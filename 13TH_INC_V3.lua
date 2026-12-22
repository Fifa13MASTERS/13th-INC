-- 13TH INC V3 | Standalone UI preview
-- Install as a LocalScript in StarterPlayerScripts in your own Roblox Studio project.
local Players = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local Tween = game:GetService('TweenService')
local player = Players.LocalPlayer
local pg = player:WaitForChild('PlayerGui')
local old = pg:FindFirstChild('13TH_INC_V3')
if old then old:Destroy() end
local C = {bg=Color3.fromRGB(15,15,17), panel=Color3.fromRGB(20,20,23), card=Color3.fromRGB(29,29,33), accent=Color3.fromRGB(218,52,72), text=Color3.fromRGB(239,239,241), muted=Color3.fromRGB(145,145,153), line=Color3.fromRGB(49,49,55)}
local function new(class, parent, props)
 local o=Instance.new(class)
 for k,v in pairs(props or {}) do o[k]=v end
 o.Parent=parent; return o
end
local function round(o,r) new('UICorner',o,{CornerRadius=UDim.new(0,r or 6)}) end
local function stroke(o) new('UIStroke',o,{Color=C.line,Thickness=1}) end
local function frame(p,size,pos,color)
 return new('Frame',p,{Size=size,Position=pos,BackgroundColor3=color or C.panel,BorderSizePixel=0})
end
local function label(p,txt,size,pos,fs,color,bold)
 return new('TextLabel',p,{Text=txt,Size=size,Position=pos,BackgroundTransparency=1,TextColor3=color or C.text,TextSize=fs or 14,Font=bold and Enum.Font.GothamMedium or Enum.Font.BuilderSans,TextXAlignment=Enum.TextXAlignment.Left})
end
local function button(p,txt,size,pos)
 local b=new('TextButton',p,{Text=txt,Size=size,Position=pos,BackgroundColor3=C.card,BorderSizePixel=0,TextColor3=C.text,Font=Enum.Font.BuilderSansMedium,TextSize=14,AutoButtonColor=true}); round(b); return b
end
local gui=new('ScreenGui',pg,{Name='13TH_INC_V3',ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local win=frame(gui,UDim2.fromOffset(700,470),UDim2.new(.5,-350,.5,-235),C.bg); round(win,10); stroke(win)
local scale=new('UIScale',win,{Scale=1})
local function fit() local cam=workspace.CurrentCamera; if cam then scale.Scale=math.min(1,(cam.ViewportSize.X-24)/700,(cam.ViewportSize.Y-24)/470) end end
fit(); if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal('ViewportSize'):Connect(fit) end
local topLine=frame(win,UDim2.new(1,-24,0,2),UDim2.fromOffset(12,0),C.accent)
local header=frame(win,UDim2.new(1,-24,0,56),UDim2.fromOffset(12,8),C.bg)
label(header,'13TH INC.',UDim2.fromOffset(230,30),UDim2.fromOffset(10,0),22,C.text,true)
label(header,'S T U D I O   /   V3.0',UDim2.fromOffset(260,20),UDim2.fromOffset(11,30),11,C.muted)
local hide=button(header,'—',UDim2.fromOffset(34,30),UDim2.new(1,-76,0,10)); local close=button(header,'×',UDim2.fromOffset(34,30),UDim2.new(1,-36,0,10))
local side=frame(win,UDim2.fromOffset(150,352),UDim2.fromOffset(12,72),C.panel); round(side,7)
local main=frame(win,UDim2.fromOffset(514,352),UDim2.fromOffset(174,72),C.panel); round(main,7)
local title=label(main,'Dashboard',UDim2.new(1,-28,0,30),UDim2.fromOffset(14,8),20,C.text,true)
local scroll=new('ScrollingFrame',main,{Size=UDim2.new(1,-24,1,-52),Position=UDim2.fromOffset(12,44),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3,ScrollBarImageColor3=C.accent})
local layout=new('UIListLayout',scroll,{Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder})
local separator=frame(win,UDim2.new(1,-40,0,1),UDim2.fromOffset(20,429),C.line)
local footer=label(win,'UI PREVIEW  •  Gameplay disconnected',UDim2.fromOffset(480,28),UDim2.fromOffset(20,432),12,C.muted)
label(win,'RIGHT SHIFT',UDim2.fromOffset(110,28),UDim2.fromOffset(580,432),11,C.accent,true)
local values={}; local nav={}; local active
local function row(h) local f=frame(scroll,UDim2.new(1,-6,0,h or 48),UDim2.new(),C.panel); local line=frame(f,UDim2.new(1,0,0,1),UDim2.new(0,0,1,-1),C.line); line.BackgroundTransparency=.55; return f end
local function note(txt) local f=row(56); local l=label(f,txt,UDim2.new(1,-24,1,-12),UDim2.fromOffset(12,6),13,C.muted); l.TextWrapped=true end
local function toggle(name)
 local f=row(); label(f,name,UDim2.new(1,-80,1,0),UDim2.fromOffset(12,0),14)
 local b=button(f,'',UDim2.fromOffset(38,20),UDim2.new(1,-52,.5,-10)); local knob=frame(b,UDim2.fromOffset(14,14),UDim2.fromOffset(3,3),C.text); round(knob,8)
 local function render() local on=values[name]==true; Tween:Create(b,TweenInfo.new(.15),{BackgroundColor3=on and C.accent or C.line}):Play(); Tween:Create(knob,TweenInfo.new(.15),{Position=UDim2.fromOffset(on and 21 or 3,3)}):Play() end
 b.Activated:Connect(function() values[name]=not values[name]; render() end); render()
end
local function slider(name,lo,hi,default)
 local f=row(65); values[name]=values[name] or default
 local l=label(f,'',UDim2.new(1,-24,0,30),UDim2.fromOffset(12,0),14)
 local track=button(f,'',UDim2.new(1,-24,0,6),UDim2.fromOffset(12,40)); track.BackgroundColor3=C.line
 local fill=frame(track,UDim2.new(),UDim2.new(),C.accent); round(fill,3)
 local function render() l.Text=name..'   '..values[name]; fill.Size=UDim2.new((values[name]-lo)/(hi-lo),0,1,0) end
 track.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then values[name]=math.floor(lo+math.clamp((i.Position.X-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)*(hi-lo)+.5); render() end end); render()
end
local function dropdown(name,opts)
 local f=row(); local index=table.find(opts,values[name]) or 1; values[name]=opts[index]
 label(f,name,UDim2.new(.45,0,1,0),UDim2.fromOffset(12,0),14)
 local b=button(f,opts[index]..'  ▾',UDim2.new(.5,-12,0,30),UDim2.new(.5,0,0,9)); local opened=false; local choices={}
 for j,opt in ipairs(opts) do local choice=button(f,opt,UDim2.new(.5,-12,0,26),UDim2.new(.5,0,0,42+(j-1)*29)); choice.Visible=false; choices[j]=choice; choice.Activated:Connect(function() index=j; values[name]=opt; b.Text=opt..'  ▾'; opened=false; f.Size=UDim2.new(1,-6,0,48); for _,c in ipairs(choices) do c.Visible=false end end) end
 b.Activated:Connect(function() opened=not opened; f.Size=UDim2.new(1,-6,0,opened and (48+#opts*29) or 48); for _,c in ipairs(choices) do c.Visible=opened end end)
end
local pages={
 Dashboard=function() note('Welcome to 13TH INC. V3 — interface preview.'); for _,n in ipairs({'Total honey','Honey / hour','Backpack','Session time'}) do local f=row(48); label(f,n,UDim2.fromScale(.6,1),UDim2.fromOffset(12,0),13,C.muted); label(f,'—',UDim2.fromScale(.3,1),UDim2.fromScale(.7,0),20,C.accent,true) end end,
 Farming=function() for _,n in ipairs({'Auto farm','Auto convert','Collect tokens','Auto sprinkler','Smart field'}) do toggle(n) end; dropdown('Field',{'Sunflower','Clover','Berry'}); dropdown('Pattern',{'Circle','Zigzag','Random'}); slider('Convert at %',10,100,90) end,
 Combat=function() toggle('Mob farming'); dropdown('Target',{'Any','Beetle','KingBeetle'}); slider('Retreat HP %',0,80,35) end,
 Quests=function() toggle('Auto quests'); dropdown('Quest giver',{'Forager','Hunter'}) end,
 Items=function() toggle('Auto dispenser') end,
 Movement=function() slider('Walk speed preview',16,60,24) end,
 Statistics=function() note('No live session data is connected.'); for _,n in ipairs({'Honey earned','Pollen collected','Quests completed','Mobs defeated'}) do note(n..': —') end end,
 Settings=function() toggle('Debug mode'); dropdown('Accent preference',{'Crimson','Slate','Neutral'}); note('Preferences are local preview values only. Right Shift shows or hides the window.') end,
 Diagnostics=function() note('UI initialized successfully.'); note('Gameplay backend: disconnected.'); note('This standalone preview does not send server requests or change character movement.') end
}
local function show(name) active=name; title.Text=name; for _,o in ipairs(scroll:GetChildren()) do if o~=layout then o:Destroy() end end; scroll.CanvasPosition=Vector2.zero; for k,b in pairs(nav) do b.BackgroundColor3=k==name and Color3.fromRGB(47,24,30) or C.panel; b.TextColor3=k==name and C.accent or C.muted end; pages[name]() end
for i,name in ipairs({'Dashboard','Farming','Combat','Quests','Items','Movement','Statistics','Settings','Diagnostics'}) do local b=button(side,'   '..name,UDim2.new(1,-12,0,32),UDim2.fromOffset(6,7+(i-1)*37)); b.TextXAlignment=Enum.TextXAlignment.Left; nav[name]=b; b.Activated:Connect(function() show(name) end) end
show('Dashboard')
local dragging,start,origin
header.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true; start=i.Position; origin=win.Position end end)
UIS.InputChanged:Connect(function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local d=i.Position-start; win.Position=origin+UDim2.fromOffset(d.X,d.Y) end end)
UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
hide.Activated:Connect(function() win.Visible=false end); close.Activated:Connect(function() win.Visible=false end)
UIS.InputBegan:Connect(function(i,processed) if not processed and i.KeyCode==Enum.KeyCode.RightShift then win.Visible=not win.Visible end end)
