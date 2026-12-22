-- 13TH INC V4 | Standalone UI preview
-- Install as a LocalScript in StarterPlayerScripts in your own Roblox Studio project.
local Players = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local Tween = game:GetService('TweenService')
local player = Players.LocalPlayer
local pg = player:WaitForChild('PlayerGui')
local old = pg:FindFirstChild('13TH_INC_V4')
if old then old:Destroy() end
local C = {bg=Color3.fromRGB(16,16,18), panel=Color3.fromRGB(21,21,23), card=Color3.fromRGB(34,34,38), accent=Color3.fromRGB(211,48,70), text=Color3.fromRGB(239,239,241), muted=Color3.fromRGB(145,145,153), line=Color3.fromRGB(45,45,48)}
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
local gui=new('ScreenGui',pg,{Name='13TH_INC_V4',ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local win=frame(gui,UDim2.fromOffset(760,610),UDim2.new(.5,-380,.5,-305),C.bg); round(win,12)
local scale=new('UIScale',win,{Scale=1})
local function fit() local cam=workspace.CurrentCamera; if cam then scale.Scale=math.min(1,(cam.ViewportSize.X-24)/760,(cam.ViewportSize.Y-24)/610) end end
fit(); if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal('ViewportSize'):Connect(fit) end
local topLine=frame(win,UDim2.new(1,-24,0,1),UDim2.fromOffset(12,10),C.accent)
local header=frame(win,UDim2.new(1,-24,0,56),UDim2.fromOffset(12,8),C.bg)
local brand=label(header,'13TH <font color="#D33046">INC.</font>',UDim2.fromOffset(150,36),UDim2.fromOffset(0,10),20,C.text,true); brand.RichText=true
label(header,'V4.0',UDim2.fromOffset(60,36),UDim2.fromOffset(104,10),12,C.muted)
local hide=button(header,'−',UDim2.fromOffset(22,30),UDim2.new(1,-44,0,10)); local close=button(header,'×',UDim2.fromOffset(22,30),UDim2.new(1,-22,0,10))
for _,b in ipairs({hide,close}) do b.BackgroundTransparency=1; b.TextColor3=C.muted end
frame(win,UDim2.new(1,-24,0,1),UDim2.fromOffset(12,68),C.line)
local side=frame(win,UDim2.fromOffset(128,482),UDim2.fromOffset(12,86),C.bg)
label(side,'WORKSPACE',UDim2.new(1,0,0,22),UDim2.new(),12,C.muted)
local main=frame(win,UDim2.fromOffset(594,482),UDim2.fromOffset(154,86),C.panel); round(main,8)
local title=label(main,'Dashboard',UDim2.new(1,-24,0,30),UDim2.fromOffset(12,8),19,C.text,true)
label(main,'Configuration',UDim2.new(1,-24,0,22),UDim2.fromOffset(12,39),13,C.muted)
local scroll=new('ScrollingFrame',main,{Size=UDim2.new(1,-24,1,-66),Position=UDim2.fromOffset(12,62),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=2,ScrollBarImageColor3=C.line})
local layout=new('UIListLayout',scroll,{Padding=UDim.new(0,0),SortOrder=Enum.SortOrder.LayoutOrder})
frame(win,UDim2.new(1,-24,0,1),UDim2.fromOffset(12,578),C.line)
label(win,'13TH INC. / V4  ·  UI PREVIEW',UDim2.fromOffset(480,26),UDim2.fromOffset(12,581),12,C.muted)
local key=label(win,'RIGHT SHIFT',UDim2.fromOffset(110,26),UDim2.new(1,-122,0,581),12,C.muted); key.TextXAlignment=Enum.TextXAlignment.Right
local values={}; local nav={}; local active
local function row(h) local f=frame(scroll,UDim2.new(1,-6,0,h or 51),UDim2.new(),C.panel); local line=frame(f,UDim2.new(1,0,0,1),UDim2.new(0,0,1,-1),C.line); line.BackgroundTransparency=.25; return f end
local function note(txt) local f=row(56); local l=label(f,txt,UDim2.new(1,-24,1,-12),UDim2.fromOffset(12,6),13,C.muted); l.TextWrapped=true end
local function toggle(name)
 local f=row(); label(f,name,UDim2.new(1,-80,1,0),UDim2.fromOffset(0,0),14)
 local b=button(f,'',UDim2.fromOffset(34,18),UDim2.new(1,-36,.5,-9)); local corner=b:FindFirstChildOfClass('UICorner'); corner.CornerRadius=UDim.new(1,0); local knob=frame(b,UDim2.fromOffset(12,12),UDim2.fromOffset(3,3),C.text); round(knob,8)
 local function render() local on=values[name]==true; Tween:Create(b,TweenInfo.new(.15),{BackgroundColor3=on and C.accent or C.line}):Play(); Tween:Create(knob,TweenInfo.new(.15),{Position=UDim2.fromOffset(on and 19 or 3,3)}):Play() end
 b.Activated:Connect(function() values[name]=not values[name]; render() end); render()
end
local function slider(name,lo,hi,default)
 local f=row(58); values[name]=values[name] or default
 local l=label(f,'',UDim2.new(1,-24,0,30),UDim2.fromOffset(0,0),14)
 local track=button(f,'',UDim2.new(1,0,0,4),UDim2.fromOffset(0,40)); track.BackgroundColor3=C.line
 local fill=frame(track,UDim2.new(),UDim2.new(),C.accent); round(fill,3)
 local function render() amount.Text=tostring(values[name])..(string.find(name,'%',1,true) and '%' or ''); fill.Size=UDim2.new((values[name]-lo)/(hi-lo),0,1,0) end
 track.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then values[name]=math.floor(lo+math.clamp((i.Position.X-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)*(hi-lo)+.5); render() end end); render()
end
local function dropdown(name,opts)
 local f=row(); local index=table.find(opts,values[name]) or 1; values[name]=opts[index]
 label(f,name,UDim2.new(.45,0,1,0),UDim2.fromOffset(0,0),14)
 local b=button(f,opts[index]..'  ▾',UDim2.fromOffset(126,30),UDim2.new(1,-126,0,9)); local opened=false; local choices={}
 for j,opt in ipairs(opts) do local choice=button(f,opt,UDim2.fromOffset(126,26),UDim2.new(1,-126,0,42+(j-1)*29)); choice.Visible=false; choices[j]=choice; choice.Activated:Connect(function() index=j; values[name]=opt; b.Text=opt..'  ▾'; opened=false; f.Size=UDim2.new(1,-6,0,51); for _,c in ipairs(choices) do c.Visible=false end end) end
 b.Activated:Connect(function() opened=not opened; f.Size=UDim2.new(1,-6,0,opened and (51+#opts*29) or 51); for _,c in ipairs(choices) do c.Visible=opened end end)
end
local pages={
 Dashboard=function() note('Welcome to 13TH INC. V4 — interface preview.'); for _,n in ipairs({'Total honey','Honey / hour','Backpack','Session time'}) do local f=row(48); label(f,n,UDim2.fromScale(.6,1),UDim2.fromOffset(12,0),13,C.muted); label(f,'—',UDim2.fromScale(.3,1),UDim2.fromScale(.7,0),20,C.accent,true) end end,
 Farming=function() for _,n in ipairs({'Auto farm','Auto convert','Collect tokens','Auto sprinkler','Smart field'}) do toggle(n) end; dropdown('Field',{'Sunflower','Clover','Berry'}); dropdown('Pattern',{'Circle','Zigzag','Random'}); slider('Convert at %',10,100,90) end,
 Combat=function() toggle('Mob farming'); dropdown('Target',{'Any','Beetle','KingBeetle'}); slider('Retreat HP %',0,80,35) end,
 Quests=function() toggle('Auto quests'); dropdown('Quest giver',{'Forager','Hunter'}) end,
 Items=function() toggle('Auto dispenser') end,
 Movement=function() slider('Walk speed preview',16,60,24) end,
 Statistics=function() note('No live session data is connected.'); for _,n in ipairs({'Honey earned','Pollen collected','Quests completed','Mobs defeated'}) do note(n..': —') end end,
 Settings=function() toggle('Debug mode'); dropdown('Accent preference',{'Crimson','Slate','Neutral'}); note('Preferences are local preview values only. Right Shift shows or hides the window.') end,
 Diagnostics=function() note('UI initialized successfully.'); note('Gameplay backend: disconnected.'); note('This standalone preview does not send server requests or change character movement.') end
}
local function show(name) active=name; title.Text=name; for _,o in ipairs(scroll:GetChildren()) do if o~=layout then o:Destroy() end end; scroll.CanvasPosition=Vector2.zero; for k,b in pairs(nav) do b.BackgroundColor3=k==name and Color3.fromRGB(47,24,30) or C.bg; b.TextColor3=k==name and C.accent or C.muted end; pages[name]() end
for i,name in ipairs({'Dashboard','Farming','Combat','Quests','Items','Movement','Statistics','Settings','Diagnostics'}) do local glyphs={'▦','✿','⚔','▤','◇','↗','▥','⚙','◎'}; local b=button(side,glyphs[i]..'  '..name,UDim2.new(1,-4,0,32),UDim2.fromOffset(0,30+(i-1)*40)); b.TextXAlignment=Enum.TextXAlignment.Left; nav[name]=b; b.Activated:Connect(function() show(name) end) end
values['Auto convert']=true; show('Farming')
local dragging,start,origin
header.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true; start=i.Position; origin=win.Position end end)
UIS.InputChanged:Connect(function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local d=i.Position-start; win.Position=origin+UDim2.fromOffset(d.X,d.Y) end end)
UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
hide.Activated:Connect(function() win.Visible=false end); close.Activated:Connect(function() win.Visible=false end)
UIS.InputBegan:Connect(function(i,processed) if not processed and i.KeyCode==Enum.KeyCode.RightShift then win.Visible=not win.Visible end end)
