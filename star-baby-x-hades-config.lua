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

local cfg={sat=100,bri=0,con=0,fov=70,fondo=1,piso=1}
pcall(function()
 if readfile and isfile and isfile("StarBabyXHades/config.txt") then
  local s=readfile("StarBabyXHades/config.txt")
  for k in pairs(cfg) do local v=tonumber(string.match(s,k.."=([%-]?%d+)")); if v then cfg[k]=v end end
 end
end)
local function save() pcall(function()
 if makefolder and isfolder and not isfolder("StarBabyXHades") then makefolder("StarBabyXHades") end
 if writefile then writefile("StarBabyXHades/config.txt",string.format("sat=%d\nbri=%d\ncon=%d\nfov=%d\nfondo=%d\npiso=%d",cfg.sat,cfg.bri,cfg.con,cfg.fov,cfg.fondo,cfg.piso)) end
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

-- FONDOS CHIDOS: presets de color del juego para clips (como la foto: cielo cyan, naranja/rojo saturado).
local orig={ClockTime=Lighting.ClockTime,Brightness=Lighting.Brightness,Ambient=Lighting.Ambient,OutdoorAmbient=Lighting.OutdoorAmbient,FogColor=Lighting.FogColor,FogStart=Lighting.FogStart,FogEnd=Lighting.FogEnd,ExposureCompensation=Lighting.ExposureCompensation,ColorShift_Top=Lighting.ColorShift_Top,ColorShift_Bottom=Lighting.ColorShift_Bottom,GlobalShadows=Lighting.GlobalShadows}
local origSky,origAtm,origBloom
pcall(function() local x=Lighting:FindFirstChildOfClass("Sky"); if x then origSky=x:Clone() end end)
pcall(function() local x=Lighting:FindFirstChildOfClass("Atmosphere"); if x then origAtm=x:Clone() end end)
pcall(function() local x=Lighting:FindFirstChildOfClass("BloomEffect"); if x then origBloom=x:Clone() end end)
local function clearFondo()
 for _,c in ipairs(Lighting:GetChildren()) do if c.Name:sub(1,14)=="StarBabyXHades" and c~=effect then c:Destroy() end end
 for k,v in pairs(orig) do pcall(function() Lighting[k]=v end) end
 local sk=Lighting:FindFirstChildOfClass("Sky"); if sk then sk:Destroy() end
 local at=Lighting:FindFirstChildOfClass("Atmosphere"); if at then at:Destroy() end
 local bl=Lighting:FindFirstChildOfClass("BloomEffect"); if bl then bl:Destroy() end
 if origSky then origSky:Clone().Parent=Lighting end
 if origAtm then origAtm:Clone().Parent=Lighting end
 if origBloom then origBloom:Clone().Parent=Lighting end
 effect.TintColor=Color3.fromRGB(255,255,255)
end
local function preset(o) return function()
 Lighting.ClockTime=o.time;Lighting.Brightness=o.bright;Lighting.GlobalShadows=true;Lighting.ExposureCompensation=o.exp or 0
 Lighting.Ambient=o.amb;Lighting.OutdoorAmbient=o.out;Lighting.ColorShift_Top=o.top;Lighting.ColorShift_Bottom=o.bot
 Lighting.FogColor=o.fog;Lighting.FogStart=o.fogS or 200;Lighting.FogEnd=o.fogE or 1000
 local sk=Lighting:FindFirstChildOfClass("Sky"); if sk then sk:Destroy() end
 local sky=Instance.new("Sky");sky.Name="StarBabyXHadesSky";sky.StarCount=o.stars or 0;sky.CelestialBodiesShown=true;sky.SunAngularSize=o.sun or 21;sky.MoonAngularSize=o.moon or 11;if o.sky then for k,v in pairs(o.sky) do sky["Skybox"..k]="rbxassetid://"..v end end;sky.Parent=Lighting
 local at=Lighting:FindFirstChildOfClass("Atmosphere"); if at then at:Destroy() end
 local atm=Instance.new("Atmosphere");atm.Name="StarBabyXHadesAtm";atm.Density=o.dens;atm.Offset=o.off or 0;atm.Color=o.atm;atm.Decay=o.decay;atm.Glare=o.glare or 0;atm.Haze=o.haze or 0;atm.Parent=Lighting
 local bl=Lighting:FindFirstChildOfClass("BloomEffect"); if bl then bl:Destroy() end
 local bloom=Instance.new("BloomEffect");bloom.Name="StarBabyXHadesBloom";bloom.Intensity=o.bloom;bloom.Size=o.bsize or 24;bloom.Threshold=o.bth or .8;bloom.Parent=Lighting
 effect.Saturation=o.sat;effect.Brightness=o.bri;effect.Contrast=o.con;effect.TintColor=o.tint or Color3.fromRGB(255,255,255)
end end
local C=Color3.fromRGB
local fondos={
 {name="Original del juego",fn=function() applyColor() end},
 {name="Golden Sunset (montana)",fn=preset{sky={Bk="16685459222",Dn="83054551696327",Ft="84557206305419",Lf="79036730424639",Rt="104477905366097",Up="114430954482775"},time=17.8,bright=2.6,exp=.1,amb=C(120,90,70),out=C(200,140,90),top=C(255,170,80),bot=C(120,60,40),fog=C(255,180,110),fogS=300,fogE=2000,stars=0,sun=25,dens=.3,off=.1,atm=C(255,200,150),decay=C(255,130,70),glare=.4,haze=1,bloom=.5,bsize=32,bth=.7,sat=.7,bri=.04,con=.3}},
 {name="Deep Nebula (espacio)",fn=preset{sky={Bk="96829848262566",Dn="14228720077",Ft="107230418810245",Lf="117115977909937",Rt="86165871352102",Up="6968437837"},time=0,bright=1.8,exp=.05,amb=C(50,40,90),out=C(70,60,130),top=C(120,80,255),bot=C(20,10,50),fog=C(30,20,70),fogS=200,fogE=1500,stars=5000,sun=0,moon=15,dens=.35,off=0,atm=C(140,110,255),decay=C(40,30,90),glare=.3,haze=2,bloom=.8,bsize=44,bth=.6,sat=.65,bri=.02,con=.35}},
 {name="Starry Night (estrellas)",fn=preset{sky={Bk="7139990253",Dn="12924907522",Ft="117087153665712",Lf="7140064653",Rt="12549360484",Up="14768377394"},time=0,bright=1.5,exp=0,amb=C(40,50,90),out=C(60,80,140),top=C(80,140,255),bot=C(15,20,50),fog=C(25,35,80),fogS=200,fogE=1500,stars=8000,sun=0,moon=20,dens=.3,off=0,atm=C(110,150,255),decay=C(30,40,90),glare=.2,haze=1.5,bloom=.6,bsize=36,bth=.65,sat=.55,bri=.02,con=.3}},
 {name="Vibrante (como la foto)",fn=preset{time=13,bright=3,exp=.15,amb=C(90,140,160),out=C(120,200,230),top=C(0,200,255),bot=C(255,90,40),fog=C(0,220,255),fogS=300,fogE=2000,stars=0,sun=25,dens=.25,off=.1,atm=C(120,230,255),decay=C(255,120,60),glare=.3,haze=1,bloom=.45,bsize=32,bth=.7,sat=.85,bri=.05,con=.35}},
 {name="Anime",fn=preset{time=14,bright=2.6,exp=.1,amb=C(150,180,220),out=C(190,220,255),top=C(80,180,255),bot=C(255,180,220),fog=C(170,225,255),fogS=250,fogE=1500,dens=.3,off=.15,atm=C(190,230,255),decay=C(255,190,220),glare=.2,haze=1.5,bloom=.6,bsize=40,bth=.75,sat=.55,bri=.08,con=.15,tint=C(255,245,255)}},
 {name="Neon",fn=preset{time=0,bright=1.6,exp=0,amb=C(40,0,80),out=C(60,0,120),top=C(0,255,255),bot=C(255,0,200),fog=C(20,0,60),fogS=80,fogE=700,stars=3000,sun=0,moon=20,dens=.4,off=0,atm=C(120,0,255),decay=C(0,255,255),glare=.6,haze=3,bloom=1.2,bsize=56,bth=.5,sat=.9,bri=0,con=.5}},
}
local function applyFondo()
 cfg.fondo=math.max(1,math.min(#fondos,cfg.fondo))
 local f=fondos[cfg.fondo];clearFondo();pcall(f.fn)
 status.Text="Fondo: "..f.name;save()
end


-- PISO / PLATAFORMA para clips: sigue al jugador bajo sus pies.
local RunService=game:GetService("RunService")
local pisos={
 {name="Quitar piso"},
 {name="Negro mate",color=C(15,15,18),mat=Enum.Material.SmoothPlastic},
 {name="Blanco",color=C(245,245,245),mat=Enum.Material.SmoothPlastic},
 {name="Neon morado",color=C(160,60,255),mat=Enum.Material.Neon},
 {name="Neon cyan",color=C(0,230,255),mat=Enum.Material.Neon},
 {name="Dorado metal",color=C(255,190,40),mat=Enum.Material.Metal},
 {name="Cristal",color=C(180,230,255),mat=Enum.Material.Glass,trans=.45},
 {name="Rojo neon",color=C(255,40,60),mat=Enum.Material.Neon},
}
local pisoPart
local function applyPiso()
 cfg.piso=math.max(1,math.min(#pisos,cfg.piso))
 if pisoPart then pisoPart:Destroy();pisoPart=nil end
 local o=pisos[cfg.piso]
 if o.color then
  pisoPart=Instance.new("Part");pisoPart.Name="StarBabyXHadesPiso";pisoPart.Size=Vector3.new(14,.5,14)
  pisoPart.Anchored=true;pisoPart.CanCollide=false;pisoPart.CanQuery=false;pisoPart.CanTouch=false
  pisoPart.Color=o.color;pisoPart.Material=o.mat;pisoPart.Transparency=o.trans or 0;pisoPart.TopSurface=Enum.SurfaceType.Smooth;pisoPart.BottomSurface=Enum.SurfaceType.Smooth
  pisoPart.Parent=Workspace
 end
 status.Text="Piso: "..o.name;save()
end
RunService.Heartbeat:Connect(function()
 if not pisoPart then return end
 local ch=LP.Character;local hrp=ch and ch:FindFirstChild("HumanoidRootPart");if not hrp then return end
 pisoPart.CFrame=CFrame.new(hrp.Position.X,hrp.Position.Y-3.4,hrp.Position.Z)
end)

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
 local c=card(380);label(c,"FONDOS CHIDOS",8,16,true)
 label(c,"Skybox con paisaje y presets para tus clips.",30,12)
 for i,f in ipairs(fondos) do
  btn(c,f.name,12,58+(i-1)*44,260,function() cfg.fondo=i;applyFondo() end)
 end
 local c2=card(420);label(c2,"PISO PARA CLIPS",8,16,true)
 label(c2,"Plataforma bajo tu personaje, te sigue.",30,12)
 for i,o in ipairs(pisos) do
  btn(c2,o.name,12,58+(i-1)*44,220,function() cfg.piso=i;applyPiso() end)
 end
end
pages.Info=function()
 local c=card(150);label(c,"STAR BABY x Scripts Hades",8,16,true)
 label(c,"Colaboracion de configuraciones.",42,13)
 label(c,"Minimiza con — y toca 3 veces una esquina para mostrar/ocultar.",70,13)
 btn(c,"Reset todo",12,104,130,function() cfg={sat=100,bri=0,con=0,fov=70,fondo=1,piso=1};applyColor();applyFov();applyFondo();applyPiso();status.Text="Todo reiniciado" end)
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

applyColor();applyFov();applyFondo();applyPiso();show("Color")
print("STAR BABY x Scripts Hades listo")
