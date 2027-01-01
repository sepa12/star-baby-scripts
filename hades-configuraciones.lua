-- HADES CONFIGURACIONES V3 (compacto)
local P,U,L=game:GetService"Players",game:GetService"UserInputService",game:GetService"Lighting"
local pl,cam=P.LocalPlayer,workspace.CurrentCamera
local pur=Color3.fromRGB(155,85,230)
local old=pl.PlayerGui:FindFirstChild"HadesConfiguraciones" if old then old:Destroy() end
local function N(c,p,t)local o=Instance.new(c)for k,v in pairs(t or{})do o[k]=v end o.Parent=p return o end
local gui=N("ScreenGui",pl:WaitForChild"PlayerGui",{Name="HadesConfiguraciones",ResetOnSpawn=false,DisplayOrder=999})
local fx=L:FindFirstChild"HadesCorrection" or N("ColorCorrectionEffect",L,{Name="HadesCorrection"})
local fr=N("Frame",gui,{Size=UDim2.fromOffset(300,350),Position=UDim2.new(.5,-150,.3,0),BackgroundColor3=Color3.fromRGB(15,13,20),BorderSizePixel=0,Active=true})
N("UICorner",fr).CornerRadius=UDim.new(0,13) N("UIStroke",fr,{Color=pur,Thickness=2})
local ti=N("TextLabel",fr,{Size=UDim2.new(1,-90,0,42),Position=UDim2.fromOffset(10,0),BackgroundTransparency=1,Text="HADES CONFIGURACIONES",TextColor3=Color3.fromRGB(205,160,255),Font=Enum.Font.GothamBold,TextSize=15})
local function B(p,txt,pos,size)local b=N("TextButton",p,{Text=txt,Position=pos,Size=size,BackgroundColor3=Color3.fromRGB(42,29,55),TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=12})N("UICorner",b).CornerRadius=UDim.new(0,7)return b end
local min=B(fr,"—",UDim2.new(1,-75,0,7),UDim2.fromOffset(30,28))
local cls=B(fr,"X",UDim2.new(1,-38,0,7),UDim2.fromOffset(30,28))
local tabs=N("Frame",fr,{Position=UDim2.fromOffset(8,48),Size=UDim2.new(1,-16,0,36),BackgroundTransparency=1})
local ct=N("Frame",fr,{Position=UDim2.fromOffset(10,94),Size=UDim2.new(1,-20,1,-104),BackgroundTransparency=1})
local tC=B(tabs,"COLOR",UDim2.new(0,0,0,0),UDim2.new(.32,0,1,0))
local tS=B(tabs,"PANTALLA",UDim2.new(.34,0,0,0),UDim2.new(.32,0,1,0))
local tF=B(tabs,"FONDOS",UDim2.new(.68,0,0,0),UDim2.new(.32,0,1,0))
local function clear()for _,v in ipairs(ct:GetChildren())do v:Destroy()end end
local function lab(txt,y,size)return N("TextLabel",ct,{Size=size or UDim2.new(1,0,0,30),Position=UDim2.fromOffset(0,y),BackgroundTransparency=1,Text=txt,TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left})end
local function ctl(name,y,mn,mx,val,step,cb)
 local l=lab("",y) local function up()l.Text=name.." : "..val cb(val)end
 B(ct,"-",UDim2.new(1,-75,0,y),UDim2.fromOffset(30,28)).Activated:Connect(function()val=math.max(mn,val-step)up()end)
 B(ct,"+",UDim2.new(1,-38,0,y),UDim2.fromOffset(30,28)).Activated:Connect(function()val=math.min(mx,val+step)up()end) up()
end
local function colorPage()clear()
 ctl("SATURACION",5,0,200,100,10,function(v)fx.Saturation=(v-100)/100 end)
 ctl("BRILLO",50,-100,100,0,5,function(v)fx.Brightness=v/100 end)
 ctl("CONTRASTE",95,-100,100,0,5,function(v)fx.Contrast=v/100 end)
end
local function screenPage()clear() lab("RESOLUCION PERSONALIZADA",0)
 local function box(ph,x)local b=N("TextBox",ct,{Size=UDim2.fromOffset(125,38),Position=UDim2.fromOffset(x,40),BackgroundColor3=Color3.fromRGB(40,30,50),TextColor3=Color3.new(1,1,1),PlaceholderText=ph,PlaceholderColor3=Color3.fromRGB(180,160,190),Text="1080",Font=Enum.Font.GothamBold,TextSize=16,ClearTextOnFocus=false,KeyboardType=Enum.KeyboardType.NumberPad})N("UICorner",b).CornerRadius=UDim.new(0,7)return b end
 local w,h=box("ANCHO",0),box("ALTO",140)
 local res=lab("RESOLUCION: 1080 x 1080",90) res.TextColor3=Color3.fromRGB(195,145,255)
 B(ct,"APLICAR",UDim2.fromOffset(0,130),UDim2.new(1,0,0,38)).Activated:Connect(function()
  local a,b=tonumber(w.Text),tonumber(h.Text)
  res.Text=(a and b and a==math.floor(a) and b==math.floor(b) and a>=100 and b>=100 and a<=7680 and b<=7680)and("OBJETIVO: "..a.." x "..b)or"VALORES NO VALIDOS"
 end)
 lab("Nota: Roblox no permite cambiar la resolucion real mediante este menu.",180,UDim2.new(1,0,0,55))
 ctl("CAMARA FOV",240,50,120,70,5,function(v)if cam then cam.FieldOfView=v end end)
end
local bgs={"","",""} -- IDs: Biblia, Anime, Ultima cena
local function bgPage()clear() lab("SELECCIONAR FONDO",0)
 for i=1,3 do B(ct,"FONDO "..i,UDim2.fromOffset(0,40+(i-1)*45),UDim2.new(1,0,0,36)).Activated:Connect(function()
  if bgs[i]~=""then fr.BackgroundColor3=Color3.fromRGB(15,13,20)warn("Fondo seleccionado: "..i)else warn("Falta configurar el ID de la imagen "..i)end
 end)end
 lab("Añade los IDs de tus imagenes para activarlas.",190)
end
tC.Activated:Connect(colorPage) tS.Activated:Connect(screenPage) tF.Activated:Connect(bgPage)
local res=B(gui,"H",UDim2.new(1,-60,.5,0),UDim2.fromOffset(45,45)) res.BackgroundColor3=pur res.TextSize=20 res.Visible=false
min.Activated:Connect(function()fr.Visible=false res.Visible=true end)
res.Activated:Connect(function()fr.Visible=true res.Visible=false end)
cls.Activated:Connect(function()fr.Visible=false res.Visible=false end)
local taps,last={},0
U.InputBegan:Connect(function(i)if i.UserInputType~=Enum.UserInputType.Touch then return end
 local s,p,m=cam.ViewportSize,i.Position,65
 if not((p.X<m and p.Y<m)or(p.X>s.X-m and p.Y<m)or(p.X<m and p.Y>s.Y-m)or(p.X>s.X-m and p.Y>s.Y-m))then return end
 local now=os.clock() if now-last>2 then taps={}end last=now table.insert(taps,now)
 if #taps>=3 then fr.Visible=not fr.Visible res.Visible=false taps={}end
end)
local drag,ds,sp=false
ti.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag,ds,sp=true,i.Position,fr.Position end end)
U.InputChanged:Connect(function(i)if drag and(i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement)then local d=i.Position-ds fr.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y)end end)
U.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end)
colorPage() print"HADES CONFIGURACIONES V3 iniciado"
