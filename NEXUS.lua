--[[
NEXUS HUB - compact customizable interface
The switches below are UI placeholders only; gameplay automation is not implemented.
]]
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
if not player then return end
local pg = player:WaitForChild("PlayerGui")
local old = pg:FindFirstChild("NEXUS_HUB")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "NEXUS_HUB"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = pg

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end
local function round(obj, radius)
    make("UICorner", {CornerRadius=UDim.new(0,radius or 8)}, obj)
end
local function outline(obj)
    make("UIStroke", {Color=Color3.fromRGB(155,105,255),Thickness=1,Transparency=0.35}, obj)
end

local themeIndex = 1
local alpha = 0.30
local scale = 1
local language = "EN"
local currentPage = "Home"
local toggleStates = {}
local palette = {}
local main, top, sidebar, content, body, titleLabel, subtitleLabel, launcher
local renderPage

local translations = {
 EN={Home="HOME",Farm="FARM",Combat="COMBAT",["Sea Events"]="SEA EVENTS",Teleport="TELEPORT",Stats="STATS",Fruits="FRUITS",Player="PLAYER",Settings="SETTINGS",
  welcome="Welcome to NEXUS HUB",intro="Compact interface • draggable • customizable",placeholder="Visual switch only — game function is not connected.",themes="Theme",transparency="Transparency",size="Menu size",language="Language",close="Hide menu",hint="Use the NEXUS icon to reopen."},
 RU={Home="ГЛАВНАЯ",Farm="ФАРМ",Combat="БОЙ",["Sea Events"]="МОРСКИЕ СОБЫТИЯ",Teleport="ТЕЛЕПОРТ",Stats="СТАТЫ",Fruits="ФРУКТЫ",Player="ИГРОК",Settings="НАСТРОЙКИ",
  welcome="Добро пожаловать в NEXUS HUB",intro="Компактное меню • перемещение • настройки",placeholder="Только визуальный переключатель — игровая функция не подключена.",themes="Тема",transparency="Прозрачность",size="Размер меню",language="Язык",close="Скрыть меню",hint="Нажми на иконку NEXUS, чтобы открыть."}
}
local function tr(key)
 return (translations[language] and translations[language][key]) or key
end
local function makePalette(n)
 local hue = ((n-1) * 0.61803398875) % 1
 return {
  accent=Color3.fromHSV(hue,0.58,1),
  bg=Color3.fromHSV(hue,0.34,0.105),
  panel=Color3.fromHSV(hue,0.30,0.17),
  card=Color3.fromHSV(hue,0.27,0.23)
 }
end
local function applyTheme()
 palette = makePalette(themeIndex)
 if not main then return end
 main.BackgroundColor3=palette.bg
 top.BackgroundColor3=palette.panel
 sidebar.BackgroundColor3=palette.panel
 content.BackgroundColor3=palette.panel
 for _,o in ipairs({main,top,sidebar,content}) do
  local s=o:FindFirstChildOfClass("UIStroke")
  if s then s.Color=palette.accent end
 end
end
local function applyTransparency()
 if not main then return end
 main.BackgroundTransparency=alpha
 top.BackgroundTransparency=math.min(0.88,alpha+0.12)
 sidebar.BackgroundTransparency=math.min(0.90,alpha+0.10)
 content.BackgroundTransparency=math.min(0.90,alpha+0.10)
end
local function applyScale()
 if main then
  main.Size=UDim2.fromOffset(math.floor(500*scale),math.floor(330*scale))
  if launcher then launcher.Size=UDim2.fromOffset(48,48) end
 end
end

main=make("Frame",{Name="Main",Size=UDim2.fromOffset(500,330),Position=UDim2.new(0.5,-250,0.5,-165),
 BackgroundColor3=Color3.fromRGB(20,16,29),BackgroundTransparency=alpha,BorderSizePixel=0},gui)
round(main,12); outline(main)
top=make("Frame",{Size=UDim2.new(1,0,0,40),BackgroundColor3=Color3.fromRGB(35,27,48),BackgroundTransparency=0.12,BorderSizePixel=0},main)
round(top,12)
make("Frame",{Position=UDim2.new(0,0,1,-9),Size=UDim2.new(1,0,0,9),BackgroundColor3=top.BackgroundColor3,BackgroundTransparency=0.12,BorderSizePixel=0},top)
make("TextLabel",{Position=UDim2.fromOffset(12,0),Size=UDim2.new(1,-100,1,0),BackgroundTransparency=1,
 Text="NEXUS HUB",TextColor3=Color3.fromRGB(248,244,255),Font=Enum.Font.GothamBold,TextSize=16,TextXAlignment=Enum.TextXAlignment.Left},top)

local function button(parent,text,pos,size)
 local b=make("TextButton",{Position=pos,Size=size,BackgroundColor3=Color3.fromRGB(58,43,78),BackgroundTransparency=0.08,
 Text=text,TextColor3=Color3.fromRGB(248,244,255),Font=Enum.Font.GothamSemibold,TextSize=11,AutoButtonColor=true},parent)
 round(b,7)
 return b
end
local hide=button(top,"×",UDim2.new(1,-36,0,6),UDim2.fromOffset(28,28))
hide.MouseButton1Click:Connect(function() main.Visible=false; launcher.Visible=true end)

sidebar=make("Frame",{Position=UDim2.fromOffset(10,50),Size=UDim2.new(0,125,1,-60),BackgroundColor3=Color3.fromRGB(35,27,48),BackgroundTransparency=0.1,BorderSizePixel=0},main)
round(sidebar,9)
content=make("Frame",{Position=UDim2.fromOffset(145,50),Size=UDim2.new(1,-155,1,-60),BackgroundColor3=Color3.fromRGB(35,27,48),BackgroundTransparency=0.1,BorderSizePixel=0},main)
round(content,9)
titleLabel=make("TextLabel",{Position=UDim2.fromOffset(12,8),Size=UDim2.new(1,-24,0,23),BackgroundTransparency=1,Text="",TextColor3=Color3.fromRGB(248,244,255),Font=Enum.Font.GothamBold,TextSize=15,TextXAlignment=Enum.TextXAlignment.Left},content)
subtitleLabel=make("TextLabel",{Position=UDim2.fromOffset(12,31),Size=UDim2.new(1,-24,0,22),BackgroundTransparency=1,Text="",TextColor3=Color3.fromRGB(190,178,210),Font=Enum.Font.Gotham,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true},content)
body=make("ScrollingFrame",{Position=UDim2.fromOffset(10,59),Size=UDim2.new(1,-20,1,-69),BackgroundTransparency=1,BorderSizePixel=0,
 ScrollBarThickness=4,CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y},content)
make("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},body)

launcher=button(gui,"N",UDim2.new(0,18,0.55,-24),UDim2.fromOffset(48,48))
launcher.TextSize=20
launcher.Visible=false
launcher.MouseButton1Click:Connect(function() main.Visible=true; launcher.Visible=false end)

local function addLabel(text)
 make("TextLabel",{Size=UDim2.new(1,-4,0,30),BackgroundColor3=palette.card or Color3.fromRGB(45,37,59),BackgroundTransparency=0.12,
 Text=text,TextColor3=Color3.fromRGB(238,231,250),Font=Enum.Font.Gotham,TextSize=11,TextWrapped=true},body)
end
local function addToggle(name)
 local row=make("Frame",{Size=UDim2.new(1,-4,0,34),BackgroundColor3=palette.card,BackgroundTransparency=0.12},body)
 round(row,7)
 make("TextLabel",{Position=UDim2.fromOffset(9,0),Size=UDim2.new(1,-80,1,0),BackgroundTransparency=1,Text=name,
  TextColor3=Color3.fromRGB(240,234,250),Font=Enum.Font.Gotham,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left},row)
 local on=toggleStates[name] or false
 local t=button(row,on and "ON" or "OFF",UDim2.new(1,-57,0,5),UDim2.fromOffset(48,24))
 t.BackgroundColor3=on and (palette.accent) or Color3.fromRGB(70,65,78)
 t.MouseButton1Click:Connect(function()
  toggleStates[name]=not (toggleStates[name] or false)
  local state=toggleStates[name]
  t.Text=state and "ON" or "OFF"
  t.BackgroundColor3=state and palette.accent or Color3.fromRGB(70,65,78)
 end)
end
local function addAction(label, callback)
 local b=button(body,label,UDim2.fromOffset(0,0),UDim2.new(1,-4,0,30))
 b.MouseButton1Click:Connect(callback)
 return b
end
local function addSettingRow(label, leftText, rightText, callbackLeft, callbackRight)
 addLabel(label)
 local row=make("Frame",{Size=UDim2.new(1,-4,0,32),BackgroundTransparency=1},body)
 local l=button(row,leftText,UDim2.fromOffset(0,0),UDim2.new(0.49,-3,1,0))
 local r=button(row,rightText,UDim2.new(0.51,0,0,0),UDim2.new(0.49,-3,1,0))
 l.MouseButton1Click:Connect(callbackLeft); r.MouseButton1Click:Connect(callbackRight)
 return l,r
end

local pages = {
 Home={"NEXUS HUB"},
 Farm={"Auto Farm","Auto Quest","Level Farm","Mastery Farm"},
 Combat={"Auto Skills","Aim Assist","Fast Attack"},
 ["Sea Events"]={"Sea Events Helper","Event Alerts"},
 Teleport={"Island Teleport","NPC Teleport","Boss Teleport"},
 Stats={"Auto Stats","Melee","Defense","Sword","Gun","Fruit"},
 Fruits={"Fruit Tracker","Fruit Notifications"},
 Player={"WalkSpeed Control","JumpPower Control","Infinite Jump"},
}
renderPage=function(name)
 currentPage=name
 for _,c in ipairs(body:GetChildren()) do if not c:IsA("UIListLayout") then c:Destroy() end end
 titleLabel.Text=tr(name)
 if name=="Settings" then
  subtitleLabel.Text=tr("intro")
  addSettingRow(tr("language"),"English","Русский",
   function() language="EN";renderPage("Settings") end,
   function() language="RU";renderPage("Settings") end)
  addSettingRow(tr("themes").."  ("..themeIndex.."/1000)","◀ PREV","NEXT ▶",
   function() themeIndex= ((themeIndex-2)%1000)+1;applyTheme();renderPage("Settings") end,
   function() themeIndex= (themeIndex%1000)+1;applyTheme();renderPage("Settings") end)
  addLabel(tr("themes")..": choose any of 1000 generated color palettes. Current: "..themeIndex)
  local entry=make("TextBox",{Size=UDim2.new(1,-4,0,30),BackgroundColor3=palette.card,Text=tostring(themeIndex),
   PlaceholderText="1 - 1000",TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.Gotham,TextSize=12,ClearTextOnFocus=false},body)
  round(entry,7)
  entry.FocusLost:Connect(function()
   local n=tonumber(entry.Text)
   if n then themeIndex=math.clamp(math.floor(n),1,1000);applyTheme();renderPage("Settings") end
  end)
  addSettingRow(tr("transparency").."  ("..math.floor(alpha*100).."%)","−","＋",
   function() alpha=math.clamp(alpha-0.05,0,0.85);applyTransparency();renderPage("Settings") end,
   function() alpha=math.clamp(alpha+0.05,0,0.85);applyTransparency();renderPage("Settings") end)
  addSettingRow(tr("size").."  ("..math.floor(scale*100).."%)","−","＋",
   function() scale=math.clamp(scale-0.1,0.65,1.25);applyScale();renderPage("Settings") end,
   function() scale=math.clamp(scale+0.1,0.65,1.25);applyScale();renderPage("Settings") end)
  addLabel("Theme range: 1–1000 • Transparency: 0–85%")
 else
  subtitleLabel.Text=(name=="Home") and tr("intro") or tr("placeholder")
  if name=="Home" then
   addLabel(tr("welcome"))
   addLabel("Compact size • transparent background • movable window and launcher icon")
   addLabel("Open Settings to change language, transparency, size and 1000 themes.")
  else
   for _,feature in ipairs(pages[name] or {}) do addToggle(feature) end
   addLabel(tr("placeholder"))
  end
 end
end

local tabs={"Home","Farm","Combat","Sea Events","Teleport","Stats","Fruits","Player","Settings"}
for i,name in ipairs(tabs) do
 local b=button(sidebar,tr(name),UDim2.fromOffset(6,6+(i-1)*34),UDim2.new(1,-12,0,29))
 b.MouseButton1Click:Connect(function() renderPage(name) end)
end

-- Drag the main window by its title bar, and drag the floating launcher independently.
local function makeDraggable(handle,target)
 local dragging=false
 local dragInput,startInput,startPosition
 handle.InputBegan:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
   dragging=true; startInput=input.Position; startPosition=target.Position
   input.Changed:Connect(function()
    if input.UserInputState==Enum.UserInputState.End then dragging=false end
   end)
  end
 end)
 handle.InputChanged:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then dragInput=input end
 end)
 UIS.InputChanged:Connect(function(input)
  if dragging and (input==dragInput or input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
   local delta=input.Position-startInput
   target.Position=UDim2.new(startPosition.X.Scale,startPosition.X.Offset+delta.X,startPosition.Y.Scale,startPosition.Y.Offset+delta.Y)
  end
 end)
end
makeDraggable(top,main)
makeDraggable(launcher,launcher)

applyTheme()
applyTransparency()
renderPage("Home")
print("[NEXUS HUB] Loaded. UI switches are visual placeholders.")
