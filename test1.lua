-- test.lua: LocalScript source for StarterPlayer > StarterPlayerScripts.
-- Requires GameServer.server.lua (BeeAction, BeeStorage, Workspace.BeeWorld).
local TIMEOUT = 10
local current = "startup"
local function diag(msg) print(`[BeeUI {string.format("%.2f", os.clock())}] {msg}`) end
local function stage(name)
	if current ~= "startup" then diag("DONE  " .. current) end
	current = name
	diag("BEGIN " .. name)
end

local function need(parent, name, class)
	local path = parent:GetFullName() .. "." .. name
	diag(`  waiting for {path}`)
	local child = parent:WaitForChild(name, TIMEOUT)
	if not child then
		error(`Missing dependency: {path} ({class}) not found after {TIMEOUT}s`, 2)
	end
	if not child:IsA(class) then
		error(`Wrong dependency: {path} is a {child.ClassName}, expected {class}`, 2)
	end
	return child
end

diag("Script started")

local function init()
	stage("1 services and local player")
	local Players = game:GetService("Players")
	local RS = game:GetService("ReplicatedStorage")
	local UIS = game:GetService("UserInputService")
	local Tween = game:GetService("TweenService")
	assert(game:GetService("RunService"):IsClient() and Players.LocalPlayer, "test.lua must run as a LocalScript on the client")
	local function invoke(...)
		local storage = RS:FindFirstChild("BeeStorage")
		if not (storage and storage:IsA("RemoteFunction")) then error("ReplicatedStorage.BeeStorage is unavailable", 0) end
		local args, result = table.pack(...), nil
		local worker = task.spawn(function()
			result = table.pack(pcall(storage.InvokeServer, storage, table.unpack(args, 1, args.n)))
		end)
		local began = os.clock()
		while not result and os.clock() - began < TIMEOUT do task.wait(0.05) end
		if not result then
			task.cancel(worker)
			error(`BeeStorage did not answer "{args[1]}" within {TIMEOUT}s`, 0)
		end
		if not result[1] then error(result[2], 0) end
		return result[2]
	end
	stage("2 configuration")
	-- ===== Config =====
	local Config
	do
		local Http = game:GetService("HttpService")
		local RS = game:GetService("ReplicatedStorage")

		local DEFAULTS = {
			AutoFarm = false, AutoConvert = true, Tokens = false, Sprinkler = false, SmartField = false,
			Combat = false, Quests = false, Dispenser = false, Debug = false,
			Field = "Sunflower", Pattern = "Circle", Target = "Any", NPC = "Forager", Accent = "Gold",
			Threshold = 90, RetreatHP = 35, WalkSpeed = 24,
			ToggleKey = "RightShift", StopKey = "P",
		}
		local FEATURES = { "AutoFarm", "AutoConvert", "Tokens", "Sprinkler", "Combat", "Quests", "Dispenser" }

		local changed = Instance.new("BindableEvent")
		Config = { values = table.clone(DEFAULTS), slot = 1, Changed = changed.Event }
		local pending

		function Config.save()
			if not Config.ready then return end
			local ok, err = pcall(function()
				invoke("save", Config.slot, Http:JSONEncode(Config.values))
			end)
			if not ok then warn("[BeeAuto] save:", err) end
		end

		local function queueSave()
			if pending then task.cancel(pending) end
			pending = task.delay(2, function()
				pending = nil
				Config.save()
			end)
		end

		function Config.set(key, value)
			if type(DEFAULTS[key]) ~= type(value) or Config.values[key] == value then return end
			Config.values[key] = value
			changed:Fire(key)
			queueSave()
		end

		function Config.export()
			return Http:JSONEncode(Config.values)
		end

		-- Unknown keys and wrong types are ignored
		function Config.import(text)
			local ok, data = pcall(Http.JSONDecode, Http, text)
			if not ok or type(data) ~= "table" then return false end
			for key, default in DEFAULTS do
				if type(data[key]) == type(default) then Config.values[key] = data[key] end
			end
			changed:Fire("*")
			queueSave()
			return true
		end

		function Config.reset()
			Config.values = table.clone(DEFAULTS)
			changed:Fire("*")
			queueSave()
		end

		function Config.load(slot)
			if pending then
				task.cancel(pending); pending = nil
				Config.save()
				task.wait(0.6)
			end
			local ok, data = pcall(invoke, "load", slot)
			if not ok then warn(`[BeeUI] Profile {slot} not loaded: {data}`); return false end
			Config.slot, Config.ready = slot, true
			Config.values = table.clone(DEFAULTS)
			if not (type(data) == "string" and Config.import(data)) then changed:Fire("*") end
			return true
		end

		function Config.stopAll()
			for _, key in FEATURES do Config.values[key] = false end
			changed:Fire("*")
			queueSave()
		end
	end

	stage("3 automation")
	-- ===== Auto =====
	local Auto
	do
		-- ONE thread decides ONE activity at a time, so features can never fight over movement.
		local Players = game:GetService("Players")
		local RS = game:GetService("ReplicatedStorage")
		local Pathfinding = game:GetService("PathfindingService")

		local player = Players.LocalPlayer
		local Action, World, Fields, Mobs, Tokens

		Auto = { status = "Idle", field = "-", errors = {}, found = {} }

		local DEPS = {
			{ "BeeAction", "ReplicatedStorage", "RemoteEvent" }, { "BeeStorage", "ReplicatedStorage", "RemoteFunction" },
			{ "BeeWorld", "Workspace", "Folder" }, { "Fields", "BeeWorld", "Folder" }, { "Mobs", "BeeWorld", "Folder" },
			{ "Tokens", "BeeWorld", "Folder" }, { "Hive", "BeeWorld", "BasePart" }, { "Dispenser", "BeeWorld", "BasePart" },
			{ "Forager", "BeeWorld", "BasePart" }, { "Hunter", "BeeWorld", "BasePart" }, { "Sunflower", "Fields", "BasePart" },
			{ "Clover", "Fields", "BasePart" }, { "Berry", "Fields", "BasePart" },
		}
		local REQUIRES = {
			AutoFarm = { "BeeAction", "Fields", "PlayerData" },
			AutoConvert = { "BeeAction", "Hive", "PlayerData" },
			Tokens = { "Fields", "Tokens" },
			Sprinkler = { "BeeAction", "Fields" },
			SmartField = { "Fields" },
			Combat = { "BeeAction", "Mobs", "Hive" },
			Quests = { "BeeAction", "Forager", "Hunter", "Fields", "Mobs", "PlayerData" },
			Dispenser = { "BeeAction", "Dispenser", "PlayerData" },
		}

		function Auto.probe()
			local found, report, signature = {}, {}, ""
			local roots = { ReplicatedStorage = RS, Workspace = workspace }
			for _, dep in DEPS do
				local name, parentName, class = dep[1], dep[2], dep[3]
				local parent = roots[parentName] or found[parentName]
				local child = parent and parent:FindFirstChild(name)
				if child and child:IsA(class) then found[name] = child; signature ..= name end
				table.insert(report, { path = parentName .. "." .. name, ok = found[name] ~= nil,
					why = child and `is a {child.ClassName}, expected {class}` or `{class} not found` })
			end
			local data = player:GetAttribute("Honey") ~= nil
			if data then found.PlayerData = true; signature ..= "PlayerData" end
			table.insert(report, { path = "Player attributes", ok = data, why = "Honey attribute not set by GameServer" })
			Auto.found = found
			Action, World, Fields, Mobs, Tokens = found.BeeAction, found.BeeWorld, found.Fields, found.Mobs, found.Tokens
			return report, signature
		end

		function Auto.missing(key)
			local list = {}
			for _, name in REQUIRES[key] or {} do
				if not Auto.found[name] then table.insert(list, name) end
			end
			return list
		end

		local function effective() -- saved settings minus unavailable features
			local v = table.clone(Config.values)
			for key in REQUIRES do
				if #Auto.missing(key) > 0 then v[key] = false end
			end
			return v
		end
		local thread, converting, sprinklerField
		local stuck, step = 0, 0

		local function log(msg)
			if Config.values.Debug then print("[BeeAuto]", msg) end
		end
		local function get(key) return player:GetAttribute(key) or 0 end
		local function flat(a, b) return ((a - b) * Vector3.new(1, 0, 1)).Magnitude end

		local function body()
			local c = player.Character
			local h = c and c:FindFirstChildOfClass("Humanoid")
			local r = c and c:FindFirstChild("HumanoidRootPart")
			if h and r and h.Health > 0 then return c, h, r end
			return nil
		end

		local function moveTo(goal, reach)
			local char, hum, root = body()
			if not char then return false end
			if flat(root.Position, goal) <= reach then return true end
			local path = Pathfinding:CreatePath({ AgentCanJump = true })
			local ok = pcall(path.ComputeAsync, path, root.Position, goal)
			local points = (ok and path.Status == Enum.PathStatus.Success) and path:GetWaypoints()
				or { { Position = goal, Action = Enum.PathWaypointAction.Walk } }
			for i, point in points do
				local started = os.clock()
				while flat(root.Position, point.Position) > (i == #points and reach or 3) do
					if hum.Health <= 0 or not root.Parent then return false end
					if point.Action == Enum.PathWaypointAction.Jump then hum.Jump = true end
					hum:MoveTo(point.Position)
					task.wait(0.1)
					if os.clock() - started > 5 then -- movement timeout
						stuck += 1
						hum.Jump = true
						log("Movement timeout " .. stuck)
						if stuck >= 3 then
							char:PivotTo(CFrame.new(goal + Vector3.new(0, 5, 0)))
							stuck = 0
						end
						return false
					end
				end
			end
			stuck = 0
			return true
		end

		local function goPad(name, label)
			Auto.status = label
			local target = World:FindFirstChild(name)
			if not target then error("Missing BeeWorld." .. name) end
			return moveTo(target.Position, 5)
		end

		local function chooseField()
			if not Fields then return nil end
			if Config.values.SmartField then
				for _, f in Fields:GetChildren() do
					if (f:GetAttribute("BoostUntil") or 0) > workspace:GetServerTimeNow() then return f end
				end
			end
			return Fields:FindFirstChild(Config.values.Field)
		end

		local function findMob(forced)
			local _, _, root = body()
			local want = forced and "Any" or Config.values.Target
			local best, score = nil, math.huge
			for _, m in Mobs:GetChildren() do
				if root and (want == "Any" or m.Name == want) then
					local d = flat(root.Position, m.Position)
					if d < score then best, score = m, d end
				end
			end
			return best
		end

		local function bestToken(field)
			local _, _, root = body()
			local weights = { Boost = 6, Ability = 3, Honey = 1 }
			local best, score = nil, 0
			for _, t in Tokens:GetChildren() do
				if root and t:GetAttribute("Field") == field.Name then
					local s = (weights[t.Name] or 1) / (flat(root.Position, t.Position) + 5)
					if s > score then best, score = t, s end
				end
			end
			return best
		end

		local function patternPoint(field)
			step += 1
			local p = Config.values.Pattern
			if p == "Circle" then
				return field.Position + Vector3.new(math.cos(step * 0.7) * 14, 0, math.sin(step * 0.7) * 14)
			elseif p == "Zigzag" then
				return field.Position + Vector3.new(step % 2 == 0 and 15 or -15, 0, (step % 8) * 4 - 14)
			end
			return field.Position + Vector3.new(math.random(-16, 16), 0, math.random(-16, 16))
		end

		local function think()
			local v = effective()
			local _, hum, root = body()
			if not hum then Auto.status = "Waiting for character"; return end

			if v.Combat and hum.Health / hum.MaxHealth * 100 < v.RetreatHP then
				while hum.Parent and hum.Health > 0 and hum.Health < hum.MaxHealth * 0.9 do
					goPad("Hive", "Retreating")
					task.wait(0.5)
				end
				return
			end

			local pollen, cap = get("Pollen"), get("Capacity")
			if v.AutoConvert and pollen > 0 and pollen >= cap * v.Threshold / 100 then converting = true end
			if converting and v.AutoConvert and pollen > 0 then
				if goPad("Hive", "Converting") then Action:FireServer("Convert") end
				return
			end
			converting = false

			local farm, fight = v.AutoFarm, v.Combat
			if v.Quests then
				local quest = player:GetAttribute("Quest")
				if quest == "" then
					if goPad(v.NPC, "Accepting quest") then Action:FireServer("Accept", v.NPC); task.wait(0.5) end
					return
				elseif get("Progress") >= get("Goal") then
					if goPad(quest, "Turning in") then Action:FireServer("TurnIn", quest); task.wait(0.5) end
					return
				end
				farm, fight = farm or quest == "Forager", fight or quest == "Hunter"
			end

			if v.Dispenser and workspace:GetServerTimeNow() >= get("DispenserAt") then
				if goPad("Dispenser", "Dispenser") then Action:FireServer("Dispense"); task.wait(0.5) end
				return
			end

			if fight then
				local mob = findMob(v.Quests and player:GetAttribute("Quest") == "Hunter")
				if mob then
					Auto.status = "Fighting " .. mob.Name
					if moveTo(mob.Position, 9) and mob.Parent then Action:FireServer("Attack", mob) end
					task.wait(0.3)
					return
				end
			end

			local field = chooseField()
			if not field or not (farm or v.Tokens or v.Sprinkler) then Auto.status = "Idle"; return end
			Auto.field = field.Name
			if math.abs(root.Position.X - field.Position.X) > 18 or math.abs(root.Position.Z - field.Position.Z) > 18 then
				Auto.status = "Travelling"
				moveTo(field.Position, 8)
				return
			end
			if v.Sprinkler and sprinklerField ~= field then
				Action:FireServer("Sprinkler")
				sprinklerField = field
			end
			local token = v.Tokens and bestToken(field)
			Auto.status = token and ("Token: " .. token.Name) or (farm and "Farming" or "Watching field")
			if farm and get("Pollen") < cap then Action:FireServer("Scoop") end
			if token then
				moveTo(token.Position, 3)
			elseif farm then
				moveTo(patternPoint(field), 3)
			end
		end

		function Auto.stop()
			if thread then task.cancel(thread); thread = nil end
			local _, hum, root = body()
			if hum then hum:MoveTo(root.Position) end
			Auto.status, converting = "Idle", false
		end

		function Auto.refresh() -- cancel everything, then restart only if something is enabled
			Auto.stop()
			local v = effective()
			if not (v.AutoFarm or v.AutoConvert or v.Tokens or v.Sprinkler or v.Combat or v.Quests or v.Dispenser) then return end
			thread = task.spawn(function()
				while true do
					local ok, err = xpcall(think, debug.traceback)
					if not ok then
						table.insert(Auto.errors, os.date("%X") .. " " .. err)
						if #Auto.errors > 20 then table.remove(Auto.errors, 1) end
						warn("[BeeAuto]", err)
						task.wait(2)
					end
					task.wait(0.15)
				end
			end)
		end

		player.CharacterAdded:Connect(function()
			sprinklerField, stuck = nil, 0
			Auto.refresh()
		end)
	end

	stage("4 window")
	-- ===== Interface =====
	local player = Players.LocalPlayer

	local ACCENTS = { Gold = Color3.fromRGB(240, 175, 40), Blue = Color3.fromRGB(70, 140, 255), Green = Color3.fromRGB(60, 190, 110) }
	local DARK, MID = Color3.fromRGB(24, 25, 30), Color3.fromRGB(40, 42, 50)
	local refreshers, binding = {}, nil

	local function new(class, props, parent)
		local o = Instance.new(class)
		if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
		if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
			o.Font, o.TextSize, o.TextColor3, o.Text = Enum.Font.Gotham, 13, Color3.new(1, 1, 1), ""
			o.BackgroundColor3 = MID
		end
		for k, v in props do o[k] = v end
		o.Parent = parent
		return o
	end
	local function accent() return ACCENTS[Config.values.Accent] or ACCENTS.Gold end

	local gui = new("ScreenGui", { Name = "BeeAuto", ResetOnSpawn = false }, need(player, "PlayerGui", "PlayerGui"))
	local window = new("Frame", { Size = UDim2.fromOffset(520, 360), Position = UDim2.new(0.5, -260, 0.5, -180), BackgroundColor3 = DARK }, gui)
	local bar = new("TextLabel", { Size = UDim2.new(1, 0, 0, 30), Text = "  Bee Automation", TextXAlignment = Enum.TextXAlignment.Left }, window)
	local content = new("Frame", { Size = UDim2.new(1, 0, 1, -30), Position = UDim2.fromOffset(0, 30), BackgroundTransparency = 1 }, window)
	local tabs = new("Frame", { Size = UDim2.new(0, 100, 1, 0), BackgroundTransparency = 1 }, content)
	new("UIListLayout", { Padding = UDim.new(0, 2) }, tabs)
	local search = new("TextBox", { Size = UDim2.new(1, -110, 0, 24), Position = UDim2.fromOffset(105, 4), PlaceholderText = "Search this tab", ClearTextOnFocus = false }, content)
	local hint = new("TextLabel", { Size = UDim2.new(1, -110, 0, 20), Position = UDim2.new(0, 105, 1, -22), BackgroundTransparency = 1, TextSize = 11 }, content)

	local function notify(text)
		local n = new("TextLabel", { TextWrapped = true, Size = UDim2.fromOffset(250, 48), Position = UDim2.new(1, -260, 1, -64), Text = text, BackgroundColor3 = accent(), TextColor3 = DARK }, gui)
		task.delay(3, n.Destroy, n)
	end

	local pages, current = {}, nil
	local function show(name)
		current = pages[name]
		search.Text = ""
		for _, page in pages do page.Visible = page == current end
	end
	local function addPage(name)
		local page = new("ScrollingFrame", { Size = UDim2.new(1, -110, 1, -56), Position = UDim2.fromOffset(105, 32), BackgroundTransparency = 1,
			AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollBarThickness = 4, Visible = false }, content)
		new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, page)
		pages[name] = page
		new("TextButton", { Size = UDim2.new(1, 0, 0, 28), Text = name }, tabs).Activated:Connect(function() show(name) end)
		return page
	end

	local function row(page, class, label, tip, height)
		local r = new(class, { Size = UDim2.new(1, -8, 0, height or 28), LayoutOrder = #page:GetChildren() }, page)
		r:SetAttribute("Search", string.lower(label))
		r.MouseEnter:Connect(function() hint.Text = tip or "" end)
		return r
	end
	local function button(page, label, tip, fn)
		local b = row(page, "TextButton", label, tip)
		b.Text = label
		b.Activated:Connect(function() fn(b) end)
		return b
	end

	local function toggle(page, key, label, tip)
		local b = button(page, label, tip, function()
			local gaps = Auto.missing(key)
			if #gaps > 0 then
				notify("Unavailable, missing: " .. table.concat(gaps, ", "))
			else
				Config.set(key, not Config.values[key])
			end
		end)
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.Text = "  " .. label
		local track = new("Frame", { Size = UDim2.fromOffset(34, 16), Position = UDim2.new(1, -42, 0.5, -8) }, b)
		local knob = new("Frame", { Size = UDim2.fromOffset(12, 12) }, track)
		table.insert(refreshers, function()
			local blocked = #Auto.missing(key) > 0
			local on = Config.values[key] and not blocked
			b.Text = "  " .. label .. (blocked and " (unavailable)" or "")
			b.TextColor3 = blocked and Color3.fromRGB(130, 132, 140) or Color3.new(1, 1, 1)
			track.BackgroundColor3 = on and accent() or DARK
			Tween:Create(knob, TweenInfo.new(0.15), { Position = UDim2.fromOffset(on and 20 or 2, 2) }):Play()
		end)
	end

	local function slider(page, key, label, min, max)
		local b = row(page, "TextButton", label, "Click or drag to set " .. label)
		local fill = new("Frame", { Size = UDim2.new(0, 0, 0, 3), Position = UDim2.new(0, 0, 1, -3) }, b)
		local dragging = false
		local function setAt(x)
			local t = math.clamp((x - b.AbsolutePosition.X) / b.AbsoluteSize.X, 0, 1)
			Config.set(key, math.floor(min + (max - min) * t + 0.5))
		end
		b.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				setAt(i.Position.X)
			end
		end)
		UIS.InputChanged:Connect(function(i)
			if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then setAt(i.Position.X) end
		end)
		UIS.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
		end)
		table.insert(refreshers, function()
			b.Text = label .. ": " .. Config.values[key]
			fill.Size = UDim2.new((Config.values[key] - min) / (max - min), 0, 0, 3)
			fill.BackgroundColor3 = accent()
		end)
	end

	local function dropdown(page, key, label, options)
		local holder = row(page, "Frame", label, "Choose " .. label)
		holder.AutomaticSize, holder.BackgroundTransparency = Enum.AutomaticSize.Y, 1
		new("UIListLayout", {}, holder)
		local head = new("TextButton", { Size = UDim2.new(1, 0, 0, 28) }, holder)
		local list = {}
		local function open(state)
			for _, o in list do o.Visible = state end
		end
		head.Activated:Connect(function() open(not list[1].Visible) end)
		for _, name in options do
			local o = new("TextButton", { Size = UDim2.new(1, 0, 0, 22), Text = name, Visible = false, BackgroundColor3 = DARK }, holder)
			o.Activated:Connect(function() open(false); Config.set(key, name) end)
			table.insert(list, o)
		end
		table.insert(refreshers, function() head.Text = label .. ": " .. Config.values[key] .. "  ▼" end)
	end

	stage("5 tabs and controls")
	local dash = addPage("Dashboard")
	local summary = row(dash, "TextLabel", "status", nil, 130)
	local graph = row(dash, "Frame", "graph", "Honey earned per 5 seconds", 80)
	graph.BackgroundColor3 = MID
	local bars = {}
	for i = 1, 30 do
		bars[i] = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale((i - 1) / 30, 1), Size = UDim2.fromScale(1 / 40, 0) }, graph)
	end

	local farm = addPage("Farming")
	toggle(farm, "AutoFarm", "Auto farm", "Scoops pollen in the chosen field")
	toggle(farm, "AutoConvert", "Auto convert", "Returns to the hive when the bag is full")
	toggle(farm, "Tokens", "Collect tokens", "Boost, then ability, then honey tokens")
	toggle(farm, "Sprinkler", "Auto sprinkler", "Places one sprinkler per field visit")
	toggle(farm, "SmartField", "Smart field", "Goes to whichever field is boosted")
	dropdown(farm, "Field", "Field", { "Sunflower", "Clover", "Berry" })
	dropdown(farm, "Pattern", "Pattern", { "Circle", "Zigzag", "Random" })
	slider(farm, "Threshold", "Convert at %", 10, 100)

	local combat = addPage("Combat")
	toggle(combat, "Combat", "Mob farming", "Fights mobs; bosses have a larger body")
	dropdown(combat, "Target", "Target", { "Any", "Beetle", "KingBeetle" })
	slider(combat, "RetreatHP", "Retreat below HP %", 0, 80)
	local mobInfo = row(combat, "TextLabel", "respawn mobs", nil, 50)

	local quests = addPage("Quests")
	toggle(quests, "Quests", "Auto quests", "Accepts, completes and turns in")
	dropdown(quests, "NPC", "Quest giver (priority)", { "Forager", "Hunter" })
	local questInfo = row(quests, "TextLabel", "progress", nil, 40)

	local items = addPage("Items")
	toggle(items, "Dispenser", "Auto dispenser", "Collects whenever the cooldown ends")

	local movement = addPage("Movement")
	slider(movement, "WalkSpeed", "Walk speed", 16, 60)

	local statsPage = addPage("Statistics")
	local statText = row(statsPage, "TextLabel", "statistics", nil, 170)

	local settings = addPage("Settings")
	toggle(settings, "Debug", "Debug mode", "Prints activity to Output")
	dropdown(settings, "Accent", "Accent colour", { "Gold", "Blue", "Green" })
	for slot = 1, 3 do
		button(settings, "Load profile " .. slot, "Switches profile; changes autosave to it", function()
			notify(Config.load(slot) and "Profile " .. slot .. " loaded" or "Storage unavailable, see Diagnostics")
		end)
	end
	local box = row(settings, "TextBox", "import export", "Export here, or paste JSON to import", 50)
	box.ClearTextOnFocus, box.TextWrapped, box.MultiLine = false, true, true
	button(settings, "Export", "Writes settings to the box", function() box.Text = Config.export() end)
	button(settings, "Import", "Reads settings from the box", function()
		notify(Config.import(box.Text) and "Imported" or "Invalid JSON")
	end)
	button(settings, "Reset defaults", "Restores every setting", Config.reset)
	for _, pair in { { "ToggleKey", "Show/hide key" }, { "StopKey", "Emergency stop key" } } do
		local b = button(settings, pair[2], "Click, then press a key", function(btn)
			binding = pair[1]
			btn.Text = "Press a key..."
		end)
		table.insert(refreshers, function() b.Text = pair[2] .. ": " .. Config.values[pair[1]] end)
	end

	local diagPage = addPage("Diagnostics")
	local depText = row(diagPage, "TextLabel", "dependencies server status", "Server objects this client needs", 250)
	local featureText = row(diagPage, "TextLabel", "features errors", "Disabled features and the latest error", 190)
	for _, label in { depText, featureText } do
		label.RichText, label.TextWrapped, label.TextSize = true, true, 12
		label.TextXAlignment, label.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
	end

	stage("6 window controls and input")
	local function stopAll()
		Auto.stop()
		Config.stopAll()
		notify("Emergency stop: all automation off")
	end
	local stopButton = new("TextButton", { Size = UDim2.fromOffset(60, 22), Position = UDim2.new(1, -96, 0, 4), Text = "STOP", BackgroundColor3 = Color3.fromRGB(200, 50, 50) }, window)
	stopButton.Activated:Connect(stopAll)
	new("TextButton", { Size = UDim2.fromOffset(28, 22), Position = UDim2.new(1, -32, 0, 4), Text = "–" }, window).Activated:Connect(function()
		content.Visible = not content.Visible
		window.Size = UDim2.fromOffset(520, content.Visible and 360 or 30)
	end)

	local dragFrom, startPos
	bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragFrom, startPos = i.Position, window.Position
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragFrom and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - dragFrom
			window.Position = startPos + UDim2.fromOffset(d.X, d.Y)
		end
	end)

	local function applySpeed(char)
		local hum = char and char:WaitForChild("Humanoid", 5)
		if char and not hum then warn("[BeeUI] Missing dependency: Humanoid not found after 5s; walk speed not applied") end
		if hum then hum.WalkSpeed = math.clamp(Config.values.WalkSpeed, 16, 60) end
	end
	player.CharacterAdded:Connect(applySpeed)

	local function render(key)
		for _, fn in refreshers do fn() end
		for _, b in bars do b.BackgroundColor3 = accent() end
		task.spawn(applySpeed, player.Character)
		if key ~= "Accent" and key ~= "ToggleKey" and key ~= "StopKey" and key ~= "Debug" then Auto.refresh() end
	end
	Config.Changed:Connect(render)

	UIS.InputBegan:Connect(function(input, processed)
		if input.UserInputType ~= Enum.UserInputType.Keyboard or UIS:GetFocusedTextBox() then return end
		local name = input.KeyCode.Name
		if binding then
			local key = binding
			binding = nil
			Config.set(key, name)
			render("ToggleKey")
		elseif name == Config.values.StopKey then
			stopAll()
		elseif name == Config.values.ToggleKey and not processed then
			window.Visible = not window.Visible
		end
	end)

	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragFrom = nil end
	end)

	search:GetPropertyChangedSignal("Text"):Connect(function()
		local q = string.lower(search.Text)
		for _, r in current:GetChildren() do
			if r:IsA("GuiObject") then r.Visible = string.find(r:GetAttribute("Search"), q, 1, true) ~= nil end
		end
	end)

	stage("7 first render")
	show("Dashboard")
	render("Accent")
	stage("8 server monitor")
	local function get(k) return player:GetAttribute(k) or 0 end
	local started, dataStart, honey0, pollen0, lastHoney = os.clock(), nil, 0, 0, 0
	local ticks, wasBoss, signature, warned, loadTried, shown, lastProblem = 0, false, nil, {}, false, false, nil

	local function update()
		local t = os.clock() - started
		local report, found = Auto.probe()
		local lines, gaps = {}, 0
		for _, r in report do
			if r.ok then
				warned[r.path] = nil
				table.insert(lines, `<font color="#5ccf80">OK</font>  {r.path}`)
			else
				gaps += 1
				local late = t >= TIMEOUT
				if late and not warned[r.path] then
					warned[r.path] = true
					warn(`[BeeUI] Missing dependency: {r.path} ({r.why})`)
				end
				table.insert(lines, late and `<font color="#ff6b6b">MISSING</font>  {r.path}: {r.why}` or `WAITING  {r.path}`)
			end
		end
		depText.Text = table.concat(lines, "\n")
		if found ~= signature then signature = found; render("*") end

		local off = {}
		for _, key in { "AutoFarm", "AutoConvert", "Tokens", "Sprinkler", "SmartField", "Combat", "Quests", "Dispenser" } do
			local need_ = Auto.missing(key)
			if #need_ > 0 then table.insert(off, `{key}: needs {table.concat(need_, ", ")}`) end
		end
		local last = Auto.errors[#Auto.errors]
		featureText.Text = (#off == 0 and "All features available" or "Disabled:\n" .. table.concat(off, "\n"))
			.. (Config.ready and "" or "\nProfiles not loaded: settings are not being saved")
			.. (last and "\nLast error: " .. string.match(last, "[^\n]*"):gsub("<", "&lt;") or "")
		if gaps > 0 and t >= TIMEOUT and not shown then
			shown = true
			if pages.Dashboard.Visible then show("Diagnostics") end
			notify(`{gaps} dependencies missing, see Diagnostics`)
		end

		if Auto.found.BeeStorage and not loadTried then
			loadTried = true
			task.spawn(function()
				if Config.load(1) then notify("Profile 1 loaded") end
			end)
		end
		if Auto.found.PlayerData and not dataStart then
			dataStart, honey0, pollen0, lastHoney = os.clock(), get("Honey"), get("PollenTotal"), get("Honey")
		end

		local hours = math.max(dataStart and os.clock() - dataStart or 0, 1) / 3600
		local earned = get("Honey") - honey0
		summary.Text = string.format("Server: %s\nStatus: %s\nField: %s\nBackpack: %d%%\nHoney: %d\nSession: %02d:%02d:%02d",
			gaps == 0 and "ready" or gaps .. " missing", Auto.status, Auto.field, get("Pollen") / math.max(get("Capacity"), 1) * 100,
			get("Honey"), t // 3600, t // 60 % 60, t % 60)
		statText.Text = string.format("Session honey: %d\nHoney/hour: %d\nPollen/hour: %d\nQuests done: %d\nItems collected: %d\nMobs defeated: %d\nErrors logged: %d",
			earned, earned / hours, (get("PollenTotal") - pollen0) / hours, get("QuestsDone"), get("Items"), get("Kills"), #Auto.errors)
		local quest = player:GetAttribute("Quest") or ""
		questInfo.Text = quest == "" and "No active quest"
			or string.format("%s: %d / %d", quest, math.min(get("Progress"), get("Goal")), get("Goal"))

		local names, boss = {}, false
		for _, m in (Auto.found.Mobs and Auto.found.Mobs:GetChildren() or {}) do
			table.insert(names, m.Name .. " " .. tostring(m:GetAttribute("Health")))
			boss = boss or m:GetAttribute("Boss")
		end
		mobInfo.Text = "Alive: " .. table.concat(names, ", ")
		if boss and not wasBoss then notify("Boss detected") end
		wasBoss = boss
		ticks += 1
		if ticks % 5 == 0 then
			for i = 1, 29 do bars[i].Size = bars[i + 1].Size end
			bars[30].Size = UDim2.fromScale(1 / 40, math.clamp((get("Honey") - lastHoney) / 500, 0, 1))
			lastHoney = get("Honey")
		end
	end

	diag("DONE  " .. current)
	return function()
		while true do
			local ok, problem = xpcall(update, debug.traceback)
			if not ok and problem ~= lastProblem then
				lastProblem = problem
				warn(`[BeeUI] Monitor error\n{problem}`)
			end
			task.wait(1)
		end
	end
end

local ok, result = xpcall(init, debug.traceback)
if not ok then
	warn(`[BeeUI] STARTUP FAILED during stage "{current}"\n{result}`)
	return
end
diag("Startup complete")
local ran, problem = xpcall(result, debug.traceback)
if not ran then warn(`[BeeUI] Statistics loop stopped\n{problem}`) end
