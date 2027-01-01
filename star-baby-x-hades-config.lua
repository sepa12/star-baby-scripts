-- STAR BABY x Scripts Hades | Configuraciones (colaboracion)
-- Script NUEVO, plantilla principal STAR BABY. No es el script de Hades.
-- Color / Pantalla / Fondos. Sin probar en juego.

local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Lighting=game:GetService("Lighting")
local Workspace=game:GetService("Workspace")
local LP=Players.LocalPlayer
local PG=LP:WaitForChild("PlayerGui")
for _,c in ipairs(PG:GetChildren()) do if c.Name=="StarBabyXHades" then c:Destroy() end end

local cfg={sat=100,bri=0,con=0,fov=70,fondo=1}
pcall(function()
 if readfile and isfile and isfile("StarBabyXHades/config.txt") then
  local s=readfile("StarBabyXHades/config.txt")
  for k in pairs(cfg) do local v=tonumber(string.match(s,k.."=([%-]?%d+)")); if v then cfg[k]=v end end
 end
end)
local function save() pcall(function()
 if makefolder and isfolder and not isfolder("StarBabyXHades") then makefolder("StarBabyXHades") end
 if writefile then writefile("StarBabyXHades/config.txt",string.format("sat=%d\nbri=%d\ncon=%d\nfov=%d\nfondo=%d",cfg.sat,cfg.bri,cfg.con,cfg.fov,cfg.fondo)) end
end) end

local effect=Lighting:FindFirstChild("StarBabyXHadesCorrection")
if not effect then effect=Instance.new("ColorCorrectionEffect");effect.Name="StarBabyXHadesCorrection";effect.Parent=Lighting end
local function applyColor() effect.Saturation=(cfg.sat-100)/100;effect.Brightness=cfg.bri/100;effect.Contrast=cfg.con/100 end
local function applyFov() local cam=Workspace.CurrentCamera; if cam then cam.FieldOfView=cfg.fov end end

local gui=Instance.new("ScreenGui");gui.Name="StarBabyXHades";gui.ResetOnSpawn=false;gui.DisplayOrder=999;gui.Parent=PG
local cam=Workspace.CurrentCamera;local vpX,vpY=800,450
pcall(function() vpX=cam.ViewportSize.X;vpY=cam.ViewportSize.Y end)
if type(vpX)~="number" then vpX=800 end;if type(vpY)~="number" then vpY=450 end
local W=math.floor(math.min(820,vpX*0.88));local H=math.floor(math.min(460,vpY*0.84))
local win=Instance.new("Frame");win.Size=UDim2.new(0,W,0,H);win.Position=UDim2.new(.5,-math.floor(W/2),.5,-math.floor(H/2))
win.BackgroundColor3=Color3.fromRGB(10,10,12);win.BorderSizePixel=0;win.Active=true;win.Parent=gui
Instance.new("UICorner",win).CornerRadius=UDim.new(0,18)
local stroke=Instance.new("UIStroke",win);stroke.Color=Color3.fromRGB(255,255,255);stroke.Thickness=1;stroke.Transparency=.7

local sideW=math.floor(W*.19)
local side=Instance.new("Frame");side.Size=UDim2.new(0,sideW,0,H);side.BackgroundColor3=Color3.fromRGB(10,10,12);side.BorderSizePixel=0;side.Parent=win
Instance.new("UICorner",side).CornerRadius=UDim.new(0,18)
local function mk(class,parent,props) local o=Instance.new(class);for k,v in pairs(props or {}) do o[k]=v end;o.Parent=parent;return o end
local function corner(o,r) Instance.new("UICorner",o).CornerRadius=UDim.new(0,r or 8) end
mk("ImageLabel",side,{Size=UDim2.new(0,28,0,28),Position=UDim2.new(0,10,0,10),BackgroundTransparency=1,Image="rbxassetid://133893797792932"})
mk("TextLabel",side,{Size=UDim2.new(1,-46,0,18),Position=UDim2.new(0,42,0,8),BackgroundTransparency=1,Text="STAR BABY",TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left})
mk("TextLabel",side,{Size=UDim2.new(1,-46,0,16),Position=UDim2.new(0,42,0,26),BackgroundTransparency=1,Text="x Scripts Hades",TextColor3=Color3.fromRGB(170,170,175),Font=Enum.Font.Gotham,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left})
mk("Frame",side,{Size=UDim2.new(1,-20,0,1),Position=UDim2.new(0,10,0,52),BackgroundColor3=Color3.fromRGB(50,50,55),BorderSizePixel=0})
mk("TextLabel",side,{Size=UDim2.new(1,-20,0,16),Position=UDim2.new(0,10,0,H-34),BackgroundTransparency=1,Text=LP.DisplayName,TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBold,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
mk("TextLabel",side,{Size=UDim2.new(1,-20,0,14),Position=UDim2.new(0,10,0,H-18),BackgroundTransparency=1,Text="Free",TextColor3=Color3.fromRGB(150,150,155),Font=Enum.Font.Gotham,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left})

local content=mk("Frame",win,{Size=UDim2.new(0,W-sideW,0,H),Position=UDim2.new(0,sideW,0,0),BackgroundTransparency=1,ClipsDescendants=true})
local bg=mk("ImageLabel",content,{Size=UDim2.new(1,0,1,0),BackgroundColor3=Color3.fromRGB(18,18,20),BorderSizePixel=0,Image="rbxassetid://112005693878234",ScaleType=Enum.ScaleType.Crop})
corner(bg,18)
mk("Frame",content,{Size=UDim2.new(1,0,1,0),BackgroundColor3=Color3.fromRGB(0,0,0),BackgroundTransparency=.25,BorderSizePixel=0})
local title=mk("TextLabel",content,{Size=UDim2.new(1,-110,0,30),Position=UDim2.new(0,16,0,12),BackgroundTransparency=1,Text="Configuraciones",TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBold,TextSize=20,TextXAlignment=Enum.TextXAlignment.Left})
local status=mk("TextLabel",content,{Size=UDim2.new(1,-110,0,18),Position=UDim2.new(0,16,0,42),BackgroundTransparency=1,Text="STAR BABY x Scripts Hades",TextColor3=Color3.fromRGB(190,190,195),Font=Enum.Font.Gotham,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left})
mk("Frame",content,{Size=UDim2.new(1,-32,0,1),Position=UDim2.new(0,16,0,64),BackgroundColor3=Color3.fromRGB(255,255,255),BackgroundTransparency=.75,BorderSizePixel=0})

local page=mk("ScrollingFrame",content,{Size=UDim2.new(1,-32,1,-84),Position=UDim2.new(0,16,0,74),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y})
mk("UIListLayout",page,{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder})

-- FONDOS DEL JUEGO: cambian cielo/Lighting/ambiente, NO la plantilla.
local orig={ClockTime=Lighting.ClockTime,Brightness=Lighting.Brightness,Ambient=Lighting.Ambient,OutdoorAmbient=Lighting.OutdoorAmbient,FogColor=Lighting.FogColor,FogStart=Lighting.FogStart,FogEnd=Lighting.FogEnd,ExposureCompensation=Lighting.ExposureCompensation,ColorShift_Top=Lighting.ColorShift_Top,ColorShift_Bottom=Lighting.ColorShift_Bottom,GlobalShadows=Lighting.GlobalShadows}
local origSky,origAtm
pcall(function() local s=Lighting:FindFirstChildOfClass("Sky"); if s then origSky=s:Clone() end end)
pcall(function() local a=Lighting:FindFirstChildOfClass("Atmosphere"); if a then origAtm=a:Clone() end end)
local function clearFondo()
 for _,c in ipairs(Lighting:GetChildren()) do
  if c.Name=="StarBabyXHadesSky" or c.Name=="StarBabyXHadesAtm" then c:Destroy() end
 end
 for k,v in pairs(orig) do pcall(function() Lighting[k]=v end) end
 -- quitar cielo/atmosfera actual y restaurar los originales del juego
 local s=Lighting:FindFirstChildOfClass("Sky"); if s then s:Destroy() end
 local a=Lighting:FindFirstChildOfClass("Atmosphere"); if a then a:Destroy() end
 if origSky then local c=origSky:Clone();c.Parent=Lighting end
 if origAtm then local c=origAtm:Clone();c.Parent=Lighting end
end
local function setSky(stars,moon,sun)
 local s=Lighting:FindFirstChildOfClass("Sky"); if s then s:Destroy() end
 local sky=Instance.new("Sky");sky.Name="StarBabyXHadesSky"
 sky.StarCount=stars or 3000;sky.CelestialBodiesShown=true
 sky.MoonAngularSize=moon or 11;sky.SunAngularSize=sun or 21
 sky.Parent=Lighting
end
local function setAtm(density,color,decay,glare,haze)
 local a=Lighting:FindFirstChildOfClass("Atmosphere"); if a then a:Destroy() end
 local atm=Instance.new("Atmosphere");atm.Name="StarBabyXHadesAtm"
 atm.Density=density;atm.Color=color;atm.Decay=decay;atm.Glare=glare or 0;atm.Haze=haze or 0
 atm.Parent=Lighting
end
local fondos={
 {name="Original del juego",fn=function() end},
 {name="Cielo estrellado",fn=function()
   Lighting.ClockTime=0;Lighting.Brightness=1;Lighting.Ambient=Color3.fromRGB(25,25,45);Lighting.OutdoorAmbient=Color3.fromRGB(35,35,60)
   Lighting.FogColor=Color3.fromRGB(10,10,25);Lighting.FogStart=200;Lighting.FogEnd=2000;setSky(6000,18,11)
   setAtm(.25,Color3.fromRGB(40,45,90),Color3.fromRGB(20,20,50),0,1) end},
 {name="Atardecer",fn=function()
   Lighting.ClockTime=18.1;Lighting.Brightness=2;Lighting.Ambient=Color3.fromRGB(120,70,50);Lighting.OutdoorAmbient=Color3.fromRGB(160,95,60)
   Lighting.FogColor=Color3.fromRGB(255,150,90);Lighting.FogStart=300;Lighting.FogEnd=2500;Lighting.ColorShift_Top=Color3.fromRGB(255,140,70)
   setSky(800,11,30);setAtm(.35,Color3.fromRGB(255,170,110),Color3.fromRGB(180,90,60),.6,2) end},
 {name="Noche",fn=function()
   Lighting.ClockTime=0;Lighting.Brightness=.6;Lighting.Ambient=Color3.fromRGB(15,15,25);Lighting.OutdoorAmbient=Color3.fromRGB(20,20,35)
   Lighting.FogColor=Color3.fromRGB(5,5,12);Lighting.FogStart=100;Lighting.FogEnd=1200;setSky(2500,14,11)
   setAtm(.4,Color3.fromRGB(25,28,55),Color3.fromRGB(10,10,25),0,1) end},
 {name="Dia soleado",fn=function()
   Lighting.ClockTime=12.5;Lighting.Brightness=3;Lighting.Ambient=Color3.fromRGB(140,140,140);Lighting.OutdoorAmbient=Color3.fromRGB(170,170,170)
   Lighting.FogColor=Color3.fromRGB(190,220,255);Lighting.FogStart=500;Lighting.FogEnd=4000;Lighting.GlobalShadows=true
   setSky(0,11,21);setAtm(.2,Color3.fromRGB(200,225,255),Color3.fromRGB(140,180,230),.3,1) end},
 {name="Niebla",fn=function()
   Lighting.ClockTime=8;Lighting.Brightness=1.2;Lighting.Ambient=Color3.fromRGB(110,115,120);Lighting.OutdoorAmbient=Color3.fromRGB(130,135,140)
   Lighting.FogColor=Color3.fromRGB(180,185,190);Lighting.FogStart=0;Lighting.FogEnd=180
   setSky(0,11,21);setAtm(.65,Color3.fromRGB(190,195,200),Color3.fromRGB(150,155,160),0,6) end},
}
local function applyFondo()
 cfg.fondo=math.max(1,math.min(#fondos,cfg.fondo))
 local f=fondos[cfg.fondo];clearFondo();pcall(f.fn)
 status.Text="Fondo del juego: "..f.name;save()
end

local order=0
local function card(h) order=order+1;local c=mk("Frame",page,{Size=UDim2.new(1,-6,0,h),BackgroundColor3=Color3.fromRGB(20,20,24),BackgroundTransparency=.15,BorderSizePixel=0,LayoutOrder=order});corner(c,12);return c end
local function label(parent,text,y,size,bold) return mk("TextLabel",parent,{Size=UDim2.new(1,-24,0,24),Position=UDim2.new(0,12,0,y),BackgroundTransparency=1,Text=text,TextColor3=Color3.fromRGB(255,255,255),Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,TextSize=size or 14,TextXAlignment=Enum.TextXAlignment.Left}) end
local function btn(parent,text,x,y,w,fn) local b=mk("TextButton",parent,{Size=UDim2.new(0,w,0,34),Position=UDim2.new(0,x,0,y),BackgroundColor3=Color3.fromRGB(255,255,255),Text=text,TextColor3=Color3.fromRGB(0,0,0),Font=Enum.Font.GothamBold,TextSize=13,AutoButtonColor=true});corner(b,8);b.Activated:Connect(fn);return b end

local pages={}
local function control(parent,name,key,min,max,step,y,apply)
 local l=label(parent,name..": "..cfg[key],y,14,true)
 btn(parent,"-",12,y+28,54,function() cfg[key]=math.max(min,cfg[key]-step);l.Text=name..": "..cfg[key];apply();save() end)
 btn(parent,"+",74,y+28,54,function() cfg[key]=math.min(max,cfg[key]+step);l.Text=name..": "..cfg[key];apply();save() end)
 btn(parent,"Reset",136,y+28,74,function() cfg[key]=key=="sat" and 100 or key=="fov" and 70 or 0;l.Text=name..": "..cfg[key];apply();save() end)
end

pages.Color=function()
 local c=card(250);label(c,"COLOR",8,16,true)
 control(c,"Saturacion","sat",0,200,10,42,applyColor)
 control(c,"Brillo","bri",-100,100,5,112,applyColor)
 control(c,"Contraste","con",-100,100,5,182,applyColor)
end
pages.Pantalla=function()
 local c=card(210);label(c,"PANTALLA",8,16,true)
 control(c,"Camara FOV","fov",50,120,5,42,applyFov)
 label(c,"Resolucion: Roblox no permite cambiar la resolucion real con un script.",122,12)
 local w=mk("TextBox",c,{Size=UDim2.new(0,110,0,36),Position=UDim2.new(0,12,0,152),BackgroundColor3=Color3.fromRGB(38,38,42),Text="1080",PlaceholderText="Ancho",TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBold,TextSize=14,ClearTextOnFocus=false,KeyboardType=Enum.KeyboardType.NumberPad});corner(w,8)
 local h=mk("TextBox",c,{Size=UDim2.new(0,110,0,36),Position=UDim2.new(0,132,0,152),BackgroundColor3=Color3.fromRGB(38,38,42),Text="1080",PlaceholderText="Alto",TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBold,TextSize=14,ClearTextOnFocus=false,KeyboardType=Enum.KeyboardType.NumberPad});corner(h,8)
 btn(c,"Ver",252,153,64,function() status.Text="Objetivo: "..w.Text.." x "..h.Text.." (solo referencia)" end)
end
pages.Fondos=function()
 local c=card(330);label(c,"FONDOS DEL JUEGO",8,16,true)
 label(c,"Cambian el cielo y el ambiente del juego.",30,12)
 for i,f in ipairs(fondos) do
  btn(c,f.name,12,58+(i-1)*44,240,function() cfg.fondo=i;applyFondo() end)
 end
end
pages.Info=function()
 local c=card(150);label(c,"STAR BABY x Scripts Hades",8,16,true)
 label(c,"Colaboracion de configuraciones.",42,13)
 label(c,"Minimiza con — y toca 3 veces una esquina para mostrar/ocultar.",70,13)
 btn(c,"Reset todo",12,104,130,function() cfg={sat=100,bri=0,con=0,fov=70,fondo=1};applyColor();applyFov();applyFondo();status.Text="Todo reiniciado" end)
end

local navBtns={}
local function show(name)
 for _,ch in ipairs(page:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
 order=0;title.Text=name;pages[name]()
 for n,b in pairs(navBtns) do b.BackgroundColor3=n==name and Color3.fromRGB(38,38,42) or Color3.fromRGB(10,10,12) end
end
local navY=68
for _,name in ipairs({"Color","Pantalla","Fondos","Info"}) do
 local b=mk("TextButton",side,{Size=UDim2.new(1,-16,0,36),Position=UDim2.new(0,8,0,navY),BackgroundColor3=Color3.fromRGB(10,10,12),Text=name,TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left});corner(b,8)
 navBtns[name]=b;b.Activated:Connect(function() show(name) end);navY=navY+42
end

local float=mk("ImageButton",gui,{Size=UDim2.new(0,56,0,56),Position=UDim2.new(1,-68,.5,-28),BackgroundColor3=Color3.fromRGB(10,10,12),Image="rbxassetid://133893797792932",Visible=false});corner(float,28)
local minB=btn(content,"—",W-sideW-96,12,38,function() win.Visible=false;float.Visible=true end)
local closeB=btn(content,"X",W-sideW-50,12,38,function() gui:Destroy() end)
float.Activated:Connect(function() win.Visible=true;float.Visible=false end)

-- Arrastrar desde el titulo
local drag=false;local ds;local sp
title.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true;ds=i.Position;sp=win.Position end end)
UIS.InputChanged:Connect(function(i) if drag and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then local d=i.Position-ds;win.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y) end end)
UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end)

-- 3 toques en esquinas
local taps=0;local last=0
UIS.InputBegan:Connect(function(i)
 if i.UserInputType~=Enum.UserInputType.Touch then return end
 local c2=Workspace.CurrentCamera;if not c2 then return end
 local s=c2.ViewportSize;local p=i.Position;local m=65
 if not ((p.X<m and p.Y<m) or (p.X>s.X-m and p.Y<m) or (p.X<m and p.Y>s.Y-m) or (p.X>s.X-m and p.Y>s.Y-m)) then return end
 local now=os.clock();if now-last>2 then taps=0 end;last=now;taps=taps+1
 if taps>=3 then win.Visible=not win.Visible;float.Visible=false;taps=0 end
end)

applyColor();applyFov();applyFondo();show("Color")
print("STAR BABY x Scripts Hades listo")
