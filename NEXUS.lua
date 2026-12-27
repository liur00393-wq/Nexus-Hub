--[[
NEXUS HUB - Winter / New Year UI
UI controls are presentation placeholders. They do not execute Blox Fruits gameplay actions.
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
gui.DisplayOrder = 2147483647
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.Parent = pg

local function make(class, props, parent)
 local o=Instance.new(class)
 for k,v in pairs(props or {}) do o[k]=v end
 o.Parent=parent
 return o
end
local function round(o,n) make("UICorner",{CornerRadius=UDim.new(0,n or 9)},o) end
local function outline(o,color)
 make("UIStroke",{Color=color or Color3.fromRGB(238,190,85),Thickness=1.2,Transparency=0.2},o)
end
local function button(parent,txt,pos,size)
 local b=make("TextButton",{Position=pos,Size=size,BackgroundColor3=Color3.fromRGB(48,18,91),
  BackgroundTransparency=0.04,Text=txt,TextColor3=Color3.fromRGB(255,246,220),
  Font=Enum.Font.GothamBold,TextSize=11,AutoButtonColor=true},parent)
 round(b,7)
 return b
end

local alpha,scale,themeIndex,language=0.28,1,1,"RU"
local states={["Smart Mode"]=true,["Selected Item"]="Меч"}
local menuMode="New"
local tabButtons={}
local tabLayout
local palette={}
local main,header,tabsBar,body,titleLabel,subtitleLabel,launcher
local currentPage="Главная"
local pageData={
 Farm={"Auto Farm Level","Auto Farm Nearest","Auto Quest","Stack Farm","Auto Chest","Auto Material","Auto Berry","Auto Farm Gifts","Auto Farm Candy","Auto Mastery Fruit","Auto Mastery Sword","Auto Mastery Gun"},
 Combat={"Auto Skills","Auto Attack","Weapon Selector","Boss Selector","Mastery Farm","Air Position Assist","Уведомления о боссах","Отслеживание комбо"},
 Sea={"Sea Events","Auto Raid","Factory Raid","Pirate Raid","Поиск морских событий","Оповещения о событиях","Трекер морских боссов","Трекер островов"},
 Teleport={"Острова (быстрый доступ)","NPC (быстрый доступ)","Боссы (быстрый доступ)","Сохранённые точки"},
 Stats={"Авто распределение статов","Статы ближнего боя","Статы защиты","Статы меча","Статы оружия","Статы фрукта"},
 Fruits={"Fruit Finder","Auto Collect Fruit","Трекер фруктов","Оповещения о фруктах","Список фруктов","Избранные фрукты"},
 Player={"Настройка скорости","Настройка прыжка","Бесконечный прыжок","Отображение координат","Информация о персонаже"},
 Misc={"Переподключение (кнопка UI)","Смена сервера (кнопка UI)","Режим экономии FPS","Отображение FPS","Сброс интерфейса"}
}
local translations={
 RU={Home="Главная",Scout="Сканер",Farm="Фарм",Combat="Бой",Sea="Море",Teleport="Телепорт",Stats="Статы",Fruits="Фрукты",Player="Игрок",Misc="Разное",Settings="Настройки",Quest="Квесты",
  welcome="Зимний выпуск NEXUS HUB",subtitle="Компактное меню • новогоднее оформление",placeholder="Переключатель интерфейса. Игровое действие пока не подключено.",
  lang="Язык",themes="Темы оформления",trans="Прозрачность",size="Размер меню",hint="Скрыть меню — нажми на снежинку."},
 EN={Home="Home",Scout="Scanner",Farm="Farm",Combat="Combat",Sea="Sea",Teleport="Teleport",Stats="Stats",Fruits="Fruits",Player="Player",Misc="Misc",Settings="Settings",Quest="Quests",
  welcome="NEXUS HUB Winter Edition",subtitle="Compact menu • New Year style",placeholder="UI switch only. Gameplay action is not connected.",
  lang="Language",themes="Themes",trans="Transparency",size="Menu size",hint="Hide the menu — tap the snowflake."}
}
local keys={"Home","Scout","Farm","Combat","Sea","Teleport","Stats","Fruits","Player","Misc","Quest","Settings"}
local function tr(k) return translations[language][k] or k end
local function makePalette(n)
 local hue=(0.76+((n-1)*0.013))%1
 return {accent=Color3.fromHSV(hue,0.82,1),gold=Color3.fromRGB(224,205,255),
  red=Color3.fromRGB(107,48,171),green=Color3.fromRGB(74,54,132),
  bg=Color3.fromRGB(9,5,24),panel=Color3.fromRGB(20,10,42),card=Color3.fromRGB(31,16,60)}
end
local function applyTheme()
 palette=makePalette(themeIndex)
 if not main then return end
 main.BackgroundColor3=palette.bg
 header.BackgroundColor3=palette.panel
 tabsBar.BackgroundColor3=palette.panel
 for _,o in ipairs({main,header,tabsBar}) do
  local s=o:FindFirstChildOfClass("UIStroke")
  if s then s.Color=palette.accent end
 end
end
local function applyAlpha()
 if not main then return end
 main.BackgroundTransparency=alpha
 header.BackgroundTransparency=math.min(.65,alpha+.08)
 tabsBar.BackgroundTransparency=math.min(.72,alpha+.12)
 body.BackgroundTransparency=1
end
local camera=workspace.CurrentCamera
local vp=camera and camera.ViewportSize or Vector2.new(900,650)
local viewportScale=math.clamp(math.min(vp.X/820,vp.Y/560),.42,1)
local function applyScale()
 if main and main:FindFirstChild("ResponsiveScale") then main.ResponsiveScale.Scale=viewportScale*scale end
end
main=make("Frame",{Name="Main",AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(780,500),Position=UDim2.new(.5,0,.5,0),
 BackgroundColor3=Color3.fromRGB(9,5,20),BackgroundTransparency=alpha,BorderSizePixel=0,ClipsDescendants=true},gui)
make("UIScale",{Name="ResponsiveScale",Scale=viewportScale},main)
local viewportConnections={}
local function refreshViewportScale()
 local cam=workspace.CurrentCamera
 if not cam then return end
 local size=cam.ViewportSize
 viewportScale=math.clamp(math.min(size.X/820,size.Y/560),.42,1)
 applyScale()
end
local function bindViewportCamera()
 for _,connection in ipairs(viewportConnections) do connection:Disconnect() end
 table.clear(viewportConnections)
 local cam=workspace.CurrentCamera
 if cam then viewportConnections[#viewportConnections+1]=cam:GetPropertyChangedSignal("ViewportSize"):Connect(refreshViewportScale) end
 refreshViewportScale()
end
bindViewportCamera()
viewportConnections[#viewportConnections+1]=workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindViewportCamera)
gui.Destroying:Connect(function() for _,connection in ipairs(viewportConnections) do connection:Disconnect() end;table.clear(viewportConnections) end)
round(main,18); outline(main,Color3.fromRGB(163,65,255))
make("UIGradient",{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(23,9,47)),ColorSequenceKeypoint.new(1,Color3.fromRGB(7,5,18))}),Rotation=25},main)
header=make("Frame",{Size=UDim2.new(1,0,0,46),BackgroundColor3=Color3.fromRGB(18,8,36),BorderSizePixel=0},main)
round(header,16)
make("Frame",{Position=UDim2.new(0,0,1,-10),Size=UDim2.new(1,0,0,10),BackgroundColor3=header.BackgroundColor3,BorderSizePixel=0},header)
local logo=make("Frame",{Position=UDim2.fromOffset(8,3),Size=UDim2.fromOffset(42,40),BackgroundColor3=Color3.fromRGB(119,24,49),BorderSizePixel=0,ZIndex=5},header);round(logo,10)
outline(logo,Color3.fromRGB(194,111,255))
make("UIStroke",{Color=Color3.fromRGB(145,48,255),Thickness=4,Transparency=.48},logo)
make("UIGradient",{Color=ColorSequence.new(Color3.fromRGB(177,38,64),Color3.fromRGB(83,18,42)),Rotation=90},logo)
make("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="NH",TextColor3=Color3.fromRGB(255,225,129),Font=Enum.Font.GothamBlack,TextSize=17,TextStrokeColor3=Color3.fromRGB(105,43,9),TextStrokeTransparency=.25,ZIndex=6},logo)
local headerHat=make("Frame",{Name="SantaHat",Size=UDim2.fromOffset(24,11),Position=UDim2.new(0,-1,0,-6),BackgroundColor3=Color3.fromRGB(194,28,48),Rotation=-22,BorderSizePixel=0,ZIndex=8},logo);round(headerHat,5)
make("Frame",{Size=UDim2.new(1,4,0,4),Position=UDim2.new(0,-2,1,-3),BackgroundColor3=Color3.fromRGB(255,247,239),BorderSizePixel=0,ZIndex=9},headerHat)
local headerPom=make("Frame",{Size=UDim2.fromOffset(7,7),Position=UDim2.new(1,-2,0,-3),BackgroundColor3=Color3.fromRGB(255,255,255),BorderSizePixel=0,ZIndex=10},logo);round(headerPom,8)
make("TextLabel",{Position=UDim2.fromOffset(54,0),Size=UDim2.new(1,-145,1,0),BackgroundTransparency=1,
 Text="NEXUS HUB  ❄  WINTER EDITION",TextColor3=Color3.fromRGB(238,220,255),Font=Enum.Font.GothamBlack,TextSize=16,TextXAlignment=Enum.TextXAlignment.Left},header)
make("Frame",{Position=UDim2.new(0,0,1,-4),Size=UDim2.new(1,0,0,4),BackgroundColor3=Color3.fromRGB(125,52,215),BorderSizePixel=0,ZIndex=header.ZIndex+1},header)
make("Frame",{Position=UDim2.new(0,0,1,-1),Size=UDim2.new(1,0,0,1),BackgroundColor3=Color3.fromRGB(235,218,255),BorderSizePixel=0,ZIndex=header.ZIndex+2},header)
make("TextLabel",{Position=UDim2.new(1,-180,0,0),Size=UDim2.fromOffset(48,46),BackgroundTransparency=1,Text="❄",TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBlack,TextSize=22},header)
make("TextLabel",{Position=UDim2.new(1,-115,0,0),Size=UDim2.fromOffset(72,46),BackgroundTransparency=1,Text="● v2.0",TextColor3=Color3.fromRGB(120,255,164),Font=Enum.Font.GothamBold,TextSize=11},header)
local close=button(header,"×",UDim2.new(1,-35,0,6),UDim2.fromOffset(27,27))
close.BackgroundColor3=Color3.fromRGB(139,42,49)
close.MouseButton1Click:Connect(function() main.Visible=false;launcher.Visible=true end)

tabsBar=make("ScrollingFrame",{Position=UDim2.fromOffset(10,56),Size=UDim2.new(0,112,1,-66),BackgroundColor3=Color3.fromRGB(19,10,37),BackgroundTransparency=.04,BorderSizePixel=0,ScrollBarThickness=2,ScrollingDirection=Enum.ScrollingDirection.Y,CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y},main)
round(tabsBar,13);outline(tabsBar,Color3.fromRGB(94,42,151))
tabLayout=make("UIListLayout",{FillDirection=Enum.FillDirection.Vertical,Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},tabsBar)
make("UIPadding",{PaddingLeft=UDim.new(0,5),PaddingTop=UDim.new(0,7),PaddingRight=UDim.new(0,5)},tabsBar)

titleLabel=make("TextLabel",{Position=UDim2.fromOffset(134,58),Size=UDim2.new(1,-148,0,24),BackgroundTransparency=1,
 Text="",TextColor3=Color3.fromRGB(255,226,155),Font=Enum.Font.GothamBold,TextSize=14,TextXAlignment=Enum.TextXAlignment.Left},main)
subtitleLabel=make("TextLabel",{Position=UDim2.fromOffset(134,82),Size=UDim2.new(1,-148,0,18),BackgroundTransparency=1,
 Text="",TextColor3=Color3.fromRGB(206,220,207),Font=Enum.Font.Gotham,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left},main)
body=make("ScrollingFrame",{Position=UDim2.fromOffset(128,108),Size=UDim2.new(1,-138,1,-118),BackgroundTransparency=1,
 BorderSizePixel=0,ScrollBarThickness=4,CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y},main)
make("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},body)
make("UIPadding",{PaddingBottom=UDim.new(0,5)},body)

launcher=button(gui,"NH",UDim2.new(0,18,.55,-25),UDim2.fromOffset(72,72))
launcher.Text=""
launcher.BackgroundColor3=Color3.fromRGB(91,16,43)
outline(launcher,Color3.fromRGB(255,218,139))
make("UIStroke",{Color=Color3.fromRGB(151,57,255),Thickness=6,Transparency=.2},launcher)
make("UIGradient",{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(190,42,73)),ColorSequenceKeypoint.new(.48,Color3.fromRGB(113,20,53)),ColorSequenceKeypoint.new(1,Color3.fromRGB(54,10,37))}),Rotation=125},launcher)
local badge=make("Frame",{Name="NHBadge",Position=UDim2.fromOffset(5,5),Size=UDim2.new(1,-10,1,-10),BackgroundColor3=Color3.fromRGB(105,18,48),BorderSizePixel=0,ZIndex=launcher.ZIndex+1},launcher)
round(badge,13);outline(badge,Color3.fromRGB(232,190,103))
make("TextLabel",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="NH",TextColor3=Color3.fromRGB(255,224,142),Font=Enum.Font.GothamBlack,TextSize=25,TextStrokeColor3=Color3.fromRGB(64,20,24),TextStrokeTransparency=.18,ZIndex=badge.ZIndex+1},badge)
-- Santa cap and white fur trim matching the generated winter badge.
local hat=make("Frame",{Name="SantaHat",Size=UDim2.fromOffset(30,14),Position=UDim2.new(0,2,0,-8),
 BackgroundColor3=Color3.fromRGB(205,24,47),Rotation=-22,BorderSizePixel=0,ZIndex=launcher.ZIndex+4},launcher)
round(hat,6)
make("Frame",{Size=UDim2.new(1,5,0,5),Position=UDim2.new(0,-2,1,-4),BackgroundColor3=Color3.fromRGB(255,247,239),
 BorderSizePixel=0,ZIndex=hat.ZIndex+1},hat)
local pom=make("Frame",{Size=UDim2.fromOffset(8,8),Position=UDim2.new(1,-1,0,-4),BackgroundColor3=Color3.fromRGB(255,255,255),
 BorderSizePixel=0,ZIndex=hat.ZIndex+2},launcher)
round(pom,9)
make("TextLabel",{Position=UDim2.new(0,0,1,-17),Size=UDim2.new(1,0,0,12),BackgroundTransparency=1,Text="✦",TextColor3=Color3.fromRGB(235,218,255),Font=Enum.Font.GothamBlack,TextSize=11,ZIndex=launcher.ZIndex+3},launcher)
launcher.Visible=false
launcher.MouseButton1Click:Connect(function() main.Visible=true;launcher.Visible=false end)

-- Global menu hotkey: RightControl works on desktop and supported keyboards.
local hotkeyConnection=UIS.InputBegan:Connect(function(input, processed)
 if processed then return end
 if input.KeyCode == Enum.KeyCode.RightControl then
  local show = not main.Visible
  main.Visible = show
  launcher.Visible = not show
 end
end)
gui.Destroying:Connect(function() if hotkeyConnection then hotkeyConnection:Disconnect();hotkeyConnection=nil end end)

local function addLabel(txt)
 local l=make("TextLabel",{Size=UDim2.new(1,-5,0,34),BackgroundColor3=palette.card,BackgroundTransparency=.12,
 Text=txt,TextColor3=Color3.fromRGB(255,239,211),Font=Enum.Font.Gotham,TextSize=11,TextWrapped=true},body)
 round(l,7)
 outline(l,Color3.fromRGB(112,76,112))
end
local monitorLabel
local setFpsSampling -- forward declaration: monitorSummary uses this before its implementation
local monitorMessage = "Мониторы выключены."
local lastSeen = {}
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local fpsValue, frameCount, fpsElapsed = 0, 0, 0
local fpsConnection
local function notify(msg)
 pcall(function() StarterGui:SetCore("SendNotification",{Title="NEXUS HUB",Text=msg,Duration=5}) end)
end
local worldScanCache=nil
local worldScanAt=0
local WORLD_SCAN_INTERVAL=8
local WORLD_SCAN_LIMIT=12000
local function scanWorld(force)
 local now=os.clock()
 if not force and worldScanCache and (now-worldScanAt)<WORLD_SCAN_INTERVAL then return worldScanCache end
 local found={leviathan={},seaBeast={},fruit={},boss={},island={}}
 local seen={leviathan={},seaBeast={},fruit={},boss={},island={}}
 local function addFound(bucket,name)
  if #found[bucket]>=20 or seen[bucket][name] then return end
  seen[bucket][name]=true
  table.insert(found[bucket],name)
 end
 local scanned=0
 for _,obj in ipairs(workspace:GetDescendants()) do
  scanned=scanned+1
  if scanned>WORLD_SCAN_LIMIT then break end
  local n=string.lower(obj.Name or "")
  if string.find(n,"leviathan",1,true) then addFound("leviathan",obj.Name)
  elseif string.find(n,"sea beast",1,true) or string.find(n,"seabeast",1,true) then addFound("seaBeast",obj.Name) end
  if string.find(n,"fruit",1,true) or string.find(n,"devil",1,true) then addFound("fruit",obj.Name) end
  if string.find(n,"boss",1,true) then addFound("boss",obj.Name) end
  if obj:IsA("Model") and (string.find(n,"island",1,true) or string.find(n,"tiki",1,true) or string.find(n,"castle",1,true)) then addFound("island",obj.Name) end
 end
 found.scanned=math.min(scanned,WORLD_SCAN_LIMIT);found.truncated=scanned>WORLD_SCAN_LIMIT
 worldScanCache=found;worldScanAt=now
 return found
end
local function monitorSummary()
 local lines={}
 local char=player.Character
 local root=char and char:FindFirstChild("HumanoidRootPart")
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 if states["Отображение координат"] and root then
  local p=root.Position
  table.insert(lines,string.format("Координаты: X %.0f | Y %.0f | Z %.0f",p.X,p.Y,p.Z))
 end
 if states["Информация о персонаже"] then
  table.insert(lines,"Персонаж: "..(hum and ("HP "..math.floor(hum.Health).."/"..math.floor(hum.MaxHealth)) or "не найден"))
 end
 setFpsSampling(states["Отображение FPS"]==true)
 if states["Отображение FPS"] then table.insert(lines,"FPS: "..tostring(fpsValue)) end
 if states["Поиск морских событий"] or states["Оповещения о событиях"] or states["Трекер морских боссов"] or states["Трекер островов"] or states["Трекер фруктов"] or states["Оповещения о фруктах"] then
  local f=scanWorld(false)
  if states["Поиск морских событий"] or states["Оповещения о событиях"] then
   table.insert(lines,"Leviathan: "..#f.leviathan.." | Sea Beast: "..#f.seaBeast)
   local key=table.concat(f.leviathan,"|")..table.concat(f.seaBeast,"|")
   if key=="" then lastSeen.sea=nil end
   if states["Оповещения о событиях"] and key~="" and key~=lastSeen.sea then notify("Обнаружен объект морского события");lastSeen.sea=key end
  end
  if states["Трекер морских боссов"] then table.insert(lines,"Морские боссы: "..#f.seaBeast) end
  if states["Трекер островов"] then table.insert(lines,"Объекты-острова: "..#f.island) end
  if states["Трекер фруктов"] or states["Оповещения о фруктах"] then
   table.insert(lines,"Объекты фруктов: "..#f.fruit)
   local key=table.concat(f.fruit,"|")
   if key=="" then lastSeen.fruit=nil end
   if states["Оповещения о фруктах"] and key~="" and key~=lastSeen.fruit then notify("Возможно, найден фрукт");lastSeen.fruit=key end
  end
 end
 monitorMessage=#lines>0 and table.concat(lines,"\n") or "Включи монитор в разделе, чтобы увидеть данные."
 if monitorLabel and monitorLabel.Parent then
  monitorLabel.Text=monitorMessage
  monitorLabel.Visible=#lines>0
 end
end
setFpsSampling = function(enabled)
 if enabled and not fpsConnection then
  fpsConnection=RunService.RenderStepped:Connect(function(dt)
   frameCount=frameCount+1;fpsElapsed=fpsElapsed+dt
   if fpsElapsed>=1 then fpsValue=math.floor(frameCount/fpsElapsed);frameCount=0;fpsElapsed=0 end
  end)
 elseif not enabled and fpsConnection then
  fpsConnection:Disconnect();fpsConnection=nil;fpsValue=0;frameCount=0;fpsElapsed=0
 end
end
gui.Destroying:Connect(function() if fpsConnection then fpsConnection:Disconnect();fpsConnection=nil end end)
task.spawn(function()
 while gui.Parent do
  local ok,err=pcall(monitorSummary)
  if not ok then warn("[NEXUS HUB] Monitor error: "..tostring(err)) end
  task.wait(2)
 end
end)
local function addToggle(name)
 local row=make("Frame",{Size=UDim2.new(1,-5,0,32),BackgroundColor3=palette.card,BackgroundTransparency=.10},body)
 round(row,7)
 make("TextLabel",{Position=UDim2.fromOffset(9,0),Size=UDim2.new(1,-78,1,0),BackgroundTransparency=1,Text=name,
  TextColor3=Color3.fromRGB(245,239,221),Font=Enum.Font.Gotham,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left},row)
 local on=states[name] or false
 local t=button(row,on and "ON" or "OFF",UDim2.new(1,-57,0,4),UDim2.fromOffset(48,24))
 t.BackgroundColor3=on and Color3.fromRGB(39,126,78) or Color3.fromRGB(78,75,78)
 t.MouseButton1Click:Connect(function()
  states[name]=not (states[name] or false)
  local v=states[name];t.Text=v and "ON" or "OFF"
  t.BackgroundColor3=v and Color3.fromRGB(39,126,78) or Color3.fromRGB(78,75,78)
  if v and (name=="Поиск морских событий" or name=="Оповещения о событиях" or name=="Трекер морских боссов" or name=="Трекер островов" or name=="Трекер фруктов" or name=="Оповещения о фруктах" or name=="Отображение координат" or name=="Информация о персонаже" or name=="Отображение FPS") then
   notify("Монитор включён: "..name)
  end
  monitorSummary()
 end)
end
local function addSettingButtons(label,a,b,fa,fb)
 addLabel(label)
 local row=make("Frame",{Size=UDim2.new(1,-5,0,30),BackgroundTransparency=1},body)
 local x=button(row,a,UDim2.fromOffset(0,0),UDim2.new(.49,-3,1,0))
 local y=button(row,b,UDim2.new(.51,0,0,0),UDim2.new(.49,-3,1,0))
 x.MouseButton1Click:Connect(fa);y.MouseButton1Click:Connect(fb)
end
local function clearBody()
 for _,c in ipairs(body:GetChildren()) do if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end end
 body.CanvasPosition=Vector2.new(0,0)
end
local renderPage
renderPage=function(key)
 clearBody()
 local name=tr(key)
 titleLabel.Text=name
 if key=="Settings" then
  subtitleLabel.Text=tr("subtitle")
  addSettingButtons("Стиль меню: "..(menuMode=="New" and "NEW • боковое" or "OLD • компактное"),"NEW MENU","OLD MENU",
   function() menuMode="New";applyMenuMode();renderPage("Settings") end,
   function() menuMode="Old";applyMenuMode();renderPage("Settings") end)
  addSettingButtons(tr("lang").." : "..(language=="RU" and "Русский" or "English"),"РУССКИЙ","ENGLISH",
   function() language="RU";renderPage("Settings") end,function() language="EN";renderPage("Settings") end)
  addSettingButtons(tr("themes").." : "..themeIndex.." / 1000","◀ −1","+1 ▶",
   function() themeIndex=((themeIndex-2)%1000)+1;applyTheme();renderPage("Settings") end,
   function() themeIndex=(themeIndex%1000)+1;applyTheme();renderPage("Settings") end)
  addLabel("Theme number: type any value from 1 to 1000")
  local box=make("TextBox",{Size=UDim2.new(1,-5,0,29),BackgroundColor3=palette.card,Text=tostring(themeIndex),PlaceholderText="1 - 1000",
   TextColor3=Color3.new(1,1,1),Font=Enum.Font.Gotham,TextSize=12,ClearTextOnFocus=false},body);round(box,7)
  box.FocusLost:Connect(function()
   local n=tonumber(box.Text)
   if n then themeIndex=math.clamp(math.floor(n),1,1000);applyTheme();renderPage("Settings") end
  end)
  addSettingButtons(tr("trans").." : "..math.floor(alpha*100).."%","− 5%","+ 5%",
   function() alpha=math.clamp(alpha-.05,0,.85);applyAlpha();renderPage("Settings") end,
   function() alpha=math.clamp(alpha+.05,0,.85);applyAlpha();renderPage("Settings") end)
  addSettingButtons(tr("size").." : "..math.floor(scale*100).."%","− 10%","+ 10%",
   function() scale=math.clamp(scale-.1,.65,1.25);applyScale();renderPage("Settings") end,
   function() scale=math.clamp(scale+.1,.65,1.25);applyScale();renderPage("Settings") end)
  addLabel("The menu and pages are clipped and scroll inside the window.")
 elseif key=="Stats" then
  subtitleLabel.Text="Локальные данные персонажа и статистики • только чтение"
  addLabel("Показываются только значения, которые Roblox действительно реплицировал этому клиенту. Отсутствующие данные не подменяются догадками.")
  local result=make("Frame",{Size=UDim2.new(1,-5,0,260),BackgroundColor3=palette.panel,BackgroundTransparency=.06},body)
  round(result,8)
  local output=make("TextLabel",{Position=UDim2.fromOffset(9,8),Size=UDim2.new(1,-18,1,-16),BackgroundTransparency=1,Text="Нажми «Обновить статистику».",TextColor3=Color3.fromRGB(245,239,221),Font=Enum.Font.Gotham,TextSize=11,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},result)
  local function refreshStats()
   local rows={}
   local roots={{"Data",player:FindFirstChild("Data")},{"leaderstats",player:FindFirstChild("leaderstats")}}
   local scanned=0
   for _,entry in ipairs(roots) do
    local root=entry[2]
    if root then
     for _,obj in ipairs(root:GetDescendants()) do
      scanned=scanned+1
      if scanned>5000 or #rows>=50 then break end
      if obj:IsA("IntValue") or obj:IsA("NumberValue") or obj:IsA("StringValue") or obj:IsA("BoolValue") then
       table.insert(rows,entry[1].." / "..obj.Name..": "..tostring(obj.Value))
      end
     end
    end
   end
   if #rows==0 then table.insert(rows,"Нет доступных числовых/текстовых значений в Data или leaderstats.") end
   table.insert(rows,1,"Проверено контейнеров: Data, leaderstats")
   output.Text=table.concat(rows,"\n")
  end
  local refresh=button(body,"⟳  ОБНОВИТЬ СТАТИСТИКУ",UDim2.new(),UDim2.new(1,-5,0,34))
  refresh.MouseButton1Click:Connect(function()
   local ok,err=pcall(refreshStats)
   if not ok then output.Text="Ошибка чтения статистики: "..tostring(err) end
  end)
  refreshStats()
  addLabel("Локальный сканер не изменяет Beli, Fragments, уровни или серверный прогресс.")
 elseif key=="Player" then
  subtitleLabel.Text="Состояние персонажа • локальная диагностика"
  local result=make("Frame",{Size=UDim2.new(1,-5,0,210),BackgroundColor3=palette.panel,BackgroundTransparency=.06},body)
  round(result,8)
  local output=make("TextLabel",{Position=UDim2.fromOffset(9,8),Size=UDim2.new(1,-18,1,-16),BackgroundTransparency=1,Text="Нажми «Обновить состояние».",TextColor3=Color3.fromRGB(245,239,221),Font=Enum.Font.Gotham,TextSize=11,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},result)
  local function refreshPlayer()
   local char=player.Character
   local hum=char and char:FindFirstChildOfClass("Humanoid")
   local root=char and char:FindFirstChild("HumanoidRootPart")
   local tool=char and char:FindFirstChildOfClass("Tool")
   local lines={"Персонаж: "..(char and char.Name or "не загружен")}
   if hum then
    table.insert(lines,string.format("HP: %.0f / %.0f",hum.Health,hum.MaxHealth))
    table.insert(lines,"Скорость ходьбы: "..tostring(hum.WalkSpeed))
    table.insert(lines,"Прыжок: "..tostring(hum.UseJumpPower and hum.JumpPower or hum.JumpHeight))
    table.insert(lines,"Состояние: "..tostring(hum:GetState()))
   else table.insert(lines,"Humanoid: не найден") end
   if root then
    local p=root.Position
    table.insert(lines,string.format("Координаты: X %.1f | Y %.1f | Z %.1f",p.X,p.Y,p.Z))
   else table.insert(lines,"Координаты: недоступны") end
   table.insert(lines,"Инструмент в руках: "..(tool and tool.Name or "нет"))
   local camera=workspace.CurrentCamera
   if camera then table.insert(lines,"Поле зрения камеры: "..math.floor(camera.FieldOfView)) end
   output.Text=table.concat(lines,"\n")
  end
  local refresh=button(body,"⟳  ОБНОВИТЬ СОСТОЯНИЕ",UDim2.new(),UDim2.new(1,-5,0,34))
  refresh.MouseButton1Click:Connect(function()
   local ok,err=pcall(refreshPlayer)
   if not ok then output.Text="Ошибка диагностики: "..tostring(err) end
  end)
  refreshPlayer()
  addLabel("Эта страница только читает локальное состояние персонажа. Она не меняет скорость, прыжок или серверные параметры.")
 elseif key=="Scout" then
  subtitleLabel.Text="Мир • подсказки • инвентарь • только чтение"
  addLabel("Сканер ищет реплицируемые объекты в Workspace. Он не телепортирует персонажа, не атакует и не вызывает игровые RemoteEvents.")
  local resultFrame=make("Frame",{Size=UDim2.new(1,-5,0,220),BackgroundColor3=palette.panel,BackgroundTransparency=.06},body)
  round(resultFrame,8)
  local resultText=make("TextLabel",{Position=UDim2.fromOffset(8,8),Size=UDim2.new(1,-16,1,-16),BackgroundTransparency=1,
   Text="Нажми «Сканировать», чтобы проверить доступные клиенту объекты.",TextColor3=Color3.fromRGB(245,239,221),
   Font=Enum.Font.Gotham,TextSize=11,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},resultFrame)
  local function runScout()
   local char=player.Character
   local root=char and char:FindFirstChild("HumanoidRootPart")
   local buckets={Fruits={},Bosses={},Materials={},Sea={},Interactions={},Inventory={}}
   local scanned=0
   for _,obj in ipairs(workspace:GetDescendants()) do
    scanned=scanned+1
    if scanned>12000 then break end
    local n=string.lower(obj.Name or "")
    if obj:IsA("ProximityPrompt") and #buckets.Interactions<12 then
     local host=obj.Parent
     local part=host and (host:IsA("BasePart") and host or host:FindFirstChildWhichIsA("BasePart",true))
     local dist=(root and part) and math.floor((root.Position-part.Position).Magnitude) or nil
     table.insert(buckets.Interactions,(obj.ActionText~="" and obj.ActionText or obj.Name).." • "..(obj.Enabled and "доступно" or "выключено")..(dist and (" • "..dist.." studs") or ""))
    end
    if obj:IsA("Model") or obj:IsA("Tool") or obj:IsA("BasePart") then
     local category
     if string.find(n,"fruit",1,true) or string.find(n,"devil",1,true) then category="Fruits"
     elseif string.find(n,"boss",1,true) or string.find(n,"saber expert",1,true) or string.find(n,"rip_indra",1,true) then category="Bosses"
     elseif string.find(n,"ore",1,true) or string.find(n,"scale",1,true) or string.find(n,"fang",1,true) or string.find(n,"leather",1,true) or string.find(n,"scrap",1,true) then category="Materials"
     elseif string.find(n,"leviathan",1,true) or string.find(n,"sea beast",1,true) or string.find(n,"seabeast",1,true) then category="Sea" end
     if category and #buckets[category]<12 then
      local part=obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart",true)
      local dist=(root and part) and math.floor((root.Position-part.Position).Magnitude) or nil
      table.insert(buckets[category],obj.Name..(dist and (" • "..dist.." studs") or " • расстояние неизвестно"))
     end
    end
   end
   local backpack=player:FindFirstChildOfClass("Backpack")
   for _,container in ipairs({backpack,player.Character}) do
    if container then for _,obj in ipairs(container:GetChildren()) do
     if obj:IsA("Tool") and #buckets.Inventory<12 then table.insert(buckets.Inventory,obj.Name) end
    end end
   end
   local lines={"Проверено объектов Workspace: "..math.min(scanned,12000)}
   for _,category in ipairs({"Fruits","Bosses","Materials","Sea","Interactions","Inventory"}) do
    table.insert(lines,"")
    table.insert(lines,category.." ("..#buckets[category]..")")
    if #buckets[category]==0 then table.insert(lines,"  Ничего не найдено среди доступных клиенту объектов.")
    else for _,item in ipairs(buckets[category]) do table.insert(lines,"  • "..item) end end
   end
   resultText.Text=table.concat(lines,"\n")
  end
  local scanButton=button(body,"⟳  СКАНИРОВАТЬ МИР",UDim2.new(),UDim2.new(1,-5,0,34))
  scanButton.MouseButton1Click:Connect(function()
   local ok,err=pcall(runScout)
   if not ok then
    resultText.Text="Ошибка сканера: "..tostring(err).."\nПопробуй обновить сканирование."
    warn("[NEXUS HUB] Scout error: "..tostring(err))
   end
  end)
  addLabel("Дополнительно: сканер показывает доступные ProximityPrompt и инструменты в Backpack/Character. Он не нажимает подсказки и не активирует предметы.")
  addLabel("Важно: названия объектов зависят от обновлений игры. Сканер может пропустить объекты, которые не реплицируются клиенту, и не подтверждает наличие предмета для подбора.")
 elseif key=="Quest" then
  subtitleLabel.Text="Smart Progress • сканер доступных данных"
  addLabel("SMART MODE анализирует требования выбранной цели и показывает следующий недостающий шаг. Он не выполняет фарм автоматически.")
  local sr=make("Frame",{Size=UDim2.new(1,-5,0,34),BackgroundColor3=palette.card},body);round(sr,7)
  make("TextLabel",{Position=UDim2.fromOffset(9,0),Size=UDim2.new(1,-90,1,0),BackgroundTransparency=1,Text="Smart Mode",TextColor3=Color3.fromRGB(245,239,221),Font=Enum.Font.GothamBold,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left},sr)
  local sb=button(sr,"ON  🔒",UDim2.new(1,-65,0,5),UDim2.fromOffset(55,24))
  sb.BackgroundColor3=Color3.fromRGB(39,126,78)
  sb.Active=false
  sb.AutoButtonColor=false
  local targets={"Godhuman","Tushita","Yama","Instinct (Воля)","Race V2 / V3"}
  addLabel("Выбери цель. Для Godhuman доступен сканер; остальные цели используют ручной трекер.")
  for _,goalName in ipairs(targets) do
   local b=button(body,(states["Quest Target"]==goalName and "✓  " or "   ")..goalName,UDim2.new(),UDim2.new(1,-5,0,30))
   b.MouseButton1Click:Connect(function() states["Quest Target"]=goalName;renderPage("Quest") end)
  end
  local function findNumeric(names)
   local roots={player:FindFirstChild("Data"),player:FindFirstChild("leaderstats"),player}
   for _,root in ipairs(roots) do if root then
    for _,obj in ipairs(root:GetDescendants()) do
     for _,alias in ipairs(names) do
      if string.lower(obj.Name)==string.lower(alias) and (obj:IsA("IntValue") or obj:IsA("NumberValue")) then return obj.Value end
     end
    end
   end end
   return nil
  end
  local function countItem(aliases)
   local total=0;local roots={player:FindFirstChild("Data"),player:FindFirstChild("Backpack"),player.Character}
   for _,root in ipairs(roots) do if root then for _,obj in ipairs(root:GetDescendants()) do
    for _,alias in ipairs(aliases) do if string.lower(obj.Name)==string.lower(alias) then
     local amount=1;local v=obj:FindFirstChild("Count") or obj:FindFirstChild("Amount") or obj:FindFirstChild("Quantity")
     if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then amount=v.Value end
     total=total+amount;break
    end end
   end end end
   return total
  end
  local function masteryOf(style)
   local roots={player:FindFirstChild("Data"),player:FindFirstChild("Backpack"),player.Character}
   for _,root in ipairs(roots) do if root then for _,obj in ipairs(root:GetDescendants()) do
    if string.lower(obj.Name)==string.lower(style) then
     local v=obj:FindFirstChild("Level") or obj:FindFirstChild("Mastery")
     if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then return v.Value end
    end
   end end end
   return nil
  end
  local goal=states["Quest Target"] or "Godhuman"
  addLabel("Цель: "..goal)
  if goal=="Godhuman" then
   local requirements={{"Superhuman",400,"mastery"},{"Death Step",400,"mastery"},{"Electric Claw",400,"mastery"},{"Sharkman Karate",400,"mastery"},{"Dragon Talon",400,"mastery"},{"Beli",5000000,"money"},{"Fragments",5000,"fragments"},{"Fish Tail",20,"item"},{"Magma Ore",20,"item"},{"Dragon Scale",10,"item"},{"Mystic Droplet",10,"item"}}
   local missing={};local complete=0
   for _,req in ipairs(requirements) do
    local have
    if req[3]=="mastery" then have=masteryOf(req[1])
    elseif req[3]=="money" then have=findNumeric({"Beli","Money"})
    elseif req[3]=="fragments" then have=findNumeric({"Fragments"})
    else have=countItem({req[1],req[1]:gsub(" ","")}) end
    local known=have~=nil;local ok=known and have>=req[2]
    if ok then complete=complete+1 else table.insert(missing,req[1]..": "..(known and tostring(have) or "нет данных").." / "..req[2]) end
    addLabel((ok and "✓ " or (known and "• " or "? "))..req[1].."  "..(known and tostring(have) or "нет данных").." / "..req[2])
   end
   addLabel("Подтверждено: "..complete.." / "..#requirements.." требований.")
   if states["Smart Mode"] then addLabel("SMART NEXT: "..(missing[1] or "Требования подтверждены. Проверь покупку у Ancient Monk.")) else addLabel("Включи Smart Mode, чтобы выделять следующий недостающий пункт.") end
   addLabel("Если значение не найдено, игра может не раскрывать его в локальных объектах или использовать другое имя. Это не означает нулевое количество.")
  else
   addLabel("Для этой цели пока доступен ручной трекер; отметки не подтверждают серверный прогресс.")
   local checklists={
    ["Tushita"]={"Доступ к Третьему морю","Проверить требования и этапы задания","Получить Tushita"},
    ["Yama"]={"Выполнить требуемые охоты/задания","Проверить условия получения","Получить Yama"},
    ["Instinct (Воля)"]={"Открыть Instinct","Прокачать уклонения","Проверить доступные улучшения"},
    ["Race V2 / V3"]={"Проверить расу и требования","Собрать необходимые предметы","Выполнить испытание"}
   }
   for _,item in ipairs(checklists[goal] or {}) do
    local row=make("Frame",{Size=UDim2.new(1,-5,0,32),BackgroundColor3=palette.card},body);round(row,7)
    local done=states["manual:"..goal..":"..item] or false
    local b=button(row,done and "✓" or "○",UDim2.fromOffset(5,4),UDim2.fromOffset(28,24))
    make("TextLabel",{Position=UDim2.fromOffset(40,0),Size=UDim2.new(1,-45,1,0),BackgroundTransparency=1,Text=item,TextColor3=Color3.fromRGB(245,239,221),Font=Enum.Font.Gotham,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left},row)
    b.MouseButton1Click:Connect(function() states["manual:"..goal..":"..item]=not done;renderPage("Quest") end)
   end
  end
  addLabel("DATA SCOUT • 3 локальных агента проверки:")
  addLabel("Stats Scout — ищет Beli, Fragments и числовые показатели в Player/Data и leaderstats.")
  addLabel("Mastery Scout — проверяет Level/Mastery у найденных стилей в Data, Backpack и Character.")
  addLabel("Inventory Scout — ищет материалы в доступном инвентаре и учитывает Count/Amount/Quantity, если игра их реплицирует.")
  local refresh=button(body,"⟳  ПОВТОРИТЬ СКАНИРОВАНИЕ",UDim2.new(),UDim2.new(1,-5,0,32))
  refresh.MouseButton1Click:Connect(function() renderPage("Quest") end)
  addLabel("Агенты только читают данные, доступные клиенту. Если значение не реплицируется или имеет другое имя, будет показано «нет данных», а не выдуманное число.")
  addLabel("Сканер не выполняет игровые действия, не вызывает RemoteEvents и не обходит античит.")
 elseif key=="Farm" then
  subtitleLabel.Text="Планировщик фарма • локальный поиск целей"
  addLabel("NEXUS помогает находить цели и вести план. Он не атакует и не запускает автоматические игровые действия.")
  addLabel("Выбранный стиль: "..(states["Selected Item"] or "Меч"))
  for _,choice in ipairs({"Меч","Фрукт","Стиль"}) do
   local pick=button(body,(states["Selected Item"]==choice and "✓  " or "   ")..choice,UDim2.new(),UDim2.new(1,-5,0,30))
   pick.MouseButton1Click:Connect(function() states["Selected Item"]=choice;renderPage("Farm") end)
  end
  local targetBox=make("TextBox",{Size=UDim2.new(1,-5,0,32),BackgroundColor3=palette.card,Text=states["Farm Target"] or "",PlaceholderText="Имя NPC / моба для поиска",TextColor3=Color3.new(1,1,1),PlaceholderColor3=Color3.fromRGB(180,165,195),Font=Enum.Font.Gotham,TextSize=11,ClearTextOnFocus=false},body)
  round(targetBox,7)
  targetBox.FocusLost:Connect(function() states["Farm Target"]=string.sub(targetBox.Text,1,40) end)
  local result=make("TextLabel",{Size=UDim2.new(1,-5,0,170),BackgroundColor3=palette.panel,Text="Введи имя цели и нажми поиск.",TextColor3=Color3.fromRGB(245,239,221),Font=Enum.Font.Gotham,TextSize=11,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},body)
  round(result,8)
  local search=button(body,"⌕  НАЙТИ ЦЕЛИ",UDim2.new(),UDim2.new(1,-5,0,32))
  search.MouseButton1Click:Connect(function()
   local query=string.lower(string.gsub(states["Farm Target"] or "","^%s*(.-)%s*$","%1"))
   if query=="" then result.Text="Сначала введи название NPC или моба.";return end
   local found={}
   local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
   local count=0
   for _,obj in ipairs(workspace:GetDescendants()) do
    count=count+1;if count>12000 then break end
    if obj:IsA("Model") and string.find(string.lower(obj.Name),query,1,true) then
     local hum=obj:FindFirstChildOfClass("Humanoid")
     local part=obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart",true)
     if hum and part and #found<12 then
      local dist=root and math.floor((root.Position-part.Position).Magnitude) or nil
      table.insert(found,obj.Name.." • HP "..math.floor(hum.Health).."/"..math.floor(hum.MaxHealth)..(dist and (" • "..dist.." studs") or ""))
     end
    end
   end
   result.Text=#found>0 and table.concat(found,"\n") or "Подходящие модели с Humanoid не найдены среди первых 12 000 объектов."
  end)
  addLabel("Поиск читает только видимые клиенту модели с Humanoid. Это список целей, а не автофарм.")
 elseif key=="Combat" then
  subtitleLabel.Text="Снаряжение • локальный трекер действий"
  addLabel("Здесь доступны сведения о предметах и наблюдение за обычными активациями инструментов. Автоатака и изменение регистрации попаданий не выполняются.")
  local result=make("TextLabel",{Size=UDim2.new(1,-5,0,170),BackgroundColor3=palette.panel,Text="Инструменты ещё не просканированы.",TextColor3=Color3.fromRGB(245,239,221),Font=Enum.Font.Gotham,TextSize=11,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},body)
  round(result,8)
  local function listTools()
   local names={}
   local backpack=player:FindFirstChildOfClass("Backpack")
   for _,container in ipairs({backpack,player.Character}) do
    if container then for _,obj in ipairs(container:GetChildren()) do if obj:IsA("Tool") then table.insert(names,(container==player.Character and "[В руках] " or "")..obj.Name) end end end
   end
   result.Text=#names>0 and table.concat(names,"\n") or "Инструменты не найдены в Backpack/Character."
  end
  local refresh=button(body,"⟳  ОБНОВИТЬ СПИСОК ОРУЖИЯ",UDim2.new(),UDim2.new(1,-5,0,32))
  refresh.MouseButton1Click:Connect(listTools);listTools()
  local combo=make("TextLabel",{Size=UDim2.new(1,-5,0,55),BackgroundColor3=palette.card,Text="Активации инструментов: 0",TextColor3=Color3.fromRGB(245,239,221),Font=Enum.Font.GothamBold,TextSize=12,TextWrapped=true},body)
  round(combo,7)
  local hits,lastHit=0,0
  local tracked={}
  local function watch(container)
   if not container then return end
   for _,obj in ipairs(container:GetChildren()) do
    if obj:IsA("Tool") and not tracked[obj] then
     tracked[obj]=obj.Activated:Connect(function()
      local now=os.clock()
      hits=(now-lastHit<=1.2) and (hits+1) or 1
      lastHit=now
      combo.Text="Активации инструментов: "..hits.."\nПоследнее действие: "..obj.Name
     end)
    end
   end
  end
  watch(player:FindFirstChildOfClass("Backpack"));watch(player.Character)
  local addedA=player.CharacterAdded:Connect(function(char) task.wait(.5);watch(char) end)
  local backpack=player:FindFirstChildOfClass("Backpack")
  local addedB=backpack and backpack.ChildAdded:Connect(function(obj) if obj:IsA("Tool") then watch(backpack) end end)
  gui.Destroying:Connect(function()
   addedA:Disconnect()
   if addedB then addedB:Disconnect() end
   for _,connection in pairs(tracked) do connection:Disconnect() end
   table.clear(tracked)
  end)
  addLabel("Счётчик реагирует на Tool.Activated, когда игра вызывает это событие на клиенте. Он не подтверждает попадания по противнику.")
 elseif key=="Sea" then
  subtitleLabel.Text="Морские события • поиск и уведомления"
  addLabel("Сканер ищет только названия объектов, доступные клиенту. Результаты не подтверждают активное событие.")
  local result=make("TextLabel",{Size=UDim2.new(1,-5,0,180),BackgroundColor3=palette.panel,Text="Нажми «Проверить море».",TextColor3=Color3.fromRGB(245,239,221),Font=Enum.Font.Gotham,TextSize=11,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},body)
  round(result,8)
  local scan=button(body,"⟳  ПРОВЕРИТЬ МОРЕ",UDim2.new(),UDim2.new(1,-5,0,32))
  scan.MouseButton1Click:Connect(function()
   local ok,data=pcall(scanWorld,true)
   if not ok then result.Text="Ошибка сканера: "..tostring(data);return end
   result.Text="Объектов проверено: "..data.scanned..(data.truncated and " (лимит достигнут)" or "").."\nLeviathan: "..#data.leviathan.."\nSea Beast: "..#data.seaBeast.."\nБоссы: "..#data.boss.."\nОстрова: "..#data.island
   for _,name in ipairs(data.leviathan) do result.Text=result.Text.."\n• "..name end
   for _,name in ipairs(data.seaBeast) do result.Text=result.Text.."\n• "..name end
  end)
  addLabel("Автоматические рейды, Factory Raid и Pirate Raid не подключены: клиентский сканер не может безопасно подтвердить запуск этих серверных событий.")
 elseif key=="Fruits" then
  subtitleLabel.Text="Фрукты • поиск • избранное"
  addLabel("Сканер ищет реплицируемые объекты по названиям. Он не подбирает предметы автоматически.")
  local result=make("TextLabel",{Size=UDim2.new(1,-5,0,190),BackgroundColor3=palette.panel,Text="Нажми поиск фруктов.",TextColor3=Color3.fromRGB(245,239,221),Font=Enum.Font.Gotham,TextSize=11,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},body)
  round(result,8)
  local scan=button(body,"⌕  НАЙТИ ФРУКТЫ",UDim2.new(),UDim2.new(1,-5,0,32))
  scan.MouseButton1Click:Connect(function()
   local ok,data=pcall(scanWorld,true)
   if not ok then result.Text="Ошибка поиска: "..tostring(data);return end
   result.Text="Найдено совпадений: "..#data.fruit..(data.truncated and " • проверка ограничена" or "")
   if #data.fruit==0 then result.Text=result.Text.."\nВидимые клиенту объекты с названием fruit/devil не найдены."
   else for _,name in ipairs(data.fruit) do result.Text=result.Text.."\n• "..name end end
  end)
  local fav=button(body,"☆  ДОБАВИТЬ ТЕКУЩУЮ ЦЕЛЬ В ИЗБРАННОЕ",UDim2.new(),UDim2.new(1,-5,0,32))
  fav.MouseButton1Click:Connect(function()
   local name=states["Fruit Favorite"] or ""
   if name=="" then name=states["Farm Target"] or "" end
   if name=="" then notify("Сначала введи название в планировщике Farm");return end
   states["Fruit Favorite"]=name
   notify("Избранное: "..name)
  end)
  addLabel("Избранное хранится только до закрытия скрипта. Это заметка, не серверная подписка.")
 elseif key=="Teleport" then
  subtitleLabel.Text="Навигация • локальные метки без телепорта"
  addLabel("Можно найти и подсветить доступную клиенту модель. Мгновенная телепортация не используется.")
  local result=make("TextLabel",{Size=UDim2.new(1,-5,0,150),BackgroundColor3=palette.panel,Text="Введи имя острова, NPC или объекта.",TextColor3=Color3.fromRGB(245,239,221),Font=Enum.Font.Gotham,TextSize=11,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},body)
  round(result,8)
  local query=make("TextBox",{Size=UDim2.new(1,-5,0,32),BackgroundColor3=palette.card,Text="",PlaceholderText="Название для поиска",TextColor3=Color3.new(1,1,1),PlaceholderColor3=Color3.fromRGB(180,165,195),Font=Enum.Font.Gotham,TextSize=11,ClearTextOnFocus=false},body)
  round(query,7)
  local activeHighlight
  local search=button(body,"⌕  НАЙТИ И ПОДСВЕТИТЬ",UDim2.new(),UDim2.new(1,-5,0,32))
  search.MouseButton1Click:Connect(function()
   local q=string.lower(string.gsub(query.Text,"^%s*(.-)%s*$","%1"))
   if q=="" then result.Text="Введи название для поиска.";return end
   local best,dist
   local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
   local checked=0
   for _,obj in ipairs(workspace:GetDescendants()) do
    checked=checked+1;if checked>12000 then break end
    if obj:IsA("Model") and string.find(string.lower(obj.Name),q,1,true) then
     local part=obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart",true)
     if part then
      local d=root and (root.Position-part.Position).Magnitude or math.huge
      if not dist or d<dist then best=obj;dist=d end
     end
    end
   end
   if not best then result.Text="Подходящий объект не найден среди проверенных клиентских объектов.";return end
   if activeHighlight then activeHighlight:Destroy() end
   activeHighlight=Instance.new("Highlight")
   activeHighlight.Name="NEXUS_LocalWaypoint"
   activeHighlight.FillColor=palette.accent
   activeHighlight.OutlineColor=Color3.fromRGB(255,224,142)
   activeHighlight.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
   activeHighlight.Adornee=best
   activeHighlight.Parent=gui
   result.Text="Метка: "..best.Name.."\nДистанция: "..(dist and math.floor(dist).." studs" or "неизвестно").."\nОбъект подсвечен локально."
  end)
  gui.Destroying:Connect(function() if activeHighlight then activeHighlight:Destroy() end end)
 elseif key=="Misc" then
  subtitleLabel.Text="Утилиты интерфейса • диагностика"
  addLabel("Дополнительные локальные инструменты. Они не меняют серверное состояние игры.")
  local report=make("TextLabel",{Size=UDim2.new(1,-5,0,100),BackgroundColor3=palette.panel,Text="Диагностика ещё не запускалась.",TextColor3=Color3.fromRGB(245,239,221),Font=Enum.Font.Gotham,TextSize=11,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},body)
  round(report,8)
  local check=button(body,"✓  ПРОВЕРИТЬ СОСТОЯНИЕ GUI",UDim2.new(),UDim2.new(1,-5,0,32))
  check.MouseButton1Click:Connect(function()
   local descendants=gui:GetDescendants()
   local errors={}
   if not main.Parent then table.insert(errors,"Main отсутствует") end
   if not body.Parent then table.insert(errors,"Body отсутствует") end
   if not launcher.Parent then table.insert(errors,"Launcher отсутствует") end
   report.Text="GUI-объектов: "..#descendants.."\nViewport: "..tostring(workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or "нет камеры").."\nFPS monitor: "..(fpsConnection and "подключён" or "выключен").."\nСостояние: "..(#errors==0 and "основные элементы на месте" or table.concat(errors,", "))
  end)
  local reset=button(body,"↺  СБРОСИТЬ НАСТРОЙКИ МЕНЮ",UDim2.new(),UDim2.new(1,-5,0,32))
  reset.MouseButton1Click:Connect(function()
   alpha,scale,themeIndex,language=0.28,1,1,"RU"
   menuMode="New";applyTheme();applyAlpha();applyScale();applyMenuMode();renderPage("Misc")
   notify("Настройки интерфейса сброшены")
  end)
  local hide=button(body,"СВЕРНУТЬ NEXUS HUB",UDim2.new(),UDim2.new(1,-5,0,32))
  hide.MouseButton1Click:Connect(function() main.Visible=false;launcher.Visible=true end)
 elseif key=="Home" then
  subtitleLabel.Text="Purple Winter • быстрый запуск разделов"
  addLabel("NEXUS HUB  |  Smart Mode: ON 🔒")
  addLabel("Управление: кнопка закрытия сворачивает меню; плавающая NH-кнопка открывает его. На ПК также работает RightControl.")
  addLabel("Выбери нужный раздел — все доступные элементы теперь отображаются внутри своих вкладок.")
  local shortcuts={{"⌕  Сканер","Scout"},{"⚔  Фарм","Farm"},{"📜  Квесты","Quest"},{"✦  Бой","Combat"},{"🌊  Море","Sea"},{"🍈  Фрукты","Fruits"},{"⌖  Телепорт","Teleport"},{"📊  Статы","Stats"},{"⚙  Настройки","Settings"}}
  for _,entry in ipairs(shortcuts) do
   local b=button(body,entry[1],UDim2.new(),UDim2.new(1,-5,0,36))
   b.TextSize=12
   b.MouseButton1Click:Connect(function() renderPage(entry[2]) end)
  end
  addLabel("Камера остаётся под управлением Roblox: меню не блокирует обычный поворот камеры, кроме перетаскивания самого окна.")
  addLabel("Важно: переключатели игровых действий пока показывают интерфейс; автоматический фарм и полёт не подключены.")
 else
  subtitleLabel.Text=tr("placeholder")
  if key=="Combat" then
   addLabel("Боевые настройки отображаются сразу. Поддерживаются только обычные игровые атаки и управление камерой; эксплойт-попадания и обход античита не включены.")
   addLabel("Воздушный бой зависит от штатной механики выбранного оружия/стиля в Blox Fruits. Этот интерфейс не меняет серверную регистрацию попаданий.")
  end
  if key=="Farm" then
   addLabel("Выбор предмета для планирования: "..(states["Selected Item"] or "Меч"))
   for _,choice in ipairs({"Меч","Фрукт","Стиль"}) do
    local pick=button(body,(states["Selected Item"]==choice and "✓  " or "   ")..choice,UDim2.new(),UDim2.new(1,-5,0,30))
    pick.MouseButton1Click:Connect(function() states["Selected Item"]=choice;renderPage("Farm") end)
   end
  end
  for _,feature in ipairs(pageData[key] or {}) do addToggle(feature) end
  monitorLabel=make("TextLabel",{Size=UDim2.new(1,-5,0,54),BackgroundColor3=palette.panel,BackgroundTransparency=.08,
   Text=monitorMessage,TextColor3=Color3.fromRGB(255,235,190),Font=Enum.Font.Gotham,TextSize=10,TextWrapped=true,
   TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,Visible=false},body)
  round(monitorLabel,8)
  addLabel("Рабочие локальные мониторы: координаты, HP, FPS и поиск объектов по названиям в Workspace. Поиск эвристический, не гарантирует обнаружение событий.")
  addLabel("Остальные переключатели пока являются элементами интерфейса и не запускают автоматический фарм/бой/телепортацию.")
 end
end

local tabNames={Home="❄  Главная",Scout="⌕  Сканер",Farm="⚔  Фарм",Combat="✦  Бой",Sea="♜  Море",Teleport="⌖  Телепорт",Stats="▥  Статы",Fruits="◆  Фрукты",Player="♙  Игрок",Misc="⚡  Разное",Quest="🎁  Квесты",Settings="⚙  Настройки"}
for i,key in ipairs(keys) do
 local b=button(tabsBar,tabNames[key] or tr(key),UDim2.fromOffset(0,0),UDim2.new(1,0,0,31))
 b.LayoutOrder=i;b.TextSize=10;b.BackgroundColor3=Color3.fromRGB(39,18,69);tabButtons[key]=b
 if key=="Home" then b.BackgroundColor3=Color3.fromRGB(104,24,220) end
 b.MouseButton1Click:Connect(function()
  for _,child in ipairs(tabsBar:GetChildren()) do if child:IsA("TextButton") then child.BackgroundColor3=Color3.fromRGB(39,18,69) end end
  b.BackgroundColor3=Color3.fromRGB(104,24,220);renderPage(key)
 end)
end

local function applyMenuMode()
 if menuMode=="New" then
  tabsBar.Position=UDim2.fromOffset(10,56);tabsBar.Size=UDim2.new(0,112,1,-66)
  tabsBar.ScrollingDirection=Enum.ScrollingDirection.Y;tabsBar.AutomaticCanvasSize=Enum.AutomaticSize.Y
  tabLayout.FillDirection=Enum.FillDirection.Vertical
  titleLabel.Position=UDim2.fromOffset(134,58);titleLabel.Size=UDim2.new(1,-148,0,24)
  subtitleLabel.Position=UDim2.fromOffset(134,82);subtitleLabel.Size=UDim2.new(1,-148,0,18)
  body.Position=UDim2.fromOffset(128,108);body.Size=UDim2.new(1,-138,1,-118)
  for _,b in pairs(tabButtons) do b.Size=UDim2.new(1,0,0,31) end
 else
  tabsBar.Position=UDim2.fromOffset(10,56);tabsBar.Size=UDim2.new(1,-20,0,38)
  tabsBar.ScrollingDirection=Enum.ScrollingDirection.X;tabsBar.AutomaticCanvasSize=Enum.AutomaticSize.X
  tabLayout.FillDirection=Enum.FillDirection.Horizontal
  titleLabel.Position=UDim2.fromOffset(12,101);titleLabel.Size=UDim2.new(1,-24,0,24)
  subtitleLabel.Position=UDim2.fromOffset(12,124);subtitleLabel.Size=UDim2.new(1,-24,0,18)
  body.Position=UDim2.fromOffset(10,148);body.Size=UDim2.new(1,-20,1,-158)
  for _,b in pairs(tabButtons) do b.Size=UDim2.fromOffset(82,28) end
 end
 tabsBar.CanvasPosition=Vector2.new(0,0)
end

local dragState={}
local dragConnections={}
local function draggable(handle,target)
 local state={dragging=false,target=target};dragState[handle]=state
 dragConnections[#dragConnections+1]=handle.InputBegan:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
   state.dragging=true;state.startPointer=input.Position;state.startAbs=target.AbsolutePosition
  end
 end)
end
 dragConnections[#dragConnections+1]=UIS.InputChanged:Connect(function(input)
  if input.UserInputType~=Enum.UserInputType.MouseMovement and input.UserInputType~=Enum.UserInputType.Touch then return end
  for _,state in pairs(dragState) do if state.dragging then
   local d=input.Position-state.startPointer
   local target=state.target
   local camera=workspace.CurrentCamera
   local viewport=camera and camera.ViewportSize
   local size=target.AbsoluteSize
   local anchor=target.AnchorPoint
   local topLeft=state.startAbs+d
   if viewport then
    topLeft=Vector2.new(
     math.clamp(topLeft.X,40-size.X,math.max(40,viewport.X-40)),
     math.clamp(topLeft.Y,40-size.Y,math.max(40,viewport.Y-40))
    )
   end
   target.Position=UDim2.fromOffset(topLeft.X+size.X*anchor.X,topLeft.Y+size.Y*anchor.Y)
  end end
end)
 dragConnections[#dragConnections+1]=UIS.InputEnded:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
   for _,state in pairs(dragState) do state.dragging=false end
  end
end)
 gui.Destroying:Connect(function() for _,c in ipairs(dragConnections) do c:Disconnect() end;table.clear(dragConnections);table.clear(dragState) end)
draggable(header,main)
draggable(launcher,launcher)

applyMenuMode()
applyTheme()
applyAlpha()
renderPage("Home")
print("[NEXUS HUB] Winter Edition loaded. Refined burgundy/gold NH badge with Santa cap and purple glow. Added Redz-inspired feature controls; gameplay automation is not implemented.")
