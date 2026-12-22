-- 13TH INC V4 | Standalone UI preview
-- Install as a LocalScript in StarterPlayerScripts in your own Roblox Studio project.
local Players = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local Tween = game:GetService('TweenService')
local player = Players.LocalPlayer
local pg = player:WaitForChild('PlayerGui')
local old = pg:FindFirstChild('13TH_INC_V4')
if old then old:Destroy() end
local VERSION = '3.0' -- shown in the header and footer
local W, H = 768, 655
local rgb = Color3.fromRGB
local C = {bg=rgb(23,24,26), panel=rgb(27,28,31), card=rgb(40,42,46), accent=rgb(220,52,72), sel=rgb(45,24,29),
 text=rgb(238,238,240), muted=rgb(168,168,174), line=rgb(56,58,63)}
-- Change FAMILY to 'Nunito' or 'Montserrat' to try another look
local DEFAULT_SIZE = 80 -- starting UI size in percent (50 to 120)
local FAMILY = 'rbxasset://fonts/families/GothamSSm.json'
local F = {body=Font.new(FAMILY,Enum.FontWeight.Medium), medium=Font.new(FAMILY,Enum.FontWeight.SemiBold), bold=Font.new(FAMILY,Enum.FontWeight.ExtraBold)}
local function new(class, parent, props)
 local o = Instance.new(class)
 for k,v in pairs(props or {}) do o[k]=v end
 o.Parent = parent; return o
end
local function round(o,r) return new('UICorner',o,{CornerRadius=UDim.new(0,0)}) end
local function frame(p,size,pos,color)
 return new('Frame',p,{Size=size,Position=pos,BackgroundColor3=color or C.panel,BorderSizePixel=0})
end
local function at(p,x,y,w,h,color) return frame(p,UDim2.fromOffset(w,h),UDim2.fromOffset(x,y),color) end
local function label(p,txt,size,pos,fs,color,font)
 return new('TextLabel',p,{Text=txt,Size=size,Position=pos,BackgroundTransparency=1,TextColor3=color or C.text,TextSize=fs or 17,FontFace=font or F.body,TextXAlignment=Enum.TextXAlignment.Left})
end
local function button(p,txt,size,pos)
 local b=new('TextButton',p,{Text=txt,Size=size,Position=pos,BackgroundColor3=C.card,BorderSizePixel=0,TextColor3=C.text,FontFace=F.medium,TextSize=17,AutoButtonColor=false})
 round(b); return b
end

-- Line icons drawn on a 14x14 grid (no asset uploads needed)
local function seg(p,x1,y1,x2,y2)
 local dx,dy=x2-x1,y2-y1
 local f=frame(p,UDim2.fromOffset(math.sqrt(dx*dx+dy*dy)+1.5,1.5),UDim2.fromOffset((x1+x2)/2,(y1+y2)/2),C.muted)
 f.AnchorPoint=Vector2.new(.5,.5); round(f,1); f.Rotation=math.deg(math.atan2(dy,dx))
end
local function path(p,pts) for i=1,#pts-3,2 do seg(p,pts[i],pts[i+1],pts[i+2],pts[i+3]) end end
local function box(p,x,y,w,h,r)
 local f=at(p,x,y,w,h); f.BackgroundTransparency=1; new('UICorner',f,{CornerRadius=UDim.new(0,r or 0)})
 new('UIStroke',f,{Color=C.muted,Thickness=1.3})
end
local icons={
 Dashboard=function(i) box(i,1,1,4,5); box(i,9,1,4,3); box(i,1,10,4,3); box(i,9,8,4,5) end,
 Farming=function(i) box(i,4,0,6,6,6); box(i,4,8,6,6,6); box(i,0,4,6,6,6); box(i,8,4,6,6,6) end,
 Combat=function(i) path(i,{1,1,11,11}); path(i,{13,1,3,11}); path(i,{8,12,12,8}); path(i,{2,8,6,12}); path(i,{11,11,13,13}); path(i,{3,11,1,13}) end,
 Quests=function(i) box(i,3,1,9,12); path(i,{1,3,3,3}); path(i,{5,5,10,5}); path(i,{5,8,10,8}) end,
 Items=function(i) path(i,{7,1,13,4,13,10,7,13,1,10,1,4,7,1}); path(i,{1,4,7,7,13,4}); path(i,{7,7,7,13}) end,
 Movement=function(i) box(i,1,1,4,7,4); box(i,9,4,4,7,4); box(i,2,10,2,2,2); box(i,10,13,2,1,2) end,
 Statistics=function(i) at(i,1,7,3,6,C.muted); at(i,6,2,3,11,C.muted); at(i,11,5,3,8,C.muted) end,
 Settings=function(i) box(i,3,3,8,8,8); box(i,6,6,2,2,2)
  for a=0,315,45 do local c,s=math.cos(math.rad(a)),math.sin(math.rad(a)); seg(i,7+c*5,7+s*5,7+c*6.5,7+s*6.5) end end,
 Diagnostics=function(i) box(i,1,1,12,12,2); path(i,{3,8,5,8,7,4,9,10,11,7}) end,
}
local function tint(icon,color)
 for _,o in ipairs(icon:GetDescendants()) do
  if o:IsA('UIStroke') then o.Color=color elseif o:IsA('Frame') then o.BackgroundColor3=color end
 end
end

local gui=new('ScreenGui',pg,{Name='13TH_INC_V4',ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local win=frame(gui,UDim2.fromOffset(W,H),UDim2.fromScale(.5,.5),C.bg); win.AnchorPoint=Vector2.new(.5,.5); round(win,20)
new('UIStroke',win,{Color=rgb(82,85,91),Thickness=1})
win.BackgroundColor3=Color3.new(1,1,1)
new('UIGradient',win,{Rotation=70,Color=ColorSequence.new({
 ColorSequenceKeypoint.new(0,rgb(44,46,50)), ColorSequenceKeypoint.new(.12,rgb(27,28,31)), ColorSequenceKeypoint.new(.5,rgb(34,36,39)),
 ColorSequenceKeypoint.new(.8,rgb(21,22,24)), ColorSequenceKeypoint.new(1,rgb(30,31,34))})})
local scale=new('UIScale',win)
local size=DEFAULT_SIZE
local function fit()
 local cam=workspace.CurrentCamera
 local limit=cam and math.min((cam.ViewportSize.X-24)/W,(cam.ViewportSize.Y-24)/H) or 1
 scale.Scale=math.min(size/100,limit)
end
fit(); if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal('ViewportSize'):Connect(fit) end

local accent=at(win,24,10,720,3,C.accent); round(accent,2)
new('UIGradient',accent,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.5,0),NumberSequenceKeypoint.new(1,1)})})
local header=at(win,12,16,744,56); header.BackgroundTransparency=1
local brand=label(header,'13TH <font color="#DC3448">INC.</font>',UDim2.fromOffset(112,30),UDim2.fromOffset(0,9),20,C.text,F.bold); brand.RichText=true
label(header,'V'..VERSION,UDim2.fromOffset(50,30),UDim2.fromOffset(116,10),13,C.text)
local hide=button(header,'−',UDim2.fromOffset(18,24),UDim2.fromOffset(709,12)); local close=button(header,'×',UDim2.fromOffset(18,24),UDim2.fromOffset(727,12))
for _,b in ipairs({hide,close}) do b.BackgroundTransparency=1; b.TextColor3=C.muted; b.TextSize=21 end
at(win,12,74,744,1,C.line)
local side=at(win,12,95,128,489); side.BackgroundTransparency=1
label(side,'WORKSPACE',UDim2.fromOffset(112,18),UDim2.fromOffset(0,0),15,C.muted)
local main=at(win,140,95,616,489,C.panel); round(main,16); new('UIStroke',main,{Color=rgb(55,57,62)})
main.BackgroundColor3=Color3.new(1,1,1); new('UIGradient',main,{Rotation=90,Color=ColorSequence.new(rgb(33,34,38),rgb(24,25,28))})
local title=label(main,'',UDim2.fromOffset(590,28),UDim2.fromOffset(11,12),21,C.text,F.bold)
label(main,'Configuration',UDim2.fromOffset(590,20),UDim2.fromOffset(11,40),15,C.muted)
local scroll=new('ScrollingFrame',main,{Size=UDim2.fromOffset(593,410),Position=UDim2.fromOffset(11,70),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y,ScrollBarThickness=2,ScrollBarImageColor3=C.muted})
local layout=new('UIListLayout',scroll,{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,0)})
at(win,12,604,744,1,C.line)
label(win,'13TH INC. / V'..VERSION:match('^%d+'),UDim2.fromOffset(200,22),UDim2.fromOffset(12,623),15)
local key=label(win,'RIGHT SHIFT',UDim2.fromOffset(120,22),UDim2.fromOffset(636,623),15); key.TextXAlignment=Enum.TextXAlignment.Right

local values={}; local nav={}
local readout=label(win,size..'%',UDim2.fromOffset(60,22),UDim2.fromOffset(354,623),14); readout.TextXAlignment=Enum.TextXAlignment.Center
local popup, popupOwner, sliding
local function closePopup() if popup then popup:Destroy(); popup=nil; popupOwner=nil end end
local order=0
local locked=false -- true while building controls that must stay inactive
local function row(h)
 order+=1
 local f=frame(scroll,UDim2.new(1,0,0,h or 50),UDim2.new(),C.panel); f.LayoutOrder=order; f.BackgroundTransparency=1
 frame(f,UDim2.new(1,0,0,1),UDim2.new(0,0,1,-1),C.line).BackgroundTransparency=.3
 return f
end
local function note(txt) local f=row(56); local l=label(f,txt,UDim2.new(1,-28,1,0),UDim2.fromOffset(14,0),16,C.muted); l.TextWrapped=true end
local function toggle(name,onChange)
 local lock=locked
 local f=row(); label(f,name,UDim2.new(1,-80,1,0),UDim2.fromOffset(14,0))
 local b=button(f,'',UDim2.fromOffset(40,22),UDim2.new(1,-54,.5,-11))
 local knob=at(b,3,3,16,16,C.text); round(knob,8)
 local function render(t)
  local on=values[name]==true
  Tween:Create(b,TweenInfo.new(t),{BackgroundColor3=on and C.accent or rgb(48,48,53)}):Play()
  Tween:Create(knob,TweenInfo.new(t),{Position=UDim2.fromOffset(on and 21 or 3,3)}):Play()
 end
 b.Activated:Connect(function() if lock then return end; values[name]=not values[name]; render(.15); if onChange then onChange(values[name]) end end); render(0)
end
local function slider(name,lo,hi,default,suffix,onChange)
 local lock=locked
 local f=row(66); values[name]=values[name] or default
 label(f,name,UDim2.new(1,-90,0,22),UDim2.fromOffset(14,9))
 local amount=label(f,'',UDim2.fromOffset(60,22),UDim2.new(1,-74,0,9),17,C.accent); amount.TextXAlignment=Enum.TextXAlignment.Right
 -- tall invisible hit area around a thin 4px track
 local hit=new('TextButton',f,{Text='',BackgroundTransparency=1,Size=UDim2.new(1,-28,0,20),Position=UDim2.fromOffset(14,36)})
 local track=frame(hit,UDim2.new(1,0,0,6),UDim2.fromOffset(0,7),rgb(48,48,53)); round(track,3)
 local fill=frame(track,UDim2.new(),UDim2.new(),C.accent); round(fill,3)
 local thumb=frame(track,UDim2.fromOffset(14,14),UDim2.new(),C.text); thumb.AnchorPoint=Vector2.new(.5,.5); round(thumb,7)
 local function render() amount.Text=values[name]..(suffix or ''); local a=(values[name]-lo)/(hi-lo); fill.Size=UDim2.fromScale(a,1); thumb.Position=UDim2.fromScale(a,.5) end
 local function set(x) values[name]=math.floor(lo+math.clamp((x-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)*(hi-lo)+.5); render(); if onChange then onChange(values[name]) end end
 hit.InputBegan:Connect(function(i) if lock then return end; if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then sliding=set; scroll.ScrollingEnabled=false; set(i.Position.X) end end)
 render()
end
local function dropdown(name,opts)
 local f=row(50); values[name]=values[name] or opts[1]
 label(f,name,UDim2.new(.5,0,1,0),UDim2.fromOffset(14,0))
 local b=button(f,'',UDim2.fromOffset(170,34),UDim2.new(1,-182,.5,-17))
 local text=label(b,values[name],UDim2.new(1,-30,1,0),UDim2.fromOffset(12,0),16)
 local arrow=at(b,150,14,10,6); arrow.BackgroundTransparency=1; path(arrow,{1,1,5,4,9,1}); tint(arrow,C.text)
 b.Activated:Connect(function()
  if popupOwner==b then closePopup() return end
  closePopup()
  local rel=(b.AbsolutePosition-win.AbsolutePosition)/scale.Scale
  local full=#opts*30+8; local h=math.min(full,248)
  local y=rel.Y+38; if y+h>H-8 then y=rel.Y-h-4 end
  popup=new('ScrollingFrame',win,{Position=UDim2.fromOffset(rel.X,y),Size=UDim2.fromOffset(170,h),BackgroundColor3=C.card,BorderSizePixel=0,ZIndex=10,Active=true,CanvasSize=UDim2.fromOffset(0,full),ScrollingDirection=Enum.ScrollingDirection.Y,ScrollBarThickness=3,ScrollBarImageColor3=C.muted}); popupOwner=b
  new('UIStroke',popup,{Color=rgb(58,58,64)})
  for j,opt in ipairs(opts) do
   local c=button(popup,opt,UDim2.fromOffset(160,28),UDim2.fromOffset(4,4+(j-1)*30)); c.TextSize=16
   if opt==values[name] then c.TextColor3=C.accent end
   c.Activated:Connect(function() values[name]=opt; text.Text=opt; closePopup() end)
  end
 end)
end
-- Movement tools: available to every player
local RunService = game:GetService('RunService')
local allowed = true
local ZONES = workspace:WaitForChild('FlowerZones',5) or workspace:FindFirstChild('FlowerZones',true)
local FIELDS = {}
if ZONES then
 for _,zone in ipairs(ZONES:GetChildren()) do table.insert(FIELDS,zone.Name) end
 table.sort(FIELDS)
end
if #FIELDS==0 then FIELDS={'No fields found'}; warn('13TH INC: no fields found in FlowerZones') end
local walkSpeed, flyParts, flyLoop
local function parts()
 local ch=player.Character
 if ch then return ch, ch:FindFirstChildOfClass('Humanoid'), ch:FindFirstChild('HumanoidRootPart') end
end
local function setWalkSpeed(v)
 walkSpeed=v; local _,hum=parts(); if hum and allowed then hum.WalkSpeed=v end
end
local function stopFly()
 if flyLoop then flyLoop:Disconnect(); flyLoop=nil end
 if flyParts then for _,o in ipairs(flyParts) do o:Destroy() end; flyParts=nil end
 local _,hum=parts(); if hum then hum.PlatformStand=false end
end
local function setFly(on)
 stopFly()
 local _,hum,root=parts()
 if not (on and allowed and hum and root) then return end
 local att=new('Attachment',root)
 local vel=new('LinearVelocity',root,{Attachment0=att,MaxForce=1e6,VectorVelocity=Vector3.zero,RelativeTo=Enum.ActuatorRelativeTo.World})
 local turn=new('AlignOrientation',root,{Attachment0=att,Mode=Enum.OrientationAlignmentMode.OneAttachment,MaxTorque=1e6,Responsiveness=40})
 flyParts={vel,turn,att}; hum.PlatformStand=true
 flyLoop=RunService.Heartbeat:Connect(function()
  local cam=workspace.CurrentCamera; local dir=Vector3.zero
  local function down(k) return not UIS:GetFocusedTextBox() and UIS:IsKeyDown(Enum.KeyCode[k]) end
  if down('W') then dir+=cam.CFrame.LookVector end
  if down('S') then dir-=cam.CFrame.LookVector end
  if down('D') then dir+=cam.CFrame.RightVector end
  if down('A') then dir-=cam.CFrame.RightVector end
  if down('Space') then dir+=Vector3.yAxis end
  if down('LeftControl') then dir-=Vector3.yAxis end
  vel.VectorVelocity=dir.Magnitude>0 and dir.Unit*(values['Fly speed'] or 50) or Vector3.zero
  turn.CFrame=cam.CFrame.Rotation
 end)
end
-- Teleports to a Part or Model inside FlowerZones
local function teleport(name)
 local target=ZONES and ZONES:FindFirstChild(name)
 local ch,hum=parts()
 if not (allowed and ch and hum) then return false end
 local cf,sz
 if target and target:IsA('Model') then cf,sz=target:GetBoundingBox()
 elseif target and target:IsA('BasePart') then cf,sz=target.CFrame,target.Size
 else return false end
 hum.Sit=false
 ch:PivotTo(CFrame.new(cf.Position+Vector3.new(0,sz.Y/2+5,0)))
 return true
end
-- Auto swing: calls your collector modules directly, so no mouse clicks happen
local swingRun = 0
local function setAutoClick(on)
 swingRun += 1
 local run = swingRun
 if not (on and allowed) then return end
 task.spawn(function()
  local RS = game:GetService('ReplicatedStorage')
  local ok, Collectors, LocalCollect, StatCache = pcall(function()
   local folder = RS:WaitForChild('Collectors', 5)
   return require(folder), require(folder:WaitForChild('LocalCollect', 5)), require(RS:WaitForChild('ClientStatCache', 5))
  end)
  if not ok then warn('13TH INC: collector modules failed to load: '..tostring(Collectors)); return end
  while run == swingRun do
   local delayTime = 0.1
   local ch = player.Character
   local tool = ch and ch:FindFirstChildOfClass('Tool')
   -- While left click is held, the collector script is already swinging
   if tool and not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
    local swung, err = pcall(function()
     local cooldown = Collectors.GetStat(tool.Name, 'Cooldown')
     if not cooldown then return end -- not a collector
     local anim = Instance.new('StringValue')
     anim.Name = 'toolanim'; anim.Value = 'Slash'; anim.Parent = tool
     LocalCollect.Run(tool)
     delayTime = cooldown / (StatCache:Get().Transient.CollectorSpeed or 1)
    end)
    if not swung then warn('13TH INC: swing failed: '..tostring(err)); delayTime = 1 end
   end
   task.wait(delayTime)
  end
 end)
end
local respawn=player.CharacterAdded:Connect(function(ch)
 stopFly(); values['Fly']=false
 ch:WaitForChild('Humanoid'); if walkSpeed then setWalkSpeed(walkSpeed) end
end)

local pages={
 Dashboard=function() note('Welcome to 13TH INC. V4 — interface preview.'); for _,n in ipairs({'Total honey','Honey / hour','Backpack','Session time'}) do local f=row(48); label(f,n,UDim2.fromScale(.6,1),UDim2.fromOffset(12,0),16,C.muted); label(f,'—',UDim2.fromScale(.3,1),UDim2.fromScale(.7,0),20,C.accent,F.bold) end end,
 Farming=function() for _,n in ipairs({'Auto farm','Auto convert','Collect tokens','Auto sprinkler','Smart field'}) do toggle(n) end; toggle('Auto click',setAutoClick); dropdown('Field',FIELDS); slider('Convert threshold',10,100,90,'%') end,
 Combat=function() toggle('Mob farming'); dropdown('Target',{'Any','Beetle','KingBeetle'}); slider('Retreat HP',0,80,35,'%') end,
 Quests=function() toggle('Auto quests'); dropdown('Quest giver',{'Forager','Hunter'}) end,
 Items=function() toggle('Auto dispenser') end,
 Movement=function()
  local state=row(34)
  local dot=at(state,14,14,6,6,allowed and C.text or C.accent)
  label(state,allowed and 'Authorized' or 'Preview mode: movement is disabled here',UDim2.new(1,-40,1,0),UDim2.fromOffset(28,0),14,C.muted)
  locked=not allowed
  slider('Walk speed',16,150,16,nil,setWalkSpeed)
  toggle('Fly',setFly)
  slider('Fly speed',10,200,50)
  note('Fly with WASD, Space to rise, Left Ctrl to descend.')
  local status=row(34); local msg=label(status,'Teleport to a field',UDim2.new(1,-28,1,0),UDim2.fromOffset(14,0),15,C.muted)
  for i=1,#FIELDS,2 do
   local f=row(36)
   for c=0,1 do
    local name=FIELDS[i+c]
    if name then
     local btn=button(f,name,UDim2.new(.5,-6,0,30),UDim2.new(c*.5,c*6,0,2)); btn.TextSize=14
     if allowed then
      btn.Activated:Connect(function() msg.Text=teleport(name) and ('Teleported to '..name) or ('Add "'..name..'" to Workspace.Fields first') end)
     end
    end
   end
  end
  if locked then
   for _,o in ipairs(scroll:GetDescendants()) do
    if o:IsA('GuiObject') and not o:IsDescendantOf(state) and o~=state then
     if o:IsA('TextLabel') or o:IsA('TextButton') then o.TextTransparency=.55 end
     if o.BackgroundTransparency<1 then o.BackgroundTransparency=.55 end
    end
   end
   locked=false
  end
 end,
 Statistics=function() note('No live session data is connected.'); for _,n in ipairs({'Honey earned','Pollen collected','Quests completed','Mobs defeated'}) do note(n..': —') end end,
 Settings=function() toggle('Debug mode'); dropdown('Accent preference',{'Crimson','Slate','Neutral'}); note('Preferences are local preview values only. Right Shift shows or hides the window.') end,
 Diagnostics=function() note('UI initialized successfully.'); note('Gameplay backend: disconnected.'); note('Movement tools are available to every player.') end
}
local function show(name)
 closePopup(); locked=false; sliding=nil; scroll.ScrollingEnabled=true; title.Text=name
 for _,o in ipairs(scroll:GetChildren()) do if o~=layout then o:Destroy() end end
 order=0; scroll.CanvasPosition=Vector2.zero
 for k,n in pairs(nav) do
  local on=k==name
  n.button.BackgroundTransparency=on and 0 or 1
  n.text.TextColor3=on and C.accent or C.muted
  tint(n.icon,on and C.accent or C.muted)
 end
 pages[name]()
end
for i,name in ipairs({'Dashboard','Farming','Combat','Quests','Items','Movement','Statistics','Settings','Diagnostics'}) do
 local b=button(side,'',UDim2.fromOffset(112,34),UDim2.fromOffset(0,30+(i-1)*46)); b.BackgroundColor3=C.sel
 local icon=at(b,4,10,14,14); icon.BackgroundTransparency=1; icons[name](icon)
 local text=label(b,name,UDim2.fromOffset(86,34),UDim2.fromOffset(26,0),14,C.muted)
 nav[name]={button=b,icon=icon,text=text}
 b.MouseEnter:Connect(function() if title.Text~=name then Tween:Create(b,TweenInfo.new(.15),{BackgroundTransparency=.6}):Play() end end)
 b.MouseLeave:Connect(function() if title.Text~=name then Tween:Create(b,TweenInfo.new(.15),{BackgroundTransparency=1}):Play() end end); b.Activated:Connect(function() show(name) end)
end
values['Auto convert']=true; show('Farming')

local dragging,start,origin
for _,c in ipairs({{0,0},{1,0},{0,1},{1,1}}) do
 local x,y=c[1],c[2]
 local grip=new('TextButton',win,{Text='',BackgroundTransparency=1,Size=UDim2.fromOffset(20,20),AnchorPoint=Vector2.new(x,y),Position=UDim2.fromScale(x,y),ZIndex=20})
 for _,dim in ipairs({Vector2.new(10,2),Vector2.new(2,10)}) do
  local mark=frame(grip,UDim2.fromOffset(dim.X,dim.Y),UDim2.fromScale(x,y),C.muted); mark.AnchorPoint=Vector2.new(x,y); mark.ZIndex=20
 end
 grip.InputBegan:Connect(function(i)
  if i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
  closePopup()
  local center=win.AbsolutePosition+win.AbsoluteSize/2
  local function dist(p) return (Vector2.new(p.X,p.Y)-center).Magnitude end
  local first,from=math.max(dist(i.Position),1),scale.Scale*100
  sliding=function(_,p) size=math.clamp(math.floor(from*dist(p)/first+.5),50,120); readout.Text=size..'%'; fit() end
 end)
end
header.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then closePopup(); dragging=true; start=i.Position; origin=win.Position end end)
local moved=UIS.InputChanged:Connect(function(i)
 if i.UserInputType~=Enum.UserInputType.MouseMovement and i.UserInputType~=Enum.UserInputType.Touch then return end
 if sliding then sliding(i.Position.X,i.Position) elseif dragging then local d=i.Position-start; win.Position=origin+UDim2.fromOffset(d.X,d.Y) end
end)
local ended=UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false; sliding=nil; scroll.ScrollingEnabled=true end end)
local function hideWindow() closePopup(); win.Visible=false end
hide.Activated:Connect(hideWindow); close.Activated:Connect(function() closePopup(); gui:Destroy() end)
local keys=UIS.InputBegan:Connect(function(i,processed) if not processed and i.KeyCode==Enum.KeyCode.RightShift then closePopup(); win.Visible=not win.Visible end end)
gui.Destroying:Connect(function() setAutoClick(false); stopFly(); if walkSpeed then setWalkSpeed(16) end; respawn:Disconnect(); moved:Disconnect(); ended:Disconnect(); keys:Disconnect() end)
