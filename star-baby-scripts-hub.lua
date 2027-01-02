-- STAR BABY SCRIPTS | Hub v90 (con KEY del hub)
-- Para Delta Executor en iPhone.
-- La key se consigue en Discord escribiendo key en #consigue-tu-key.
-- Las keys se validan en el servidor, no estan en este archivo.
-- REGLA: la version solo sube cuando cambia un SCRIPT (se agrega/quita/cambia).
-- PROHIBIDO PARA SIEMPRE (Brandon los probo y no los quiere): Axur Hub, Goha Hub, ZWARE.
-- NUNCA volver a ponerlos.
-- ADVERTENCIA: usar scripts te puede banear la cuenta. Usalo bajo tu propio riesgo.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer

-- UI parent: gethui / CoreGui (PlayerGui no mostro la UI en Delta)
local parent
pcall(function() parent = gethui() end)
if not parent then
    pcall(function() parent = game:GetService("CoreGui") end)
end
if not parent then
    parent = player:WaitForChild("PlayerGui")
end

-- Link de la pagina del hub (se muestra en la vista Info)
local PAGE_URL = "https://sepa12.github.io/star-baby-scripts/"

-- ============ VERSION DEL HUB (aviso de actualizacion, como Sena) ============
-- Cuando sale una version nueva, la version vieja YA NO SE ABRE: en su
-- lugar sale un aviso de que hay que actualizar (igual que hizo Sena
-- cuando quedo desactualizado). Asi nadie sigue usando un hub viejo.
-- Como funciona: el hub tiene su version (HUB_VERSION) y al arrancar
-- baja version.txt del repo, que siempre tiene la version mas nueva.
-- Si la del repo es mayor que la del hub, sale el aviso y el hub viejo
-- no se abre. Si la descarga falla o no hay version nueva, el hub corre
-- normal (nunca se bloquea por un error del chequeo).
-- OJO: cada vez que se sube una version nueva del hub, hay que subir
-- tambien version.txt con el numero nuevo, si no el aviso no sale.
local HUB_VERSION = 108
local VERSION_URL = "https://raw.githubusercontent.com/sepa12/star-baby-scripts/main/version.txt"

local function latestVersionFromWeb()
    local ok, latest = pcall(function()
        local text = game:HttpGet(VERSION_URL)
        return tonumber((text or ""):match("^%s*(%d+)%s*$"))
    end)
    if ok and latest and latest > HUB_VERSION then
        return latest
    end
    return nil
end

-- ============================================================
-- SCRIPTS (todos de Steal an Egg, todos SIN KEY)
-- Formato: {name = "Nombre", desc = "Descripcion corta.", icon = "★",
--           key = "SIN KEY" o "KEY", url = "https://..."}
--  * Si pones "url", el boton Ejecutar corre ese loadstring (abre el
--    hub externo). Si NO pones "url", pon su funcion en scriptFuncs
--    ["Nombre"] = function(on) ... end (on = true prende, on = false apaga)
--  * "key" es la etiqueta que se ve en la fila: "SIN KEY" (no pide key)
--    o "KEY" (si pide key). Si no la pones, no sale etiqueta.
--  * "isNew = true" marca el script mas nuevo: su fila muestra una
--    etiqueta "NUEVO". REGLA: solo UN script la lleva a la vez; cuando
--    se agregue un script nuevo, el isNew se mueve al nuevo y se quita
--    del anterior. Es cambio de diseno: NO sube la version.
-- ============================================================
local scriptsList = {
    {name = "Chilli Hub", desc = "Auto Steal, Instant Steal, ESP, Fly y mas.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/tienkhanh1/spicy/main/Chilli.lua"},
    {name = "Sena Hub", desc = "Auto Steal, Botting Mode, Rift, Auto Hatch y mas.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive"},
    {name = "Zeroin Hub", desc = "Auto Steal, Steal por valor, Auto Hatch y mas.", icon = "★", key = "SIN KEY", url = "https://zeroinhub.com/api/script"},
    {name = "Monarch Hub", desc = "Auto Steal Eggs, Auto Farm, Auto Place.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/nobuxy/monarch.win/refs/heads/main/Monarch.lua"},
    {name = "FoxName Hub", desc = "Auto Steal, God Mode, Auto Upgrade Base, Fuse.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/caomod2077/Script/refs/heads/main/Fn-stealanegg.lua"},
    {name = "BigFroot", desc = "Auto Steal Eggs, Auto Hatch, Anti-Ban.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/hanniii1/Loader/refs/heads/main/BFLoader.lua"},
    {name = "CloutHub", desc = "Egg Sniper, Auto Steal, God Mode, Auto Claim.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/ClouthubOnTop/Loader/main/main.lua"},
    {name = "Syntaxis", desc = "Auto Steal, Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/quantumdingle123/Syntaxis/main/BiteBySyntax"},
    {name = "Ajjans Hub", desc = "Auto Steal, Auto Hatch, Auto Fuse, ESP y mas.", icon = "★", key = "CON KEY", url = "https://api.luarmor.net/files/v4/loaders/359e97f8618e9008afe5f496184ebb7c.lua"}, -- Steal an Egg | Brandon lo pidio en Scripts 2026-12-11 (es de Steal an Egg, 9no script); listado SIN KEY en 4 sitios PERO Brandon confirmo con foto 2026-12-11 que SI pide key (Ajjan Hub Key System, premium); etiqueta corregida a CON KEY, sin subir version; loader Luarmor 1,293 B cifrado; host api.luarmor.net autorizado en v21
}

-- JUEGOS (otros juegos, no Steal an Egg): misma forma que scriptsList
-- (name, desc, icon, key, url). Vive como campo de scriptsList para no
-- gastar un local del chunk principal (limite 200 de Lua, el hub ya
-- esta al limite: este cambio suma 0 locales netos). El isNew la lleva
-- solo UN script a la vez y es el mas nuevo (ahora: Keyboard Wars). Cada
-- fila lleva EL NOMBRE DEL JUEGO (Brandon 2026-12-04: no un solo boton
-- generico que detecte el juego solo) y un script sin key verificado
-- en ScriptBlox para ese juego. Steal an Egg NO esta aqui: ya esta en
-- Scripts. El script de STAR BABY para Throw An Egg Into Space salio
-- de esta lista en v8 (Brandon lo pidio); sigue en el repo y en el
-- Universal loader.
scriptsList.games = {
    {name = "Super Power Training Simulator", desc = "#1 NUEVO | Moondiety | Auto Farm de stats, Auto Kill y mas", icon = "★", key = "SIN KEY", isNew = true, url = "https://moondiety.com/loader"}, -- PlaceId 2202352383, universe 767752328; Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos; listado ScriptBlox [KEYLESS] Moondiety Auto Farm/Auto Kill, loader oficial moondiety.com, sin probar en juego
    {name = "Throw a Seed", desc = "#2 NUEVO | Moondiety | script dedicado y mas", icon = "★", key = "SIN KEY", isNew = true, url = "https://moondiety.com/loader"}, -- PlaceId 129081220403721, universe 10775182046; Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos; juego visible en la vista previa oficial de moondiety.com (45+ juegos), loader oficial, sin probar en juego
    {name = "Ability Arena", desc = "#3 NUEVO | Moondiety | Auto Farm, Auto Punch y mas", icon = "★", key = "CON KEY", isNew = true, url = "https://moondiety.com/loader"}, -- PlaceId 110175021189594, universe 10230942274; Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos; tarjeta Rscripts de Moondiety marca Key aunque el titulo dice KEYLESS: etiquetado CON KEY por honestidad, loader oficial, sin probar en juego
    {name = "Build the Pyramid!", desc = "NUEVO | Moondiety | OP Auto Farm, Everything Auto y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- PlaceId 123720558354386, universe 10765012427; Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos; tarjeta Rscripts [KEYLESS] Moondiety OP Auto Farm/Everything Auto, loader oficial, sin probar en juego
    {name = "100 Miles Down the River", desc = "NUEVO | Moondiety | Auto Paddle, ESP y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- PlaceId 95105291546154, universe 10770526777; Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos; listado Moondiety Hub keyless Auto Paddle/ESP, loader oficial, sin probar en juego
    {name = "Feed A Mosquito", desc = "NUEVO | Moondiety | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- PlaceId 125310131519813; Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); funciones especificas de Moondiety verificadas en agregador, loader oficial, sin probar en juego
    {name = "Land or Die!", desc = "NUEVO | Moondiety | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- PlaceId 75547400568620, universe 9312646406; Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); ficha Land or Die Moondiety Hub probada nov 2026, loader oficial, sin probar en juego
    {name = "Drain the Lake", desc = "NUEVO | Moondiety | script dedicado y mas", icon = "★", key = "CON KEY", url = "https://moondiety.com/loader"}, -- PlaceId 138381251771774, universe 10267363348; Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); funciones especificas Moondiety; una fuente lo marca KEY SYSTEM: etiquetado CON KEY por honestidad, loader oficial, sin probar en juego
    {name = "Grow a Garden 2", desc = "NUEVO | Moondiety | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- PlaceId 97598239454123, universe 10200395747; Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); soporte Moondiety verificado en agregador, loader oficial, sin probar en juego
    {name = "Plants vs Brainrots", desc = "NUEVO | Moondiety | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- PlaceId 127742093697776, universe 8316902627; Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); soporte Moondiety verificado en agregador, loader oficial, sin probar en juego
    {name = "Find The Anomaly", desc = "NUEVO | Moondiety | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- PlaceId 104950695908342, universe 10774254581; Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); probable: ficha con pestanas Lobby/Anomaly/Code Rewards, loader oficial, sin probar en juego
    {name = "Destroy Planets for Powers!", desc = "NUEVO | Moondiety | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- PlaceId 77455314188256, universe 10778768941; Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); probable: ficha Auto Destroy/Auto Skill, loader oficial, sin probar en juego
    {name = "OpenCraft", desc = "NUEVO | Moondiety | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- PlaceId 114933900009778, universe 10779178117; Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); probable: ficha Mining/Fishing/Auto Sleep/Auto Torch, loader oficial, sin probar en juego
    {name = "Bee Swarm Simulator", desc = "NUEVO | Moondiety | Full AFK Farm, Combat, Quest y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda donde ya esta); reemplaza Kron Hub, listado ScriptBlox [KEYLESS] Moondiety, loader oficial, sin probar en juego
    {name = "Blade Ball", desc = "NUEVO | Moondiety | Auto Parry, Rage Parry, Triggerbot y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); reemplaza SP Hub, listado ScriptBlox [KEYLESS] Moondiety actualizado 2026-12-25, loader oficial, sin probar en juego
    {name = "Blox Fruits", desc = "NUEVO | Moondiety | Auto Farm y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); reemplaza Axonic, listado ScriptBlox [KEYLESS] Moondiety, loader oficial, sin probar en juego
    {name = "Dandy's World", desc = "NUEVO | Moondiety | Auto Farm, movimientos y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); reemplaza Axonic, listado ScriptBlox [KEYLESS] Moondiety, loader oficial, sin probar en juego
    {name = "Fisch", desc = "NUEVO | Moondiety | Auto Fish, Auto Farm, Totem y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); reemplaza VIXIE, listado ScriptBlox [KEYLESS] Moondiety, loader oficial, sin probar en juego
    {name = "Ink Game", desc = "NUEVO | Moondiety | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); reemplaza Horizon Hub CON KEY, soporte Moondiety indicado en fuentes de terceros, loader oficial, sin probar en juego
    {name = "Dead Rails", desc = "NUEVO | Moondiety | Auto Win y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); reemplaza Snowy Hub CON KEY, listado Moondiety Auto Win, loader oficial, sin probar en juego
    {name = "Grow a Garden", desc = "NUEVO | Moondiety | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); reemplaza ZapHub, soporte Moondiety indicado en fuentes de terceros, loader oficial, sin probar en juego
    {name = "99 Nights in the Forest", desc = "NUEVO | Moondiety | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); reemplaza VOIDWARE, soporte Moondiety indicado en lista anterior del hub, loader oficial, sin probar en juego
    {name = "Steal a Brainrot", desc = "NUEVO | Moondiety | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- Brandon 2027-01-02 ordeno poner todos los scripts de Moondiety sin repetidos (Sena se queda); reemplaza script anterior, soporte Moondiety indicado en fuentes de terceros, loader oficial, sin probar en juego
    {name = "Murder Mystery 2", desc = "Moondiety | Auto Farm, ESP de roles, Silent Aim y mas", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"}, -- PlaceId 142823291, universe 66654135; Brandon 2027-01-01 dijo X08 Hub v106 esta muy feo y pidio otro: Moondiety SIN KEY (listado ScriptBlox actualizado 2026-12-25, reportes de prueba 2026-12-21 en Delta Android sin key: Auto Farm monedas/Snow Tokens, ESP de roles, Silent Aim, Auto Shoot Murderer, recoger pistola; loader moondiety.com HTTP 200 -> flowauth, hosts ya autorizados; mismo loader ya usado en Evade/Adopt Me/TSB/Jujutsu), sin probar en juego por Brandon
    {name = "Knife Ability Test", desc = "King's Hub / Real King | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/zReal-King/Knife-Ability-Test/main/Gui"}, -- PlaceId 621129760, universe 254394801; Brandon 2027-01-01 ordeno poner scripts Real King sin repetir; duplicados omitidos Color Mix/Evade/Murder Mystery 2/Murderers VS Sheriffs; payload raw HTTP 200 sin signos de key system, sin probar en juego
    {name = "Zombie: HyperLoot", desc = "King's Hub / Real King | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/zReal-King/Zombie-HyperLoot/main/Main.lua"}, -- PlaceId 100822312246972, universe 8558608973; Brandon 2027-01-01 ordeno poner scripts Real King sin repetir; duplicados omitidos Color Mix/Evade/Murder Mystery 2/Murderers VS Sheriffs; payload raw HTTP 200 sin signos de key system, sin probar en juego
    {name = "SHARP: Murderers VS Sheriffs", desc = "King's Hub / Real King | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/zReal-King/SHARP/main/Main.lua"}, -- PlaceId 113506071094099, universe 7996365376; Brandon 2027-01-01 ordeno poner scripts Real King sin repetir; duplicados omitidos Color Mix/Evade/Murder Mystery 2/Murderers VS Sheriffs; payload raw HTTP 200 sin signos de key system, sin probar en juego
    {name = "Sell Lemons", desc = "King's Hub / Real King | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/zReal-King/Sell-Lemons/main/Main.lua"}, -- PlaceId 79268393072444, universe 7395930870; Brandon 2027-01-01 ordeno poner scripts Real King sin repetir; duplicados omitidos Color Mix/Evade/Murder Mystery 2/Murderers VS Sheriffs; payload raw HTTP 200 sin signos de key system, sin probar en juego
    {name = "Rainbow Friends", desc = "King's Hub / Real King | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/zReal-King/Rainbow-Friends/main/Main.lua"}, -- PlaceId 7991339063, universe 3085257211; Brandon 2027-01-01 ordeno poner scripts Real King sin repetir; duplicados omitidos Color Mix/Evade/Murder Mystery 2/Murderers VS Sheriffs; payload raw HTTP 200 sin signos de key system, sin probar en juego
    {name = "Piano Rhythm Tiles", desc = "Real King | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/zReal-King/miscellaneous/main/Piano-Rhythm-Tiles.lua"}, -- PlaceId 101999883467300, universe 10766845655; Brandon 2027-01-01 ordeno poner scripts Real King sin repetir; duplicados omitidos Color Mix/Evade/Murder Mystery 2/Murderers VS Sheriffs; payload raw HTTP 200 sin signos de key system, sin probar en juego
    {name = "50 Player Musical Chairs", desc = "Real King | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/zReal-King/miscellaneous/main/50-Player-Musical-Chairs.lua"}, -- PlaceId 127682143676579, universe 10774963532; Brandon 2027-01-01 ordeno poner scripts Real King sin repetir; duplicados omitidos Color Mix/Evade/Murder Mystery 2/Murderers VS Sheriffs; payload raw HTTP 200 sin signos de key system, sin probar en juego
    {name = "Click the Flag", desc = "Real King | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/zReal-King/miscellaneous/main/Click-the-Flag"}, -- PlaceId 3408507762, universe 1217298587; Brandon 2027-01-01 ordeno poner scripts Real King sin repetir; duplicados omitidos Color Mix/Evade/Murder Mystery 2/Murderers VS Sheriffs; payload raw HTTP 200 sin signos de key system, sin probar en juego
    {name = "Pillar Chase", desc = "Real King | Pillar Chase 2, script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/zReal-King/miscellaneous/main/Pillar-Chase-2"}, -- PlaceId 121255181515820, universe 9515324315; Brandon 2027-01-01 ordeno poner scripts Real King sin repetir; duplicados omitidos Color Mix/Evade/Murder Mystery 2/Murderers VS Sheriffs; payload raw HTTP 200 sin signos de key system, sin probar en juego
    {name = "SNIPER BHOP", desc = "Real King | script dedicado y mas", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/zReal-King/miscellaneous/main/Sniper-Bhop"}, -- PlaceId 132574656992851, universe 6828750170; Brandon 2027-01-01 ordeno poner scripts Real King sin repetir; duplicados omitidos Color Mix/Evade/Murder Mystery 2/Murderers VS Sheriffs; payload raw HTTP 200 sin signos de key system, sin probar en juego
    {name = "Cut To Fit", desc = "ScriptNow Hub | Auto Puzzle, Auto Place, Auto Cut y mas", icon = "★", key = "SIN KEY", url = "https://pastefy.app/cXyXS9Wj/raw"}, -- PlaceId 110419815124197, universe 10787551808, is that boin?; pedido id77 Tu_bot485 2027-01-01 ([24H] Corte para ajustar); ScriptNow Hub dedicado listado SIN KEY 2026-12-31 Auto Puzzle/Auto Place/Auto Cut/Auto Next Level, loader pastefy HTTP 200 17,825 B Lua legible, host pastefy.app autorizado en v104, sin probar en juego
    {name = "Color Mix", desc = "Real King | Perfect Match, Auto Color Mix, Auto Farm y mas", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/zReal-King/miscellaneous/refs/heads/main/Color-Mix"}, -- PlaceId 109198498098714, universe 10790264741, 1000 CCU!; pedido id76 Tu_bot485 2027-01-01 ([fiesta] Mezcla de colores); Real King dedicado listado SIN KEY 2026-12-31 Perfect Match/Auto Color Mix/Auto Farm, loader raw HTTP 200, host ya autorizado, sin probar en juego
    {name = "Pull an Animal", desc = "Ouroboros Hub | Auto farm y mas", icon = "★", key = "CON KEY", url = "https://flowauth.net/v1/ui/2e31bcde4daddac08f93224fc3e13f97.lua"}, -- PlaceId 74881901433804, universe 10774891466; pedido id75 Tu_bot485 2027-01-01 (Jalar un animal); Brandon ordeno borrar el propio STAR BABY v101 y dejar Ouroboros Hub CON KEY otra vez (v102); Ouroboros dedicado listado 2026-12-30, loader flowauth HTTP 200 con UA Roblox, host ya autorizado, sin probar en juego
    {name = "Eat Tiramisu!", desc = "STAR BABY | Auto ciclo comer/caminadora, Auto mejoras, Teleports y mas", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/sepa12/star-baby-scripts/main/eat-tiramisu-star-baby.lua"}, -- PlaceId 123977685808949, universe/GameId 10782331009, Second Spoon; pedido id73 Tu_bot485 2026-12-30 ([CAPITULO 5] Come tiramisu); sin script dedicado SIN/CON KEY verificado, Brandon ordeno crear uno propio con su plantilla y aprobo funciones; solo y equipos: al hacer equipo manda a otro servidor reserved/sub-lugar, deteccion por GameId + busqueda en vivo del tiramisu/caminadora mas cercanos, sin posiciones fijas ni remotes inventados (prompts/herramientas/botones GUI reales, stats -- si no se detectan); SIN KEY, sin probar en juego
    {name = "Knife For Animals", desc = "FW Script | Auto Throw, Auto Training, Auto Sell, Auto Upgrade y mas", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/BIANTCA/Script/refs/heads/main/FW%20Script/fwLoader.lua"}, -- PlaceId 103535523451445, universe 10781798986; pedido id72 TU_bot920 2026-12-30; Brandon pidio buscar SIN KEY: FW Script dedicado por GameId (archivo 10781798986.lua HTTP 200 51707 B, codigo legible Auto Throw/Training/Sell/Upgrade/Claims, sin key system en loader ni en el archivo del juego; loader HTTP 200 2074 B, host raw.githubusercontent ya autorizado), reemplaza Ouroboros CON KEY de v97, sin probar en juego
    {name = "Climb the Creepypasta Tower", desc = "STAR BABY | Auto subir, Anti-caida, ESP checkpoints y creepypastas", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/sepa12/star-baby-scripts/main/climb-creepypasta-tower-star-baby.lua"}, -- PlaceId 93587364463265, universe 10773611097; pedidos id65/id66 no192411 2026-12-28 (Escala la Torre de Creepypastas), sin script dedicado SIN/CON KEY, Brandon ordeno crear uno propio; torre obby por pisos, sin remotes inventados: checkpoints reales del mapa, anti-caida, ESP, fullbright; SIN KEY, sin probar en juego
    {name = "Shred A Billion", desc = "STAR BABY | Auto aspirar, Auto triturar, Auto mejorar, ESP dinero y llave", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/sepa12/star-baby-scripts/main/shred-a-billion-star-baby.lua"}, -- PlaceId 125332227026284, universe 10773168221, Blue Chip studios; pedido id67 Tu_bot485 2026-12-28 (Destruye un billon), sin script dedicado SIN/CON KEY, Brandon ordeno crear uno propio; aspirar billetes/triturar/mejorar, sin remotes inventados: herramienta, prompts y botones GUI reales; SIN KEY, sin probar en juego
    {name = "Rancheria, Nuevo Leon", desc = "COMBO_WICK | Silent Aim, Aimbot, Auto Shoot, Triggerbot y mas", icon = "★", key = "CON KEY", url = "https://raw.githubusercontent.com/checkurasshole/Script/main/IQ"}, -- PlaceId 17209126270, universe 5890877847, Rancheros Productions, unico lugar del universo (API oficial Roblox 2026-12-28); pedido id64 no192411 2026-12-28 (Rancheria, Nuevo Leon); COMBO_WICK dedicado CON KEY (key gratis 8h/premium, keys.combowick.com, actualizado 2026-12-06, pagina actualizada 2026-12-21: Silent Aim/Aimbot/Auto Shoot/Triggerbot/No Recoil/No Spread/Big Hitboxes/Auto Capture Zones y mas, movil+PC); SIN KEY Forever MX/SLX solo salen en wiki SEO sin listado directo verificable ni payload inspeccionable, no usados; loader raw GitHub ya permitido y ya usado en Charge/Real Plane, sin probar en juego por Brandon; buscar SIN KEY cuando Brandon pida revisar los CON KEY
    {name = "Feed Your Head", desc = "STAR BABY | Auto comida, Auto entrenar, Auto reclamar, ESP comida y Anti-AFK", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/sepa12/star-baby-scripts/main/feed-your-head-star-baby.lua"}, -- PlaceId 115613318691380, universe 10781810773, xFrozen Admins; pedido id63 Tu_bot485 2026-12-28 (Alimenta tu cabeza), sin script dedicado publico SIN/CON KEY, Brandon ordeno crear uno propio con su plantilla; mecanicas oficiales entrenar velocidad/atrapar comida/cabeza gana Cash offline, sin remotes inventados: auto comida y caminadora por objetos reales del mapa, auto reclamar prompts, mejoras por botones reales GUI; SIN KEY, sin probar en juego por Brandon
    {name = "Dragon Ball Rage", desc = "afyzone | Auto Farm de stats, Auto Zenkai Boost, Auto Transform, Anti-AFK y mas (sin menu, arranca solo)", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/afyzone/lua/refs/heads/main/Dragon%20Ball%20Rage/AutoFarm.lua"}, -- PlaceId 71315343, sub-lugares Yardrat 1357512648, Time Chamber 1362482151, Beerus Planet 3336119605, Gravity Chamber 3371469539, HFIL 15669378828, Admin Event 102432987635197/116421598222230, Plushenza 105326626626130, universe 98929893; pedido id61 no192411 2026-12-26 ([INVIERNO] Furia de las Esferas del Dragon); afyzone dedicado SIN KEY, codigo legible sin key system ni webhook, verificado en ScriptBlox (etocats, afyW), actualizado 2026-08-11, raw HTTP 200 12,302 B (host ya permitido); sin menu: arranca solo con Auto Farm/Auto Zenkai/Auto Transform/Anti-AFK, Dragon Ball Finder apagado por defecto; sin probar en juego por Brandon; 10x Hub SIN KEY descartado por viejo (2021)
    {name = "Charge Your Phone With Potatoes", desc = "COMBO_WICK | Auto Perfect Squeeze, Auto Sell Power, Auto Buy Upgrades y mas", icon = "★", key = "CON KEY", url = "https://raw.githubusercontent.com/checkurasshole/Script/main/IQ"}, -- PlaceId 106690540783420, sub-lugar Main Game 136049748095325, universe 10774737741; pedido id58 Tu_bot485 2026-12-25 ([Navidad] Carga tu telefono con patatas); COMBO_WICK dedicado CON KEY (key gratis 8h/premium, keys.combowick.com, actualizado 2026-11-20), sin SIN KEY dedicado verificado (solo universal Infinite Yield en guias, no usado); loader raw GitHub HTTP 200 25,906 B ofuscado multi-juego (host ya permitido), sin probar en juego por Brandon; buscar SIN KEY cuando Brandon pida revisar los CON KEY
    {name = "Real Plane Damage", desc = "COMBO_WICK | Instant Cash, No Crash, Auto Smash, Auto Buy Planes y mas", icon = "★", key = "CON KEY", url = "https://raw.githubusercontent.com/checkurasshole/Script/main/IQ"}, -- PlaceId 91523653293303, universe 10778312932; pedido id57 no192411 2026-12-25 (Dano real del avion [fisica de colision]); COMBO_WICK dedicado CON KEY (key gratis 8h/premium, keys.combowick.com, actualizado 2026-12-16), sin SIN KEY dedicado verificado (chesa/anthonyami/Yuri tambien CON KEY; rscripts 2026-12-25 sin autor/key verificable); loader raw GitHub HTTP 200 25,906 B ofuscado multi-juego (host ya permitido), sin probar en juego por Brandon; buscar SIN KEY cuando Brandon pida revisar los CON KEY
    {name = "BloxNG", desc = "Robscript Team | Auto Farm de choques, reparacion automatica, Speed Boost y mas (menu en ingles)", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/bobloscript/robscript/refs/heads/main/BloxNG"}, -- PlaceId 83784149502814, sub-lugares Crash Grid 77019638238008, Cliff 86231769908437, Race Circuit 89382767232752, Desert Valley 90557900160929, City Map 92257771499690, Jump Map 97581945586425, Canyon 103800687246333, universe 10770604649; pedidos id55 e id56 no192411 2026-12-25 (BloxNG [Fisica de colision]); Robscript Team dedicado SIN KEY, codigo legible sin key system, Auto Farm de choques con reparacion y reingreso al carro, Car Mods velocidad/manejo, menu en ingles, UI Airflow raw GitHub (host ya permitido); probado por autor en PC/movil 2026-11-20/25, sin probar en juego por Brandon; uso: spawnear carro, sentarse de conductor y prender Auto Farm (The Pit o Capture Spot); alternativas ReefHub SIN KEY actualizado 2026-12-22 y London pastebin ofuscado quedaron de respaldo si Robscript no abre
    {name = "Survive Your Ideas", desc = "Robscript Team | Palabra en vivo, catalogo de palabras, torres seguras y mas (menu en ingles, ejecutar en partida)", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/bobloscript/robscript/refs/heads/main/SurviveYourIdeas"}, -- PlaceId lobby 77900175935766, arena/sub-lugar 109001332046330, universe 10769671316; pedidos id53 (🎄 Sobrevive a tus ideas) e id54 (Juego (sublugar)) no192411 2026-12-25; Robscript Team dedicado SIN KEY, codigo legible sin key system, UI Airflow raw GitHub (host ya permitido), vista previa de la palabra mientras escriben, catalogo, alertas y marcadores de torres/bunkers; probado por autor en PC 2026-11-06, menu en ingles y toggle de teclado, sin probar en juego/movil por Brandon; alternativas ReefHub/XVC SIN KEY listadas pero payload ofuscado quedaron de respaldo si Robscript no abre en movil
    {name = "Free Fire Zone (MAX)", desc = "Brazilian Exploits | Aimbot, ESP, Hitbox, Fly y mas (menu en portugues)", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/BrazilianExploits-lol/FF-MAX/refs/heads/main/FFMAX.lua"}, -- PlaceId 128305027942532, sub-lugares 75450087092333 (Isla Social) y 90382297581647 (DE CLASIFICATORIA), universe 10778274769; pedido id52 no192411 2026-12-25 (Zona de fuego libre (MAXIMA)); los dedicados listados (CM HUB/Nevalium/MeGirlMaker CON KEY, Kimkung silent aim SIN KEY sin menu) apuntan al place viejo 99610146753435 ya borrado o son hubs sin verificar; Brazilian Exploits FFMAX es codigo legible SIN KEY con menu WindUI (Aimbot/Auto Shoot/ESP caja-linea-esqueleto/Hitbox/Fullbright/velocidad/salto/Fly/Noclip, menu en portugues, funciones genericas de shooter sin remotes del juego, no venderlo como dedicado de remotes); raw HTTP 200 17,621 B sin key system y WindUI HTTP 200; sin probar en juego por Brandon; si reportan que no abre o no jala, cambiar por un dedicado CON KEY verificado del place actual
    {name = "Realistic Bike Crashes", desc = "ReefHub | Money Farm, Anti Crash, Auto Wheelie, Speed Boost y mas", icon = "★", key = "SIN KEY", url = "https://rscripts.net/raw/reefhub-or-money-farm-anti-crash-speed-boost-and-much-more_1796697253347_P8Gz0F1fT8.txt"}, -- PlaceId 86643068378208, universe 10778887318; pedido id51 no192411 2026-12-25 (Accidentes de bicicleta realistas); ReefHub dedicado listado SIN KEY en Rscripts 2026-12-08 (repost 2026-12-19, mismas funciones: noclip trafico/policia, speed boost, wheelie assist/auto wheelie/auto tricks, crash proof/auto repair, police ESP, auto claim, teleports; Auto Farm completo es Lifetime de pago, lo gratis no pide key); loader rscripts HTTP 200 (461 B, host ya permitido) -> gist ReefHubOfficial HTTP 200 payload 249,829 B ofuscado con universe 10778887318 y wheelie, sin key system visible; alternativa COMBO_WICK CON KEY actualizada 2026-12-21 quedo de respaldo si ReefHub falla; sin probar en juego por Brandon
    {name = "+1 Speed Keyboard Escape", desc = "VALOR HUB | Auto Farm Wins, Rebirth, Auto Buy, Mundos 1-4 y mas", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/X50-1-Speed-Keyboard-Escape-or-Candy-and-Chocolate-VALOR-HUB-or-Auto-Farm-Wins-Rebirth-Auto-Buy-or-Free-Key-243305"}, -- PlaceId 95082159892680, sub-lugar 118941584817777, universe 9584852943; pedido id50 huevito_KR8 2026-12-25 ([MUNDO 4] +1 Velocidad de Escape del Teclado); VALOR HUB dedicado listado CON KEY (free key) en ScriptBlox, publicado 2026-12-13 actualizado 2026-12-20, mundos 1-4, raw HTTP 200 loader 111 B a raw GitHub 469,345 B ofuscado; sin SIN KEY verificado reciente (los keyless son viejos/sin verificar), sin probar en juego por Brandon; buscar SIN KEY cuando Brandon pida revisar los CON KEY
    {name = "Hypershot", desc = "VYN HUB | Silent Aim, Rapid Fire, No Recoil, ESP y mas", icon = "★", key = "SIN KEY", url = "https://vynhub.cc/script"}, -- PlaceId 17516596118, universe 5995470825; pedido id49 huevito_KR8 2026-12-24 ([NAVIDAD!] Disparo Hiper); reemplazo 2026-12-25 por reportes huevito_KR8 SB-1798180592-608 y SB-1798182678-676 'no abre': el anterior Silent Aim Open Source no trae menu/GUI, solo engancha GetMousePos (raw legible HTTP 200) y depende de PlayerGui.GameUI.GameUIMod + ReplicatedStorage.Modules.GlobalStuff; VYN HUB de starky (ScriptBlox 239217, verificado, actualizado 2026-12-24, creator-checked 2026-12-22) lista Hypershot explicito SIN KEY con silent aim, projectile prediction, auto/rapid fire, no reload/spread/recoil y ESP; loader Lua vynhub.cc -> api.luarmor.net (ya permitido) -> cdn.luarmor.net, payload ofuscado, sin probar en juego por Brandon; Snowy Hub CON KEY quedo de respaldo local v87 por si VYN falla
    {name = "+1 Power Fruit Evolution", desc = "GoldHub | Auto Farm, Instant Kill, Auto Stage, Auto Train y mas", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/1-Power-Fruit-Evolution-AUTOFARM-INSTANT-KILLAUTO-STAGE-AUTO-TRAIN-AND-MORE-235353"}, -- PlaceId 109238145423218, universe 10767749891; pedido id48 huevito_KR8 2026-12-24; GoldHub dedicado listado CON KEY en ScriptBlox (gameId 109238145423218, no universal, no patched), loader HTTP 200 a pasteblox 1,127,009 B con key system de GoldHub para este juego, sin probar en juego por Brandon; buscar SIN KEY cuando Brandon pida revisar los CON KEY
    {name = "Kings of the Path", desc = "Infinite Yield Universal | Admin universal: fly, speed, teleport y mas (no dedicado)", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"}, -- PlaceId 99616101604926, universe 10787278834; pedido id47 no192411 2026-12-24 (Reyes del Camino [Beta], antes Kings of the Road); no hay script dedicado en ScriptBlox/web, universal Infinite Yield SIN KEY etiquetado honesto como universal (no dedicado, NO Maddura porque su key route esta rota), raw HTTP 200 Lua 508,173 B, sin probar en juego por Brandon; cambiar cuando salga uno dedicado
    {name = "Natural Disaster Survival", desc = "Luna.dev Forecast | Auto Survive, ESP, deteccion de desastres y mas", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/Natural-Disaster-Survival-Lunadev-or-Forecast-or-Auto-Survive-ESP-and-More-Open-Source-238857"}, -- PlaceId 189707, universe 65241; pedido id45 no192411 2026-12-23 (Supervivencia de desastres naturales); Luna.dev Forecast dedicado open source listado SIN KEY en ScriptBlox, codigo legible 76,769 B HTTP 200 con chequeo PlaceId 189707, sin probar en juego por Brandon
    {name = "Flood a House", desc = "Undocalls Hub | Auto Fill, Auto Pour, Auto Buy y mas", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/PETS-Flood-a-House-Undocalls-Hub-or-Auto-Fill-Auto-Pour-and-Auto-Buy-240402"}, -- PlaceId 137903283126131, universe 10774945867; pedido id44 Tu_bot485 2026-12-23 ([🎄] Inundar una casa); Undocalls Hub dedicado listado CON KEY en ScriptBlox (gameId 137903283126131, no universal, no patched), loader HTTP 200 117 B a raw GitHub 208,004 B ofuscado, sin probar en juego por Brandon
    {name = "Build to Defend Loot", desc = "Tora Hub | Auto Farm, Instant Steal, Walk Speed, Inf Jump", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/gumanba/Scripts/main/BuildtoDefendLoot"}, -- PlaceId 96280251181127, universe 9496852407, sub-lugar New Players 101840804580458; pedido id43 Tu_bot485 2026-12-23; Tora Hub/gumanba dedicado listado SIN KEY, raw HTTP 200 Lua obfuscado 48121 B, sin probar en juego por Brandon
    {name = "Eat 1 Million Cookies", desc = "taco feet | Auto Eat, Auto Deposit, Auto Upgrade y mas", icon = "★", key = "SIN KEY", url = "https://rscripts.net/raw/taco-feet-or-eat-a-million-cookies-or-auto-farm-no-key_1797500801667_IAsBN9zbeV.txt"}, -- PlaceId 128798909540153, universe 10775760200; pedido id34 Tu_bot485 2026-12-20; taco feet dedicado listado SIN KEY en rscripts (keySystem=false, publicado 2026-12-18), raw HTTP 200, probado por autor en PC, movil sin probar; sin probar en juego por Brandon
    {name = "Horror One Block [GUNS]", desc = "Maddura Universal | ESP y Aimbot universal.", icon = "★", key = "CON KEY", url = "https://raw.githubusercontent.com/Flosseyy/universal/main/universall.lua"}, -- PlaceId 83267598392288, universe 10780095983; pedido id31 estiven223111 2026-12-20 (Horror de un bloque [armas]); no hay script dedicado en ScriptBlox/web, universal Maddura CON KEY honesto como CHASING MEMES, payload ofuscado 157,056 B HTTP 200, sin probar en juego; cambiar cuando salga uno dedicado
    {name = "Huss For Eggs", desc = "STAR BABY | Robar huevos, Mejoras automaticas, Admin y Eventos", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/sepa12/star-baby-scripts/main/huss-for-eggs-star-baby.lua"}, -- PlaceId 116567001489742, universe 10777966915; script propio STAR BABY aprobado por Brandon 2026-12-19, reemplaza ValueHat Hub; probado por Brandon en juego
    {name = "Road to Area 51", desc = "Moondiety | Kill Aura, Auto Farm y mas", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/Road-to-Area-51-KEYLESS-Moondiety-or-Combat-Aim-Kill-Aura-Auto-Everything-241656"}, -- PlaceId 115862955981341, universe 10776816185; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado SIN KEY, loader HTTP 200 58 B, 131006 jugando al revisar, sin probar en juego
    {name = "Hyper Realistic Ragdoll", desc = "Godmode, Infinite KOs, Kill Aura y mas", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/Hyper-Realistic-Ragdoll-Godmode-Infinite-KOs-Free-gamepasses-Kill-aura-238304"}, -- PlaceId 101277003916102, universe 10773618503; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado CON KEY, loader HTTP 200 56 B, 124582 jugando al revisar, sin probar en juego
    {name = "Build an AI", desc = "Rift | Auto Build, Training y mas", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/Build-an-AI-KEYLESS-Rift-or-Auto-Build-Open-Boxes-Training-and-ESP-243740"}, -- PlaceId 125668991074299, universe 10776505075; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado SIN KEY, loader HTTP 200 59 B, 99873 jugando al revisar, sin probar en juego
    {name = "Volleyball Legends", desc = "VALOR HUB | Auto Play, Auto Spike y mas", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/UPD-Volleyball-Legends-VALOR-HUB-or-Auto-Play-AI-Auto-Spike-Auto-Serve-or-Free-Key-239325"}, -- PlaceId 73956553001240, universe 6931042565; ScriptBlox reciente/tendencia 2026-12-19, listado, listado CON KEY, loader HTTP 200 111 B, 85364 jugando al revisar, sin probar en juego
    {name = "Catalog Avatar Creator", desc = "ReefHub | Copia avatares y guarda outfits", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/Catalog-Avatar-Creator-ReefHub-or-KEYLESS-Avatar-Copier-Save-Outfits-and-Much-More-238945"}, -- PlaceId 7041939546, universe 2711375305; ScriptBlox reciente/tendencia 2026-12-19, listado, listado SIN KEY, loader HTTP 200 179 B, 80839 jugando al revisar, sin probar en juego
    {name = "Practical Basketball", desc = "Rift | Auto Green, Auto Dunk y mas", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/ALPHA-Practical-Basketball-Rift-or-Auto-Green-Auto-Guard-Auto-Dunk-Auto-Farm-and-ESP-240274"}, -- PlaceId 80681221431821, universe 7529591378; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado CON KEY, loader HTTP 200 59 B, 69931 jugando al revisar, sin probar en juego
    {name = "Ragdoll Soccer", desc = "Silent Aim, Auto Farm, Ball Magnet y mas", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/Ragdoll-Soccer-KEYLESS-or-Silent-Aim-Autofarm-Ball-Magnet-Auto-Save-239761"}, -- PlaceId 106931373443671, universe 10770730129; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado SIN KEY, loader HTTP 200 54 B, 66123 jugando al revisar, sin probar en juego
    {name = "untitled monkey game", desc = "Rift | Auto Escape, Auto Revive y ESP", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/untitled-monkey-game-Rift-KEYLESS-Auto-Escape-Auto-Revive-Inf-Stamina-and-ESP-240125"}, -- PlaceId 78203199643918, universe 10777305926; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado SIN KEY, loader HTTP 200 59 B, 57355 jugando al revisar, sin probar en juego
    {name = "Steal an Anime Pack", desc = "Axon Hub | Auto Steal, Auto Rebirth y mas", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/X4-EVENT-Steal-an-Anime-Pack-Axon-Hub-or-Auto-Steal-Auto-Rebirth-Auto-Sell-and-NO-KEY-244167"}, -- PlaceId 133151378618377, universe 10701622575; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado SIN KEY, loader HTTP 200 83 B, 56268 jugando al revisar, sin probar en juego
    {name = "DON'T TRUST YOUR FRIENDS", desc = "Overflow | Auto Loot, Auto Floors y mas", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/DONT-TRUST-YOUR-FRIENDS-SKINWALKER-Overflow-Auto-Loot-Auto-Floors-Infinite-Stamina-and-More-243980"}, -- PlaceId 123104944483519, universe 10773898062; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado CON KEY, loader HTTP 200 60 B, 49988 jugando al revisar, sin probar en juego
    {name = "LifeTogether RP", desc = "Fling All, All Cars, Fly y mas", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/LifeTogether-RP-STEPS-KEYLESS-or-Fling-All-Free-Gamepasses-All-Cars-Fly-and-More-238456"}, -- PlaceId 13967668166, universe 4839802560; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado SIN KEY, loader HTTP 200 54 B, 48076 jugando al revisar, sin probar en juego
    {name = "Half Punch", desc = "Kill All, Instant Kill, Inf Stamina y mas", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/Half-Punch-KEYLESS-or-Kill-All-Instant-Kill-Inf-Stamina-No-Knockback-239217"}, -- PlaceId 73547227876007, universe 10773149360; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado CON KEY, loader HTTP 200 54 B, 47843 jugando al revisar, sin probar en juego
    {name = "Huss Valley", desc = "ReefHub | Auto Cross, Auto Dash y mas", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/Huss-Valley-TEAMS-ReefHub-or-Auto-Cross-Auto-Dash-Auto-Catch-and-Much-More-239280"}, -- PlaceId 107535308163741, universe 10764627709; ScriptBlox reciente/tendencia 2026-12-19, listado, listado SIN KEY, loader HTTP 200 117 B, 45875 jugando al revisar, sin probar en juego
    {name = "Build a Bakery", desc = "Overflow | Auto Bakery y Auto Checkout", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/Build-a-Bakery-Overflow-Auto-Bakery-Perfect-Timing-Auto-Checkout-and-More-243978"}, -- PlaceId 113450637321433, universe 9469309118; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado CON KEY, loader HTTP 200 60 B, 43432 jugando al revisar, sin probar en juego
    {name = "Clean a Pool!", desc = "Auto Collect, Auto Clean, Auto Sell y mas", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/Clean-a-Pool-BEST-SCRIPT-or-Auto-Collect-or-Auto-Clean-or-Auto-Sell-More-243235"}, -- PlaceId 105806886567421, universe 10774538332; ScriptBlox reciente/tendencia 2026-12-19, listado, listado CON KEY, loader HTTP 200 79 B, 42764 jugando al revisar, sin probar en juego
    {name = "The Forge", desc = "Auto Mine, Auto Forge, Auto Quest y mas", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/The-Forge-x-BEST-FREE-SCRIPT-Auto-Mine-Auto-Forge-Auto-Quest-238463"}, -- PlaceId 76558904092080, universe 7671049560; ScriptBlox reciente/tendencia 2026-12-19, listado, listado SIN KEY, loader HTTP 200 59 B, 41982 jugando al revisar, sin probar en juego
    {name = "Violence District", desc = "Script keyless y mas", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/Violence-District-Script-keyless-239660"}, -- PlaceId 93978595733734, universe 6739698191; ScriptBlox reciente/tendencia 2026-12-19, listado, listado SIN KEY, loader HTTP 200 316 B, 38394 jugando al revisar, sin probar en juego
    {name = "Voxel Wars", desc = "Silent Aim, No Recoil, Auto Fire y ESP", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/Voxel-Wars-KEYLESS-or-Silent-Aim-No-Spread-No-Recoil-Auto-Fire-and-ESP-238775"}, -- PlaceId 78884249003161, universe 10773416193; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado SIN KEY, loader HTTP 200 54 B, 36388 jugando al revisar, sin probar en juego
    {name = "Illegal Soccer", desc = "Project Abyss | Auto Play, Auto GK y mas", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/Illegal-Soccer-Project-Abyss-or-Auto-Play-Auto-GK-Auto-Tackle-And-More-243941"}, -- PlaceId 126987974021910, universe 10155360168; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado CON KEY, loader HTTP 200 78 B, 35514 jugando al revisar, sin probar en juego
    {name = "Attack on Titan Revolution", desc = "Instant Kill, Infinite Gas, Auto Farm y mas", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/Attack-on-Titan-Revolution-KEYLESS-or-Instant-Kill-All-Infinite-Gas-Auto-Farm-and-More-240443"}, -- PlaceId 13379208636, universe 4658598196; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado CON KEY, loader HTTP 200 54 B, 29798 jugando al revisar, sin probar en juego
    {name = "Ability Craft", desc = "Snowy Hub | Auto Farm, Auto Craft y mas", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/RIVALS-Ability-Craft-Snowy-Hub-or-Auto-Farm-Hits-Auto-Craft-Auto-Block-and-More-240511"}, -- PlaceId 100528969248837, universe 10769419495; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado CON KEY, loader HTTP 200 93 B, 27990 jugando al revisar, sin probar en juego
    {name = "Squid Game X", desc = "Samaae | Auto Win, ESP, Hitbox y mas", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/Squid-Game-X-Best-Rework-Script-Samaae-Keyless-All-feauture-God-mode-238977"}, -- PlaceId 7554888362, universe 2936053166; ScriptBlox reciente/tendencia 2026-12-19, listado, listado SIN KEY, loader HTTP 200 82 B, 21431 jugando al revisar, sin probar en juego
    {name = "Blue Lock: Rivals", desc = "Horizon Hub | Auto Goal y Grab Ball", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/Yukimiya-Blue-Lock-Rivals-Horizon-Hub-or-Auto-Goal-and-Grab-Ball-243973"}, -- PlaceId 18668065416, universe 6325068386; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado CON KEY, loader HTTP 200 109 B, 19444 jugando al revisar, sin probar en juego
    {name = "RoChess!", desc = "Axonic | Auto Play", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/RoChess-Axonic-or-Auto-Play-243540"}, -- PlaceId 130878180532794, universe 10773907070; ScriptBlox reciente/tendencia 2026-12-19, verificado, listado SIN KEY, loader HTTP 200 122 B, 18474 jugando al revisar, sin probar en juego
    {name = "Mega Fun Obby", desc = "Auto Complete: pasa las etapas solo.", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/Mega-Fun-Obby-2895-Stages-Auto-Complete-57756"}, -- PlaceId 12996397, universe 5215344; ScriptBlox API 2026-12-19, verificado, listado SIN KEY, codigo legible 1,316 B sin sistema de key, sin probar en juego
    {name = "Slap Battles", desc = "Forge Hub | Godmode, Combat, Slap Farms y mas.", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/UPDATE-Slap-Battles-Forge-Hub-18488"}, -- PlaceId 6403373529, universe 2380077519; ScriptBlox API 2026-12-19, verificado, listado CON KEY, loader Luarmor HTTP 200, sin probar en juego
    {name = "Westbound", desc = "Silent Aim, Animal ESP, Rob Aura y mas.", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/Westbound-pro-7125"}, -- PlaceId 2474168535, universe 873703865; ScriptBlox API 2026-12-19, verificado, listado SIN KEY, codigo legible 54,761 B, sin probar en juego
    {name = "Build A Boat For Treasure", desc = "Auto Builds, Bloques infinitos y mas.", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/Build-A-Boat-For-Treasure-Ultimte-B3BFT-Script-28601"}, -- PlaceId 537413528, universe 210851291; ScriptBlox API 2026-12-19, verificado, listado CON KEY, loader luau.pro HTTP 200, sin probar en juego
    {name = "Your Bizarre Adventure", desc = "MonHub | Auto Farm items, Auto Sell, Auto Server Hop y mas.", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/CDR-and-DD-Your-Bizarre-Adventure-MonHub-or-Item-Autofarm-AutoSell-Auto-ServerHop-and-more!-230405"}, -- PlaceId 2809202155, universe 1016936714; ScriptBlox API 2026-12-19, loader Luarmor HTTP 200 (key), sin probar en juego
    {name = "Flood Escape 2", desc = "Auto Farm rapido, Lost Page y Escapee.", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/LUMINANCE-Flood-Escape-2-Flood-Escape-2-Quickest-Auto-Farm-and-Lost-Page-and-Escapee-49056"}, -- PlaceId 738339342, universe 323675642; ScriptBlox API 2026-12-19, verificado, codigo legible 100,586 B sin sistema de key, sin probar en juego
    {name = "FIGHT 999999 NOOBS", desc = "Ouroboros Hub | Auto Farm, Auto Skills, Auto Rebirth y mas.", icon = "★", key = "CON KEY", url = "https://flowauth.net/v1/ui/2e31bcde4daddac08f93224fc3e13f97.lua"}, -- PlaceId 121482018726795, universe 10775817418, BluePrintCreative; pedido id30 Estiven202674 2026-12-19 (Lucha contra 999999 novatos); Ouroboros Hub dedicado listado CON KEY, payload Luraph 1,520,845 B HTTP 200, sin probar en juego
    {name = "Fish for Secret Animals!", desc = "Sena Hub | Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive"}, -- PlaceId 107192230357786, universe 10774303559, Chill Shark; pedido id27 Tu_bot485 2026-12-18; cambiado de ValueHat a Sena Hub 2026-12-18 noche por Brandon (supported-games de Sena lo lista), sin probar en juego
    {name = "Kick a Lucky Block", desc = " Tora Hub | Perfect Kick, Auto Farm, Auto Train, Rebirth y mas.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/gumanba/Scripts/main/KickaLuckyBlock"}, -- PlaceId 89469502395769 ([W3] 101156452064831), universe 10004244222; pedido id26 Josue0988e 2026-12-18; Tora Hub listado SIN KEY, payload ofuscado 77,672 B HTTP 200, sin probar en juego
    {name = "Toilet Tower Defense", desc = "Kero Hub | Auto Join, Auto Summon, Auto Skip, Macro y mas.", icon = "★", key = "CON KEY", url = "https://raw.githubusercontent.com/KeroTwT/Kero-Hub/refs/heads/main/KeroHub"}, -- PlaceId 13775256536, universe 4778845442; pedido id25 Josue0988e 2026-12-18; Kero Hub dedicado (Sources/Toilet Tower Defense en su repo), listado CON KEY, payload Luraph 240,125 B HTTP 200, sin probar en juego
    {name = "Skibidi Astro Tower Defense", desc = "Kero Hub | Auto Join, Auto Summon, Auto Skip, Macro y mas.", icon = "★", key = "CON KEY", url = "https://raw.githubusercontent.com/KeroTwT/Kero-Hub/refs/heads/main/KeroHub"}, -- PlaceId 134030636172931, universe 10772478335; pedido id24 Josue0988e 2026-12-18; Kero Hub dedicado (Sources/Skibidi Astro TD), etiqueta CON KEY por listados contradictorios, payload Luraph 240,125 B, sin probar en juego
    {name = "SAB RNG", desc = "Maddura Universal | ESP y Aimbot universal.", icon = "★", key = "CON KEY", url = "https://raw.githubusercontent.com/Flosseyy/universal/main/universall.lua"}, -- PlaceId 130031908619678, universe 10779357107; pedido id23 Josue0988e 2026-12-18; no hay script dedicado en ScriptBlox/web, universal Maddura CON KEY honesto como CHASING MEMES, cambiar cuando salga uno dedicado, sin probar en juego
    {name = "Find A Secret Room", desc = "Secret Room ++ | Ve a la habitacion secreta, ESP, Fly, Noclip y mas.", icon = "★", key = "SIN KEY", url = "https://pastebin.com/raw/qmh1UX7S"}, -- PlaceId 90797276427301, universe 10773593093, SECRET ADMIN CLUB; Brandon 2026-12-18; Secret Room ++ by retadent777, codigo legible 36,146 B, KeySystem=false verificado, sin probar en juego
    {name = "CHASING MEMES!", desc = "Maddura Universal | ESP y Aimbot universal.", icon = "★", key = "CON KEY", url = "https://raw.githubusercontent.com/Flosseyy/universal/main/universall.lua"}, -- PlaceId 116893785160448; pedido id21 2026-12-18, Brandon: ponlo con key luego que haya otro lo cambias; no hay script dedicado ni con key, universal Maddura listado CON KEY ScriptBlox, payload ofuscado 157,056 B, sin probar en juego; cambiar cuando salga uno dedicado
    {name = "Bed Battles", desc = "COMBO_WICK | Kill Aura, Bed Breaker, Auto Bridge, No Knockback y mas.", icon = "★", key = "CON KEY", url = "https://raw.githubusercontent.com/checkurasshole/Script/main/IQ"}, -- PlaceId 98809730960814; Brandon 2026-12-18 manquesea CON KEY, COMBO_WICK key gratis 8h/premium, sin probar en juego
    {name = "Net a Fish!", desc = "Auto Fish, Auto Rebirth, Auto Collect y mas.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/Yuda1na/NETAFISH/refs/heads/main/FishANET"}, -- PlaceId 93898234979111; pedido #añadir-script 2026-12-17, codigo legible 30,195 B sin sistema de key verificado, sin probar en juego
    {name = "Keyboard Wars", desc = " Auto Word Farm: completa palabras solo.", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/Keyboard-Wars-Auto-Word-Farm-232162"}, -- PlaceId 119355263204054; TheAuraFarmer, payload legible sin key verificado 2026-12-17, sin probar en juego; script propio STAR BABY borrado del hub por orden de Brandon 2026-12-17
    {name = "The Fortress", desc = " Auto Farm: recolecta mascotas solo, camina hasta ellas y las recoge con E (Gold, Diamond, Rainbow).", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/THE-FORTRESS-La-Fortaleza-Auto-Farm-Script-238594"}, -- PlaceId 72216813649086, SAMUjuega00 (The Fortress / Steal and Collect Pets)
    {name = "Pixel Blade", desc = "Generic Hub | Auto Farm, Kill Aura, Auto Dodge, Pesca y Quests.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/adnwack-hue/scripts/refs/heads/main/GPBHub.lua"}, -- PlaceId 18172550962; Generic Hub World 5 verificado SIN KEY ScriptBlox, payload 200 2026-12-17, obfuscado 2.8MB sin probar en juego; SP Hub anterior reemplazado a pedido de Brandon por uno mas completo
    {name = "Throw An Egg Into Space", desc = "Sena Hub | Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive"}, -- PlaceId 128516664027669; SenaHub supported 2026-12-17 Brandon
    {name = "Melt & Steal an Egg", desc = "Sena Hub | Auto Farm, Auto Steal y mas.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive"}, -- PlaceId 111605641107400; SenaHub supported 2026-12-17 Brandon
    {name = "Grow Wings!", desc = "Sena Hub | Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive"}, -- PlaceId 135213262003668; SenaHub supported 2026-12-17 Brandon
    {name = "Melt Ice for Dinos", desc = "Sena Hub | Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive"}, -- PlaceId 135771443416012; SenaHub supported 2026-12-17 Brandon
    {name = "Throw a Friend for Monsters", desc = "Sena Hub | Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive"}, -- PlaceId 135753683017288; SenaHub supported 2026-12-17 Brandon
    {name = "Slay and Steal an Egg", desc = "Sena Hub | Auto Farm, Auto Steal y mas.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive"}, -- PlaceId 72981495076369; SenaHub supported 2026-12-17 Brandon
    {name = "Chop a Tree and Grow an Egg", desc = "Sena Hub | Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive"}, -- PlaceId 86473586185495; SenaHub supported 2026-12-17 Brandon
    {name = "Giftsplosion", desc = "Sena Hub | Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive"}, -- PlaceId 132335197074703; SenaHub supported 2026-12-17 Brandon
    {name = "Build Your WaterPark", desc = "STAR BABY | Anti-AFK, volar, noclip y guia de construccion.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/sepa12/star-baby-scripts/main/build-your-waterpark-star-baby.lua"}, -- PlaceId 121405506891190; script propio Brandon 2026-12-16, sin probar, NO anunciar en Discord hasta que le convenza
    {name = "Anime Pixel Legends", desc = "Sena Hub | Auto Battle, Auto Story y Auto Boss.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive"}, -- PlaceId 127888232241302; el mas jugado 2026-12-16, listado SIN KEY verificado, sin probar en juego
    {name = "DOORS", desc = "Abysall Hub | ESP y bypass de entidades.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/bocaj111004/Abysall/refs/heads/main/Loader.luau"}, -- PlaceId 6516141723; agregado 2026-12-16 vacaciones, loader legible sin key, sin probar en juego
    {name = "Evolve A Pet", desc = "Auto Fruit, Auto spawn y x2 Train.", icon = "★", key = "CON KEY", url = "https://scriptblox.com/raw/Evolve-A-Pet-Auto-Fruit-Auto-spawn-x2-Train-241648"}, -- PlaceId 87702110422798; agregado 2026-12-13 CON KEY por Brandon
    {name = "Name Them All", desc = "SpecterHub | Respuesta automatica.", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/Name-Them-All-SpecterHub-Keyless-auto-answer-238858"}, -- PlaceId 99066225512279; repuesto 2026-12-13 por Brandon
    {name = "BlockSpin", desc = "Robscript Team | Auto Job, ESP y AimLock.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/bobloscript/robscript/refs/heads/main/BlockSpin"}, -- PlaceId 104715542330896; sin key verificado en codigo legible 2026-12-12; sin probar en juego
    {name = "BedWars", desc = "Cornucopia | Kill Aura, Bed ESP, Fly, Scaffold, Auto Buy y mas.", icon = "★", key = "CON KEY", url = "https://raw.githubusercontent.com/basaltwhaleravine/echo-hub-yvvb/main/Cornucopia-BedWars-script.lua"}, -- PlaceId 6872265039, Easy.gg (BedWars) | Cornucopia, listado SIN KEY en rscripts/GameGeekFusion PERO Brandon confirmo con foto 2026-12-11 que SI pide key (KEY SYSTEM, free key sin ads); etiqueta corregida a CON KEY, sin subir version; payload 291,185 B ofuscado
    {name = "Hoodside", desc = "Silent Aim, Auto Farm, ESP y desbloquea todos los carros.", icon = "★", key = "CON KEY", url = "https://raw.githubusercontent.com/sepa12/star-baby-scripts/main/hoodside-loader.lua"}, -- PlaceId 121821824337864, Tamal Studio (Hoodside) | Brandon lo pidio con key 2026-12-11 ('manquesea con key') y dijo 'Ponle Todo': la fila usa TODO el codigo que paso, con la analitica de rscripts + el loader ccrrrr7/sportsclub; script TODO ofuscado (Luraph), NO se puede verificar si pide key ni que hace; Brandon dice que SI agarra (2026-12-11)
    {name = "Street Life Remastered", desc = "Vida de calle: roba bancos, pelea por territorios y compra carros exóticos.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/ljjdwawdwd/StreetLifeMain/refs/heads/main/Slr.lua"}, -- PlaceId 71600459831333, flipsy's games
    {name = "Wheelie District", desc = "Haz caballitos en moto y bici por la ciudad y arma combos para ganar cash.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/GZSSF/Wheelie-District/main/Wheelie-District"}, -- PlaceId 89490838554710, Wheelie District Studios
    {name = "Murderers VS Sheriffs DUELS", desc = "CKO Hub.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/CKOHUB1/CKOHUB/refs/heads/main/CKOMVS"}, -- PlaceId 12355337193, Red21 Games | CKO Hub, loadstring pasado por Brandon 2026-12-18 ("Pon ese"); loader 84 B a api.obscuravm.com, payload interno ofuscado Obscura 10,609 B sin signos de key en texto plano, key no verificable, sin probar en juego; reemplaza Melon Hub v59
    {name = "Steal with Spider Arms", desc = "Sena Hub | Auto Farm, Auto Steal y mas.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive"}, -- PlaceId 120413462077800, Myth Records
    {name = "Snipe For Animals", desc = "Sena Hub | Auto Snipe, Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive"},
    {name = "RIVALS", desc = "Axonic | Wallbang y ESP.", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/RIVALS-Axonic-or-WallBang-and-Esp-Open-Source-238889"}, -- PlaceId 17625359962 | EGFS murio 404 2026-12-17; Axonic verificado SIN KEY ScriptBlox, payload legible 42,733 B PlayerGui, sin key signs, sin probar
    {name = "Throw Food For Animals", desc = "Sena Hub | Auto Throw, Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive"},
    {name = "Jujutsu Shenanigans", desc = "Moondiety | Auto Farm, Combat y mas.", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"},
    {name = "Anime Crusaders X", desc = "Rift | Auto Farm, Match Bot, ESP y mas.", icon = "★", key = "SIN KEY", url = "https://rifton.top/loader.lua"},
    {name = "Anime Adventures", desc = "Mythios | Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://mythios.online/api/freemium"},
    {name = "The Strongest Battlegrounds", desc = "Moondiety | Auto Farm, Invisibilidad y mas.", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"},
    {name = "Evade", desc = "Moondiety | Auto Farm, Fly, Troll y mas.", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"},
    {name = "Forsaken", desc = "Forsaken Plus | Autogen, Anim Changer y mas.", icon = "★", key = "SIN KEY", url = "https://naikoscripts.pages.dev/ForsakenPlus"},
    {name = "King Legacy", desc = "IRIDIUM HUB.", icon = "★", key = "SIN KEY", url = "https://iridiumon.top/loader"},
    {name = "Tower of Hell", desc = "Mystrix Hub | God Mode, Auto Win y mas.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/ummarxfarooq/mystrix-hub/refs/heads/main/loader"},
    {name = "Driving Empire", desc = "Mystrix Hub | Auto Farm, Auto Races y mas.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/ummarxfarooq/mystrix-hub/refs/heads/main/loader"},
    {name = "Dress To Impress", desc = "Advanced Money ESP.", icon = "★", key = "SIN KEY", url = "https://pastebin.com/raw/fvnaQ0a8"},
    {name = "Adopt Me", desc = "Moondiety | Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader"},
    {name = "Brookhaven RP", desc = "Sander XY.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/kigredns/testUIDK/refs/heads/main/panel.lua"},
    {name = "Pet Simulator 99", desc = "Sena Hub | Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive"}, -- cambiado de 6FootScripts a Sena Hub 2026-12-18 noche por Brandon (player-active de Sena lo lista, 15o juego soportado), sin probar en juego
    {name = "Break and Steal an Egg", desc = "Sena Hub | Auto Farm, Auto Steal y mas.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive"},
}

-- DETECCION DE JUEGO ACTUAL (auditoria completa 2026-12-18, Brandon:
-- "Arregla todos los de espanol, ingles"). Una sola tabla para Inicio
-- y para la pantalla de key: TODOS los lugares de cada universo
-- (lobby, partida, trade hub, mundos, etc., verificados en la API
-- de Roblox) + nombres oficiales en ingles y espanol. Sin esto, en
-- un sub-lugar o con el juego en espanol salia "Pedir script"
-- aunque el script ya estuviera en el hub. Solo deteccion: no
-- sube la version (la version sube solo si cambia un script).
scriptsList.detectPlaces = {
    [125310131519813] = "Feed A Mosquito",
    [75547400568620] = "Land or Die!",
    [138381251771774] = "Drain the Lake",
    [97598239454123] = "Grow a Garden 2",
    [127742093697776] = "Plants vs Brainrots",
    [104950695908342] = "Find The Anomaly",
    [77455314188256] = "Destroy Planets for Powers!",
    [114933900009778] = "OpenCraft",
    [95105291546154] = "100 Miles Down the River",
    [2202352383] = "Super Power Training Simulator",
    [117251918330975] = "Super Power Training Simulator",
    [129081220403721] = "Throw a Seed",
    [110175021189594] = "Ability Arena",
    [106986181033085] = "Ability Arena",
    [123720558354386] = "Build the Pyramid!",
    [621129760] = "Knife Ability Test",
    [100822312246972] = "Zombie: HyperLoot",
    [113506071094099] = "SHARP: Murderers VS Sheriffs",
    [79268393072444] = "Sell Lemons",
    [7991339063] = "Rainbow Friends",
    [101999883467300] = "Piano Rhythm Tiles",
    [127682143676579] = "50 Player Musical Chairs",
    [3408507762] = "Click the Flag",
    [121255181515820] = "Pillar Chase",
    [132574656992851] = "SNIPER BHOP",
    [110419815124197] = "Cut To Fit",
    [109198498098714] = "Color Mix",
    [74881901433804] = "Pull an Animal",
    [123977685808949] = "Eat Tiramisu!",
    [103535523451445] = "Knife For Animals",
    [93587364463265] = "Climb the Creepypasta Tower",
    [125332227026284] = "Shred A Billion",
    [79099947064837] = "Shred A Billion", -- sub-lugar Christmas Vault
    [84148631541894] = "Shred A Billion", -- sub-lugar Crab Cage
    [117520635567822] = "Shred A Billion", -- sub-lugar The Forgotten Mines
    [127370657170532] = "Shred A Billion", -- sub-lugar Vault
    [131224081110062] = "Shred A Billion", -- sub-lugar Pharaoh's Tomb
    [17209126270] = "Rancheria, Nuevo Leon",
    [115613318691380] = "Feed Your Head",
    [71315343] = "Dragon Ball Rage",
    [1357512648] = "Dragon Ball Rage", -- sub-lugar Yardrat
    [1362482151] = "Dragon Ball Rage", -- sub-lugar Time Chamber
    [3336119605] = "Dragon Ball Rage", -- sub-lugar Beerus Planet
    [3371469539] = "Dragon Ball Rage", -- sub-lugar Gravity Chamber
    [15669378828] = "Dragon Ball Rage", -- sub-lugar HFIL
    [102432987635197] = "Dragon Ball Rage", -- sub-lugar Admin Event
    [105326626626130] = "Dragon Ball Rage", -- sub-lugar Plushenza
    [116421598222230] = "Dragon Ball Rage", -- sub-lugar Admin Event
    [106690540783420] = "Charge Your Phone With Potatoes",
    [136049748095325] = "Charge Your Phone With Potatoes", -- sub-lugar Main Game
    [91523653293303] = "Real Plane Damage",
    [83784149502814] = "BloxNG",
    [77019638238008] = "BloxNG", -- sub-lugar Crash Grid
    [86231769908437] = "BloxNG", -- sub-lugar Cliff
    [89382767232752] = "BloxNG", -- sub-lugar Race Circuit
    [90557900160929] = "BloxNG", -- sub-lugar Desert Valley
    [92257771499690] = "BloxNG", -- sub-lugar City Map
    [97581945586425] = "BloxNG", -- sub-lugar Jump Map
    [103800687246333] = "BloxNG", -- sub-lugar Canyon
    [77900175935766] = "Survive Your Ideas", -- lobby
    [109001332046330] = "Survive Your Ideas", -- arena/sub-lugar (pedido id54)
    [128305027942532] = "Free Fire Zone (MAX)",
    [75450087092333] = "Free Fire Zone (MAX)", -- sub-lugar "Isla Social" del mismo universo 10778274769
    [90382297581647] = "Free Fire Zone (MAX)", -- sub-lugar "DE CLASIFICATORIA" del mismo universo 10778274769
    [86643068378208] = "Realistic Bike Crashes",
    [95082159892680] = "+1 Speed Keyboard Escape",
    [118941584817777] = "+1 Speed Keyboard Escape", -- sub-lugar del mismo universo 9584852943
    [17516596118] = "Hypershot",
    [109238145423218] = "+1 Power Fruit Evolution",
    [99616101604926] = "Kings of the Path",
    [189707] = "Natural Disaster Survival",
    [137903283126131] = "Flood a House",
    [96280251181127] = "Build to Defend Loot",
    [101840804580458] = "Build to Defend Loot", -- sub-lugar "Build to Defend Loot [New Players]" (pedido id43 en espanol)
    [128798909540153] = "Eat 1 Million Cookies",
    [75725354778839] = "Eat 1 Million Cookies", -- sub-lugar "Eat Round" del mismo universo (pedido id33)
    [83267598392288] = "Horror One Block [GUNS]",
    [115862955981341] = "Road to Area 51",
    [74927646465737] = "Hyper Realistic Ragdoll",
    [101277003916102] = "Hyper Realistic Ragdoll",
    [87832458279889] = "Build an AI",
    [125668991074299] = "Build an AI",
    [73956553001240] = "Volleyball Legends",
    [74691681039273] = "Volleyball Legends",
    [85395484560711] = "Volleyball Legends",
    [86789627188240] = "Volleyball Legends",
    [96802054849934] = "Volleyball Legends",
    [102580589030177] = "Volleyball Legends",
    [103521881639626] = "Volleyball Legends",
    [109684591839194] = "Volleyball Legends",
    [117134837736236] = "Volleyball Legends",
    [134314141048307] = "Volleyball Legends",
    [7041939546] = "Catalog Avatar Creator",
    [17504916360] = "Catalog Avatar Creator",
    [90645325222168] = "Catalog Avatar Creator",
    [112195452862898] = "Catalog Avatar Creator",
    [131580720689382] = "Catalog Avatar Creator",
    [78438427735992] = "Practical Basketball",
    [79672855812610] = "Practical Basketball",
    [80681221431821] = "Practical Basketball",
    [85576197307056] = "Practical Basketball",
    [104645279125178] = "Practical Basketball",
    [106120159518740] = "Practical Basketball",
    [113883239895081] = "Practical Basketball",
    [115491614485922] = "Practical Basketball",
    [115776365257536] = "Practical Basketball",
    [118669925076970] = "Practical Basketball",
    [119587547774646] = "Practical Basketball",
    [133311125103681] = "Practical Basketball",
    [137269396533485] = "Practical Basketball",
    [137939444694121] = "Practical Basketball",
    [138505112166361] = "Practical Basketball",
    [76989843787467] = "Ragdoll Soccer",
    [106931373443671] = "Ragdoll Soccer",
    [134415766792804] = "Ragdoll Soccer",
    [78203199643918] = "untitled monkey game",
    [81659831134127] = "Steal an Anime Pack",
    [95246865696948] = "Steal an Anime Pack",
    [123202665987553] = "Steal an Anime Pack",
    [133151378618377] = "Steal an Anime Pack",
    [135412798316370] = "Steal an Anime Pack",
    [73150908557710] = "DON'T TRUST YOUR FRIENDS",
    [74750587127462] = "DON'T TRUST YOUR FRIENDS",
    [86855030951861] = "DON'T TRUST YOUR FRIENDS",
    [96415671708206] = "DON'T TRUST YOUR FRIENDS",
    [98136923972399] = "DON'T TRUST YOUR FRIENDS",
    [123104944483519] = "DON'T TRUST YOUR FRIENDS",
    [127144178851197] = "DON'T TRUST YOUR FRIENDS",
    [13967668166] = "LifeTogether RP",
    [99154507657228] = "LifeTogether RP",
    [99644611200703] = "LifeTogether RP",
    [73547227876007] = "Half Punch",
    [107535308163741] = "Huss Valley",
    [77280807745306] = "Build a Bakery",
    [110335423632743] = "Build a Bakery",
    [110558700094266] = "Build a Bakery",
    [113450637321433] = "Build a Bakery",
    [119765884630378] = "Build a Bakery",
    [127605380923539] = "Build a Bakery",
    [79958635687382] = "Clean a Pool!",
    [105806886567421] = "Clean a Pool!",
    [110567861531689] = "Clean a Pool!",
    [110722448793625] = "Clean a Pool!",
    [121983479124577] = "Clean a Pool!",
    [131580865121992] = "Clean a Pool!",
    [74414241680540] = "The Forge",
    [76558904092080] = "The Forge",
    [77021753415709] = "The Forge",
    [84980181568016] = "The Forge",
    [129009554587176] = "The Forge",
    [131884594917121] = "The Forge",
    [9245727061] = "Violence District",
    [93978595733734] = "Violence District",
    [78884249003161] = "Voxel Wars",
    [96243092258374] = "Illegal Soccer",
    [102433846300648] = "Illegal Soccer",
    [121114260864117] = "Illegal Soccer",
    [126987974021910] = "Illegal Soccer",
    [13379208636] = "Attack on Titan Revolution",
    [13379349730] = "Attack on Titan Revolution",
    [13904207646] = "Attack on Titan Revolution",
    [14012874501] = "Attack on Titan Revolution",
    [14638336319] = "Attack on Titan Revolution",
    [14916516914] = "Attack on Titan Revolution",
    [14932214603] = "Attack on Titan Revolution",
    [15030367419] = "Attack on Titan Revolution",
    [15220308770] = "Attack on Titan Revolution",
    [15374465998] = "Attack on Titan Revolution",
    [15824912319] = "Attack on Titan Revolution",
    [17688739434] = "Attack on Titan Revolution",
    [112374853034490] = "Attack on Titan Revolution",
    [126678335159530] = "Attack on Titan Revolution",
    [100528969248837] = "Ability Craft",
    [7554888362] = "Squid Game X",
    [7559074529] = "Squid Game X",
    [76172769094087] = "Ink Game",
    [90407707718652] = "Ink Game",
    [99567941238278] = "Ink Game",
    [102391133856018] = "Ink Game",
    [105920136178200] = "Ink Game",
    [112870079482136] = "Ink Game",
    [113555439745862] = "Ink Game",
    [114383846028474] = "Ink Game",
    [117204087899754] = "Ink Game",
    [119099244949868] = "Ink Game",
    [121431824618615] = "Ink Game",
    [122816944483266] = "Ink Game",
    [124951684724346] = "Ink Game",
    [125009265613167] = "Ink Game",
    [135136333168784] = "Ink Game",
    [138384426832196] = "Ink Game",
    [18668065416] = "Blue Lock: Rivals",
    [87645694182203] = "Blue Lock: Rivals",
    [92517437168342] = "Blue Lock: Rivals",
    [96295071527827] = "Blue Lock: Rivals",
    [99999183305180] = "Blue Lock: Rivals",
    [106833553760600] = "Blue Lock: Rivals",
    [115110570222234] = "Blue Lock: Rivals",
    [120174012332958] = "Blue Lock: Rivals",
    [124044706645343] = "Blue Lock: Rivals",
    [124087144919678] = "Blue Lock: Rivals",
    [131643749602479] = "Blue Lock: Rivals",
    [130878180532794] = "RoChess!",
    [12996397] = "Mega Fun Obby",
    [6403373529] = "Slap Battles",
    [7234087065] = "Slap Battles",
    [9015014224] = "Slap Battles",
    [9020359053] = "Slap Battles",
    [9068206286] = "Slap Battles",
    [9426795465] = "Slap Battles",
    [9431156611] = "Slap Battles",
    [11359765900] = "Slap Battles",
    [11367956190] = "Slap Battles",
    [11520107397] = "Slap Battles",
    [11828384869] = "Slap Battles",
    [12432152490] = "Slap Battles",
    [12712288037] = "Slap Battles",
    [12845859004] = "Slap Battles",
    [13833961666] = "Slap Battles",
    [14422118326] = "Slap Battles",
    [15228348051] = "Slap Battles",
    [15507333474] = "Slap Battles",
    [16034567693] = "Slap Battles",
    [17290438723] = "Slap Battles",
    [18550498098] = "Slap Battles",
    [18698003301] = "Slap Battles",
    [74169485398268] = "Slap Battles",
    [75803343514634] = "Slap Battles",
    [77283826005207] = "Slap Battles",
    [77963332815593] = "Slap Battles",
    [78262906459073] = "Slap Battles",
    [78804514423551] = "Slap Battles",
    [78881944976773] = "Slap Battles",
    [79885102123162] = "Slap Battles",
    [80420091630966] = "Slap Battles",
    [82340649038345] = "Slap Battles",
    [84036228662234] = "Slap Battles",
    [84245222894009] = "Slap Battles",
    [86045914443715] = "Slap Battles",
    [86643839793301] = "Slap Battles",
    [89837553336708] = "Slap Battles",
    [90553746175288] = "Slap Battles",
    [92483185275059] = "Slap Battles",
    [92516899071319] = "Slap Battles",
    [93981091811742] = "Slap Battles",
    [94481828238038] = "Slap Battles",
    [95356852680586] = "Slap Battles",
    [95706409702231] = "Slap Battles",
    [97220865182663] = "Slap Battles",
    [98726100529621] = "Slap Battles",
    [98871361390239] = "Slap Battles",
    [101113181694564] = "Slap Battles",
    [101960002094215] = "Slap Battles",
    [102908326578005] = "Slap Battles",
    [103505724406848] = "Slap Battles",
    [106620300132058] = "Slap Battles",
    [109531711255421] = "Slap Battles",
    [112289147222584] = "Slap Battles",
    [113228834069218] = "Slap Battles",
    [115782629143468] = "Slap Battles",
    [117232463555132] = "Slap Battles",
    [117549528393007] = "Slap Battles",
    [118650724506449] = "Slap Battles",
    [122901288403496] = "Slap Battles",
    [122902713960550] = "Slap Battles",
    [124596094333302] = "Slap Battles",
    [125845699717230] = "Slap Battles",
    [127174121130060] = "Slap Battles",
    [128229958211947] = "Slap Battles",
    [132277598079047] = "Slap Battles",
    [133668037883089] = "Slap Battles",
    [136005148166028] = "Slap Battles",
    [136690395520488] = "Slap Battles",
    [136802962479827] = "Slap Battles",
    [138102496057858] = "Slap Battles",
    [2474168535] = "Westbound",
    [537413528] = "Build A Boat For Treasure",
    [1930665568] = "Build A Boat For Treasure",
    [1930863474] = "Build A Boat For Treasure",
    [1930866268] = "Build A Boat For Treasure",
    [2809202155] = "Your Bizarre Adventure",
    [4643697430] = "Your Bizarre Adventure",
    [5290796989] = "Your Bizarre Adventure",
    [5290908008] = "Your Bizarre Adventure",
    [5818059480] = "Your Bizarre Adventure",
    [5818061503] = "Your Bizarre Adventure",
    [12807820316] = "Your Bizarre Adventure",
    [12807832128] = "Your Bizarre Adventure",
    [738339342] = "Flood Escape 2",
    [1273079594] = "Flood Escape 2",
    [12339127827] = "Flood Escape 2",
    [106367520547839] = "Flood Escape 2",
    [121482018726795] = "FIGHT 999999 NOOBS",
    [116567001489742] = "Huss For Eggs",
    [107192230357786] = "Fish for Secret Animals!",
    [89469502395769] = "Kick a Lucky Block",
    [101156452064831] = "Kick a Lucky Block",
    [77340226777613] = "Kick a Lucky Block",
    [123774637082661] = "Kick a Lucky Block",
    [130945110913635] = "Kick a Lucky Block",
    [13775256536] = "Toilet Tower Defense",
    [14082129854] = "Toilet Tower Defense",
    [14264219661] = "Toilet Tower Defense",
    [14682939953] = "Toilet Tower Defense",
    [78131544126864] = "Toilet Tower Defense",
    [91076993851198] = "Toilet Tower Defense",
    [93712201161812] = "Toilet Tower Defense",
    [100784362746270] = "Toilet Tower Defense",
    [131703399727686] = "Toilet Tower Defense",
    [132406355716904] = "Toilet Tower Defense",
    [134030636172931] = "Skibidi Astro Tower Defense",
    [90776979120691] = "Skibidi Astro Tower Defense",
    [92839402092172] = "Skibidi Astro Tower Defense",
    [139583913413202] = "Skibidi Astro Tower Defense",
    [130031908619678] = "SAB RNG",
    [90797276427301] = "Find A Secret Room",
    [116893785160448] = "CHASING MEMES!",
    [92979036683393] = "Bed Battles",
    [96669866022819] = "Bed Battles",
    [98809730960814] = "Bed Battles",
    [93898234979111] = "Net a Fish!",
    [119355263204054] = "Keyboard Wars",
    [72216813649086] = "The Fortress",
    [18172550962] = "Pixel Blade",
    [120978039705269] = "Pixel Blade",
    [13772394625] = "Blade Ball",
    [14368557094] = "Blade Ball",
    [14732610803] = "Blade Ball",
    [14915220621] = "Blade Ball",
    [15131065025] = "Blade Ball",
    [15144787112] = "Blade Ball",
    [15185247558] = "Blade Ball",
    [15234596844] = "Blade Ball",
    [15264892126] = "Blade Ball",
    [15509350986] = "Blade Ball",
    [15517169103] = "Blade Ball",
    [15552588346] = "Blade Ball",
    [15582821022] = "Blade Ball",
    [15582823307] = "Blade Ball",
    [16044264830] = "Blade Ball",
    [16281300371] = "Blade Ball",
    [16331595046] = "Blade Ball",
    [16331596518] = "Blade Ball",
    [16331598816] = "Blade Ball",
    [16331600459] = "Blade Ball",
    [16456370330] = "Blade Ball",
    [16581637217] = "Blade Ball",
    [16581648071] = "Blade Ball",
    [17757592456] = "Blade Ball",
    [71039363739363] = "Blade Ball",
    [92458008626219] = "Blade Ball",
    [97204747083036] = "Blade Ball",
    [111661204337143] = "Blade Ball",
    [118889133905297] = "Blade Ball",
    [128516664027669] = "Throw An Egg Into Space",
    [111605641107400] = "Melt & Steal an Egg",
    [135213262003668] = "Grow Wings!",
    [103616684756668] = "Melt Ice for Dinos",
    [120751138505220] = "Melt Ice for Dinos",
    [122502677465466] = "Melt Ice for Dinos",
    [135771443416012] = "Melt Ice for Dinos",
    [85701692006898] = "Throw a Friend for Monsters",
    [135753683017288] = "Throw a Friend for Monsters",
    [72981495076369] = "Slay and Steal an Egg",
    [86473586185495] = "Chop a Tree and Grow an Egg",
    [132335197074703] = "Giftsplosion",
    [121405506891190] = "Build Your WaterPark",
    [127888232241302] = "Anime Pixel Legends",
    [70876832253163] = "Dead Rails",
    [74106709399219] = "Dead Rails",
    [96831577561553] = "Dead Rails",
    [98018823628597] = "Dead Rails",
    [110282088381749] = "Dead Rails",
    [111285651581407] = "Dead Rails",
    [116495829188952] = "Dead Rails",
    [125359649563800] = "Dead Rails",
    [133377094302868] = "Dead Rails",
    [136023390055175] = "Dead Rails",
    [6516141723] = "DOORS",
    [6839171747] = "DOORS",
    [10549820578] = "DOORS",
    [12308344607] = "DOORS",
    [87716067947993] = "DOORS",
    [110258689672367] = "DOORS",
    [87702110422798] = "Evolve A Pet",
    [86832427169750] = "Name Them All",
    [99066225512279] = "Name Them All",
    [95898900045000] = "BlockSpin",
    [97556409405464] = "BlockSpin",
    [102036043572089] = "BlockSpin",
    [104715542330896] = "BlockSpin",
    [113269916962108] = "BlockSpin",
    [132247642420063] = "BlockSpin",
    [6872265039] = "BedWars",
    [6872274481] = "BedWars",
    [8444591321] = "BedWars",
    [8560631822] = "BedWars",
    [16008862571] = "BedWars",
    [121821824337864] = "Hoodside",
    [78906538690694] = "Steal a Brainrot",
    [85621847059032] = "Steal a Brainrot",
    [96342491571673] = "Steal a Brainrot",
    [99392882090073] = "Steal a Brainrot",
    [99606176102979] = "Steal a Brainrot",
    [109983668079237] = "Steal a Brainrot",
    [119594317142884] = "Steal a Brainrot",
    [123923334828954] = "Steal a Brainrot",
    [128762245270197] = "Steal a Brainrot",
    [128855408206367] = "Steal a Brainrot",
    [71600459831333] = "Street Life Remastered",
    [89490838554710] = "Wheelie District",
    [12355337193] = "Murderers VS Sheriffs DUELS",
    [13771457545] = "Murderers VS Sheriffs DUELS",
    [14195703130] = "Murderers VS Sheriffs DUELS",
    [15385224902] = "Murderers VS Sheriffs DUELS",
    [87333519612415] = "Murderers VS Sheriffs DUELS",
    [89998471604139] = "Murderers VS Sheriffs DUELS",
    [115422257980204] = "Murderers VS Sheriffs DUELS",
    [135856908115931] = "Murderers VS Sheriffs DUELS", -- [DUELS] Murderers VS Sheriffs (universo 7219654364, MVS Duels Community); pedidos id36-39 "[DUELOS] 4v4" 2026-12-21: faltaba este universo entero y salia Pedir script
    [74084441161738] = "Murderers VS Sheriffs DUELS", -- [DUELS] Pro Servers
    [81344624573389] = "Murderers VS Sheriffs DUELS", -- [DUELS] Ranked
    [92876937625630] = "Murderers VS Sheriffs DUELS", -- [DUELS] 2v2
    [97251114306253] = "Murderers VS Sheriffs DUELS", -- Infection
    [101617670515690] = "Murderers VS Sheriffs DUELS", -- [DUELS] 3v3
    [114176825419426] = "Murderers VS Sheriffs DUELS", -- FFA
    [123627218337521] = "Murderers VS Sheriffs DUELS", -- [DUELS] 4v4 / [DUELOS] 4v4
    [124848751642883] = "Murderers VS Sheriffs DUELS", -- [DUELS] 1v1
    [134441881015981] = "Murderers VS Sheriffs DUELS", -- [DUELS] 5v5
    [137570376387995] = "Murderers VS Sheriffs DUELS", -- Prod Testing
    [120413462077800] = "Steal with Spider Arms",
    [134649509355224] = "Snipe For Animals",
    [17625359962] = "RIVALS",
    [18126510175] = "RIVALS",
    [71874690745115] = "RIVALS",
    [117398147513099] = "RIVALS",
    [129604661913557] = "RIVALS",
    [133215910299950] = "RIVALS",
    [114712519580290] = "Throw Food For Animals",
    [120219252362013] = "Throw Food For Animals",
    [9391468976] = "Jujutsu Shenanigans",
    [17016840407] = "Jujutsu Shenanigans",
    [72115712027203] = "Anime Crusaders X",
    [82961470083571] = "Anime Crusaders X",
    [107573139811370] = "Anime Crusaders X",
    [16732694052] = "Fisch",
    [17800150007] = "Fisch",
    [70451556031302] = "Fisch",
    [72907489978215] = "Fisch",
    [85537329004957] = "Fisch",
    [99519129453387] = "Fisch",
    [105044186406168] = "Fisch",
    [106011698424775] = "Fisch",
    [112780263016678] = "Fisch",
    [131716211654599] = "Fisch",
    [16116270224] = "Dandy's World",
    [16552821455] = "Dandy's World",
    [18984416148] = "Dandy's World",
    [128362090926296] = "Dandy's World",
    [8304191830] = "Anime Adventures",
    [8349889591] = "Anime Adventures",
    [10098525303] = "Anime Adventures",
    [14229762361] = "Anime Adventures",
    [14229839966] = "Anime Adventures",
    [14918509670] = "Anime Adventures",
    [10449761463] = "The Strongest Battlegrounds",
    [12360882630] = "The Strongest Battlegrounds",
    [130818724007978] = "The Strongest Battlegrounds",
    [131048399685555] = "The Strongest Battlegrounds",
    [1537690962] = "Bee Swarm Simulator",
    [15579077077] = "Bee Swarm Simulator",
    [17579225831] = "Bee Swarm Simulator",
    [17579226768] = "Bee Swarm Simulator",
    [137594107439804] = "Bee Swarm Simulator",
    [9872472334] = "Evade",
    [10324346056] = "Evade",
    [10324347967] = "Evade",
    [10662542523] = "Evade",
    [10808838353] = "Evade",
    [11353528705] = "Evade",
    [96537472072550] = "Evade",
    [99214917572799] = "Evade",
    [18687417158] = "Forsaken",
    [83645629621104] = "Forsaken",
    [86454545238517] = "Forsaken",
    [94626476208514] = "Forsaken",
    [106560117662077] = "Forsaken",
    [121734482848047] = "Forsaken",
    [4520749081] = "King Legacy",
    [5931540094] = "King Legacy",
    [6381829480] = "King Legacy",
    [15759515082] = "King Legacy",
    [1962086868] = "Tower of Hell",
    [3582763398] = "Tower of Hell",
    [5253186791] = "Tower of Hell",
    [7227293156] = "Tower of Hell",
    [7237794334] = "Tower of Hell",
    [7237795212] = "Tower of Hell",
    [94971861814985] = "Tower of Hell",
    [3351674303] = "Driving Empire",
    [5918142776] = "Driving Empire",
    [12633767856] = "Driving Empire",
    [12633809000] = "Driving Empire",
    [15547586975] = "Driving Empire",
    [71775212858107] = "Driving Empire",
    [99421106727783] = "Driving Empire",
    [126851911577827] = "Driving Empire",
    [15101393044] = "Dress To Impress",
    [15642262165] = "Dress To Impress",
    [15642275269] = "Dress To Impress",
    [17481176031] = "Dress To Impress",
    [75162152842511] = "Dress To Impress",
    [75652884473137] = "Dress To Impress",
    [76735507908705] = "Dress To Impress",
    [85362299150334] = "Dress To Impress",
    [89606894431558] = "Dress To Impress",
    [91776555715931] = "Dress To Impress",
    [91871924599325] = "Dress To Impress",
    [93577264377184] = "Dress To Impress",
    [93992691003401] = "Dress To Impress",
    [97593129117094] = "Dress To Impress",
    [101385542053286] = "Dress To Impress",
    [110125451314286] = "Dress To Impress",
    [110326291691920] = "Dress To Impress",
    [112689131371607] = "Dress To Impress",
    [114053697102355] = "Dress To Impress",
    [115557972852282] = "Dress To Impress",
    [127076465038391] = "Dress To Impress",
    [129371234022752] = "Dress To Impress",
    [131051956752171] = "Dress To Impress",
    [133076638292461] = "Dress To Impress",
    [137041148301025] = "Dress To Impress",
    [2753915549] = "Blox Fruits",
    [4442272183] = "Blox Fruits",
    [7449423635] = "Blox Fruits",
    [73902483975735] = "Blox Fruits",
    [76401440271920] = "Blox Fruits",
    [79091703265657] = "Blox Fruits",
    [85211729168715] = "Blox Fruits",
    [92968389658553] = "Blox Fruits",
    [95165932064349] = "Blox Fruits",
    [100117331123089] = "Blox Fruits",
    [101151419317285] = "Blox Fruits",
    [113741252407134] = "Blox Fruits",
    [114279672983750] = "Blox Fruits",
    [117896981438898] = "Blox Fruits",
    [122478697296975] = "Blox Fruits",
    [920587237] = "Adopt Me",
    [101395111990323] = "Adopt Me",
    [132388544979740] = "Adopt Me",
    [4924922222] = "Brookhaven RP",
    [92106543276146] = "Brookhaven RP",
    [93138165643153] = "Brookhaven RP",
    [79546208627805] = "99 Nights in the Forest",
    [126371807511901] = "99 Nights in the Forest",
    [126509999114328] = "99 Nights in the Forest",
    [142823291] = "Murder Mystery 2",
    [335132309] = "Murder Mystery 2",
    [636649648] = "Murder Mystery 2",
    [80469437126309] = "Murder Mystery 2",
    [8737899170] = "Pet Simulator 99",
    [13764885284] = "Pet Simulator 99",
    [15502339080] = "Pet Simulator 99",
    [15588442388] = "Pet Simulator 99",
    [16498369169] = "Pet Simulator 99",
    [17503543197] = "Pet Simulator 99",
    [85920622393590] = "Pet Simulator 99",
    [95635359880599] = "Pet Simulator 99",
    [119454325063278] = "Pet Simulator 99",
    [130404940988186] = "Pet Simulator 99",
    [140403681187145] = "Pet Simulator 99",
    [87227267199968] = "Grow a Garden",
    [91867617264223] = "Grow a Garden",
    [124977557560410] = "Grow a Garden",
    [126884695634066] = "Grow a Garden",
    [129954712878723] = "Grow a Garden",
    [140380064106600] = "Grow a Garden",
    [114326934417838] = "Break and Steal an Egg",
    [80978566387592] = "Sena Hub",
    [107778070777162] = "Sena Hub",
    [119319574401111] = "Sena Hub",
    [133470009013038] = "Sena Hub",
}
scriptsList.detectAliases = {
    ["feed a mosquito"] = "Feed A Mosquito",
    ["land or die"] = "Land or Die!",
    ["drain the lake"] = "Drain the Lake",
    ["grow a garden 2"] = "Grow a Garden 2",
    ["plants vs brainrots"] = "Plants vs Brainrots",
    ["find the anomaly"] = "Find The Anomaly",
    ["destroy planets for powers"] = "Destroy Planets for Powers!",
    ["opencraft"] = "OpenCraft",
    ["100 miles down the river"] = "100 Miles Down the River",
    ["100 millas rio abajo"] = "100 Miles Down the River",
    ["super power training simulator"] = "Super Power Training Simulator",
    ["simulador entrenamiento superpoderes"] = "Super Power Training Simulator",
    ["throw a seed"] = "Throw a Seed",
    ["lanza semilla"] = "Throw a Seed",
    ["ability arena"] = "Ability Arena",
    ["arena habilidades"] = "Ability Arena",
    ["build the pyramid"] = "Build the Pyramid!",
    ["construye piramide"] = "Build the Pyramid!",
    ["knife ability test"] = "Knife Ability Test",
    ["prueba de habilidad con cuchillo"] = "Knife Ability Test",
    ["zombie: hyperloot"] = "Zombie: HyperLoot",
    ["zombi hyperloot"] = "Zombie: HyperLoot",
    ["sharp: murderers vs sheriffs"] = "SHARP: Murderers VS Sheriffs",
    ["sharp asesinos contra sheriffs"] = "SHARP: Murderers VS Sheriffs",
    ["sell lemons"] = "Sell Lemons",
    ["vende limones"] = "Sell Lemons",
    ["rainbow friends"] = "Rainbow Friends",
    ["amigos arcoiris"] = "Rainbow Friends",
    ["piano rhythm tiles"] = "Piano Rhythm Tiles",
    ["piano ritmo"] = "Piano Rhythm Tiles",
    ["50 player musical chairs"] = "50 Player Musical Chairs",
    ["sillas musicales 50 jugadores"] = "50 Player Musical Chairs",
    ["click the flag"] = "Click the Flag",
    ["haz clic en la bandera"] = "Click the Flag",
    ["pillar chase"] = "Pillar Chase",
    ["persecucion de pilares"] = "Pillar Chase",
    ["sniper bhop"] = "SNIPER BHOP",
    ["francotirador bhop"] = "SNIPER BHOP",
    ["cut to fit"] = "Cut To Fit",
    ["corte para ajustar"] = "Cut To Fit",
    ["cortar para ajustar"] = "Cut To Fit",
    ["color mix"] = "Color Mix",
    ["mezcla de colores"] = "Color Mix",
    ["pull an animal"] = "Pull an Animal",
    ["jalar un animal"] = "Pull an Animal",
    ["eat tiramisu"] = "Eat Tiramisu!",
    ["come tiramisu"] = "Eat Tiramisu!",
    ["come tiramisú"] = "Eat Tiramisu!",
    ["capitulo 5 come tiramisu"] = "Eat Tiramisu!",
    ["knife for animals"] = "Knife For Animals",
    ["cuchillo para animales"] = "Knife For Animals",
    ["climb the creepypasta tower"] = "Climb the Creepypasta Tower",
    ["escala la torre de creepypastas"] = "Climb the Creepypasta Tower",
    ["torre de creepypastas"] = "Climb the Creepypasta Tower",
    ["shred a billion"] = "Shred A Billion",
    ["destruye un billon"] = "Shred A Billion",
    ["destruye un billón"] = "Shred A Billion",
    ["christmas vault"] = "Shred A Billion",
    ["crab cage"] = "Shred A Billion",
    ["the forgotten mines"] = "Shred A Billion",
    ["pharaoh's tomb"] = "Shred A Billion",
    ["rancheria nuevo leon"] = "Rancheria, Nuevo Leon",
    ["rancheria"] = "Rancheria, Nuevo Leon",
    ["mega update rancheria nuevo leon"] = "Rancheria, Nuevo Leon",
    ["feed your head"] = "Feed Your Head",
    ["alimenta tu cabeza"] = "Feed Your Head",
    ["alimenta cabeza"] = "Feed Your Head",
    ["dragon ball rage"] = "Dragon Ball Rage",
    ["winter dragon ball rage"] = "Dragon Ball Rage",
    ["furia de las esferas del dragon"] = "Dragon Ball Rage",
    ["invierno furia de las esferas del dragon"] = "Dragon Ball Rage",
    ["furia esferas dragon"] = "Dragon Ball Rage",
    ["charge your phone with potatoes"] = "Charge Your Phone With Potatoes",
    ["charge your phone with potato"] = "Charge Your Phone With Potatoes",
    ["carga tu telefono con patatas"] = "Charge Your Phone With Potatoes",
    ["carga tu telefono con papas"] = "Charge Your Phone With Potatoes",
    ["real plane damage"] = "Real Plane Damage",
    ["real plane damage crash physics"] = "Real Plane Damage",
    ["dano real del avion"] = "Real Plane Damage",
    ["dano real avion fisica colision"] = "Real Plane Damage",
    ["bloxng"] = "BloxNG",
    ["bloxng crash physics"] = "BloxNG",
    ["bloxng fisica colision"] = "BloxNG",
    ["bloxng fisica de colision"] = "BloxNG",
    ["survive your ideas"] = "Survive Your Ideas",
    ["sobrevive a tus ideas"] = "Survive Your Ideas",
    ["sobrevive tus ideas"] = "Survive Your Ideas",
    ["free fire zone max"] = "Free Fire Zone (MAX)",
    ["free fire zone maxima"] = "Free Fire Zone (MAX)",
    ["free fire zone"] = "Free Fire Zone (MAX)",
    ["zona de fuego libre maxima"] = "Free Fire Zone (MAX)",
    ["zona fuego libre maxima"] = "Free Fire Zone (MAX)",
    ["zona de fuego libre"] = "Free Fire Zone (MAX)",
    ["zona fuego libre"] = "Free Fire Zone (MAX)",
    ["realistic bike crashes"] = "Realistic Bike Crashes",
    ["bike crashes"] = "Realistic Bike Crashes",
    ["accidentes bicicleta realistas"] = "Realistic Bike Crashes",
    ["accidentes bici realistas"] = "Realistic Bike Crashes",
    ["choques bicicleta realistas"] = "Realistic Bike Crashes",
    ["1 speed keyboard escape"] = "+1 Speed Keyboard Escape",
    ["speed keyboard escape"] = "+1 Speed Keyboard Escape",
    ["1 velocidad escape teclado"] = "+1 Speed Keyboard Escape",
    ["velocidad escape teclado"] = "+1 Speed Keyboard Escape",
    ["escape teclado"] = "+1 Speed Keyboard Escape",
    ["hypershot"] = "Hypershot",
    ["disparo hiper"] = "Hypershot",
    ["hyper shot"] = "Hypershot",
    ["1 power fruit evolution"] = "+1 Power Fruit Evolution",
    ["power fruit evolution"] = "+1 Power Fruit Evolution",
    ["evolucion fruta poder"] = "+1 Power Fruit Evolution",
    ["kings of the path"] = "Kings of the Path",
    ["kings of the road"] = "Kings of the Path",
    ["reyes del camino"] = "Kings of the Path",
    ["reyes camino"] = "Kings of the Path",
    ["road to area 51"] = "Road to Area 51",
    ["camino area 51"] = "Road to Area 51",
    ["hyper realistic ragdoll"] = "Hyper Realistic Ragdoll",
    ["muneco hiperrealista"] = "Hyper Realistic Ragdoll",
    ["build an ai"] = "Build an AI",
    ["construye ia"] = "Build an AI",
    ["volleyball legends"] = "Volleyball Legends",
    ["leyendas voleibol"] = "Volleyball Legends",
    ["catalog avatar creator"] = "Catalog Avatar Creator",
    ["creador avatar catalogo"] = "Catalog Avatar Creator",
    ["practical basketball"] = "Practical Basketball",
    ["baloncesto practico"] = "Practical Basketball",
    ["ragdoll soccer"] = "Ragdoll Soccer",
    ["futbol muneco"] = "Ragdoll Soccer",
    ["untitled monkey game"] = "untitled monkey game",
    ["juego mono"] = "untitled monkey game",
    ["steal an anime pack"] = "Steal an Anime Pack",
    ["roba paquete anime"] = "Steal an Anime Pack",
    ["don t trust your friends"] = "DON'T TRUST YOUR FRIENDS",
    ["no confies amigos"] = "DON'T TRUST YOUR FRIENDS",
    ["lifetogether rp"] = "LifeTogether RP",
    ["vida juntos"] = "LifeTogether RP",
    ["half punch"] = "Half Punch",
    ["medio punetazo"] = "Half Punch",
    ["huss valley"] = "Huss Valley",
    ["valle huss"] = "Huss Valley",
    ["build a bakery"] = "Build a Bakery",
    ["construye panaderia"] = "Build a Bakery",
    ["clean a pool"] = "Clean a Pool!",
    ["limpia piscina"] = "Clean a Pool!",
    ["the forge"] = "The Forge",
    ["la forja"] = "The Forge",
    ["violence district"] = "Violence District",
    ["distrito violencia"] = "Violence District",
    ["voxel wars"] = "Voxel Wars",
    ["guerras voxel"] = "Voxel Wars",
    ["illegal soccer"] = "Illegal Soccer",
    ["futbol ilegal"] = "Illegal Soccer",
    ["attack on titan revolution"] = "Attack on Titan Revolution",
    ["ataque titanes"] = "Attack on Titan Revolution",
    ["ability craft"] = "Ability Craft",
    ["crea habilidades"] = "Ability Craft",
    ["squid game x"] = "Squid Game X",
    ["juego calamar x"] = "Squid Game X",
    ["ink game"] = "Ink Game",
    ["juego calamar ink"] = "Ink Game",
    ["blue lock rivals"] = "Blue Lock: Rivals",
    ["blue lock rivales"] = "Blue Lock: Rivals",
    ["rochess"] = "RoChess!",
    ["ajedrez rochess"] = "RoChess!",
    ["mega fun obby"] = "Mega Fun Obby",
    ["obby diversion mega"] = "Mega Fun Obby",
    ["slap battles"] = "Slap Battles",
    ["batallas bofetadas"] = "Slap Battles",
    ["westbound"] = "Westbound",
    ["direccion oeste"] = "Westbound",
    ["build boat treasure"] = "Build A Boat For Treasure",
    ["construye barco tesoro"] = "Build A Boat For Treasure",
    ["your bizarre adventure"] = "Your Bizarre Adventure",
    ["tu aventura bizarra"] = "Your Bizarre Adventure",
    ["flood escape 2"] = "Flood Escape 2",
    ["escape inundacion 2"] = "Flood Escape 2",
    ["fight 999999 noobs"] = "FIGHT 999999 NOOBS",
    ["lucha contra 999999 novatos"] = "FIGHT 999999 NOOBS",
    ["lucha 999999 novatos"] = "FIGHT 999999 NOOBS",
    ["horror one block"] = "Horror One Block [GUNS]",
    ["horror one block guns"] = "Horror One Block [GUNS]",
    ["horror un bloque"] = "Horror One Block [GUNS]",
    ["horror de un bloque"] = "Horror One Block [GUNS]",
    ["horror de un bloque armas"] = "Horror One Block [GUNS]",
    ["build to defend loot"] = "Build to Defend Loot",
    ["build defend loot"] = "Build to Defend Loot",
    ["build to defend loot new players"] = "Build to Defend Loot",
    ["construye para defender el botin"] = "Build to Defend Loot",
    ["construye para defender el botin nuevos jugadores"] = "Build to Defend Loot",
    ["construye defender botin"] = "Build to Defend Loot",
    ["defiende el botin"] = "Build to Defend Loot",
    ["eat 1 million cookies"] = "Eat 1 Million Cookies",
    ["eat round"] = "Eat 1 Million Cookies",
    ["eat a million cookies"] = "Eat 1 Million Cookies",
    ["come 1 millon de galletas"] = "Eat 1 Million Cookies",
    ["come un millon de galletas"] = "Eat 1 Million Cookies",
    ["comer 1 millon de galletas"] = "Eat 1 Million Cookies",
    ["natural disaster survival"] = "Natural Disaster Survival",
    ["supervivencia de desastres naturales"] = "Natural Disaster Survival",
    ["supervivencia desastres naturales"] = "Natural Disaster Survival",
    ["desastres naturales"] = "Natural Disaster Survival",
    ["flood a house"] = "Flood a House",
    ["flood house"] = "Flood a House",
    ["inundar una casa"] = "Flood a House",
    ["inunda una casa"] = "Flood a House",
    ["inundar la casa"] = "Flood a House",
    ["huss for eggs"] = "Huss For Eggs",
    ["huss para huevos"] = "Huss For Eggs",
    ["fish secret animals"] = "Fish for Secret Animals!",
    ["peces animales secretos"] = "Fish for Secret Animals!",
    ["pesca animales secretos"] = "Fish for Secret Animals!",
    ["kick lucky block"] = "Kick a Lucky Block",
    ["patea bloque suerte"] = "Kick a Lucky Block",
    ["toilet tower defense"] = "Toilet Tower Defense",
    ["defensa torre bano"] = "Toilet Tower Defense",
    ["skibidi astro tower defense"] = "Skibidi Astro Tower Defense",
    ["defensa torre skibidi"] = "Skibidi Astro Tower Defense",
    ["sab rng"] = "SAB RNG",
    ["1 hielo derretido dinosaurios"] = "Melt Ice for Dinos",
    ["1 melt ice for dinos"] = "Melt Ice for Dinos",
    ["99 nights forest"] = "99 Nights in the Forest",
    ["99 nights in forest"] = "99 Nights in the Forest",
    ["99 noches bosque"] = "99 Nights in the Forest",
    ["abandonado"] = "Forsaken",
    ["actualizacion 11 parte 1 legado rey"] = "King Legacy",
    ["actualizacion abandonado"] = "Forsaken",
    ["actualizacion aventuras anime"] = "Anime Adventures",
    ["actualizacion batallas cama"] = "Bed Battles",
    ["adopt me"] = "Adopt Me",
    ["adoptame"] = "Adopt Me",
    ["anime adventures"] = "Anime Adventures",
    ["anime crusaders x"] = "Anime Crusaders X",
    ["anime pixel legends"] = "Anime Pixel Legends",
    ["asesinos oficiales"] = "Murderers VS Sheriffs DUELS",
    ["asesinos vs oficiales policia"] = "Murderers VS Sheriffs DUELS",
    ["atrapa pez"] = "Net a Fish!",
    ["aventuras anime"] = "Anime Adventures",
    ["batalla cama"] = "Bed Battles",
    ["batallas cama"] = "Bed Battles",
    ["bed battle"] = "Bed Battles",
    ["bed battles"] = "Bed Battles",
    ["bedwars"] = "BedWars",
    ["bee swarm"] = "Bee Swarm Simulator",
    ["bee swarm simulator"] = "Bee Swarm Simulator",
    ["big upd wheelie district"] = "Wheelie District",
    ["blade ball"] = "Blade Ball",
    ["blockspin"] = "BlockSpin",
    ["blox fruits"] = "Blox Fruits",
    ["bola hoja"] = "Blade Ball",
    ["break steal egg"] = "Break and Steal an Egg",
    ["brookhaven rp"] = "Brookhaven RP",
    ["build your waterpark"] = "Build Your WaterPark",
    ["campos batalla mas fuertes"] = "The Strongest Battlegrounds",
    ["celestial explosion regalos hoja pixeles"] = "Pixel Blade",
    ["celestial giftsplosion pixel blade"] = "Pixel Blade",
    ["chasing memes"] = "CHASING MEMES!",
    ["chop tree grow egg"] = "Chop a Tree and Grow an Egg",
    ["christmas anime crusaders x"] = "Anime Crusaders X",
    ["construye tu parque acuatico"] = "Build Your WaterPark",
    ["corta arbol haz crecer huevo"] = "Chop a Tree and Grow an Egg",
    ["crea jardin"] = "Grow a Garden",
    ["creator steal egg"] = "Sena Hub",
    ["cruzados anime x"] = "Anime Crusaders X",
    ["cultiva jardin"] = "Grow a Garden",
    ["dandy s world"] = "Dandy's World",
    ["dandy s world christmas"] = "Dandy's World",
    ["dandys world"] = "Dandy's World",
    ["day 18 adopt me"] = "Adopt Me",
    ["day 7 dress to impress"] = "Dress To Impress",
    ["dead rails"] = "Dead Rails",
    ["derretir robar huevo"] = "Melt & Steal an Egg",
    ["disparo animales"] = "Snipe For Animals",
    ["distrito wheelie"] = "Wheelie District",
    ["doors"] = "DOORS",
    ["dress to impress"] = "Dress To Impress",
    ["driving empire"] = "Driving Empire",
    ["driving empire winterfest event"] = "Driving Empire",
    ["duelos asesinos sheriffs"] = "Murderers VS Sheriffs DUELS",
    ["duels"] = "Murderers VS Sheriffs DUELS",
    ["duelos 1v1"] = "Murderers VS Sheriffs DUELS",
    ["duelos 2v2"] = "Murderers VS Sheriffs DUELS",
    ["duelos 3v3"] = "Murderers VS Sheriffs DUELS",
    ["duelos 4v4"] = "Murderers VS Sheriffs DUELS",
    ["duelos 5v5"] = "Murderers VS Sheriffs DUELS",
    ["duels 1v1"] = "Murderers VS Sheriffs DUELS",
    ["duels 2v2"] = "Murderers VS Sheriffs DUELS",
    ["duels 3v3"] = "Murderers VS Sheriffs DUELS",
    ["duels 4v4"] = "Murderers VS Sheriffs DUELS",
    ["duels 5v5"] = "Murderers VS Sheriffs DUELS",
    ["duelos ranked"] = "Murderers VS Sheriffs DUELS",
    ["duels ranked"] = "Murderers VS Sheriffs DUELS",
    ["encuentra cuarto secreto"] = "Find A Secret Room",
    ["encuentra habitacion secreta"] = "Find A Secret Room",
    ["evade"] = "Evade",
    ["evolucionar mascota"] = "Evolve A Pet",
    ["evolve pet"] = "Evolve A Pet",
    ["find secret room"] = "Find A Secret Room",
    ["fisch"] = "Fisch",
    ["fisch fischmas"] = "Fisch",
    ["forsaken"] = "Forsaken",
    ["fortaleza"] = "The Fortress",
    ["habitacion secreta"] = "Find A Secret Room",
    ["fortaleza roba colecciona mascotas"] = "The Fortress",
    ["fortress"] = "The Fortress",
    ["fortress steal collect pets"] = "The Fortress",
    ["giftsplosion"] = "Giftsplosion",
    ["giro bloques"] = "BlockSpin",
    ["gran actualizacion distrito wheelie"] = "Wheelie District",
    ["grow garden"] = "Grow a Garden",
    ["grow wings"] = "Grow Wings!",
    ["guerra teclado"] = "Keyboard Wars",
    ["guerras teclado"] = "Keyboard Wars",
    ["haz crecer alas"] = "Grow Wings!",
    ["hoja pixeles"] = "Pixel Blade",
    ["hoodside"] = "Hoodside",
    ["imperio conduccion"] = "Driving Empire",
    ["jujutsu shenanigans"] = "Jujutsu Shenanigans",
    ["keyboard wars"] = "Keyboard Wars",
    ["king legacy"] = "King Legacy",
    ["lanza amigo monstruos"] = "Throw a Friend for Monsters",
    ["lanza huevo espacio"] = "Throw An Egg Into Space",
    ["lanzar comida animales"] = "Throw Food For Animals",
    ["legado rey"] = "King Legacy",
    ["leyendas pixeles anime"] = "Anime Pixel Legends",
    ["mascotas lanza amigo monstruos"] = "Throw a Friend for Monsters",
    ["mata roba huevo"] = "Slay and Steal an Egg",
    ["match bed battles"] = "Bed Battles",
    ["melt ice for dinos"] = "Melt Ice for Dinos",
    ["melt steal egg"] = "Melt & Steal an Egg",
    ["misterio asesinato 2"] = "Murder Mystery 2",
    ["mundo dandy"] = "Dandy's World",
    ["mundo dandy navidad"] = "Dandy's World",
    ["murder mystery 2"] = "Murder Mystery 2",
    ["murderers vs sheriffs"] = "Murderers VS Sheriffs DUELS",
    ["murderers vs sheriffs duels"] = "Murderers VS Sheriffs DUELS",
    ["mvsd"] = "Murderers VS Sheriffs DUELS",
    ["mvsd duelos asesinos sheriffs"] = "Murderers VS Sheriffs DUELS",
    ["mvsd murderers vs sheriffs duels"] = "Murderers VS Sheriffs DUELS",
    ["name them all"] = "Name Them All",
    ["navidad cruzados anime x"] = "Anime Crusaders X",
    ["net fish"] = "Net a Fish!",
    ["nombralos todos"] = "Name Them All",
    ["nuevos coches imperio conduccion"] = "Driving Empire",
    ["persiguiendo memes"] = "CHASING MEMES!",
    ["pet sim 99"] = "Pet Simulator 99",
    ["pet simulator 99"] = "Pet Simulator 99",
    ["pet simulator 99 espanol"] = "Pet Simulator 99",
    ["pets throw friend for monsters"] = "Throw a Friend for Monsters",
    ["pez narvales"] = "Fisch",
    ["pixel blade"] = "Pixel Blade",
    ["rieles muertos"] = "Dead Rails",
    ["rieles muertos alfa"] = "Dead Rails",
    ["rivales"] = "RIVALS",
    ["rivals"] = "RIVALS",
    ["rng pet simulator 99"] = "Pet Simulator 99",
    ["roba brainrot"] = "Steal a Brainrot",
    ["roba colecciona mascotas"] = "The Fortress",
    ["roba huevo"] = "Sena Hub",
    ["robar brainrot"] = "Steal a Brainrot",
    ["robar brazos arana"] = "Steal with Spider Arms",
    ["robar huevo"] = "Sena Hub",
    ["romper robar huevo"] = "Break and Steal an Egg",
    ["s18 bedwars"] = "BedWars",
    ["sena hub"] = "Sena Hub",
    ["simulador enjambre abejas"] = "Bee Swarm Simulator",
    ["simulador mascotas 99"] = "Pet Simulator 99",
    ["slay steal egg"] = "Slay and Steal an Egg",
    ["snipe for animals"] = "Snipe For Animals",
    ["steal brainrot"] = "Steal a Brainrot",
    ["steal collect pets"] = "The Fortress",
    ["steal egg"] = "Sena Hub",
    ["steal egg new players"] = "Sena Hub",
    ["steal with spider arms"] = "Steal with Spider Arms",
    ["street life remastered"] = "Street Life Remastered",
    ["strongest battlegrounds"] = "The Strongest Battlegrounds",
    ["throw egg into space"] = "Throw An Egg Into Space",
    ["throw food for animals"] = "Throw Food For Animals",
    ["throw friend for monsters"] = "Throw a Friend for Monsters",
    ["torre infierno"] = "Tower of Hell",
    ["tower of hell"] = "Tower of Hell",
    ["travesuras jujutsu"] = "Jujutsu Shenanigans",
    ["upd 11 part 1 king legacy"] = "King Legacy",
    ["upd bed battles"] = "Bed Battles",
    ["upd forsaken"] = "Forsaken",
    ["update anime adventures"] = "Anime Adventures",
    ["vestirse impresionar"] = "Dress To Impress",
    ["vida callejera remasterizada"] = "Street Life Remastered",
    ["vistete impresionar"] = "Dress To Impress",
    ["wheelie district"] = "Wheelie District",
}
-- UniverseId (game.GameId) -> fila: en sub-lugares nuevos el PlaceId
-- y el nombre ('Juego') no alcanzan, pero el GameId es el mismo en
-- todo el universo (Brandon 2026-12-28, sublugar Shred).
scriptsList.detectUniverses = {
    [9312646406] = "Land or Die!",
    [10267363348] = "Drain the Lake",
    [10200395747] = "Grow a Garden 2",
    [8316902627] = "Plants vs Brainrots",
    [10774254581] = "Find The Anomaly",
    [10778768941] = "Destroy Planets for Powers!",
    [10779178117] = "OpenCraft",
    [10770526777] = "100 Miles Down the River",
    [767752328] = "Super Power Training Simulator",
    [10775182046] = "Throw a Seed",
    [10230942274] = "Ability Arena",
    [10765012427] = "Build the Pyramid!",
    [254394801] = "Knife Ability Test",
    [8558608973] = "Zombie: HyperLoot",
    [7996365376] = "SHARP: Murderers VS Sheriffs",
    [7395930870] = "Sell Lemons",
    [3085257211] = "Rainbow Friends",
    [10766845655] = "Piano Rhythm Tiles",
    [10774963532] = "50 Player Musical Chairs",
    [1217298587] = "Click the Flag",
    [9515324315] = "Pillar Chase",
    [6828750170] = "SNIPER BHOP",
    [10787551808] = "Cut To Fit",
    [10790264741] = "Color Mix",
    [10774891466] = "Pull an Animal",
    [10782331009] = "Eat Tiramisu!", -- equipos/reserved: mismo GameId en todo el universo
    [10781798986] = "Knife For Animals",
    [10773611097] = "Climb the Creepypasta Tower",
    [10773168221] = "Shred A Billion",
    [5890877847] = "Rancheria, Nuevo Leon",
    [10781810773] = "Feed Your Head",
    [98929893] = "Dragon Ball Rage",
    [10774737741] = "Charge Your Phone With Potatoes",
    [10778312932] = "Real Plane Damage",
    [10770604649] = "BloxNG",
    [10769671316] = "Survive Your Ideas",
    [10778274769] = "Free Fire Zone (MAX)",
    [10778887318] = "Realistic Bike Crashes",
    [9584852943] = "+1 Speed Keyboard Escape",
    [5995470825] = "Hypershot",
    [10767749891] = "+1 Power Fruit Evolution",
    [10787278834] = "Kings of the Path",
    [65241] = "Natural Disaster Survival",
    [10774945867] = "Flood a House",
    [9496852407] = "Build to Defend Loot",
    [10775760200] = "Eat 1 Million Cookies",
    [10780095983] = "Horror One Block [GUNS]",
    [10777966915] = "Huss For Eggs",
    [10776816185] = "Road to Area 51",
    [10773618503] = "Hyper Realistic Ragdoll",
    [10776505075] = "Build an AI",
    [6931042565] = "Volleyball Legends",
    [2711375305] = "Catalog Avatar Creator",
    [7529591378] = "Practical Basketball",
    [10770730129] = "Ragdoll Soccer",
    [10777305926] = "untitled monkey game",
    [10701622575] = "Steal an Anime Pack",
    [10773898062] = "DON'T TRUST YOUR FRIENDS",
    [4839802560] = "LifeTogether RP",
    [10773149360] = "Half Punch",
    [10764627709] = "Huss Valley",
    [9469309118] = "Build a Bakery",
    [10774538332] = "Clean a Pool!",
    [7671049560] = "The Forge",
    [6739698191] = "Violence District",
    [10773416193] = "Voxel Wars",
    [10155360168] = "Illegal Soccer",
    [4658598196] = "Attack on Titan Revolution",
    [10769419495] = "Ability Craft",
    [2936053166] = "Squid Game X",
    [7008097940] = "Ink Game",
    [6325068386] = "Blue Lock: Rivals",
    [10773907070] = "RoChess!",
    [5215344] = "Mega Fun Obby",
    [2380077519] = "Slap Battles",
    [873703865] = "Westbound",
    [210851291] = "Build A Boat For Treasure",
    [1016936714] = "Your Bizarre Adventure",
    [323675642] = "Flood Escape 2",
    [10775817418] = "FIGHT 999999 NOOBS",
    [10774303559] = "Fish for Secret Animals!",
    [10004244222] = "Kick a Lucky Block",
    [4778845442] = "Toilet Tower Defense",
    [10772478335] = "Skibidi Astro Tower Defense",
    [10779357107] = "SAB RNG",
    [10773593093] = "Find A Secret Room",
}
-- Normaliza nombres para comparar: fuera acentos (la n con tilde
-- y las vocales acentuadas llegan en UTF-8 y sin esto se parten
-- en dos pedazos), minusculas, fuera emojis/corchetes/signos y
-- fuera palabras vacias en ingles y espanol (and/the/a/an,
-- de/la/el/un/una/y/en/para/con...). Asi "Robar un huevo",
-- "Roba un huevo" y "Steal an Egg" caen en la misma fila.
scriptsList.normDetectName = function(x)
    local t = tostring(x or "")
    t = t:gsub("\195\161", "a")
    t = t:gsub("\195\169", "e")
    t = t:gsub("\195\173", "i")
    t = t:gsub("\195\179", "o")
    t = t:gsub("\195\186", "u")
    t = t:gsub("\195\188", "u")
    t = t:gsub("\195\177", "n")
    t = t:gsub("\195\129", "A")
    t = t:gsub("\195\137", "E")
    t = t:gsub("\195\141", "I")
    t = t:gsub("\195\147", "O")
    t = t:gsub("\195\154", "U")
    t = t:gsub("\195\156", "U")
    t = t:gsub("\195\145", "N")
    t = string.lower(t)
    t = t:gsub("[^%a%d]+", " ")
    t = " " .. t .. " "
    for _, w in ipairs({"and","the","a","an","de","la","el","los","las","un","una","unos","unas","y","en","del","al","contra","para","por","con"}) do
        t = t:gsub(" " .. w .. " ", " ")
    end
    t = t:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
    return t
end
-- Nombre de juego (ingles o espanol, con etiqueta tipo [UPD] o
-- [ACTUALIZACION] adelante) -> nombre de la fila, o nil. Gana el
-- alias mas largo contenido: "Mata y roba un huevo" pega con su
-- fila y no con "roba huevo" de Steal an Egg.
scriptsList.detectRowByName = function(gname)
    local gn = scriptsList.normDetectName(gname)
    if gn == "" then return nil end
    if scriptsList.detectAliases[gn] then return scriptsList.detectAliases[gn] end
    local best, bestLen = nil, 0
    local padded = " " .. gn .. " "
    for alias, rowName in pairs(scriptsList.detectAliases) do
        if #alias > bestLen and string.find(padded, " " .. alias .. " ", 1, true) then
            best, bestLen = rowName, #alias
        end
    end
    return best
end


-- Firma real de Shred A Billion (Brandon 2026-12-28: en su sublugar
-- seguia saliendo "Juego" pese al GameId): la GUI del juego dice
-- "Llena tu bolsa" / "Fill your bag", o trae la barra de dinero
-- "$x / $y" con porcentaje y hay billetes/aspiradora en el mapa o
-- la mochila. SOLO se usa si el nombre es generico ("Juego"/"Game")
-- y ninguna otra deteccion pego, para no robarle la fila a otro juego.
scriptsList.detectShredSignature = function()
    local cache = scriptsList._shredSigCache
    if cache and (cache.result or os.time() - cache.at < 5) then
        return cache.result
    end
    local result = false
    local phrase, moneyBar, percent = false, false, false
    local function scanGui(root, cap)
        if not root then return end
        local ok, descendants = pcall(function() return root:GetDescendants() end)
        if not ok or type(descendants) ~= "table" then return end
        for i, inst in ipairs(descendants) do
            if i > cap or phrase then break end
            local okText, text = pcall(function() return inst.Text end)
            if okText and type(text) == "string" and text ~= "" then
                local norm = scriptsList.normDetectName(text)
                if string.find(norm, "llena tu bolsa", 1, true)
                    or string.find(norm, "fill your bag", 1, true) then
                    phrase = true
                else
                    local low = string.lower(text)
                    if string.find(low, "%$[%d,%.]+%s*/%s*%$") then moneyBar = true end
                    if string.find(low, "%d+%%") then percent = true end
                end
            end
        end
    end
    local playerGui, workspaceRoot = nil, nil
    pcall(function() playerGui = player:FindFirstChild("PlayerGui") end)
    pcall(function() workspaceRoot = game:GetService("Workspace") end)
    scanGui(playerGui, 4000)
    if not phrase then scanGui(workspaceRoot, 8000) end
    if phrase then
        result = true
    elseif moneyBar and percent then
        local function hasObject(root, cap)
            if not root then return false end
            local ok, descendants = pcall(function() return root:GetDescendants() end)
            if not ok or type(descendants) ~= "table" then return false end
            for i, inst in ipairs(descendants) do
                if i > cap then break end
                local okName, name = pcall(function() return inst.Name end)
                if okName and type(name) == "string" and name ~= "" then
                    local padded = " " .. scriptsList.normDetectName(name) .. " "
                    for _, word in ipairs({"billete", "billetes", "cash", "money",
                        "dinero", "bill", "bills", "vacuum", "aspiradora",
                        "shredder", "trituradora"}) do
                        if string.find(padded, " " .. word, 1, true) then
                            return true
                        end
                    end
                end
            end
            return false
        end
        local backpack, character = nil, nil
        pcall(function() backpack = player:FindFirstChild("Backpack") end)
        pcall(function() character = player.Character end)
        result = hasObject(backpack, 500)
            or hasObject(character, 500)
            or hasObject(workspaceRoot, 8000)
    end
    scriptsList._shredSigCache = {at = os.time(), result = result}
    return result
end

-- Fila del juego actual: PlaceId, luego GameId/universeId, luego nombre.
-- OJO orientacion: detectUniverses es [universeId] = "Nombre fila"
-- (gameIcons, mas abajo, es al reves: ["Nombre"] = universeId, y aqui
-- tambien se revisa al reves como respaldo). En sublugares el nombre
-- llega como "Juego" y el PlaceId puede ser nuevo, pero el GameId es
-- el del universo completo: ese manda.
scriptsList.detectRowCurrent = function(gname)
    local gid = tonumber(game.GameId) or 0
    -- Respaldo directo Shred A Billion (Brandon 2026-12-28: seguia
    -- saliendo "Juego" en su sublugar): su GameId siempre es este.
    if gid == 10773168221 then return "Shred A Billion" end
    local byPlace = scriptsList.detectPlaces and scriptsList.detectPlaces[game.PlaceId or 0]
    if byPlace then return byPlace end
    if gid ~= 0 and scriptsList.detectUniverses then
        local byUniverse = scriptsList.detectUniverses[gid]
            or scriptsList.detectUniverses[tostring(gid)]
        if byUniverse then return byUniverse end
    end
    if gid ~= 0 and scriptsList.gameIcons then
        for rowName, universeId in pairs(scriptsList.gameIcons) do
            if tonumber(universeId) == gid then return rowName end
        end
    end
    if gname then
        local byName = scriptsList.detectRowByName(gname)
        if byName then return byName end
        local generic = scriptsList.normDetectName(gname)
        if (generic == "juego" or generic == "game")
            and scriptsList.detectShredSignature() then
            return "Shred A Billion"
        end
    end
    return nil
end

-- Funciones de los scripts (una por nombre en scriptsList, solo si NO
-- tienen "url" arriba)
local scriptFuncs = {}

-- Estado de cada script (true = prendido)
local running = {}
-- Favoritos (por nombre)
local favorites = {}
-- Vista actual: "Inicio", "Scripts", "Juegos", "Favoritos", "Sugerencias", "Info"
local currentView = "Inicio"
-- Texto de busqueda
local searchText = ""

-- ============ DATOS DEL USUARIO (se guardan en archivo) ============
-- Se guarda: primera vez que uso el hub, scripts ejecutados y favoritos.
-- El archivo vive en el executor (Delta): StarBabyHub/userdata.json
-- Todo va en pcall: si el executor no deja guardar archivos, el hub
-- sigue jalando, solo que los datos no se guardan al cerrar.
local DATA_FOLDER = "StarBabyHub"
local DATA_FILE = DATA_FOLDER .. "/userdata.json"
local userData = { firstUse = os.time(), executed = 0, ownerPassHash = nil, key = nil, keyFirstUse = nil, welcomeUsed = false, keyRemaining = nil, keyValidatedAt = nil, keyPermanent = false, counted = false, lang = "es", theme = "starlight", onboardingDone = true }

local function favoritesArray()
    local t = {}
    for name, v in pairs(favorites) do
        if v then table.insert(t, name) end
    end
    return t
end

local function favoritesCount()
    local n = 0
    for _, v in pairs(favorites) do
        if v then n = n + 1 end
    end
    return n
end

local function saveUserData()
    pcall(function()
        if makefolder and isfolder and not isfolder(DATA_FOLDER) then
            makefolder(DATA_FOLDER)
        end
        local data = {
            userId = player.UserId,
            firstUse = userData.firstUse,
            executed = userData.executed,
            favorites = favoritesArray(),
            ownerPassHash = userData.ownerPassHash,
            key = userData.key,
            keyFirstUse = userData.keyFirstUse,
            welcomeUsed = userData.welcomeUsed,
            keyRemaining = userData.keyRemaining,
            keyValidatedAt = userData.keyValidatedAt,
            keyPermanent = userData.keyPermanent,
            counted = userData.counted,
            lang = userData.lang,
            theme = userData.theme,
            onboardingDone = userData.onboardingDone,
        }
        writefile(DATA_FILE, HttpService:JSONEncode(data))
    end)
end

local function loadUserData()
    local ok, content = pcall(function() return readfile(DATA_FILE) end)
    if ok and content and content ~= "" then
        local ok2, data = pcall(function() return HttpService:JSONDecode(content) end)
        if ok2 and type(data) == "table" and data.userId == player.UserId then
            userData.firstUse = data.firstUse or os.time()
            userData.executed = data.executed or 0
            userData.ownerPassHash = data.ownerPassHash
            userData.key = data.key
            userData.keyFirstUse = data.keyFirstUse
            userData.welcomeUsed = data.welcomeUsed or false
            userData.keyRemaining = data.keyRemaining
            userData.keyValidatedAt = data.keyValidatedAt
            userData.keyPermanent = data.keyPermanent == true
            userData.counted = data.counted or false
            userData.theme = type(data.theme) == "string" and data.theme or "starlight"
            userData.onboardingDone = data.onboardingDone == true
            if data.lang == "es" or data.lang == "en" or data.lang == "pt" then
                userData.lang = data.lang
            else
                userData.lang = "es"
            end
            if type(data.favorites) == "table" then
                for _, name in ipairs(data.favorites) do
                    favorites[name] = true
                end
            end
            return
        end
    end
    -- Usuario nuevo (o no hay archivo): la primera vez es ahora
    userData.firstUse = os.time()
    userData.executed = 0
    userData.ownerPassHash = nil
    userData.key = nil
    userData.keyFirstUse = nil
    userData.welcomeUsed = false
    userData.keyRemaining = nil
    userData.keyValidatedAt = nil
    userData.keyPermanent = false
    userData.counted = false
    userData.lang = "es"
    userData.theme = "starlight"
    userData.onboardingDone = true
    saveUserData()
end

loadUserData()

-- ===== PLANTILLA NUEVA estilo Moondiety (Brandon 2027-01-02, video completo) =====
-- Vino/rojo, sidebar inset, cards y botones rojos, 12 themes.
-- Primera vez con esta plantilla: Crimson + bienvenida otra vez.
if not userData.moonTemplateV2 then userData.moonTemplateV2=true; userData.theme="crimson"; userData.onboardingDone=false; saveUserData() end
scriptsList.themes = {
    {id="crimson", name="Crimson", accent=Color3.fromRGB(237,28,64), bg=Color3.fromRGB(62,10,24), bg2=Color3.fromRGB(28,6,16), card=Color3.fromRGB(52,14,28), side=Color3.fromRGB(20,7,11)},
    {id="girly", name="Girly", accent=Color3.fromRGB(236,72,153), bg=Color3.fromRGB(62,12,40), bg2=Color3.fromRGB(28,7,22), card=Color3.fromRGB(52,16,40), side=Color3.fromRGB(20,8,16)},
    {id="nebula", name="Nebula", accent=Color3.fromRGB(147,51,234), bg=Color3.fromRGB(42,14,72), bg2=Color3.fromRGB(18,8,38), card=Color3.fromRGB(40,18,66), side=Color3.fromRGB(14,8,26)},
    {id="celestial", name="Celestial", accent=Color3.fromRGB(59,130,246), bg=Color3.fromRGB(12,32,68), bg2=Color3.fromRGB(7,16,38), card=Color3.fromRGB(16,36,70), side=Color3.fromRGB(8,14,28)},
    {id="frosty", name="Frosty", darkText=true, accent=Color3.fromRGB(125,211,252), bg=Color3.fromRGB(18,42,62), bg2=Color3.fromRGB(9,22,36), card=Color3.fromRGB(20,44,64), side=Color3.fromRGB(9,18,26)},
    {id="cyberpunk", name="Cyberpunk", darkText=true, accent=Color3.fromRGB(45,212,191), bg=Color3.fromRGB(8,52,52), bg2=Color3.fromRGB(5,28,30), card=Color3.fromRGB(10,52,52), side=Color3.fromRGB(6,20,20)},
    {id="aurora", name="Aurora", darkText=true, accent=Color3.fromRGB(74,222,128), bg=Color3.fromRGB(10,52,30), bg2=Color3.fromRGB(6,28,18), card=Color3.fromRGB(12,50,32), side=Color3.fromRGB(7,20,13)},
    {id="solar", name="Solar", darkText=true, accent=Color3.fromRGB(250,204,21), bg=Color3.fromRGB(62,48,8), bg2=Color3.fromRGB(32,24,6), card=Color3.fromRGB(58,46,12), side=Color3.fromRGB(22,17,7)},
    {id="abyss", name="Abyss", accent=Color3.fromRGB(99,102,241), bg=Color3.fromRGB(24,24,66), bg2=Color3.fromRGB(12,12,36), card=Color3.fromRGB(26,26,62), side=Color3.fromRGB(11,11,26)},
    {id="starlight", name="Starlight", darkText=true, accent=Color3.fromRGB(245,245,245), bg=Color3.fromRGB(38,38,42), bg2=Color3.fromRGB(16,16,18), card=Color3.fromRGB(36,36,40), side=Color3.fromRGB(13,13,15)},
    {id="eclipse", name="Eclipse", accent=Color3.fromRGB(161,161,170), bg=Color3.fromRGB(30,30,34), bg2=Color3.fromRGB(13,13,15), card=Color3.fromRGB(30,30,34), side=Color3.fromRGB(11,11,13)},
    {id="sunset", name="Sunset", accent=Color3.fromRGB(249,115,22), bg=Color3.fromRGB(66,28,10), bg2=Color3.fromRGB(34,14,7), card=Color3.fromRGB(60,28,14), side=Color3.fromRGB(24,11,7)},
}
scriptsList.theme = function()
    for _, t in ipairs(scriptsList.themes) do
        if t.id == userData.theme then return t end
    end
    return scriptsList.themes[1]
end

-- ============================================================
-- IDIOMAS (ES/EN/PT): todos los textos de la interfaz viven en LANGS
-- y T(k) devuelve el texto en el idioma guardado (userData.lang).
-- El idioma se guarda en userdata.json; si falta o es invalido, es "es".
scriptsList.LANGS = {
    es = {
        nav_inicio = "Inicio", nav_scripts = "Scripts", nav_juegos = "Juegos",
        nav_favoritos = "Favoritos", nav_sugerencias = "Sugerencias", nav_chat = "Chat", nav_info = "Info",
        view_Inicio_t = "INICIO", view_Inicio_s = "Información del usuario",
        view_Scripts_t = "SCRIPTS", view_Scripts_s = "Scripts disponibles",
        sae_only = "Solo para Steal an Egg",
        view_Juegos_t = "JUEGOS", view_Juegos_s = "Scripts para otros juegos",
        view_Favoritos_t = "FAVORITOS", view_Favoritos_s = "Mis favoritos",
        view_Sugerencias_t = "SUGERENCIAS", view_Sugerencias_s = "Envía tus ideas y reportes",
        view_Chat_t = "CHAT", view_Chat_s = "Chat en vivo con la comunidad",
        view_Info_t = "INFO", view_Info_s = "Acerca de STAR BABY",
        search_ph = "Buscar",
        empty_noscripts = "Sin scripts todavia.",
        empty_nofav = "Todavía no tienes scripts favoritos",
        empty_nogames = "Sin juegos todavia.",
        empty_noscripts_add = "Sin scripts todavia.\nPasame el script + nombre y lo agrego.",
        empty_noresults = "No se encontró ningún script.\nPrueba con otro nombre.",
        btn_run = "▶ Ejecutar", btn_open = "Abierto", btn_stop = "■ Detener", btn_report = "Reportar", report_text = "No funciona: ", report_done = "Reportado", report_title = "Reportar: ", report_ph = "¿Qué no jala? Escríbelo aquí...", report_send = "ENVIAR", report_cancel = "Cancelar",
        badge_nokey = "SIN KEY", badge_new = "NUEVO",
        online = "EN LÍNEA", key_expired = "KEY EXPIRADA", key_perm = "PERMANENTE",
        home_title = "★ INFORMACIÓN DEL USUARIO", home_since = "Desde: ", event_tag = "★ EVENTO • HOY", event_date = "Sáb 5 dic • ", count_left = "Faltan ", count_live = "¡Ya empezó!", admin_tag = "★ PRÓXIMO EVENTO", admin_date = "Sáb 19 dic",
        home_exec = "EJECUTADOS", home_fav = "FAVORITOS", home_sug = "SUGERENCIAS",
        sugg_cat = "Categoría", sugg_yours = "Tu sugerencia",
        sugg_send = "ENVIAR SUGERENCIA", sugg_mine = "MIS SUGERENCIAS",
        sugg_none = "Aún no has enviado sugerencias.",
        sugg_help = "¿Un script no jala? Cierra el hub y vuelve a ejecutarlo. Ayuda: Discord discord.gg/GyNWxNBJCV",
        sugg_privacy = "Al enviar, se comparte tu nombre de usuario de Roblox en nuestro Discord. Tu ID de Roblox solo se usa para contar usuarios en línea.",
        sugg_write_first = "Escribe tu sugerencia antes de enviarla.",
        sugg_too_long = "Tu sugerencia es muy larga (máx. 500 caracteres).",
        sugg_sent = "¡Sugerencia enviada! Gracias por tu idea.",
        sugg_saved = "Guardada. Se enviará cuando haya conexión con Discord.",
        info_page = "Página", info_copy_page = "Copiar link de la pagina", info_copy_discord = "Copiar Discord",
        info_copied = "¡Copiado!", info_nocopy = "No se pudo copiar",
        info_status = "Estado: Online", info_scripts = "Scripts: ",
        upd_title = "★ ¡HAY UNA VERSIÓN NUEVA! ★",
        upd_msg = "Estás usando la versión v%d y ya salió la v%d. Esta versión ya no funciona, así que la desactivamos para que nadie tenga problemas.\n\nLa versión más nueva ya está en nuestro Discord. Entra, agarra el hub nuevo y en un minuto ya estás de vuelta.\n\nCopia el link de abajo, ábrelo en tu navegador y vuelve a entrar al juego. Si lo pegas en el chat de Roblox te lo van a filtrar, así que usa el navegador.",
        upd_copy = "Copiar link de Discord",
        upd_copied = "¡Copiado! Únete a nuestro Discord", upd_close = "Cerrar",
        key_sub = "Pon tu key para entrar al hub",
        key_ph = "Ingresa tu key...", key_enter = "Continuar",
        key_getkey = "Obtener Key", key_joindiscord = "Unirse a Discord",
        key_game = "Juego:", key_supported = "Compatible", key_hubonly = "Hub",
        key_discord = "ÚNETE A NUESTRO DISCORD",
        key_discord_sub = "Escribe key en #consigue-tu-key, te dura 24 horas",
        key_trust = "100% Seguro  |  Scripts Actualizados  |  Compatible con Movil",
        key_join = "Únete a nuestro Discord: ",
        key_welcome_used = "Esta key de bienvenida ya la usaste, consigue una en Discord escribiendo key en #consigue-tu-key.",
        key_wrong = "Key incorrecta, revisa y prueba otra vez.",
        reset_data = "Restablecer mis datos", reset_done = "¡Datos restablecidos!",
        comm_sub = "Unete a nuestro servidor",
        cat_new_idea = "Nueva idea", cat_new_script = "Nuevo script",
        cat_new_feature = "Nueva función", cat_report = "Reportar error",
        sugg_ph = "Escribe tu idea, el script que quieres o el error que encontraste...",
        chat_ph = "Escribe un mensaje...", chat_send = "ENVIAR", chat_sent = "¡Enviado!", chat_empty = "Aún no hay mensajes. ¡Sé el primero en escribir!", chat_error = "No se pudo enviar, intenta de nuevo.",
        status_pending = "PENDIENTE", status_sent = "ENVIADA",
        info_version = "Versión", info_state = "Estado", info_scripts_row = "Scripts",
    },
    en = {
        nav_inicio = "Home", nav_scripts = "Scripts", nav_juegos = "Games",
        nav_favoritos = "Favorites", nav_sugerencias = "Suggestions", nav_chat = "Chat", nav_info = "Info",
        view_Inicio_t = "HOME", view_Inicio_s = "User information",
        view_Scripts_t = "SCRIPTS", view_Scripts_s = "Available scripts",
        sae_only = "Only for Steal an Egg",
        view_Juegos_t = "GAMES", view_Juegos_s = "Scripts for other games",
        view_Favoritos_t = "FAVORITES", view_Favoritos_s = "My favorites",
        view_Sugerencias_t = "SUGGESTIONS", view_Sugerencias_s = "Send your ideas and reports",
        view_Chat_t = "CHAT", view_Chat_s = "Live chat with the community",
        view_Info_t = "INFO", view_Info_s = "About STAR BABY",
        search_ph = "Search",
        empty_noscripts = "No scripts yet.",
        empty_nofav = "You don't have favorite scripts yet",
        empty_nogames = "No games yet.",
        empty_noscripts_add = "No scripts yet.\nSend me the script + name and I'll add it.",
        empty_noresults = "No script found.\nTry another name.",
        btn_run = "▶ Run", btn_open = "Open", btn_stop = "■ Stop", btn_report = "Report", report_text = "Not working: ", report_done = "Reported", report_title = "Report: ", report_ph = "What is not working? Write it here...", report_send = "SEND", report_cancel = "Cancel",
        badge_nokey = "NO KEY", badge_new = "NEW",
        online = "ONLINE", key_expired = "KEY EXPIRED", key_perm = "PERMANENT",
        home_title = "★ USER INFORMATION", home_since = "Since: ", event_tag = "★ EVENT • TODAY", event_date = "Sat Dec 5 • ", count_left = "Starts in ", count_live = "Live now!", admin_tag = "★ NEXT EVENT", admin_date = "Sat Dec 19",
        home_exec = "RUN", home_fav = "FAVORITES", home_sug = "SUGGESTIONS",
        sugg_cat = "Category", sugg_yours = "Your suggestion",
        sugg_send = "SEND SUGGESTION", sugg_mine = "MY SUGGESTIONS",
        sugg_none = "You haven't sent any suggestions yet.",
        sugg_help = "A script not working? Close the hub and run it again. Help: Discord discord.gg/GyNWxNBJCV",
        sugg_privacy = "When you send, your Roblox username is shared in our Discord. Your Roblox ID is only used to count users online.",
        sugg_write_first = "Write your suggestion before sending it.",
        sugg_too_long = "Your suggestion is too long (max 500 characters).",
        sugg_sent = "Suggestion sent! Thanks for your idea.",
        sugg_saved = "Saved. It will be sent when there's a connection to Discord.",
        info_page = "Page", info_copy_page = "Copy page link", info_copy_discord = "Copy Discord",
        info_copied = "Copied!", info_nocopy = "Couldn't copy",
        info_status = "Status: Online", info_scripts = "Scripts: ",
        upd_title = "★ THERE'S A NEW VERSION! ★",
        upd_msg = "You're using version v%d and v%d is already out. This version no longer works, so we disabled it to keep everyone safe.\n\nThe latest version is already in our Discord. Join, grab the new hub and you're back in within a minute.\n\nCopy the link below, open it in your browser, and rejoin the game. If you paste it into Roblox chat it will be filtered, so use a browser.",
        upd_copy = "Copy Discord link",
        upd_copied = "Copied! Join our Discord", upd_close = "Close",
        key_sub = "Enter your key to access the hub",
        key_ph = "Enter your key...", key_enter = "Continue",
        key_getkey = "Get Key", key_joindiscord = "Join Discord",
        key_game = "Game:", key_supported = "Supported", key_hubonly = "Hub",
        key_discord = "JOIN OUR DISCORD",
        key_discord_sub = "Type key in #consigue-tu-key, it lasts 24 hours",
        key_trust = "100% Safe  |  Updated Scripts  |  Mobile Compatible",
        key_join = "Join our Discord: ",
        key_welcome_used = "You already used this welcome key, get one on Discord by typing key in #consigue-tu-key.",
        key_wrong = "Wrong key, check and try again.",
        reset_data = "Reset my data", reset_done = "Data reset!",
        comm_sub = "Join our server",
        cat_new_idea = "New idea", cat_new_script = "New script",
        cat_new_feature = "New feature", cat_report = "Report bug",
        sugg_ph = "Write your idea, the script you want, or the error you found...",
        chat_ph = "Write a message...", chat_send = "SEND", chat_sent = "Sent!", chat_empty = "No messages yet. Be the first to write!", chat_error = "Couldn't send, try again.",
        status_pending = "PENDING", status_sent = "SENT",
        info_version = "Version", info_state = "Status", info_scripts_row = "Scripts",
    },
    pt = {
        nav_inicio = "Início", nav_scripts = "Scripts", nav_juegos = "Jogos",
        nav_favoritos = "Favoritos", nav_sugerencias = "Sugestões", nav_chat = "Chat", nav_info = "Info",
        view_Inicio_t = "INÍCIO", view_Inicio_s = "Informações do usuário",
        view_Scripts_t = "SCRIPTS", view_Scripts_s = "Scripts disponíveis",
        sae_only = "Somente para Steal an Egg",
        view_Juegos_t = "JOGOS", view_Juegos_s = "Scripts para outros jogos",
        view_Favoritos_t = "FAVORITOS", view_Favoritos_s = "Meus favoritos",
        view_Sugerencias_t = "SUGESTÕES", view_Sugerencias_s = "Envie suas ideias e denúncias",
        view_Chat_t = "CHAT", view_Chat_s = "Chat ao vivo com a comunidade",
        view_Info_t = "INFO", view_Info_s = "Sobre STAR BABY",
        search_ph = "Buscar",
        empty_noscripts = "Sem scripts ainda.",
        empty_nofav = "Você ainda não tem scripts favoritos",
        empty_nogames = "Sem jogos ainda.",
        empty_noscripts_add = "Sem scripts ainda.\nMe mande o script + nome e eu adiciono.",
        empty_noresults = "Nenhum script encontrado.\nTente outro nome.",
        btn_run = "▶ Executar", btn_open = "Aberto", btn_stop = "■ Parar", btn_report = "Reportar", report_text = "Não funciona: ", report_done = "Reportado", report_title = "Reportar: ", report_ph = "O que não funciona? Escreva aqui...", report_send = "ENVIAR", report_cancel = "Cancelar",
        badge_nokey = "SEM CHAVE", badge_new = "NOVO",
        online = "ONLINE", key_expired = "CHAVE EXPIRADA", key_perm = "PERMANENTE",
        home_title = "★ INFORMAÇÕES DO USUÁRIO", home_since = "Desde: ", event_tag = "★ EVENTO • HOJE", event_date = "Sáb 5 dez • ", count_left = "Faltam ", count_live = "Já começou!", admin_tag = "★ PRÓXIMO EVENTO", admin_date = "Sáb 19 dez",
        home_exec = "EXECUTADOS", home_fav = "FAVORITOS", home_sug = "SUGESTÕES",
        sugg_cat = "Categoria", sugg_yours = "Sua sugestão",
        sugg_send = "ENVIAR SUGESTÃO", sugg_mine = "MINHAS SUGESTÕES",
        sugg_none = "Você ainda não enviou sugestões.",
        sugg_help = "Um script não funciona? Feche o hub e execute novamente. Ajuda: Discord discord.gg/GyNWxNBJCV",
        sugg_privacy = "Ao enviar, seu nome de usuário do Roblox é compartilhado em nosso Discord. Seu ID do Roblox só é usado para contar usuários online.",
        sugg_write_first = "Escreva sua sugestão antes de enviar.",
        sugg_too_long = "Sua sugestão é muito longa (máx. 500 caracteres).",
        sugg_sent = "Sugestão enviada! Obrigado pela sua ideia.",
        sugg_saved = "Salva. Será enviada quando houver conexão com o Discord.",
        info_page = "Página", info_copy_page = "Copiar link da página", info_copy_discord = "Copiar Discord",
        info_copied = "Copiado!", info_nocopy = "Não foi possível copiar",
        info_status = "Estado: Online", info_scripts = "Scripts: ",
        upd_title = "★ HÁ UMA NOVA VERSÃO! ★",
        upd_msg = "Você está usando a versão v%d e a v%d já saiu. Esta versão não funciona mais, então a desativamos para ninguém ter problemas.\n\nA versão mais nova já está no nosso Discord. Entre, pegue o hub novo e em um minuto você já está de volta.\n\nCopie o link abaixo, abra no seu navegador e volte a entrar no jogo. Se colar no chat do Roblox ele será filtrado, então use o navegador.",
        upd_copy = "Copiar link do Discord",
        upd_copied = "Copiado! Entre no nosso Discord", upd_close = "Fechar",
        key_sub = "Digite sua chave para entrar no hub",
        key_ph = "Digite sua chave...", key_enter = "Continuar",
        key_getkey = "Obter Chave", key_joindiscord = "Entrar no Discord",
        key_game = "Jogo:", key_supported = "Suportado", key_hubonly = "Hub",
        key_discord = "ENTRE NO NOSSO DISCORD",
        key_discord_sub = "Digite key em #consigue-tu-key, dura 24 horas",
        key_trust = "100% Seguro  |  Scripts Atualizados  |  Compativel com Celular",
        key_join = "Entre no nosso Discord: ",
        key_welcome_used = "Você já usou esta chave de boas-vindas, pegue uma no Discord digitando key em #consigue-tu-key.",
        key_wrong = "Chave incorreta, confira e tente novamente.",
        reset_data = "Redefinir meus dados", reset_done = "Dados redefinidos!",
        comm_sub = "Entre no nosso servidor",
        cat_new_idea = "Nova ideia", cat_new_script = "Novo script",
        cat_new_feature = "Nova função", cat_report = "Reportar erro",
        sugg_ph = "Escreva sua ideia, o script que você quer ou o erro que encontrou...",
        chat_ph = "Escreva uma mensagem...", chat_send = "ENVIAR", chat_sent = "Enviado!", chat_empty = "Ainda não há mensagens. Seja o primeiro a escrever!", chat_error = "Não foi possível enviar, tente novamente.",
        status_pending = "PENDENTE", status_sent = "ENVIADA",
        info_version = "Versão", info_state = "Estado", info_scripts_row = "Scripts",
    },
}

local function T(k)
    local lang = userData.lang or "es"
    local t = scriptsList.LANGS[lang]
    if t and t[k] then
        return t[k]
    end
    local es = scriptsList.LANGS.es
    if es and es[k] then
        return es[k]
    end
    return k
end

-- Traduce la descripcion de una fila (info.desc): las descripciones
-- mezclan terminos de juego en ingles (Auto Steal, ESP, Fly, God Mode:
-- asi los conocen los jugadores en todos los idiomas, no se traducen)
-- con palabras en espanol ("y mas.", "para", "Invisibilidad",
-- "Steal por valor"). En espanol se deja tal cual; en ingles y
-- portugues se traducen solo esas palabras. Las filas se reconstruyen
-- con refreshList(), asi que al cambiar de idioma se actualizan solas.
scriptsList.translateDesc = function(desc)
    local lang = userData.lang or "es"
    if lang == "es" then
        -- Las descripciones se guardan en ingles: traducir los nombres
        -- de funciones a espanol. Frases largas primero (p. ej.
        -- "Auto Steal Eggs" antes que "Auto Steal", para no partirlas).
        desc = string.gsub(desc, "Auto Steal Eggs", "Robo de Huevos Automático")
        desc = string.gsub(desc, "Advanced Money ESP", "ESP de Dinero Avanzado")
        desc = string.gsub(desc, "Perfect Auto Throw", "Lanzamiento Automático Perfecto")
        desc = string.gsub(desc, "Auto Upgrade Base", "Mejora de Base Automática")
        desc = string.gsub(desc, "Auto Steal", "Robo Automático")
        desc = string.gsub(desc, "Instant Steal", "Robo Instantáneo")
        desc = string.gsub(desc, "Instant Snipe", "Francotirador Instantáneo")
        desc = string.gsub(desc, "Egg Sniper", "Francotirador de Huevos")
        desc = string.gsub(desc, "Botting Mode", "Modo Bot")
        desc = string.gsub(desc, "Auto Hatch", "Eclosión Automática")
        desc = string.gsub(desc, "Auto Farm", "Granja Automática")
        desc = string.gsub(desc, "Auto Place", "Colocación Automática")
        desc = string.gsub(desc, "God Mode", "Modo Dios")
        desc = string.gsub(desc, "Auto Claim", "Reclamo Automático")
        desc = string.gsub(desc, "Auto Train", "Entrenamiento Automático")
        desc = string.gsub(desc, "Combat", "Combate")
        desc = string.gsub(desc, "Match Bot", "Bot de Partidas")
        desc = string.gsub(desc, "Fly", "Vuelo")
        desc = string.gsub(desc, "Troll", "Trolleo")
        desc = string.gsub(desc, "Autogen", "Generación Automática")
        desc = string.gsub(desc, "Anim Changer", "Cambiador de Animaciones")
        desc = string.gsub(desc, "Auto Win", "Victoria Automática")
        desc = string.gsub(desc, "Auto Races", "Carreras Automáticas")
        desc = string.gsub(desc, "Level Farm", "Farmeo de Nivel")
        desc = string.gsub(desc, "Auto Rank", "Rango Automático")
        desc = string.gsub(desc, "Rift", "Grieta")
        desc = string.gsub(desc, "Steal por valor", "Robo por valor")
        desc = string.gsub(desc, "Fuse", "Fusión")
        desc = string.gsub(desc, "y mas%.", "y más.")
        return desc
    end
    if lang == "en" then
        desc = string.gsub(desc, "Vida de calle: roba bancos, pelea por territorios y compra carros exóticos%.", "Street life: rob banks, fight for turf and buy exotic cars.")
        desc = string.gsub(desc, "Haz caballitos en moto y bici por la ciudad y arma combos para ganar cash%.", "Pull wheelies on bikes around the city and chain combos to earn cash.")
        desc = string.gsub(desc, "Auto Farm: recolecta mascotas solo, camina hasta ellas y las recoge con E %(Gold, Diamond, Rainbow%)%.", "Auto Farm: collects pets on its own, walks to them and picks them up with E (Gold, Diamond, Rainbow).")
        desc = string.gsub(desc, "Auto Steal: roba los mejores brainrots solo, bloquea tu base y evita trampas%.", "Auto Steal: steals the best brainrots on its own, locks your base and avoids traps.")
        desc = string.gsub(desc, "Silent Aim, Auto Farm, ESP y desbloquea todos los carros%.", "Silent Aim, Auto Farm, ESP and unlocks all cars.")
        desc = string.gsub(desc, "y mas%.", "and more.")
        desc = string.gsub(desc, "Invisibilidad", "Invisibility")
        desc = string.gsub(desc, "Steal por valor", "Steal by value")
        desc = string.gsub(desc, " para ", " for ")
        desc = string.gsub(desc, "Roba huevos de criaturas dormidas", "Steal eggs from sleeping creatures")
        desc = string.gsub(desc, " y escapa trepando paredes con tus brazos de araña%.", " and escape by climbing walls with your spider arms.")
        return desc
    end
    desc = string.gsub(desc, "Vida de calle: roba bancos, pelea por territorios y compra carros exóticos%.", "Vida na rua: roube bancos, lute por territórios e compre carros exóticos.")
    desc = string.gsub(desc, "Haz caballitos en moto y bici por la ciudad y arma combos para ganar cash%.", "Empine motos e bicicletas pela cidade e faça combos para ganhar dinheiro.")
    desc = string.gsub(desc, "Duelos de cuchillo contra pistola, 1v1 a 4v4%. Elimina al otro equipo para ganar%.", "Duelos de faca contra revólver, 1v1 a 4v4. Elimine o outro time para vencer.")
    desc = string.gsub(desc, "Auto Farm: recolecta mascotas solo, camina hasta ellas y las recoge con E %(Gold, Diamond, Rainbow%)%.", "Auto Farm: coleta mascotes sozinho, caminha até elas e as recolhe com E (Gold, Diamond, Rainbow).")
    desc = string.gsub(desc, "Auto Steal: roba los mejores brainrots solo, bloquea tu base y evita trampas%.", "Auto Steal: rouba os melhores brainrots sozinho, bloqueia sua base e evita armadilhas.")
    desc = string.gsub(desc, "Silent Aim, Auto Farm, ESP y desbloquea todos los carros%.", "Silent Aim, Auto Farm, ESP e desbloqueia todos os carros.")
    desc = string.gsub(desc, "y mas%.", "e mais.")
    desc = string.gsub(desc, "Invisibilidad", "Invisibilidade")
    desc = string.gsub(desc, "Roba huevos de criaturas dormidas", "Roube ovos de criaturas adormecidas")
    desc = string.gsub(desc, " y escapa trepando paredes con tus brazos de araña%.", " e escape escalando paredes com seus braços de aranha.")
    -- Mismas funciones que en espanol, en portugues. Frases largas
    -- primero ("Auto Steal Eggs" antes que "Auto Steal").
    desc = string.gsub(desc, "Auto Steal Eggs", "Roubo de Ovos Automático")
    desc = string.gsub(desc, "Advanced Money ESP", "ESP de Dinheiro Avançado")
    desc = string.gsub(desc, "Perfect Auto Throw", "Arremesso Automático Perfeito")
    desc = string.gsub(desc, "Auto Upgrade Base", "Melhoria de Base Automática")
    desc = string.gsub(desc, "Auto Steal", "Roubo Automático")
    desc = string.gsub(desc, "Instant Steal", "Roubo Instantâneo")
    desc = string.gsub(desc, "Instant Snipe", "Atirador Instantâneo")
    desc = string.gsub(desc, "Egg Sniper", "Atirador de Ovos")
    desc = string.gsub(desc, "Botting Mode", "Modo Bot")
    desc = string.gsub(desc, "Auto Hatch", "Eclosão Automática")
    desc = string.gsub(desc, "Auto Farm", "Fazenda Automática")
    desc = string.gsub(desc, "Auto Place", "Posicionamento Automático")
    desc = string.gsub(desc, "God Mode", "Modo Deus")
    desc = string.gsub(desc, "Auto Claim", "Resgate Automático")
    desc = string.gsub(desc, "Auto Train", "Treinamento Automático")
    desc = string.gsub(desc, "Combat", "Combate")
    desc = string.gsub(desc, "Match Bot", "Bot de Partidas")
    desc = string.gsub(desc, "Fly", "Voo")
    desc = string.gsub(desc, "Troll", "Trollagem")
    desc = string.gsub(desc, "Autogen", "Geração Automática")
    desc = string.gsub(desc, "Anim Changer", "Trocador de Animações")
    desc = string.gsub(desc, "Auto Win", "Vitória Automática")
    desc = string.gsub(desc, "Auto Races", "Corridas Automáticas")
    desc = string.gsub(desc, "Level Farm", "Farm de Nível")
    desc = string.gsub(desc, "Auto Rank", "Rank Automático")
    desc = string.gsub(desc, "Rift", "Fenda")
    desc = string.gsub(desc, "Steal por valor", "Roubo por valor")
    desc = string.gsub(desc, "Fuse", "Fusão")
    return desc
end

-- Nombres de juegos en espanol/portugues (solo Juegos: los nombres de
-- Scripts son marcas de hubs y no se traducen). La clave interna sigue
-- siendo info.name (en ingles) para favoritos, busqueda y ejecucion;
-- solo se traduce lo que se muestra. Fisch, Evade y Brookhaven RP no
-- estan aqui: son el nombre propio del juego y se quedan igual.
scriptsList.GAME_NAMES = {
    ["Feed A Mosquito"] = {es = "Alimenta un Mosquito", pt = "Alimenta un Mosquito"},
    ["Land or Die!"] = {es = "Aterriza o Muere", pt = "Aterriza o Muere"},
    ["Drain the Lake"] = {es = "Drena el Lago", pt = "Drena el Lago"},
    ["Grow a Garden 2"] = {es = "Cultiva un Jardin 2", pt = "Cultiva un Jardin 2"},
    ["Plants vs Brainrots"] = {es = "Plantas vs Brainrots", pt = "Plantas vs Brainrots"},
    ["Find The Anomaly"] = {es = "Encuentra la Anomalia", pt = "Encuentra la Anomalia"},
    ["Destroy Planets for Powers!"] = {es = "Destruye Planetas por Poderes", pt = "Destruye Planetas por Poderes"},
    ["OpenCraft"] = {es = "OpenCraft", pt = "OpenCraft"},
    ["100 Miles Down the River"] = {es = "100 Millas Rio Abajo", pt = "100 Milhas Rio Abaixo"},
    ["Super Power Training Simulator"] = {es = "Simulador de Entrenamiento de Superpoderes", pt = "Simulador de Treino de Superpoderes"},
    ["Throw a Seed"] = {es = "Lanza una Semilla", pt = "Jogue uma Semente"},
    ["Ability Arena"] = {es = "Arena de Habilidades", pt = "Arena de Habilidades"},
    ["Build the Pyramid!"] = {es = "Construye la Piramide", pt = "Construa a Piramide"},
    ["Road to Area 51"] = {es = "Camino al Area 51", pt = "Caminho para a Area 51"},
    ["Hyper Realistic Ragdoll"] = {es = "Muneco hiperrealista", pt = "Boneco hiper-realista"},
    ["Build an AI"] = {es = "Construye una IA", pt = "Construa uma IA"},
    ["Volleyball Legends"] = {es = "Leyendas del voleibol", pt = "Lendas do volei"},
    ["Catalog Avatar Creator"] = {es = "Creador de avatar de catalogo", pt = "Criador de avatar do catalogo"},
    ["Practical Basketball"] = {es = "Baloncesto practico", pt = "Basquete pratico"},
    ["Ragdoll Soccer"] = {es = "Futbol muneco", pt = "Futebol boneco"},
    ["untitled monkey game"] = {es = "Juego del mono", pt = "Jogo do macaco"},
    ["Steal an Anime Pack"] = {es = "Roba un paquete de anime", pt = "Roube um pacote de anime"},
    ["DON'T TRUST YOUR FRIENDS"] = {es = "No confies en tus amigos", pt = "Nao confie nos seus amigos"},
    ["LifeTogether RP"] = {es = "Vida juntos RP", pt = "Vida juntos RP"},
    ["Half Punch"] = {es = "Medio punetazo", pt = "Meio soco"},
    ["Huss Valley"] = {es = "Valle Huss", pt = "Vale Huss"},
    ["Build a Bakery"] = {es = "Construye una panaderia", pt = "Construa uma padaria"},
    ["Clean a Pool!"] = {es = "Limpia una piscina", pt = "Limpe uma piscina"},
    ["The Forge"] = {es = "La forja", pt = "A forja"},
    ["Violence District"] = {es = "Distrito de violencia", pt = "Distrito da violencia"},
    ["Voxel Wars"] = {es = "Guerras voxel", pt = "Guerras voxel"},
    ["Illegal Soccer"] = {es = "Futbol ilegal", pt = "Futebol ilegal"},
    ["Attack on Titan Revolution"] = {es = "Ataque a los titanes revolucion", pt = "Ataque dos titas revolucao"},
    ["Ability Craft"] = {es = "Crea habilidades", pt = "Crie habilidades"},
    ["Squid Game X"] = {es = "Juego del calamar X", pt = "Jogo da lula X"},
    ["Ink Game"] = {es = "Juego del calamar", pt = "Jogo da lula"},
    ["Blue Lock: Rivals"] = {es = "Blue Lock rivales", pt = "Blue Lock rivais"},
    ["RoChess!"] = {es = "Ajedrez RoChess", pt = "Xadrez RoChess"},
    ["Mega Fun Obby"] = {es = "Obby de diversion mega", pt = "Obby de Mega Diversao"},
    ["Slap Battles"] = {es = "Slap Battles", pt = "Batalhas de Bofetadas"},
    ["Westbound"] = {es = "En direccion oeste", pt = "Sentido Oeste"},
    ["Build A Boat For Treasure"] = {es = "Construye un barco para el tesoro", pt = "Construa um barco para o tesouro"},
    ["Your Bizarre Adventure"] = {es = "Tu aventura bizarra", pt = "Sua aventura bizarra"},
    ["Flood Escape 2"] = {es = "Escape de la inundacion 2", pt = "Fuga da inundacao 2"},
    ["FIGHT 999999 NOOBS"] = {es = "Lucha contra 999999 novatos", pt = "Lute contra 999999 novatos"},
    ["Horror One Block [GUNS]"] = {es = "Horror de un bloque [armas]", pt = "Horror de um bloco [armas]"},
    ["Build to Defend Loot"] = {es = "Construye para defender el botin", pt = "Construa para defender o saque"},
    ["Eat 1 Million Cookies"] = {es = "Come 1 millon de galletas", pt = "Coma 1 milhao de biscoitos"},
    ["Knife Ability Test"] = {es = "Prueba de habilidad con cuchillo", pt = "Knife Ability Test"},
    ["Zombie: HyperLoot"] = {es = "Zombi HyperLoot", pt = "Zombie: HyperLoot"},
    ["SHARP: Murderers VS Sheriffs"] = {es = "SHARP Asesinos contra Sheriffs", pt = "SHARP: Murderers VS Sheriffs"},
    ["Sell Lemons"] = {es = "Vende limones", pt = "Sell Lemons"},
    ["Rainbow Friends"] = {es = "Amigos arcoiris", pt = "Rainbow Friends"},
    ["Piano Rhythm Tiles"] = {es = "Piano ritmo", pt = "Piano Rhythm Tiles"},
    ["50 Player Musical Chairs"] = {es = "Sillas musicales 50 jugadores", pt = "50 Player Musical Chairs"},
    ["Click the Flag"] = {es = "Haz clic en la bandera", pt = "Click the Flag"},
    ["Pillar Chase"] = {es = "Persecucion de pilares", pt = "Pillar Chase"},
    ["SNIPER BHOP"] = {es = "Francotirador Bhop", pt = "SNIPER BHOP"},
    ["Cut To Fit"] = {es = "Corte para ajustar", pt = "Cortar para ajustar"},
    ["Color Mix"] = {es = "Mezcla de colores", pt = "Mistura de cores"},
    ["Pull an Animal"] = {es = "Jalar un animal", pt = "Puxar um animal"},
    ["Eat Tiramisu!"] = {es = "Come tiramisu", pt = "Coma tiramisu"},
    ["Knife For Animals"] = {es = "Cuchillo para animales", pt = "Faca para animais"},
    ["Climb the Creepypasta Tower"] = {es = "Escala la Torre de Creepypastas", pt = "Escale a Torre de Creepypastas"},
    ["Shred A Billion"] = {es = "Destruye un billon", pt = "Destrua um bilhao"},
    ["Rancheria, Nuevo Leon"] = {es = "Rancheria, Nuevo Leon", pt = "Rancheria, Nuevo Leon"},
    ["Feed Your Head"] = {es = "Alimenta tu cabeza", pt = "Alimente sua cabeca"},
    ["Dragon Ball Rage"] = {es = "Furia de las Esferas del Dragon", pt = "Furia das Esferas do Dragao"},
    ["BloxNG"] = {es = "BloxNG [Fisica de colision]", pt = "BloxNG [Fisica de colisao]"},
    ["Survive Your Ideas"] = {es = "Sobrevive a tus ideas", pt = "Sobreviva as suas ideias"},
    ["Free Fire Zone (MAX)"] = {es = "Zona de fuego libre (MAXIMA)", pt = "Free Fire Zone (MAX)"},
    ["+1 Speed Keyboard Escape"] = {es = "+1 Velocidad de Escape del Teclado", pt = "+1 Velocidade de Fuga do Teclado"},
    ["Realistic Bike Crashes"] = {es = "Accidentes de bicicleta realistas", pt = "Acidentes de bicicleta realistas"},
    ["Hypershot"] = {es = "Disparo Hiper", pt = "Hypershot"},
    ["+1 Power Fruit Evolution"] = {es = "+1 Evolucion de Fruta de Poder", pt = "+1 Evolucao de Fruta de Poder"},
    ["Kings of the Path"] = {es = "Reyes del Camino", pt = "Reis da Estrada"},
    ["Natural Disaster Survival"] = {es = "Supervivencia de desastres naturales", pt = "Sobrevivencia a desastres naturais"},
    ["Flood a House"] = {es = "Inundar una casa", pt = "Inundar uma casa"},
    ["Huss For Eggs"] = {es = "Huss para huevos", pt = "Huss para Ovos"},
    ["Fish for Secret Animals!"] = {es = "Peces para animales secretos", pt = "Peixes para Animais Secretos"},
    ["Kick a Lucky Block"] = {es = "Patea un bloque de la suerte", pt = "Chute um bloco da sorte"},
    ["Toilet Tower Defense"] = {es = "Defensa de la Torre del Bano", pt = "Defesa da Torre do Banheiro"},
    ["Skibidi Astro Tower Defense"] = {es = "Defensa de la Torre de Skibidi", pt = "Defesa da Torre Skibidi"},
    ["SAB RNG"] = {es = "SAB RNG", pt = "SAB RNG"},
    ["Find A Secret Room"] = {es = "Encuentra una habitacion secreta", pt = "Encontre um quarto secreto"},
    ["CHASING MEMES!"] = {es = "¡Persiguiendo Memes!", pt = "Perseguindo Memes!"},
    ["Keyboard Wars"] = {es = "Guerras de Teclado", pt = "Guerras de Teclado"},
    ["Pixel Blade"] = {es = "Hoja de Pixeles", pt = "Lâmina de Pixels"},
    ["Blade Ball"] = {es = "Bola de Cuchilla", pt = "Bola de Lâmina"},
    ["Throw An Egg Into Space"] = {es = "Lanza un Huevo al Espacio", pt = "Jogue um Ovo no Espaço"},
    ["Melt & Steal an Egg"] = {es = "Derrite y Roba un Huevo", pt = "Derreta e Roube um Ovo"},
    ["Grow Wings!"] = {es = "¡Haz Crecer Alas!", pt = "Faça Crescer Asas!"},
    ["Melt Ice for Dinos"] = {es = "Derrite Hielo para Dinos", pt = "Derreta Gelo para Dinos"},
    ["Throw a Friend for Monsters"] = {es = "Lanza un Amigo a los Monstruos", pt = "Jogue um Amigo para os Monstros"},
    ["Slay and Steal an Egg"] = {es = "Mata y Roba un Huevo", pt = "Mate e Roube um Ovo"},
    ["Chop a Tree and Grow an Egg"] = {es = "Tala un Arbol y Cria un Huevo", pt = "Corte uma Arvore e Crie um Ovo"},
    ["Steal with Spider Arms"] = {es = "Robar con brazos de araña", pt = "Roubar com braços de aranha"},
    ["Snipe For Animals"] = {es = "Francotirador de Animales", pt = "Atirador de Animais"},
    ["RIVALS"] = {es = "RIVALES", pt = "RIVAIS"},
    ["Throw Food For Animals"] = {es = "Lanza Comida a los Animales", pt = "Jogue Comida para Animais"},
    ["Jujutsu Shenanigans"] = {es = "Travesuras de Jujutsu", pt = "Travessuras de Jujutsu"},
    ["Anime Crusaders X"] = {es = "Cruzados de Anime X", pt = "Cruzados de Anime X"},
    ["Dandy's World"] = {es = "El Mundo de Dandy", pt = "O Mundo de Dandy"},
    ["Anime Adventures"] = {es = "Aventuras de Anime", pt = "Aventuras de Anime"},
    ["The Strongest Battlegrounds"] = {es = "Los Campos de Batalla Más Fuertes", pt = "Os Campos de Batalha Mais Fortes"},
    ["Bee Swarm Simulator"] = {es = "Simulador de Enjambre de Abejas", pt = "Simulador de Enxame de Abelhas"},
    ["Forsaken"] = {es = "Abandonados", pt = "Abandonados"},
    ["King Legacy"] = {es = "Legado del Rey", pt = "Legado do Rei"},
    ["Tower of Hell"] = {es = "Torre del Infierno", pt = "Torre do Inferno"},
    ["Driving Empire"] = {es = "Imperio de Conducción", pt = "Império de Direção"},
    ["Dress To Impress"] = {es = "Vístete para Impresionar", pt = "Vista-se para Impressionar"},
    ["Blox Fruits"] = {es = "Frutas Blox", pt = "Frutas Blox"},
    ["Adopt Me"] = {es = "Adóptame", pt = "Adote-me"},
    ["99 Nights in the Forest"] = {es = "99 Noches en el Bosque", pt = "99 Noites na Floresta"},
    ["Murder Mystery 2"] = {es = "Misterio de Asesinato 2", pt = "Mistério de Assassinato 2"},
    ["Pet Simulator 99"] = {es = "Simulador de Mascotas 99", pt = "Simulador de Pets 99"},
    ["Grow a Garden"] = {es = "Cultiva un Jardín", pt = "Cultive um Jardim"},
    ["Break and Steal an Egg"] = {es = "Rompe y Roba un Huevo", pt = "Quebre e Roube um Ovo"},
    ["Street Life Remastered"] = {es = "Vida de Calle Remasterizada", pt = "Vida na Rua Remasterizada"},
    ["Wheelie District"] = {es = "Distrito de Wheelie", pt = "Distrito de Wheelie"},
    ["Murderers VS Sheriffs DUELS"] = {es = "Asesinos VS Sheriffs DUELOS", pt = "Assassinos VS Xerifes DUELOS"},
    ["The Fortress"] = {es = "LA FORTALEZA", pt = "A Fortaleza"},
    ["Steal a Brainrot"] = {es = "Roba un Brainrot", pt = "Roube um Brainrot"},
}

scriptsList.translateName = function(name)
    local lang = userData.lang or "es"
    if lang == "en" then
        return name
    end
    local entry = scriptsList.GAME_NAMES[name]
    if entry and entry[lang] then
        return entry[lang]
    end
    return name
end

do
    local latest = latestVersionFromWeb()
    if latest then
        -- Hay version nueva: aviso estilo Sena y NO se abre el hub viejo.
        local gui = Instance.new("ScreenGui")
        gui.Name = "StarBabyUpdate"
        gui.ResetOnSpawn = false
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        gui.IgnoreGuiInset = true
        gui.Parent = parent

        local box = Instance.new("Frame")
        box.Size = UDim2.new(0, 380, 0, 300)
        box.Position = UDim2.new(0.5, -190, 0.5, -150)
        box.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        box.BorderColor3 = Color3.fromRGB(255, 255, 255)
        box.BorderSizePixel = 2
        box.Active = true
        box.Draggable = true
        box.Parent = gui
        -- Pixeles enteros: con escala 0.5 y viewport impar el centro cae en
        -- medio pixel y el texto se ve borroso (igual que la ventana main).
        local vp = workspace and workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
        if vp then
            box.Position = UDim2.new(0, math.floor((vp.X - 380) / 2 + 0.5), 0, math.floor((vp.Y - 300) / 2 + 0.5))
        end
        local boxCorner = Instance.new("UICorner")
        boxCorner.CornerRadius = UDim.new(0, 10)
        boxCorner.Parent = box

        local title = Instance.new("TextLabel")
        title.TextStrokeTransparency = 1
        title.Size = UDim2.new(1, -20, 0, 30)
        title.Position = UDim2.new(0, 10, 0, 12)
        title.BackgroundTransparency = 1
        title.Text = T("upd_title")
        title.TextColor3 = Color3.fromRGB(255, 255, 255)
        title.TextSize = 18
        title.Font = Enum.Font.GothamBold
        title.Parent = box

        local msg = Instance.new("TextLabel")
        msg.TextStrokeTransparency = 1
        msg.Size = UDim2.new(1, -24, 0, 150)
        msg.Position = UDim2.new(0, 12, 0, 46)
        msg.BackgroundTransparency = 1
        msg.Text = string.format(T("upd_msg"), HUB_VERSION, latest)
        msg.TextColor3 = Color3.fromRGB(255, 255, 255)
        msg.TextSize = 12
        msg.Font = Enum.Font.Gotham
        msg.TextWrapped = true
        msg.TextXAlignment = Enum.TextXAlignment.Left
        msg.TextYAlignment = Enum.TextYAlignment.Top
        msg.Parent = box

        -- Caja del link de Discord, estilo Sena: fondo oscuro, "DISCORD"
        -- a la izquierda y el invite a la derecha.
        local discBox = Instance.new("Frame")
        discBox.Size = UDim2.new(1, -24, 0, 40)
        discBox.Position = UDim2.new(0, 12, 0, 204)
        discBox.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        discBox.BorderSizePixel = 0
        discBox.Parent = box
        local discBoxCorner = Instance.new("UICorner")
        discBoxCorner.CornerRadius = UDim.new(0, 8)
        discBoxCorner.Parent = discBox

        local discTag = Instance.new("TextLabel")
        discTag.TextStrokeTransparency = 1
        discTag.Size = UDim2.new(0, 80, 1, 0)
        discTag.Position = UDim2.new(0, 14, 0, 0)
        discTag.BackgroundTransparency = 1
        discTag.Text = "DISCORD"
        discTag.TextColor3 = Color3.fromRGB(150, 150, 150)
        discTag.TextSize = 13
        discTag.Font = Enum.Font.GothamBold
        discTag.TextXAlignment = Enum.TextXAlignment.Left
        discTag.Parent = discBox

        local discLink = Instance.new("TextLabel")
        discLink.TextStrokeTransparency = 1
        discLink.Size = UDim2.new(1, -112, 1, 0)
        discLink.Position = UDim2.new(0, 100, 0, 0)
        discLink.BackgroundTransparency = 1
        discLink.Text = "discord.gg/UHyqnW2cE7"
        discLink.TextColor3 = Color3.fromRGB(255, 255, 255)
        discLink.TextSize = 15
        discLink.Font = Enum.Font.GothamBold
        discLink.TextXAlignment = Enum.TextXAlignment.Left
        discLink.Parent = discBox

        local copyBtn = Instance.new("TextButton")
        copyBtn.TextStrokeTransparency = 1
        copyBtn.Size = UDim2.new(0, 230, 0, 36)
        copyBtn.Position = UDim2.new(0, 12, 0, 252)
        copyBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        copyBtn.BorderSizePixel = 0
        copyBtn.Text = T("upd_copy")
        copyBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
        copyBtn.TextSize = 15
        copyBtn.Font = Enum.Font.GothamBold
        copyBtn.Parent = box
        local copyCorner = Instance.new("UICorner")
        copyCorner.CornerRadius = UDim.new(0, 8)
        copyCorner.Parent = copyBtn
        copyBtn.MouseButton1Click:Connect(function()
            pcall(function() setclipboard("https://discord.gg/UHyqnW2cE7") end)
            copyBtn.Text = T("upd_copied")
            task.delay(2, function()
                if copyBtn and copyBtn.Parent then
                    copyBtn.Text = T("upd_copy")
                end
            end)
        end)

        local closeBtn = Instance.new("TextButton")
        closeBtn.TextStrokeTransparency = 1
        closeBtn.Size = UDim2.new(0, 106, 0, 36)
        closeBtn.Position = UDim2.new(0, 250, 0, 252)
        closeBtn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        closeBtn.BorderColor3 = Color3.fromRGB(255, 255, 255)
        closeBtn.BorderSizePixel = 1
        closeBtn.Text = T("upd_close")
        closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        closeBtn.TextSize = 14
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.Parent = box
        local closeCorner = Instance.new("UICorner")
        closeCorner.CornerRadius = UDim.new(0, 8)
        closeCorner.Parent = closeBtn
        closeBtn.MouseButton1Click:Connect(function()
            gui:Destroy()
        end)

        return
    end
end

-- ============ KEY DEL HUB (24h por usuario) ============
-- El hub pide una key para abrirse. La key se consigue en Discord escribiendo key en #consigue-tu-key.
-- Hay 50 keys validas. Cada key le dura 24h a quien la usa. Ademas hay
-- 20 keys PERMANENTES para creadores de videos: no caducan y el contador
-- muestra PERMANENTE. Las keys se validan en el servidor (ver abajo):
-- el bot de Discord reparte las 50 del pool y Brandon entrega las
-- permanentes a mano despues de revisar el video.
-- KEYS (desde fase 2, 2026-12-04): las keys ya NO viven en este archivo.
-- Se validan en el servidor (Supabase Edge Function hub-api): el servidor
-- guarda la lista de keys, su duracion y quien la esta usando. El hub solo
-- guarda la key escrita + lo que el servidor respondio (tiempo restante y
-- si es permanente) en userdata.json. Asi nadie puede leer las keys del
-- archivo publico ni inventarse una.
-- userData.key = la key escrita por el usuario
-- userData.keyRemaining = segundos que le quedan segun el servidor
-- userData.keyValidatedAt = os.time() cuando el servidor la valido
-- userData.keyPermanent = true si el servidor dijo que es permanente
local function normalizeKey(s)
    s = tostring(s or "")
    s = s:gsub("^%s+", ""):gsub("%s+$", "")
    return s:upper()
end

-- Valida con el tiempo que dio el servidor (se actualiza cada vez que
-- el servidor valida la key). Si el servidor no responde, se usa el
-- ultimo tiempo guardado: el hub sigue abriendo sin internet.
local function isKeyValid()
    if not userData.key or userData.key == "" then return false end
    if userData.keyPermanent then return true end
    local rem = userData.keyRemaining
    local at = userData.keyValidatedAt
    if not rem or type(rem) ~= "number" or not at or type(at) ~= "number" then return false end
    return (os.time() - at) < rem
end

-- Pregunta al servidor si una key es valida. Devuelve true + tiempo
-- restante + si es permanente, o false + el motivo (invalid/claimed/
-- expired/rate_limited/network/no_api). Guarda el resultado en userData.
local function validateKeyWithServer(key)
    if not scriptsList.hubApi then
        return false, "no_api"
    end
    local data = scriptsList.hubApi("validate-key", {key = key, userId = player.UserId})
    if not data then
        return false, "network"
    end
    if data.valid then
        userData.key = key
        userData.keyRemaining = data.remaining_seconds
        userData.keyValidatedAt = os.time()
        userData.keyPermanent = data.permanent == true
        saveUserData()
        return true, data.remaining_seconds, data.permanent == true
    end
    return false, data.error or "invalid"
end

-- ============ PANEL DEL PROPIETARIO (seguridad) ============
-- NOTA: este hub es un script de cliente (Lua) que se descarga de una
-- URL publica de GitHub. NO hay un servidor ni un backend que valide
-- la contrasena. Por eso la contrasena NO es seguridad real: cualquiera
-- que abra el script puede ver como funciona y saltarse el bloqueo.
-- Lo que SI hace: solo tu cuenta (tu UserId) ve el boton, y un usuario
-- normal que corre el loadstring NO puede entrar. La contrasena NUNCA
-- se guarda en el codigo: solo se guarda su huella (hash) en TU archivo
-- local (StarBabyHub/userdata.json, en tu dispositivo). La contrasena
-- solo protege este panel, no el resto del hub.
local OWNER_USER_ID = 11499849828 -- Brandon (Tu_bot485)

-- Huella simple de la contrasena (no es criptografia, solo evita que la
-- contrasena quede escrita en texto claro en el archivo local)
local function hashPassword(s)
    local h = 5381
    for i = 1, #s do
        h = ((h * 33) + string.byte(s, i)) % 4294967296
    end
    return tostring(h)
end

-- ============ SUGERENCIAS (envio a Discord) ============
-- Las sugerencias se envian al canal privado de Discord de Brandon a
-- traves del servidor (Edge Function hub-api, fase 2): el servidor
-- guarda la sugerencia y la manda a Discord con el webhook, que vive
-- SOLO en el servidor como secreto (ya no esta en este archivo publico).
-- Si el envio falla, la sugerencia se guarda en el archivo local y se
-- reintenta al abrir el hub.
-- NOTA: HttpService NO funciona desde un script de cliente (LocalScript).
-- Por eso se usa la funcion "request" del executor (Delta), que corre
-- en el dispositivo del jugador.
local SUGGESTION_FILE = DATA_FOLDER .. "/suggestions.json"
local mySuggestions = {} -- las sugerencias que TU enviaste desde este dispositivo

local function saveSuggestions()
    pcall(function()
        if makefolder and isfolder and not isfolder(DATA_FOLDER) then
            makefolder(DATA_FOLDER)
        end
        writefile(SUGGESTION_FILE, HttpService:JSONEncode(mySuggestions))
    end)
end

local function loadSuggestions()
    local ok, content = pcall(function() return readfile(SUGGESTION_FILE) end)
    if ok and content and content ~= "" then
        local ok2, data = pcall(function() return HttpService:JSONDecode(content) end)
        if ok2 and type(data) == "table" then
            mySuggestions = data
        end
    end
end

-- Envia UNA sugerencia al servidor (Edge Function hub-api): el servidor
-- la guarda y la manda al Discord de Brandon. Devuelve true si el
-- servidor la acepto (ok == true, incluye duplicate == true: ya estaba
-- guardada, no se duplica), false si fallo o no hay conexion.
local function sendSuggestionToDiscord(sug)
    if not scriptsList.hubApi then
        return false
    end
    local data = scriptsList.hubApi("suggest", {
        username = player.Name,
        displayName = player.DisplayName,
        userId = player.UserId,
        scriptName = sug.scriptName,
        category = sug.category,
        id = sug.id,
        date = sug.date,
        text = sug.text,
    })
    if not data then
        return false
    end
    return data.ok == true
end

loadSuggestions()

-- ============ UI ============
local gui = Instance.new("ScreenGui")
gui.Name = "STARBABY_ScriptsHub"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent

-- ---------- ESTRELLAS QUE SE MUEVEN (adentro de la ventana) ----------
-- Solo "★" (la estrella de 4 puntas no existe en la fuente y se veia
-- Pocas y discretas, para un fondo limpio. Llamar ANTES de poner los
-- botones/texto para que las estrellas queden detras de ellos.
local function makeStars(parentFrame, count)
    for i = 1, count do
        local size = math.random(6, 11)
        local s = Instance.new("TextLabel")
        s.TextStrokeTransparency = 1
        s.Size = UDim2.new(0, size, 0, size)
        s.Position = UDim2.new(math.random(), 0, math.random(), 0)
        s.BackgroundTransparency = 1
        s.Font = Enum.Font.GothamBold
        s.TextSize = size
        s.TextColor3 = Color3.fromRGB(255, 255, 255)
        s.Text = "★"
        s.TextTransparency = 0.5 + math.random() * 0.3
        s.Parent = parentFrame
        -- Titila (parpadea) y flota despacio dentro del marco
        task.spawn(function()
            while s.Parent do
                local t = TweenService:Create(s, TweenInfo.new(math.random(8, 20) / 10, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {TextTransparency = 0.9})
                t:Play()
                task.wait(math.random(1, 4))
                local drift = TweenService:Create(s, TweenInfo.new(math.random(4, 9), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Position = UDim2.new(math.random(), 0, math.random(), 0)})
                drift:Play()
                task.wait(math.random(4, 9))
            end
        end)
    end
end

-- ---------- Ventana principal (ancha, como la foto) ----------
local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 760, 0, 430)
main.Position = UDim2.new(0.5, -380, 0.5, -215)
main.BackgroundColor3 = scriptsList.theme().bg
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Active = true
main.Draggable = true
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 18)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = scriptsList.theme().accent
mainStroke.Thickness = 1
mainStroke.Transparency = 0.45
scriptsList.mainStroke = mainStroke
scriptsList.mainFrame = main
mainStroke.Parent = main

-- Fondo foto de Brandon (2026-12-17) estilo Sena: foto completa +
-- velo oscuro para que el texto se lea. ZIndex 0, todo lo demas encima.
do
    local bg = Instance.new("ImageLabel")
    bg.Name = "BackgroundPhoto"
    bg.Size = UDim2.new(0.79, 14, 1, 0)
    bg.Position = UDim2.new(0.21, -14, 0, 0)
    bg.BackgroundTransparency = 1
    bg.BorderSizePixel = 0
    bg.Image = "rbxassetid://112005693878234"
    bg.ImageTransparency = 0.88
    bg.ScaleType = Enum.ScaleType.Crop
    bg.ZIndex = 0
    scriptsList.bgPhoto = bg
    bg.ClipsDescendants = true
    bg.Parent = main
    -- Esquinas derechas redondas (ClipsDescendants no recorta al UICorner
    -- del padre): UICorner propio; el borde izquierdo va 14px bajo la
    -- sidebar (ZIndex mayor) para esconder ese redondeo.
    local bgCorner = Instance.new("UICorner")
    bgCorner.CornerRadius = UDim.new(0, 18)
    bgCorner.Parent = bg
    local veil = Instance.new("Frame")
    veil.Name = "BackgroundVeil"
    veil.Size = UDim2.new(0.79, 14, 1, 0)
    veil.Position = UDim2.new(0.21, -14, 0, 0)
    veil.BackgroundColor3 = scriptsList.theme().bg2
    veil.BackgroundTransparency = 0.18
    scriptsList.bgVeil = veil
    veil.BorderSizePixel = 0
    veil.ZIndex = 0
    veil.ClipsDescendants = true
    veil.Parent = main
    local veilCorner = Instance.new("UICorner")
    veilCorner.CornerRadius = UDim.new(0, 18)
    veilCorner.Parent = veil
end

-- La ventana se centra con escala 0.5: en celulares con viewport de alto
-- impar (p. ej. 375) el centro cae en medio pixel y TODO el texto se ve
-- borroso. Se coloca con pixeles enteros segun el tamano real de la
-- pantalla y se vuelve a ajustar al girar el celular o al soltar un
-- arrastre (sin re-centrar: conserva donde la dejo el usuario).
do
    local function snapMain(center)
        if not workspace then return end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        local w = math.floor(math.min(vp.X * 0.92, 760) + 0.5)
        local h = math.floor(math.min(vp.Y * 0.86, 430) + 0.5)
        main.Size = UDim2.new(0, w, 0, h)
        local p = main.Position
        local x = center and math.floor((vp.X - w) / 2 + 0.5) or math.floor(p.X.Scale * vp.X + p.X.Offset + 0.5)
        local y = center and math.floor((vp.Y - h) / 2 + 0.5) or math.floor(p.Y.Scale * vp.Y + p.Y.Offset + 0.5)
        x = math.max(0, math.min(x, math.max(0, vp.X - w)))
        y = math.max(0, math.min(y, math.max(0, vp.Y - h)))
        main.Position = UDim2.new(0, x, 0, y)
    end
    snapMain(true)
    local cam = workspace and workspace.CurrentCamera
    if cam then
        cam:GetPropertyChangedSignal("ViewportSize"):Connect(snapMain)
    end
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            snapMain()
        end
    end)
end

-- ---------- Barra lateral (izquierda, como la foto) ----------
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0.21, -8, 1, -16)
sidebar.Position = UDim2.new(0, 8, 0, 8)
sidebar.BackgroundColor3 = scriptsList.theme().side
scriptsList.sidebarFrame = sidebar
sidebar.BackgroundTransparency = 0
sidebar.BorderSizePixel = 0
sidebar.ClipsDescendants = true
sidebar.Parent = main

local sideCorner = Instance.new("UICorner")
sideCorner.CornerRadius = UDim.new(0, 14)
sideCorner.Parent = sidebar

-- Relleno cuadrado en el borde derecho: el UICorner redondea las 4
-- esquinas, pero solo las izquierdas deben verse redondas (como Sena);
-- este relleno del mismo color tapa el redondeo derecho.
do
    local fill = Instance.new("Frame")
    fill.Name = "SidebarRightFill"
    fill.Size = UDim2.new(0, 14, 1, 0)
    fill.Position = UDim2.new(1, -14, 0, 0)
    fill.BackgroundColor3 = scriptsList.theme().side
    fill.BackgroundTransparency = 0
    fill.BorderSizePixel = 0
    fill.ZIndex = 0
    fill.Parent = sidebar
end

-- Estrellas que se mueven en el fondo de la barra lateral (pocas)
-- sidebar solida sin estrellas (estilo Sena)

-- Logo: foto de Brandon en miniatura + STAR BABY SCRIPTS
-- (2026-12-17: Brandon pidio quitar la estrella y poner su foto.)
local logoThumb = Instance.new("ImageLabel")
logoThumb.Name = "LogoPhoto"
logoThumb.Size = UDim2.new(0, 28, 0, 28)
logoThumb.Position = UDim2.new(0, 10, 0, 14)
logoThumb.BackgroundColor3 = Color3.fromRGB(32, 32, 36)
logoThumb.BackgroundTransparency = 0
logoThumb.BorderSizePixel = 0
logoThumb.Image = "rbxassetid://112005693878234"
logoThumb.ScaleType = Enum.ScaleType.Crop
logoThumb.Parent = sidebar

local logoThumbCorner = Instance.new("UICorner")
logoThumbCorner.CornerRadius = UDim.new(0, 8)
logoThumbCorner.Parent = logoThumb

local logoName = Instance.new("TextLabel")
logoName.TextStrokeTransparency = 1
logoName.Size = UDim2.new(1, -46, 0, 18)
logoName.Position = UDim2.new(0, 44, 0, 14)
logoName.TextXAlignment = Enum.TextXAlignment.Left
logoName.BackgroundTransparency = 1
logoName.Font = Enum.Font.GothamBold
logoName.TextSize = 13
logoName.TextColor3 = Color3.fromRGB(255, 255, 255)
logoName.Text = "STAR BABY"
logoName.Parent = sidebar

local logoSub = Instance.new("TextLabel")
logoSub.TextStrokeTransparency = 1
logoSub.Size = UDim2.new(1, -46, 0, 14)
logoSub.Position = UDim2.new(0, 44, 0, 32)
logoSub.TextXAlignment = Enum.TextXAlignment.Left
logoSub.BackgroundTransparency = 1
logoSub.Font = Enum.Font.GothamBold
logoSub.TextSize = 11
logoSub.TextColor3 = scriptsList.theme().accent
scriptsList.logoSub = logoSub
logoSub.Text = "SCRIPTS"
logoSub.Parent = sidebar

-- Nombre del juego actual bajo el logo (como Sena)
do
    local g = Instance.new("TextLabel")
    g.TextStrokeTransparency = 1
    g.Size = UDim2.new(1, -50, 0, 14)
    g.Position = UDim2.new(0, 44, 0, 46)
    g.BackgroundTransparency = 1
    g.Font = Enum.Font.Gotham
    g.TextSize = 11
    g.TextColor3 = Color3.fromRGB(170, 170, 170)
    g.TextXAlignment = Enum.TextXAlignment.Left
    g.TextTruncate = Enum.TextTruncate.AtEnd
    g.Text = ""
    g.Parent = sidebar
    task.spawn(function()
        local ok, info = pcall(function()
            return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
        end)
        local rowName = scriptsList.detectRowCurrent and scriptsList.detectRowCurrent(ok and info and info.Name or nil)
        if rowName then
            g.Text = rowName
        elseif ok and info and info.Name then
            g.Text = string.gsub(info.Name, "[^%w%s%&%!%-]", "")
        end
    end)
end
-- sin iconos en la navegacion (Brandon 2026-12-17): solo texto

-- Botones de navegacion (barra lateral)
-- 7 botones de 24px con paso 25 (hueco de 1px entre botones, para que no
-- se vean como un solo bloque pegado): 70, 95, 120, 145, 170, 195, 220.
-- El ultimo termina en 244 y el bloque de abajo (★ STAR BABY) empieza en
-- 248: quedan 4px libres. Azul oscuro (REDISENO azul 2026-12-11), con
-- borde azul fino. Texto 13 para que se lea bien en el telefono.
-- iconos en sidebar como Moondiety
local navIcons = {Inicio="⌂  ", Scripts="★  ", Juegos="▦  ", Favoritos="♡  ", Sugerencias="✎  ", Chat="◉  ", Info="ⓘ  "}
local navNames = {"Inicio", "Scripts", "Juegos", "Favoritos", "Sugerencias", "Chat", "Info"}
local navBtns = {}
do
    local div = Instance.new("Frame")
    div.Size = UDim2.new(1, -20, 0, 1)
    div.Position = UDim2.new(0, 10, 0, 64)
    div.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    div.BackgroundTransparency = 0.88
    div.BorderSizePixel = 0
    div.Parent = sidebar
end
-- Navegacion desplazable como Sena (Brandon 2026-12-18): sidebar
-- angosta (19%, donde marco la raya verde), botones en ScrollingFrame,
-- secciones MAIN/COMUNIDAD/EXTRA, rayita fina de 3px pegada al borde
-- derecho SIN tapar letras; seleccionado = solo fondo pill, sin raya
-- izquierda sobre el texto. Usuario fijo abajo.
local navScroll = Instance.new("ScrollingFrame")
navScroll.Name = "NavScroll"
navScroll.Size = UDim2.new(1, 0, 1, -112)
navScroll.Position = UDim2.new(0, 0, 0, 68)
navScroll.BackgroundTransparency = 1
navScroll.BorderSizePixel = 0
navScroll.ScrollBarThickness = 3
navScroll.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
navScroll.ScrollBarImageTransparency = 0.35
navScroll.ScrollingDirection = Enum.ScrollingDirection.Y
navScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
navScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
navScroll.Parent = sidebar
do
    local sections = {
        {"MAIN", {"Inicio", "Scripts", "Juegos", "Favoritos"}},
        {"COMUNIDAD", {"Sugerencias", "Chat"}},
        {"EXTRA", {"Info"}},
    }
    local navY = 4
    for _, sec in ipairs(sections) do
        local ml = Instance.new("TextLabel")
        ml.TextStrokeTransparency = 1
        ml.Size = UDim2.new(1, -22, 0, 14)
        ml.Position = UDim2.new(0, 12, 0, navY)
        ml.BackgroundTransparency = 1
        ml.Font = Enum.Font.GothamBold
        ml.TextSize = 10
        ml.TextColor3 = Color3.fromRGB(120, 120, 125)
        ml.TextXAlignment = Enum.TextXAlignment.Left
        ml.Text = sec[1]
        ml.Parent = navScroll
        navY = navY + 18
        for _, n in ipairs(sec[2]) do
            local b = Instance.new("TextButton")
            b.TextStrokeTransparency = 1
            b.Size = UDim2.new(1, -16, 0, 36)
            b.Position = UDim2.new(0, 6, 0, navY)
            b.BackgroundColor3 = scriptsList.theme().accent
            b.BackgroundTransparency = 1
            b.BorderSizePixel = 0
            b.Font = Enum.Font.GothamBold
            b.TextSize = 14
            b.TextColor3 = Color3.fromRGB(255, 255, 255)
            b.Text = (navIcons[n] or "") .. T("nav_" .. string.lower(n))
            b.TextXAlignment = Enum.TextXAlignment.Left
            b.Parent = navScroll
            local pad = Instance.new("UIPadding")
            pad.PaddingLeft = UDim.new(0, 12)
            pad.Parent = b
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, 10)
            c.Parent = b
            local st = Instance.new("UIStroke")
            st.Color = Color3.fromRGB(255, 255, 255)
            st.Thickness = 1
            st.Transparency = 1
            st.Parent = b
            navBtns[n] = b
            navY = navY + 40
        end
        navY = navY + 6
    end
    navScroll.CanvasSize = UDim2.new(0, 0, 0, navY + 4)
end

-- Parte baja de la barra lateral: comunidad
local commStar = Instance.new("TextLabel")
commStar.TextStrokeTransparency = 1
commStar.Size = UDim2.new(1, 0, 0, 16)
commStar.Position = UDim2.new(0, 0, 1, -52)
commStar.Visible = false
commStar.BackgroundTransparency = 1
commStar.Font = Enum.Font.GothamBold
commStar.TextSize = 14
commStar.TextColor3 = Color3.fromRGB(150, 200, 255)
commStar.Text = "★"
commStar.Parent = sidebar

local commName = Instance.new("TextLabel")
commName.TextStrokeTransparency = 1
commName.Size = UDim2.new(1, 0, 0, 14)
commName.Position = UDim2.new(0, 12, 1, -36)
commName.TextXAlignment = Enum.TextXAlignment.Left
commName.Text = player.Name
commName.BackgroundTransparency = 1
commName.Font = Enum.Font.GothamBold
commName.TextSize = 11
commName.TextColor3 = Color3.fromRGB(255, 255, 255)
commName.Parent = sidebar

local commSub = Instance.new("TextLabel")
commSub.TextStrokeTransparency = 1
commSub.Size = UDim2.new(1, 0, 0, 14)
commSub.Position = UDim2.new(0, 12, 1, -20)
commSub.TextXAlignment = Enum.TextXAlignment.Left
commSub.BackgroundTransparency = 1
commSub.Font = Enum.Font.Gotham
commSub.TextSize = 9
commSub.TextColor3 = scriptsList.theme().accent
commSub.Text = "Free"
commSub.Parent = sidebar

do
    local frames = 0
    RunService.Heartbeat:Connect(function() frames = frames + 1 end)
    task.spawn(function()
        while commSub.Parent do
            frames = 0
            task.wait(1)
            commSub.Text = "Free - " .. tostring(frames) .. " FPS"
        end
    end)
end

-- ---------- Area de contenido (derecha) ----------
local content = Instance.new("Frame")
content.Size = UDim2.new(0.79, 0, 1, 0)
content.Position = UDim2.new(0.21, 0, 0, 0)
content.BackgroundTransparency = 1
content.ClipsDescendants = true
content.Parent = main

-- Estrellas que se mueven en el fondo del area de contenido (pocas)
-- foto visible, sin estrellas encima

-- Botones minimizar / cerrar (arriba a la derecha)
local minBtn = Instance.new("TextButton")
minBtn.TextStrokeTransparency = 1
minBtn.Size = UDim2.new(0, 24, 0, 24)
minBtn.Position = UDim2.new(1, -64, 0, 10)
minBtn.BackgroundColor3 = scriptsList.theme().card
minBtn.BackgroundTransparency = 0
minBtn.BorderSizePixel = 0
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Text = "—"
minBtn.Parent = content

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 8)
minCorner.Parent = minBtn

local minStroke = Instance.new("UIStroke")
minStroke.Color = Color3.fromRGB(255, 255, 255)
minStroke.Thickness = 1
minStroke.Transparency = 0.6
minStroke.Parent = minBtn

-- Cerrar: blanco con X negra (negro, gris y blanco solamente, sin rojo)
local closeBtn = Instance.new("TextButton")
closeBtn.TextStrokeTransparency = 1
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -36, 0, 10)
closeBtn.BackgroundColor3 = scriptsList.theme().card
closeBtn.BackgroundTransparency = 0
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Text = "X"
closeBtn.Parent = content

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeBtn

-- Boton flotante para reabrir (arriba a la izquierda, no tapa el centro)
local floatBtn = Instance.new("TextButton")
floatBtn.TextStrokeTransparency = 1
floatBtn.Name = "FloatBtn"
floatBtn.Size = UDim2.new(0, 56, 0, 56)
floatBtn.Position = UDim2.new(0, 10, 0, 60)
floatBtn.BackgroundColor3 = scriptsList.theme().bg2
floatBtn.BorderSizePixel = 0
floatBtn.Font = Enum.Font.GothamBold
floatBtn.TextSize = 12
floatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
floatBtn.Text = ""
floatBtn.Visible = false
floatBtn.Active = true
floatBtn.Draggable = true
floatBtn.Parent = gui

-- Logo STAR BABY dentro del boton flotante. OJO: hay que usar el ID de
-- la IMAGEN (116679477225694), no el de la calcomania (121521564674270):
-- un ImageLabel no dibuja un decal, por eso el logo no se veia en el
-- juego ("La foto tampoco"). Brandon subio el logo y Roblox creo los
-- dos activos: la calcomania 121521564674270 y su imagen 116679477225694.
local floatLogo = Instance.new("ImageLabel")
floatLogo.Name = "FloatLogo"
floatLogo.Size = UDim2.new(0, 48, 0, 48)
floatLogo.Position = UDim2.new(0.5, 0, 0.5, 0)
floatLogo.AnchorPoint = Vector2.new(0.5, 0.5)
floatLogo.BackgroundTransparency = 1
floatLogo.BorderSizePixel = 0
floatLogo.Image = "rbxassetid://133893797792932"
floatLogo.ScaleType = Enum.ScaleType.Fit
floatLogo.Parent = floatBtn

local floatCorner = Instance.new("UICorner")
floatCorner.CornerRadius = UDim.new(0, 12)
floatCorner.Parent = floatBtn

local floatStroke = Instance.new("UIStroke")
floatStroke.Color = scriptsList.theme().accent
floatStroke.Thickness = 2
floatStroke.Transparency = 0.15
scriptsList.floatStroke = floatStroke
floatStroke.Parent = floatBtn

local function hideHub()
    main.Visible = false
    floatBtn.Visible = true
end

local function showHub()
    main.Visible = true
    floatBtn.Visible = false
end

-- X cierra por completo (Brandon 2026-12-16); — solo minimiza.
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)
minBtn.MouseButton1Click:Connect(hideHub)
floatBtn.MouseButton1Click:Connect(showHub)

-- Encabezado (titulo y subtitulo cambian en cada vista)
local headerTitle = Instance.new("TextLabel")
headerTitle.TextStrokeTransparency = 1
headerTitle.Size = UDim2.new(1, -452, 0, 22)
headerTitle.TextTruncate = Enum.TextTruncate.AtEnd
headerTitle.Position = UDim2.new(0, 18, 0, 14)
headerTitle.BackgroundTransparency = 1
headerTitle.Font = Enum.Font.GothamBold
headerTitle.TextSize = 20
headerTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
headerTitle.TextXAlignment = Enum.TextXAlignment.Left
headerTitle.Text = T("view_Inicio_t")
headerTitle.Parent = content

-- Brillo que se mueve en el encabezado
local headerShine = Instance.new("UIGradient")
headerShine.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150, 150, 150)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
})
headerShine.Offset = Vector2.new(-1, 0)
headerShine.Parent = headerTitle

local headerShineTween = TweenService:Create(headerShine, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true), {Offset = Vector2.new(1, 0)})
headerShineTween:Play()

local headerSub = Instance.new("TextLabel")
headerSub.TextStrokeTransparency = 1
headerSub.Size = UDim2.new(1, -452, 0, 14)
headerSub.TextTruncate = Enum.TextTruncate.AtEnd
headerSub.Position = UDim2.new(0, 18, 0, 36)
headerSub.Visible = false
headerSub.BackgroundTransparency = 1
headerSub.Font = Enum.Font.Gotham
headerSub.TextSize = 12
headerSub.TextColor3 = Color3.fromRGB(195, 195, 195)
headerSub.TextXAlignment = Enum.TextXAlignment.Left
headerSub.Text = T("view_Inicio_s")
headerSub.Parent = content

-- Etiqueta "Solo para Steal an Egg": va en el hueco bajo el subtitulo,
-- a la izquierda del buscador (misma altura que el buscador, y 56..74).
-- Solo se ve en la vista Scripts (setView la muestra/oculta y le pone
-- el texto con T("sae_only")). Sin fondo, texto gris claro como el
-- subtitulo. Se guarda en scriptsList (no un local nuevo) para no
-- subir el conteo de locales del chunk principal.
scriptsList.saeLabel = Instance.new("TextLabel")
scriptsList.saeLabel.TextStrokeTransparency = 1
scriptsList.saeLabel.Size = UDim2.new(0, 250, 0, 14)
scriptsList.saeLabel.Position = UDim2.new(0, 18, 0, 54)
scriptsList.saeLabel.BackgroundTransparency = 1
scriptsList.saeLabel.Font = Enum.Font.Gotham
scriptsList.saeLabel.TextSize = 12
scriptsList.saeLabel.TextColor3 = Color3.fromRGB(170, 170, 170)
scriptsList.saeLabel.TextXAlignment = Enum.TextXAlignment.Left
scriptsList.saeLabel.Text = T("sae_only")
scriptsList.saeLabel.Visible = false
scriptsList.saeLabel.Parent = content

-- Boton de idioma (ES/EN/PT) en el encabezado: traduce la interfaz
-- del hub. Va en la fila del SUBTITULO, a la derecha (x 230..290):
-- la fila del titulo esta llena (titulo + EN LINEA + KEY + min + X)
-- y ahi el boton tapaba el titulo "SUGERENCIAS" (el area de contenido
-- solo tiene 430px de ancho). El subtitulo es corto y termina antes de
-- x=230, y los paneles empiezan en y=52 (el boton termina en y=50),
-- asi que aqui no tapa nada. Se crea DESPUES de headerTitle para que
-- se vea por encima.
scriptsList.langBtn = Instance.new("TextButton")
scriptsList.langBtn.TextStrokeTransparency = 1
scriptsList.langBtn.Size = UDim2.new(0, 64, 0, 30)
scriptsList.langBtn.Position = UDim2.new(1, -330, 0, 10)
scriptsList.langBtn.BackgroundColor3 = scriptsList.theme().accent
scriptsList.langBtn.BackgroundTransparency = 0
scriptsList.langBtn.BorderSizePixel = 0
scriptsList.langBtn.Font = Enum.Font.GothamBold
scriptsList.langBtn.TextSize = 12
scriptsList.langBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
scriptsList.langBtn.Text = "◎ " .. string.upper(userData.lang or "es")
scriptsList.langBtn.Parent = content

do
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = scriptsList.langBtn
end

-- Menu desplegable con los 3 idiomas (nombres en su propio idioma).
scriptsList.langDrop = Instance.new("Frame")
scriptsList.langDrop.Size = UDim2.new(0, 110, 0, 78)
scriptsList.langDrop.Position = UDim2.new(1, -330, 0, 44)
scriptsList.langDrop.BackgroundColor3 = scriptsList.theme().card
scriptsList.langDrop.BorderSizePixel = 0
scriptsList.langDrop.ZIndex = 10
scriptsList.langDrop.Visible = false
scriptsList.langDrop.Parent = content

do
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = scriptsList.langDrop
    local langs = {{"es", "Español"}, {"en", "English"}, {"pt", "Português"}}
    for i, pair in ipairs(langs) do
        local opt = Instance.new("TextButton")
        opt.TextStrokeTransparency = 1
        opt.Size = UDim2.new(0, 110, 0, 26)
        opt.Position = UDim2.new(0, 0, 0, (i - 1) * 26)
        opt.BackgroundTransparency = 1
        opt.BorderSizePixel = 0
        opt.Font = Enum.Font.Gotham
        opt.TextSize = 13
        opt.TextColor3 = Color3.fromRGB(255, 255, 255)
        opt.Text = pair[2]
        opt.Parent = scriptsList.langDrop
        opt.MouseButton1Click:Connect(function()
            userData.lang = pair[1]
            saveUserData()
            scriptsList.langBtn.Text = "◎ " .. string.upper(pair[1])
            scriptsList.langDrop.Visible = false
            scriptsList.applyLang()
        end)
    end
end

scriptsList.langBtn.MouseButton1Click:Connect(function()
    scriptsList.langDrop.Visible = not scriptsList.langDrop.Visible
end)

-- Tiempo que le queda a la key (arriba a la derecha, junto a minimizar/cerrar).
-- Va en un bloque do para no gastar variables locales del archivo (Lua
-- solo permite 200 por funcion y el hub ya esta al limite).
do
    local function fmtKeyLeft()
        if userData.keyPermanent then
            return "KEY: " .. T("key_perm")
        end
        local rem = userData.keyRemaining
        local at = userData.keyValidatedAt
        if not rem or type(rem) ~= "number" or not at or type(at) ~= "number" then
            return "KEY: --"
        end
        local left = rem - (os.time() - at)
        if left <= 0 then
            return T("key_expired")
        end
        if left > 86400 then
            local d = math.floor(left / 86400)
            local h = math.floor((left % 86400) / 3600)
            return string.format("KEY: %dd %02dh", d, h)
        end
        local h = math.floor(left / 3600)
        local m = math.floor((left % 3600) / 60)
        return string.format("KEY: %dh %02dm", h, m)
    end

    local lbl = Instance.new("TextLabel")
    lbl.TextStrokeTransparency = 1
    lbl.Name = "KeyTimeLabel"
    lbl.Size = UDim2.new(0, 110, 0, 14)
    lbl.Position = UDim2.new(0, 18, 0, 36)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextColor3 = Color3.fromRGB(220, 220, 220)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = fmtKeyLeft()
    lbl.Parent = content

    -- Actualiza el tiempo que le queda a la key (cada 30 segundos)
    task.spawn(function()
        while lbl.Parent do
            lbl.Text = fmtKeyLeft()
            if scriptsList.eventCount then scriptsList.eventCount.Text = scriptsList.adminCountdownText() end
            task.wait(30)
        end
    end)

    -- Refresco inmediato al cambiar de idioma (applyLang lo llama; el
    -- loop de arriba solo lo actualiza cada 30s).
    scriptsList.refreshKey = function()
        lbl.Text = fmtKeyLeft()
        if scriptsList.eventCount then scriptsList.eventCount.Text = scriptsList.adminCountdownText() end
    end
end

-- Gente EN LINEA (arriba, junto a la key). Cada hub abierto avisa
-- "estoy aqui" cada 30s a Supabase (tabla presence) y el hub cuenta
-- los que avisaron en los ultimos 90s. Al salir de Roblox dejan de
-- avisar y desaparecen en ~1 min (no es instantaneo: no hay aviso de
-- salida, el servidor solo deja de escucharlos). La anon key de
-- Supabase es publica por diseno (va en el script, como las keys del
-- hub) y la tabla solo permite select/insert/update a anon.
-- Va en un bloque do para no gastar variables locales del archivo.
do
    local lbl = Instance.new("TextLabel")
    lbl.TextStrokeTransparency = 1
    lbl.Name = "OnlineLabel"
    lbl.Size = UDim2.new(0, 92, 0, 30)
    lbl.Position = UDim2.new(1, -430, 0, 10)
    lbl.BackgroundColor3 = Color3.fromRGB(18, 18, 20)
    lbl.BackgroundTransparency = 0.25
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.TextXAlignment = Enum.TextXAlignment.Right
    lbl.Text = "● -- " .. T("online")
    lbl.Parent = content
    -- Ultimo numero de gente en linea (para refrescar el texto al
    -- instante al cambiar de idioma, sin esperar al heartbeat de 30s).
    local lastOnline

    -- (La URL REST de presence ya no se usa: todo va por hubApi.)
    local SB_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhrY2N1cXN6aHB5YWpybWNia213Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTYwMDEwMTQsImV4cCI6MjExMTU3NzAxNH0.q2wstWerngHYT5Esas0yZS1SAXUG_zaviB9y6uUOV2o"
    local reqFunc = request or (http and http.request) or (syn and syn.request)

    -- API del servidor (Edge Function hub-api). Todas las llamadas al
    -- servidor pasan por aqui. Devuelve la tabla decodificada o nil si
    -- fallo. La anon key va en los headers porque la funcion exige JWT.
    local HUB_API_URL = "https://xkccuqszhpyajrmcbkmw.supabase.co/functions/v1/hub-api"
    local function hubApi(action, payload)
        if not reqFunc then return nil end
        payload = payload or {}
        payload.action = action
        local ok, res = pcall(function()
            return reqFunc({
                Url = HUB_API_URL,
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "application/json",
                    ["apikey"] = SB_KEY,
                    ["Authorization"] = "Bearer " .. SB_KEY,
                },
                Body = HttpService:JSONEncode(payload),
            })
        end)
        if not ok or not res then return nil end
        local body = res.Body or res.body
        if not body then return nil end
        local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
        if ok2 and type(data) == "table" then return data end
        return nil
    end
    scriptsList.hubApi = hubApi

    -- Avisa "estoy aqui" y lee cuantos hay en linea, en una sola llamada
    -- al servidor (hub-api heartbeat): el servidor actualiza mi fila y
    -- devuelve cuantos avisaron en los ultimos 90s.
    local function refreshOnline()
        -- Juego actual para el panel #player-active (presence_by_game):
        -- nombre EXACTO de la fila del hub segun detectPlaces; Steal an
        -- Egg se detecta como "Sena Hub" y se manda como juego. Si el
        -- juego no esta en el hub, gameName va vacio y solo cuenta en
        -- el total EN LINEA, nunca con un nombre inventado.
        local rowName = scriptsList.detectRowCurrent and scriptsList.detectRowCurrent()
        local gameName = rowName
        if gameName == "Sena Hub" then gameName = "Steal an Egg" end
        local data = hubApi("heartbeat", {
            userId = player.UserId,
            gameName = gameName or "",
            placeId = game.PlaceId or 0,
        })
        if data and data.ok and type(data.online) == "number" then
            lastOnline = data.online
            lbl.Text = "● " .. tostring(data.online) .. " " .. T("online")
        end
    end

    -- Refresco inmediato al cambiar de idioma (applyLang lo llama; el
    -- loop de 30s solo lo actualiza en cada heartbeat).
    scriptsList.refreshOnline = function()
        if lastOnline then
            lbl.Text = "● " .. tostring(lastOnline) .. " " .. T("online")
        else
            lbl.Text = "● -- " .. T("online")
        end
    end

    -- Contador global de ejecuciones por script (tabla script_stats en
    -- el mismo proyecto Supabase). Cada ejecucion suma 1 al contador
    -- de ese script y el hub lee el Top 3 para las etiquetas
    -- "#1", "#2", "#3". Va en este mismo bloque para reutilizar SB_KEY
    -- y reqFunc (HttpGet no puede mandar headers).
    -- Suma 1 al contador global del script. Se dispara en un hilo
    -- aparte y con pcall: si la red falla, el script se ejecuta igual
    -- (el contador es solo un extra, nunca bloquea nada).
    scriptsList.recordExecution = function(scriptName)
        if not scriptName then
            return
        end
        task.spawn(function()
            pcall(function()
                hubApi("exec", {scriptName = scriptName, userId = player.UserId})
            end)
        end)
    end

    -- Lee el Top 3 (los 3 scripts con mas ejecuciones entre todos los
    -- usuarios). REGLA (Brandon 2026-12-03): solo para Scripts (Steal
    -- an Egg): el ranking se busca SOLO entre scriptsList, nunca entre
    -- scriptsList.games, por muchas ejecuciones que tenga un juego.
    -- Solo hay top 3 si hay ejecuciones > 0: si la tabla esta vacia o
    -- la lectura falla, no hay ranking (nunca se inventa uno).
    -- Actualiza las etiquetas si ya existe la funcion que las dibuja.
    local function refreshTop3()
        local data = hubApi("stats")
        if not data or not data.ok or type(data.counts) ~= "table" then
            return
        end
        -- Top 3: los 3 scripts de Steal an Egg con mas ejecuciones (> 0),
        -- ordenados de mayor a menor. REGLA (Brandon 2026-12-03): solo
        -- para Scripts: los juegos se saltan aunque tengan mas.
        -- Solo hay top 3 si hay ejecuciones > 0; si la tabla esta vacia
        -- o la lectura falla, no hay ranking (nunca se inventa uno).
        local scored = {}
        for name, n in pairs(data.counts) do
            if type(n) == "number" and n > 0 then
                for _, info in ipairs(scriptsList) do
                    if info.name == name then
                        table.insert(scored, {name = name, n = n})
                        break
                    end
                end
            end
        end
        table.sort(scored, function(a, b) return a.n > b.n end)
        local top = {}
        for i = 1, math.min(3, #scored) do
            top[i] = scored[i].name
        end
        scriptsList.top3Names = top
        if scriptsList.applyTop3 then
            pcall(scriptsList.applyTop3)
        end
    end

    -- Espera a que el usuario tenga una key valida (ya entro al hub)
    -- y luego avisa + lee el numero cada 30 segundos.
    task.spawn(function()
        while not isKeyValid() and lbl.Parent do
            task.wait(1)
        end
        if not lbl.Parent then
            return
        end
        while lbl.Parent do
            refreshOnline()
            refreshTop3()
            task.wait(30)
        end
    end)
end

-- Buscador (solo se ve en Scripts y Favoritos)
-- Marco visible + caja de texto adentro con relleno a la izquierda,
-- para que el texto no toque el borde ni tenga contorno raro.
local searchFrame = Instance.new("Frame")
searchFrame.Size = UDim2.new(0, 150, 0, 30)
searchFrame.Position = UDim2.new(1, -258, 0, 10)
searchFrame.BackgroundColor3 = scriptsList.theme().card
searchFrame.BackgroundTransparency = 0.25
searchFrame.BorderSizePixel = 0
searchFrame.Visible = false -- oculto por defecto (solo se ve en Scripts y Juegos)
searchFrame.Parent = content

local searchCorner = Instance.new("UICorner")
searchCorner.CornerRadius = UDim.new(0, 13)
searchCorner.Parent = searchFrame

local searchStroke = Instance.new("UIStroke")
searchStroke.Color = Color3.fromRGB(255, 255, 255)
searchStroke.Thickness = 1
searchStroke.Transparency = 0.4
searchStroke.Parent = searchFrame

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -24, 1, 0)
searchBox.Position = UDim2.new(0, 12, 0, 0)
searchBox.BackgroundTransparency = 1
searchBox.BorderSizePixel = 0
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
searchBox.TextXAlignment = Enum.TextXAlignment.Left
searchBox.TextStrokeTransparency = 1
searchBox.PlaceholderText = T("search_ph")
searchBox.PlaceholderColor3 = Color3.fromRGB(160, 160, 160)
searchBox.Text = ""
searchBox.ClearTextOnFocus = false
searchBox.Parent = searchFrame
do
    local div = Instance.new("Frame")
    div.Size = UDim2.new(1, -36, 0, 1)
    div.Position = UDim2.new(0, 18, 0, 50)
    div.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    div.BackgroundTransparency = 0.88
    div.BorderSizePixel = 0
    div.Parent = content
end

-- Lista de scripts (scroll)
local listScroll = Instance.new("ScrollingFrame")
listScroll.Size = UDim2.new(1, -36, 1, -124)
listScroll.Position = UDim2.new(0, 18, 0, 80)
listScroll.BackgroundTransparency = 1
listScroll.BorderSizePixel = 0
listScroll.ScrollBarThickness = 5
listScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
listScroll.Parent = content

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.Parent = listScroll

-- Relleno abajo para que la ultima tarjeta no quede cortada
local listPad = Instance.new("UIPadding")
listPad.PaddingBottom = UDim.new(0, 10)
listPad.Parent = listScroll

-- Mensaje cuando la lista esta vacia (el texto cambia segun la vista)
local emptyLabel = Instance.new("TextLabel")
emptyLabel.TextStrokeTransparency = 1
emptyLabel.Size = UDim2.new(1, 0, 0, 170)
emptyLabel.BackgroundTransparency = 1
emptyLabel.Font = Enum.Font.GothamBold
emptyLabel.TextSize = 14
emptyLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
emptyLabel.TextXAlignment = Enum.TextXAlignment.Center
emptyLabel.TextYAlignment = Enum.TextYAlignment.Center
emptyLabel.Text = T("empty_noscripts")
emptyLabel.Visible = false
emptyLabel.Parent = listScroll

-- Panel de INICIO: INFORMACION DEL USUARIO (se muestra en vez de la lista)
local homePanel = Instance.new("Frame")
homePanel.Size = UDim2.new(1, -36, 1, -124)
homePanel.Position = UDim2.new(0, 18, 0, 80)
homePanel.BackgroundColor3 = scriptsList.theme().card
homePanel.BackgroundTransparency = 0.35
homePanel.BorderSizePixel = 0
homePanel.Visible = false
homePanel.Parent = content

local homeCorner = Instance.new("UICorner")
homeCorner.CornerRadius = UDim.new(0, 10)
homeCorner.Parent = homePanel

local homeStroke = Instance.new("UIStroke")
homeStroke.Color = Color3.fromRGB(255, 255, 255)
homeStroke.Thickness = 1
homeStroke.Transparency = 0.7
homeStroke.Parent = homePanel

local homeTitle = Instance.new("TextLabel")
homeTitle.TextStrokeTransparency = 1
homeTitle.Size = UDim2.new(1, -24, 0, 16)
homeTitle.Position = UDim2.new(0, 12, 0, 14)
homeTitle.BackgroundTransparency = 1
homeTitle.Font = Enum.Font.GothamBold
homeTitle.TextSize = 13
homeTitle.TextColor3 = scriptsList.theme().accent
homeTitle.TextXAlignment = Enum.TextXAlignment.Left
homeTitle.Text = T("home_title")
homeTitle.Parent = homePanel

-- Avatar de Roblox (se carga solo, no bloquea la UI)
local homeAvatar = Instance.new("ImageLabel")
homeAvatar.Size = UDim2.new(0, 64, 0, 64)
homeAvatar.Position = UDim2.new(0, 12, 0, 40)
homeAvatar.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
homeAvatar.BorderSizePixel = 0
homeAvatar.Image = ""
homeAvatar.Parent = homePanel

local homeAvatarCorner = Instance.new("UICorner")
homeAvatarCorner.CornerRadius = UDim.new(0, 12)
homeAvatarCorner.Parent = homeAvatar

local homeAvatarStroke = Instance.new("UIStroke")
homeAvatarStroke.Color = scriptsList.theme().accent
homeAvatarStroke.Thickness = 1
homeAvatarStroke.Transparency = 0.5
homeAvatarStroke.Parent = homeAvatar

-- Bloque de identidad: usuario, Display Name, ID y fecha
local homeUserName = Instance.new("TextLabel")
homeUserName.TextStrokeTransparency = 1
homeUserName.Size = UDim2.new(0, 150, 0, 18)
homeUserName.Position = UDim2.new(0, 88, 0, 40)
homeUserName.BackgroundTransparency = 1
homeUserName.Font = Enum.Font.GothamBold
homeUserName.TextSize = 15
homeUserName.TextColor3 = Color3.fromRGB(255, 255, 255)
homeUserName.TextXAlignment = Enum.TextXAlignment.Left
homeUserName.Text = "@" .. player.Name
homeUserName.Parent = homePanel

local homeDisplayName = Instance.new("TextLabel")
homeDisplayName.TextStrokeTransparency = 1
homeDisplayName.Size = UDim2.new(0, 150, 0, 16)
homeDisplayName.Position = UDim2.new(0, 88, 0, 58)
homeDisplayName.BackgroundTransparency = 1
homeDisplayName.Font = Enum.Font.Gotham
homeDisplayName.TextSize = 12
homeDisplayName.TextColor3 = Color3.fromRGB(200, 200, 200)
homeDisplayName.TextXAlignment = Enum.TextXAlignment.Left
homeDisplayName.Text = player.DisplayName
homeDisplayName.Parent = homePanel

local homeUserId = Instance.new("TextLabel")
homeUserId.TextStrokeTransparency = 1
homeUserId.Size = UDim2.new(0, 150, 0, 16)
homeUserId.Position = UDim2.new(0, 88, 0, 74)
homeUserId.BackgroundTransparency = 1
homeUserId.Font = Enum.Font.Gotham
homeUserId.TextSize = 12
homeUserId.TextColor3 = Color3.fromRGB(170, 170, 170)
homeUserId.TextXAlignment = Enum.TextXAlignment.Left
homeUserId.Text = "ID: " .. tostring(player.UserId)
homeUserId.Parent = homePanel

local homeSince = Instance.new("TextLabel")
homeSince.TextStrokeTransparency = 1
homeSince.Size = UDim2.new(0, 150, 0, 16)
homeSince.Position = UDim2.new(0, 88, 0, 90)
homeSince.BackgroundTransparency = 1
homeSince.Font = Enum.Font.Gotham
homeSince.TextSize = 12
homeSince.TextColor3 = Color3.fromRGB(170, 170, 170)
homeSince.TextXAlignment = Enum.TextXAlignment.Left
homeSince.Text = T("home_since") .. "—"
homeSince.Parent = homePanel

-- Hora del evento A Strange Chill: 5 dic 2026, 15:00 UTC (10 AM Eastern /
-- 8 AM Phoenix). os.date usa la zona horaria del dispositivo, asi cada
-- usuario ve la hora en SU pais. (0 locales: campos de scriptsList.)
scriptsList.EVENT_TS = 1796482800
scriptsList.EVENT_TIME = (os.date("%I:%M %p", scriptsList.EVENT_TS)):gsub("^0", "")

-- Cuenta regresiva al evento: "Faltan 17h 53m" (o "Faltan 1d 5h" si
-- falta mas de un dia, "Faltan 23m" si falta menos de una hora).
scriptsList.eventCountdownText = function()
    local left = scriptsList.EVENT_TS - os.time()
    if left <= 0 then
        return T("count_live")
    end
    local d = math.floor(left / 86400)
    local h = math.floor((left % 86400) / 3600)
    local m = math.floor((left % 3600) / 60)
    if d > 0 then
        return T("count_left") .. d .. "d " .. h .. "h"
    elseif h > 0 then
        return T("count_left") .. h .. "h " .. m .. "m"
    else
        return T("count_left") .. m .. "m"
    end
end

-- Proximo Admin Abuse: sabado 12 dic 2026, 15:00 UTC (8 AM Phoenix).
-- ADMIN_TS verificado: 1797087600 = sab 12 dic 15:00 UTC. La cuenta
-- regresiva usa el mismo formato que la del evento ("Faltan Xd Xh").
-- NO se muestra la hora en el banner (Brandon 2026-12-05): solo la
-- fecha y la cuenta regresiva en vivo.
scriptsList.ADMIN_TS = 1797692400
scriptsList.adminCountdownText = function()
    local left = scriptsList.ADMIN_TS - os.time()
    if left <= 0 then
        return T("count_live")
    end
    local d = math.floor(left / 86400)
    local h = math.floor((left % 86400) / 3600)
    local m = math.floor((left % 3600) / 60)
    if d > 0 then
        return T("count_left") .. d .. "d " .. h .. "h"
    elseif h > 0 then
        return T("count_left") .. h .. "h " .. m .. "m"
    else
        return T("count_left") .. m .. "m"
    end
end

-- Juego actual (Brandon 2026-12-16): reemplaza la caja del evento.
-- Muestra el juego donde esta, si ya hay script en el hub y un boton
-- abajo: Ejecutar si ya hay script, Pedir script si no hay (manda el pedido
-- a hub-api script_request, igual que #anadir-script).
do
    local box = Instance.new("Frame")
    box.Size = UDim2.new(0.44, -12, 0, 112)
    box.Position = UDim2.new(0.56, 0, 0, 36)
    box.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
    box.BackgroundTransparency = 0.35
    box.BorderSizePixel = 0
    box.Parent = homePanel
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 14); bc.Parent = box
    local bs = Instance.new("UIStroke"); bs.Color = Color3.fromRGB(60, 140, 255); bs.Thickness = 1; bs.Transparency = 0.35; bs.Parent = box
    local photo = Instance.new("ImageLabel")
    photo.Size = UDim2.new(0, 58, 0, 58); photo.Position = UDim2.new(0, 10, 0, 10)
    photo.BackgroundColor3 = Color3.fromRGB(45, 45, 45); photo.BorderSizePixel = 0
    photo.Image = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId or 0) .. "&w=150&h=150"
    photo.ScaleType = Enum.ScaleType.Crop; photo.Parent = box
    local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 10); pc.Parent = photo
    local tag = Instance.new("TextLabel")
    tag.TextStrokeTransparency = 1; tag.Size = UDim2.new(1, -86, 0, 14); tag.Position = UDim2.new(0, 78, 0, 10)
    tag.BackgroundTransparency = 1; tag.Font = Enum.Font.GothamBold; tag.TextSize = 11
    tag.TextColor3 = Color3.fromRGB(150, 200, 255); tag.TextXAlignment = Enum.TextXAlignment.Left
    tag.Text = "★ JUEGO ACTUAL"; tag.Parent = box
    local title = Instance.new("TextLabel")
    title.TextStrokeTransparency = 1; title.Size = UDim2.new(1, -86, 0, 38); title.Position = UDim2.new(0, 78, 0, 26)
    title.BackgroundTransparency = 1; title.Font = Enum.Font.GothamBold; title.TextSize = 17
    title.TextWrapped = true
    title.TextYAlignment = Enum.TextYAlignment.Top
    title.TextColor3 = Color3.fromRGB(255, 255, 255); title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextTruncate = Enum.TextTruncate.AtEnd; title.Text = "Roblox"; title.Parent = box
    local status = Instance.new("TextLabel")
    status.TextStrokeTransparency = 1; status.Size = UDim2.new(1, -86, 0, 14); status.Position = UDim2.new(0, 78, 0, 62)
    status.BackgroundTransparency = 1; status.Font = Enum.Font.Gotham; status.TextSize = 11
    status.TextColor3 = Color3.fromRGB(200, 220, 255); status.TextXAlignment = Enum.TextXAlignment.Left
    status.Text = "..."; status.Parent = box
    local btn = Instance.new("TextButton")
    btn.TextStrokeTransparency = 1; btn.Size = UDim2.new(1, -20, 0, 28); btn.Position = UDim2.new(0, 10, 0, 76)
    btn.BackgroundColor3 = Color3.fromRGB(60, 140, 255); btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold; btn.TextSize = 14; btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = "Pedir script"; btn.Parent = box
    local btnc = Instance.new("UICorner"); btnc.CornerRadius = UDim.new(0, 8); btnc.Parent = btn
    local gname = "Roblox"
    pcall(function()
        local info = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
        if info and type(info.Name) == "string" and info.Name ~= "" then gname = info.Name end
    end)
    title.Text = gname
    local pid = game.PlaceId or 0
    -- PlaceId -> fila: TODOS los lugares de cada universo estan en
    -- scriptsList.detectPlaces (auditoria 2026-12-18); si el PlaceId
    -- no esta (lugar nuevo), se busca por nombre en ingles/espanol.
    local byPlace = scriptsList.detectPlaces
    local normName = scriptsList.normDetectName
    local function findRow(rowName)
        for _, g in ipairs(scriptsList.games) do
            if g.name == rowName then return g end
        end
        for _, g in ipairs(scriptsList) do
            if g.name == rowName then return g end
        end
        return nil
    end
    -- Una sola ruta de deteccion: PlaceId -> GameId -> nombre
    -- (detectRowCurrent). Asi un sublugar con nombre "Juego" y
    -- PlaceId nuevo igual cae en su fila por el GameId.
    local info = nil
    local detectedRow = scriptsList.detectRowCurrent and scriptsList.detectRowCurrent(gname)
    if detectedRow then info = findRow(detectedRow) end
    if not info then
        -- Respaldo: nombre de fila contenido en el nombre del juego
        -- (cubre etiquetas nuevas tipo [W4] +1 al principio).
        local gn = normName(gname)
        local best, bestLen = nil, 0
        for _, g in ipairs(scriptsList.games) do
            local rn = normName(g.name)
            if rn == gn then
                best = g
                break
            elseif rn ~= "" and #rn > bestLen
                and string.find(" " .. gn .. " ", " " .. rn .. " ", 1, true) then
                best, bestLen = g, #rn
            end
        end
        info = best
    end
    local has = info ~= nil
    if has then title.Text = info.name end
    if has then
        status.Text = "Ya hay script en el hub"
        btn.Text = T("btn_run")
    else
        status.Text = "Todavia no hay script"
        btn.Text = "Pedir script"
    end
    local sent = false
    local runningNow = false
    btn.MouseButton1Click:Connect(function()
        if has then
            -- Idea de Brandon 2026-12-17: si ya hay script para el
            -- juego actual, el boton lo ejecuta directo (ya no dice
            -- Ver script ni Pedir script).
            if runningNow then return end
            runningNow = true
            btn.Text = "Ejecutando..."
            task.spawn(function()
                local ok = false
                if scriptsList.executeInfo then
                    ok = scriptsList.executeInfo(info)
                end
                runningNow = false
                if ok then
                    btn.Text = T("btn_open")
                    status.Text = "Script ejecutado"
                else
                    btn.Text = T("btn_run")
                    status.Text = "No se pudo, prueba otra vez"
                end
            end)
        elseif not sent then
            sent = true
            btn.Text = "Enviando..."
            task.spawn(function()
                local data = nil
                if scriptsList.hubApi then
                    data = scriptsList.hubApi("script_request", {username = player.Name, game = gname, placeId = game.PlaceId or 0, gameId = game.GameId or 0, universeId = game.GameId or 0})
                end
                if data and data.ok then
                    btn.Text = "Pedido enviado"
                    status.Text = "Lo revisamos pronto"
                else
                    sent = false
                    btn.Text = "Pedir script"
                    status.Text = "No se pudo, prueba otra vez"
                end
            end)
        end
    end)
end

-- Linea divisoria
local homeDivider = Instance.new("Frame")
homeDivider.Size = UDim2.new(1, -24, 0, 1)
homeDivider.Position = UDim2.new(0, 12, 0, 156)
homeDivider.BackgroundColor3 = Color3.fromRGB(60, 140, 255)
homeDivider.BackgroundTransparency = 0.75
homeDivider.BorderSizePixel = 0
homeDivider.Parent = homePanel

-- Estadisticas como 2 cajas visuales (numero grande + etiqueta)
-- (REDISENO azul 2026-12-11: fondo azul oscuro, borde azul, texto azul claro.)
local function makeStatBox(x, captionText)
    local box = Instance.new("Frame")
    box.Size = UDim2.new(0.5, -18, 0, 46)
    box.Position = UDim2.new(x == 12 and 0 or 0.5, x == 12 and 12 or 6, 0, 164)
    box.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
    box.BackgroundTransparency = 0.35
    box.BorderSizePixel = 0
    box.Parent = homePanel
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 10)
    bc.Parent = box
    local bs = Instance.new("UIStroke")
    bs.Color = Color3.fromRGB(60, 140, 255)
    bs.Thickness = 1
    bs.Transparency = 0.6
    bs.Parent = box
    local v = Instance.new("TextLabel")
    v.TextStrokeTransparency = 1
    v.Size = UDim2.new(1, 0, 0, 22)
    v.Position = UDim2.new(0, 0, 0, 6)
    v.BackgroundTransparency = 1
    v.Font = Enum.Font.GothamBold
    v.TextSize = 20
    v.TextColor3 = Color3.fromRGB(255, 255, 255)
    v.TextXAlignment = Enum.TextXAlignment.Center
    v.Text = "0"
    v.Parent = box
    local c = Instance.new("TextLabel")
    c.TextStrokeTransparency = 1
    c.Size = UDim2.new(1, 0, 0, 12)
    c.Position = UDim2.new(0, 0, 0, 32)
    c.BackgroundTransparency = 1
    c.Font = Enum.Font.Gotham
    c.TextSize = 9
    c.TextColor3 = Color3.fromRGB(150, 200, 255)
    c.TextXAlignment = Enum.TextXAlignment.Center
    c.Text = captionText
    c.Name = "Caption"
    c.Parent = box
    return v
end

local homeExecuted = makeStatBox(12, T("home_exec"))
local homeFavs = makeStatBox(208, T("home_fav"))

-- Cargar el avatar del usuario (no bloquea la UI)
task.spawn(function()
    local ok, thumb = pcall(function()
        return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)
    if ok and thumb and thumb ~= "" then
        homeAvatar.Image = thumb
    end
end)

-- Actualiza los datos del usuario en Inicio
local function updateHome()
    homeSince.Text = T("home_since") .. os.date("%d/%m/%Y", userData.firstUse)
    homeExecuted.Text = tostring(userData.executed)
    homeFavs.Text = tostring(favoritesCount())
end

-- Se llama cada vez que se ejecuta un script
local function onScriptExecuted(scriptName)
    userData.executed = userData.executed + 1
    saveUserData()
    updateHome()
    -- Suma 1 al contador global de ese script (para el Top 3).
    -- Con pcall: si algo falla, el contador local ya quedo bien.
    if scriptName and scriptsList.recordExecution then
        pcall(scriptsList.recordExecution, scriptName)
    end
end

-- Panel de SUGERENCIAS: formulario + mis sugerencias + ayuda corta.
local suggPanel = Instance.new("ScrollingFrame")
suggPanel.Size = UDim2.new(1, -36, 1, -124)
suggPanel.Position = UDim2.new(0, 18, 0, 80)
suggPanel.BackgroundColor3 = scriptsList.theme().card
suggPanel.BackgroundTransparency = 0.35
suggPanel.BorderSizePixel = 0
suggPanel.ScrollBarThickness = 5
suggPanel.CanvasSize = UDim2.new(0, 0, 0, 0)
suggPanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
suggPanel.Visible = false
suggPanel.Parent = content

local suggCorner = Instance.new("UICorner")
suggCorner.CornerRadius = UDim.new(0, 10)
suggCorner.Parent = suggPanel

local suggStroke = Instance.new("UIStroke")
suggStroke.Color = Color3.fromRGB(255, 255, 255)
suggStroke.Thickness = 1
suggStroke.Transparency = 0.7
suggStroke.Parent = suggPanel

local suggLayout = Instance.new("UIListLayout")
suggLayout.Padding = UDim.new(0, 6)
suggLayout.Parent = suggPanel

local suggPad = Instance.new("UIPadding")
suggPad.PaddingTop = UDim.new(0, 6)
suggPad.PaddingBottom = UDim.new(0, 12)
suggPad.PaddingLeft = UDim.new(0, 8)
suggPad.PaddingRight = UDim.new(0, 8)
suggPad.Parent = suggPanel

-- ============ SUGERENCIAS ============
-- Formulario para enviar ideas/reportes a Brandon. Se envian a su
-- canal privado de Discord (webhook). Si el envio falla, la sugerencia
-- se guarda en el archivo local y se reintenta al abrir el hub.

local SUGGESTION_MAX_CHARS = 500
local SUGGESTION_CATEGORIES = {"Nueva idea", "Nuevo script", "Nueva función", "Reportar error"}
-- Claves de traduccion de categorias y estados (el valor guardado y lo
-- que se manda a Discord sigue siendo el texto en espanol; solo el texto
-- que se ve en el hub se traduce). Campos de scriptsList, 0 locales.
scriptsList.CAT_KEYS = {["Nueva idea"] = "cat_new_idea", ["Nuevo script"] = "cat_new_script", ["Nueva función"] = "cat_new_feature", ["Reportar error"] = "cat_report"}
scriptsList.STATUS_KEYS = {["PENDIENTE"] = "status_pending", ["ENVIADA"] = "status_sent"}
-- Hosts autorizados para ejecutar scripts (auditoria 2026-12-04): el
-- boton Ejecutar solo descarga codigo de estos hosts. Si un enlace
-- apunta a otro host, no se ejecuta nada. Lista sacada de los 38
-- enlaces reales del hub (8 scripts + 30 juegos). gist se agrego en
-- v17 porque el script de Steal a Brainrot (Snipcola) vive en un Gist
-- de GitHub; es host oficial de GitHub, igual que raw.githubusercontent.
-- api.luarmor.net se agrego en v21 porque el loader de Ajjans Hub
-- (Steal an Egg, pedido por Brandon) vive ahi; su codigo va cifrado.
-- vynhub.cc se agrego en v87 porque el loader VYN HUB de Hypershot
-- SIN KEY vive ahi y de ahi manda a api.luarmor.net, ya permitido.
scriptsList.ALLOWED_SCRIPT_HOSTS = {
        ["obfuscatorhub.lol"] = true,
    ["raw.githubusercontent.com"] = true, ["moondiety.com"] = true,
    ["senahub.xyz"] = true, ["zeroinhub.com"] = true, ["zaphub.xyz"] = true,
    ["scriptblox.com"] = true, ["rifton.top"] = true, ["pastebin.com"] = true,
    ["naikoscripts.pages.dev"] = true, ["mythios.online"] = true,
    ["iridiumon.top"] = true, ["files.vapevoidware.xyz"] = true,
    ["gist.githubusercontent.com"] = true, ["api.luarmor.net"] = true, ["flowauth.net"] = true, ["rscripts.net"] = true, ["vynhub.cc"] = true, ["pastefy.app"] = true,
}
scriptsList.isAllowedScriptUrl = function(u)
    local host = tostring(u or ""):match("^https://([^/]+)")
    return host ~= nil and scriptsList.ALLOWED_SCRIPT_HOSTS[host] == true
end
-- Ejecuta el script de una fila (url) con la misma seguridad y
-- contador que el boton Ejecutar de las filas. Lo usan las filas y
-- el boton Ejecutar de la caja JUEGO ACTUAL en Inicio (Brandon
-- 2026-12-17). Devuelve true si el script corrio.
scriptsList.executeInfo = function(info)
    if not info or not info.url then return false end
    local ok = false
    if scriptsList.isAllowedScriptUrl(info.url) then
        local bodyOk, body = pcall(function() return game:HttpGet(info.url) end)
        if bodyOk and type(body) == "string" and body ~= "" then
            local fn = loadstring(body)
            if fn then
                ok = pcall(fn)
            end
        end
    end
    if ok then
        onScriptExecuted(info.name)
    end
    return ok
end
local selectedCategory = "Nueva idea"

-- Etiqueta de categoria
local suggCatLabel = Instance.new("TextLabel")
suggCatLabel.TextStrokeTransparency = 1
suggCatLabel.Size = UDim2.new(1, 0, 0, 16)
suggCatLabel.BackgroundTransparency = 1
suggCatLabel.Font = Enum.Font.GothamBold
suggCatLabel.TextSize = 12
suggCatLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
suggCatLabel.TextXAlignment = Enum.TextXAlignment.Left
suggCatLabel.Text = T("sugg_cat")
suggCatLabel.Parent = suggPanel
suggCatLabel.LayoutOrder = 1

-- Cuadro de categorias (2x2)
local suggCatFrame = Instance.new("Frame")
suggCatFrame.Size = UDim2.new(1, 0, 0, 62)
suggCatFrame.BackgroundTransparency = 1
suggCatFrame.Parent = suggPanel
suggCatFrame.LayoutOrder = 2

local catBtns = {}
local function updateCatBtns()
    for name, b in pairs(catBtns) do
        b.Text = T(scriptsList.CAT_KEYS[name] or name)
        if name == selectedCategory then
            b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            b.TextColor3 = Color3.fromRGB(0, 0, 0)
        else
            b.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
            b.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
end

for i, cat in ipairs(SUGGESTION_CATEGORIES) do
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    local b = Instance.new("TextButton")
    b.TextStrokeTransparency = 1
    b.Size = UDim2.new(0.5, -4, 0, 28)
    b.Position = UDim2.new(0.5 * col, col == 1 and 4 or 0, 0, row * 34)
    b.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = T(scriptsList.CAT_KEYS[cat] or cat)
    b.Parent = suggCatFrame
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 8)
    bc.Parent = b
    local bs = Instance.new("UIStroke")
    bs.Color = Color3.fromRGB(255, 255, 255)
    bs.Thickness = 1
    bs.Transparency = 0.6
    bs.Parent = b
    catBtns[cat] = b
    b.MouseButton1Click:Connect(function()
        selectedCategory = cat
        updateCatBtns()
    end)
end
updateCatBtns()

-- Etiqueta del texto
local suggTextLabel = Instance.new("TextLabel")
suggTextLabel.TextStrokeTransparency = 1
suggTextLabel.Size = UDim2.new(1, 0, 0, 16)
suggTextLabel.BackgroundTransparency = 1
suggTextLabel.Font = Enum.Font.GothamBold
suggTextLabel.TextSize = 12
suggTextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
suggTextLabel.TextXAlignment = Enum.TextXAlignment.Left
suggTextLabel.Text = T("sugg_yours")
suggTextLabel.Parent = suggPanel
suggTextLabel.LayoutOrder = 3

-- Caja de texto (varias lineas, max 500 caracteres)
local suggTextBox = Instance.new("TextBox")
suggTextBox.Size = UDim2.new(1, 0, 0, 64)
suggTextBox.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
suggTextBox.BorderSizePixel = 0
suggTextBox.Font = Enum.Font.Gotham
suggTextBox.TextSize = 12
suggTextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
suggTextBox.TextXAlignment = Enum.TextXAlignment.Left
suggTextBox.TextYAlignment = Enum.TextYAlignment.Top
suggTextBox.TextWrapped = true
suggTextBox.MultiLine = true
suggTextBox.TextStrokeTransparency = 1
suggTextBox.PlaceholderText = T("sugg_ph")
suggTextBox.PlaceholderColor3 = Color3.fromRGB(160, 160, 160)
suggTextBox.Text = ""
suggTextBox.ClearTextOnFocus = false
-- (Sin MaxLength: TextBox NO tiene esa propiedad en Roblox; ponerla
-- rompia todo el hub. El limite de 500 se revisa al enviar.)
suggTextBox.Parent = suggPanel
suggTextBox.LayoutOrder = 4

local suggTextCorner = Instance.new("UICorner")
suggTextCorner.CornerRadius = UDim.new(0, 8)
suggTextCorner.Parent = suggTextBox

local suggTextStroke = Instance.new("UIStroke")
suggTextStroke.Color = Color3.fromRGB(255, 255, 255)
suggTextStroke.Thickness = 1
suggTextStroke.Transparency = 0.4
suggTextStroke.Parent = suggTextBox

-- Contador de caracteres
local suggCounter = Instance.new("TextLabel")
suggCounter.TextStrokeTransparency = 1
suggCounter.Size = UDim2.new(1, 0, 0, 14)
suggCounter.BackgroundTransparency = 1
suggCounter.Font = Enum.Font.Gotham
suggCounter.TextSize = 11
suggCounter.TextColor3 = Color3.fromRGB(170, 170, 170)
suggCounter.TextXAlignment = Enum.TextXAlignment.Right
suggCounter.Text = "0/" .. tostring(SUGGESTION_MAX_CHARS)
suggCounter.Parent = suggPanel
suggCounter.LayoutOrder = 5

suggTextBox:GetPropertyChangedSignal("Text"):Connect(function()
    suggCounter.Text = tostring(#suggTextBox.Text) .. "/" .. tostring(SUGGESTION_MAX_CHARS)
end)

-- Aviso de privacidad (auditoria 2026-12-04): al enviar una sugerencia
-- se comparte el nombre de usuario de Roblox en el Discord de STAR BABY.
-- Se muestra antes del boton ENVIAR para que el usuario lo vea.
do
    local lbl = Instance.new("TextLabel")
    lbl.TextStrokeTransparency = 1
    lbl.Size = UDim2.new(1, 0, 0, 28)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 11
    lbl.TextColor3 = Color3.fromRGB(170, 170, 170)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextYAlignment = Enum.TextYAlignment.Top
    lbl.TextWrapped = true
    lbl.Text = T("sugg_privacy")
    lbl.Parent = suggPanel
    lbl.LayoutOrder = 6
    scriptsList.suggPrivacyLabel = lbl
end

-- Boton enviar
local suggSendBtn = Instance.new("TextButton")
suggSendBtn.TextStrokeTransparency = 1
suggSendBtn.Size = UDim2.new(1, 0, 0, 32)
suggSendBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
suggSendBtn.BorderSizePixel = 0
suggSendBtn.Font = Enum.Font.GothamBold
suggSendBtn.TextSize = 13
suggSendBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
suggSendBtn.Text = T("sugg_send")
suggSendBtn.Parent = suggPanel
suggSendBtn.LayoutOrder = 7

local suggSendCorner = Instance.new("UICorner")
suggSendCorner.CornerRadius = UDim.new(0, 8)
suggSendCorner.Parent = suggSendBtn

-- Estado / confirmacion
local suggStatus = Instance.new("TextLabel")
suggStatus.TextStrokeTransparency = 1
suggStatus.Size = UDim2.new(1, 0, 0, 16)
suggStatus.BackgroundTransparency = 1
suggStatus.Font = Enum.Font.Gotham
suggStatus.TextSize = 11
suggStatus.TextColor3 = Color3.fromRGB(200, 200, 200)
suggStatus.TextXAlignment = Enum.TextXAlignment.Left
suggStatus.Text = ""
suggStatus.Parent = suggPanel
suggStatus.LayoutOrder = 8

-- Separador
local suggDivider = Instance.new("Frame")
suggDivider.Size = UDim2.new(1, 0, 0, 1)
suggDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
suggDivider.BackgroundTransparency = 0.75
suggDivider.BorderSizePixel = 0
suggDivider.Parent = suggPanel
suggDivider.LayoutOrder = 9

-- Mis sugerencias (las que TU enviaste desde este dispositivo)
local suggMineLabel = Instance.new("TextLabel")
suggMineLabel.TextStrokeTransparency = 1
suggMineLabel.Size = UDim2.new(1, 0, 0, 16)
suggMineLabel.BackgroundTransparency = 1
suggMineLabel.Font = Enum.Font.GothamBold
suggMineLabel.TextSize = 12
suggMineLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
suggMineLabel.TextXAlignment = Enum.TextXAlignment.Left
suggMineLabel.Text = T("sugg_mine")
suggMineLabel.Parent = suggPanel
suggMineLabel.LayoutOrder = 10

local suggListFrame = Instance.new("Frame")
suggListFrame.Size = UDim2.new(1, 0, 0, 0)
suggListFrame.BackgroundTransparency = 1
suggListFrame.Visible = false
suggListFrame.Parent = suggPanel
suggListFrame.LayoutOrder = 12

local suggEmptyLabel = Instance.new("TextLabel")
suggEmptyLabel.TextStrokeTransparency = 1
suggEmptyLabel.Size = UDim2.new(1, 0, 0, 16)
suggEmptyLabel.BackgroundTransparency = 1
suggEmptyLabel.Font = Enum.Font.Gotham
suggEmptyLabel.TextSize = 11
suggEmptyLabel.TextColor3 = Color3.fromRGB(170, 170, 170)
suggEmptyLabel.TextXAlignment = Enum.TextXAlignment.Left
suggEmptyLabel.Text = T("sugg_none")
suggEmptyLabel.Parent = suggPanel
suggEmptyLabel.LayoutOrder = 11

-- Lista de mis sugerencias (se actualiza con refreshMySuggestions)
local function refreshMySuggestions()
    for _, child in ipairs(suggListFrame:GetChildren()) do
        if child:IsA("Frame") or child:IsA("TextLabel") then
            child:Destroy()
        end
    end
    local n = #mySuggestions
    if n == 0 then
        suggEmptyLabel.Visible = true
        suggListFrame.Visible = false
        suggListFrame.Size = UDim2.new(1, 0, 0, 0)
    else
        suggEmptyLabel.Visible = false
        suggListFrame.Visible = true
        local y = 0
        for _, sug in ipairs(mySuggestions) do
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 28)
            row.Position = UDim2.new(0, 0, 0, y)
            row.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
            row.BackgroundTransparency = 0.35
            row.BorderSizePixel = 0
            row.Parent = suggListFrame
            local rc = Instance.new("UICorner")
            rc.CornerRadius = UDim.new(0, 6)
            rc.Parent = row
            local txt = Instance.new("TextLabel")
            txt.TextStrokeTransparency = 1
            txt.Size = UDim2.new(1, -36, 1, 0)
            txt.Position = UDim2.new(0, 0, 0, 0)
            txt.BackgroundTransparency = 1
            txt.Font = Enum.Font.Gotham
            txt.TextSize = 11
            txt.TextColor3 = Color3.fromRGB(200, 200, 200)
            txt.TextXAlignment = Enum.TextXAlignment.Left
            txt.TextTruncate = Enum.TextTruncate.AtEnd
            local short = sug.text
            if #short > 40 then short = short:sub(1, 40) .. "..." end
            txt.Text = "  [" .. T(scriptsList.CAT_KEYS[sug.category] or sug.category) .. "] " .. short .. " — " .. T(scriptsList.STATUS_KEYS[sug.status] or sug.status)
            txt.Parent = row
            -- Boton para borrar mi sugerencia de la lista (solo de aqui:
            -- lo que ya se mando al Discord de Brandon se queda ahi).
            -- Es una X: el lapiz no se ve en Roblox (sale un cuadrito).
            local delBtn = Instance.new("TextButton")
            delBtn.TextStrokeTransparency = 1
            delBtn.Size = UDim2.new(0, 24, 0, 20)
            delBtn.Position = UDim2.new(1, -28, 0, 4)
            delBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
            delBtn.BorderSizePixel = 0
            delBtn.Font = Enum.Font.GothamBold
            delBtn.TextSize = 12
            delBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            delBtn.Text = "X"
            delBtn.Parent = row
            local dc = Instance.new("UICorner")
            dc.CornerRadius = UDim.new(0, 5)
            dc.Parent = delBtn
            delBtn.MouseButton1Click:Connect(function()
                for i, s in ipairs(mySuggestions) do
                    if s == sug then
                        table.remove(mySuggestions, i)
                        break
                    end
                end
                saveSuggestions()
                refreshMySuggestions()
            end)
            y = y + 34
        end
        suggListFrame.Size = UDim2.new(1, 0, 0, y - 6)
    end
end

-- Ayuda corta (para no perder el soporte que estaba en Ayuda)
local suggHelpLabel = Instance.new("TextLabel")
suggHelpLabel.TextStrokeTransparency = 1
suggHelpLabel.Size = UDim2.new(1, 0, 0, 28)
suggHelpLabel.BackgroundTransparency = 1
suggHelpLabel.Font = Enum.Font.Gotham
suggHelpLabel.TextSize = 11
suggHelpLabel.TextColor3 = Color3.fromRGB(170, 170, 170)
suggHelpLabel.TextXAlignment = Enum.TextXAlignment.Left
suggHelpLabel.TextYAlignment = Enum.TextYAlignment.Top
suggHelpLabel.TextWrapped = true
suggHelpLabel.Text = T("sugg_help")
suggHelpLabel.Parent = suggPanel
suggHelpLabel.LayoutOrder = 13

-- (La seccion del propietario y el boton "Copiar link de Discord" se
-- quitaron en v16 por peticion de Brandon. El panel del propietario
-- sigue en el codigo pero ya no tiene boton para abrirse.)

-- Enviar la sugerencia (boton)
suggSendBtn.MouseButton1Click:Connect(function()
    local text = suggTextBox.Text or ""
    text = text:gsub("^%s+", ""):gsub("%s+$", "")
    if text == "" then
        suggStatus.Text = T("sugg_write_first")
        return
    end
    if #text > SUGGESTION_MAX_CHARS then
        suggStatus.Text = T("sugg_too_long")
        return
    end
    local sug = {
        id = "SB-" .. tostring(os.time()) .. "-" .. tostring(math.random(100, 999)),
        category = selectedCategory,
        text = text,
        date = os.date("%d/%m/%Y %H:%M"),
        status = "PENDIENTE",
    }
    local sent = false
    sent = sendSuggestionToDiscord(sug)
    if sent then
        sug.status = "ENVIADA"
        suggStatus.Text = T("sugg_sent")
    else
        sug.status = "PENDIENTE"
        suggStatus.Text = T("sugg_saved")
    end
    table.insert(mySuggestions, 1, sug)
    saveSuggestions()
    refreshMySuggestions()
    suggTextBox.Text = ""
    suggCounter.Text = "0/" .. tostring(SUGGESTION_MAX_CHARS)
end)

-- (El boton "Panel del propietario" se quito en v16 por peticion de
-- Brandon. El panel sigue en el codigo pero ya no tiene boton.)

-- Panel de INFO: filas ordenadas + enlace de la pagina + copiar
local infoPanel = Instance.new("Frame")
infoPanel.Size = UDim2.new(1, -36, 1, -124)
infoPanel.Position = UDim2.new(0, 18, 0, 80)
infoPanel.BackgroundColor3 = scriptsList.theme().card
infoPanel.BackgroundTransparency = 0.35
infoPanel.BorderSizePixel = 0
infoPanel.Visible = false
infoPanel.Parent = content

local infoCorner = Instance.new("UICorner")
infoCorner.CornerRadius = UDim.new(0, 10)
infoCorner.Parent = infoPanel

local infoStroke = Instance.new("UIStroke")
infoStroke.Color = Color3.fromRGB(255, 255, 255)
infoStroke.Thickness = 1
infoStroke.Transparency = 0.7
infoStroke.Parent = infoPanel

local infoTitle = Instance.new("TextLabel")
infoTitle.TextStrokeTransparency = 1
infoTitle.Size = UDim2.new(1, -24, 0, 16)
infoTitle.Position = UDim2.new(0, 12, 0, 12)
infoTitle.BackgroundTransparency = 1
infoTitle.Font = Enum.Font.GothamBold
infoTitle.TextSize = 13
infoTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
infoTitle.TextXAlignment = Enum.TextXAlignment.Left
infoTitle.Text = "★  STAR BABY SCRIPTS"
infoTitle.Parent = infoPanel

-- Fila de info: etiqueta a la izquierda, valor a la derecha
local function makeInfoRow(y, labelText, valueText, storeKey)
    local l = Instance.new("TextLabel")
    l.TextStrokeTransparency = 1
    l.Size = UDim2.new(0, 90, 0, 18)
    l.Position = UDim2.new(0, 12, 0, y)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.Gotham
    l.TextSize = 12
    l.TextColor3 = Color3.fromRGB(170, 170, 170)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Text = labelText
    l.Parent = infoPanel
    if storeKey then scriptsList[storeKey] = l end
    local v = Instance.new("TextLabel")
    v.TextStrokeTransparency = 1
    v.Size = UDim2.new(1, -110, 0, 18)
    v.Position = UDim2.new(0, 102, 0, y)
    v.BackgroundTransparency = 1
    v.Font = Enum.Font.GothamBold
    v.TextSize = 12
    v.TextColor3 = Color3.fromRGB(255, 255, 255)
    v.TextXAlignment = Enum.TextXAlignment.Right
    v.Text = valueText
    v.Parent = infoPanel
    return v
end

makeInfoRow(36, T("info_version"), "v" .. tostring(HUB_VERSION), "infoVersionLabel")
makeInfoRow(56, T("info_state"), "Online", "infoStateLabel")
local infoScriptsValue = makeInfoRow(76, T("info_scripts_row"), tostring(#scriptsList), "infoScriptsLabel")

-- Fila Discord (2026-11-30): link del servidor nuevo STAR BABY SCRIPTS.
-- El valor es un boton: al tocarlo copia la invitacion. Todo en do-block
-- para no sumar locales al chunk principal (limite 200 de Lua).
do
    local DISCORD_URL = "https://discord.gg/UHyqnW2cE7"
    local dl = Instance.new("TextLabel")
    dl.TextStrokeTransparency = 1
    dl.Size = UDim2.new(0, 90, 0, 18)
    dl.Position = UDim2.new(0, 12, 0, 96)
    dl.BackgroundTransparency = 1
    dl.Font = Enum.Font.Gotham
    dl.TextSize = 12
    dl.TextColor3 = Color3.fromRGB(170, 170, 170)
    dl.TextXAlignment = Enum.TextXAlignment.Left
    dl.Text = "Discord"
    dl.Parent = infoPanel
    local dv = Instance.new("TextButton")
    dv.TextStrokeTransparency = 1
    dv.Size = UDim2.new(1, -110, 0, 18)
    dv.Position = UDim2.new(0, 102, 0, 96)
    dv.BackgroundTransparency = 1
    dv.Font = Enum.Font.GothamBold
    dv.TextSize = 12
    dv.TextColor3 = Color3.fromRGB(255, 255, 255)
    dv.TextXAlignment = Enum.TextXAlignment.Right
    dv.Text = "discord.gg/UHyqnW2cE7"
    dv.Parent = infoPanel
    dv.MouseButton1Click:Connect(function()
        local ok = false
        pcall(function()
            if setclipboard then
                setclipboard(DISCORD_URL)
                ok = true
            end
        end)
        if ok then
            dv.Text = T("info_copied")
        else
            dv.Text = T("info_nocopy")
        end
        task.delay(1.5, function()
            dv.Text = "discord.gg/UHyqnW2cE7"
        end)
    end)
end

-- Linea divisoria
local infoDivider = Instance.new("Frame")
infoDivider.Size = UDim2.new(1, -24, 0, 1)
infoDivider.Position = UDim2.new(0, 12, 0, 118)
infoDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
infoDivider.BackgroundTransparency = 0.75
infoDivider.BorderSizePixel = 0
infoDivider.Parent = infoPanel

local infoPageLabel = Instance.new("TextLabel")
infoPageLabel.TextStrokeTransparency = 1
infoPageLabel.Size = UDim2.new(1, -24, 0, 12)
infoPageLabel.Position = UDim2.new(0, 12, 0, 126)
infoPageLabel.BackgroundTransparency = 1
infoPageLabel.Font = Enum.Font.Gotham
infoPageLabel.TextSize = 11
infoPageLabel.TextColor3 = Color3.fromRGB(170, 170, 170)
infoPageLabel.TextXAlignment = Enum.TextXAlignment.Left
infoPageLabel.Text = T("info_page")
infoPageLabel.Parent = infoPanel

local infoPageUrl = Instance.new("TextLabel")
infoPageUrl.TextStrokeTransparency = 1
infoPageUrl.Size = UDim2.new(1, -24, 0, 14)
infoPageUrl.Position = UDim2.new(0, 12, 0, 140)
infoPageUrl.BackgroundTransparency = 1
infoPageUrl.Font = Enum.Font.Gotham
infoPageUrl.TextSize = 11
infoPageUrl.TextColor3 = Color3.fromRGB(255, 255, 255)
infoPageUrl.TextXAlignment = Enum.TextXAlignment.Left
infoPageUrl.Text = PAGE_URL
infoPageUrl.Parent = infoPanel

-- Boton para copiar el link de la pagina
local copyPageBtn = Instance.new("TextButton")
copyPageBtn.TextStrokeTransparency = 1
copyPageBtn.Size = UDim2.new(0.5, -12, 0, 32)
copyPageBtn.Position = UDim2.new(0, 8, 1, -40)
copyPageBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
copyPageBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
copyPageBtn.Font = Enum.Font.GothamBold
copyPageBtn.TextSize = 13
copyPageBtn.Text = T("info_copy_page")
copyPageBtn.Parent = infoPanel

local copyPageCorner = Instance.new("UICorner")
copyPageCorner.CornerRadius = UDim.new(0, 8)
copyPageCorner.Parent = copyPageBtn

copyPageBtn.MouseButton1Click:Connect(function()
    local ok = false
    pcall(function()
        if setclipboard then
            setclipboard(PAGE_URL)
            ok = true
        end
    end)
    if ok then
        copyPageBtn.Text = T("info_copied")
    else
        copyPageBtn.Text = T("info_nocopy")
    end
    task.delay(1.5, function()
        copyPageBtn.Text = T("info_copy_page")
    end)
end)

-- Boton para copiar el link de Discord (junto al de la pagina).
-- En do-block para no sumar locales al chunk (limite 200); se guarda en
-- scriptsList para que applyLang lo pueda re-textualizar.
do
    local copyDiscordBtn = Instance.new("TextButton")
    copyDiscordBtn.TextStrokeTransparency = 1
    copyDiscordBtn.Size = UDim2.new(0.5, -12, 0, 32)
    copyDiscordBtn.Position = UDim2.new(0.5, 4, 1, -40)
    copyDiscordBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    copyDiscordBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
    copyDiscordBtn.Font = Enum.Font.GothamBold
    copyDiscordBtn.TextSize = 13
    copyDiscordBtn.Text = T("info_copy_discord")
    copyDiscordBtn.Parent = infoPanel
    local copyDiscordCorner = Instance.new("UICorner")
    copyDiscordCorner.CornerRadius = UDim.new(0, 8)
    copyDiscordCorner.Parent = copyDiscordBtn
    scriptsList.copyDiscordBtn = copyDiscordBtn
    copyDiscordBtn.MouseButton1Click:Connect(function()
        local ok = false
        pcall(function()
            if setclipboard then
                setclipboard("https://discord.gg/UHyqnW2cE7")
                ok = true
            end
        end)
        if ok then
            copyDiscordBtn.Text = T("info_copied")
        else
            copyDiscordBtn.Text = T("info_nocopy")
        end
        task.delay(1.5, function()
            copyDiscordBtn.Text = T("info_copy_discord")
        end)
    end)
end

-- Barra de estado (abajo): 3 elementos distribuidos uniformemente
local statusBar = Instance.new("Frame")
statusBar.Size = UDim2.new(1, -28, 0, 26)
statusBar.Position = UDim2.new(0, 14, 1, -40)
statusBar.BackgroundColor3 = scriptsList.theme().card
statusBar.BackgroundTransparency = 0.35
statusBar.BorderSizePixel = 0
statusBar.Parent = content

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 8)
statusCorner.Parent = statusBar

local statusStroke = Instance.new("UIStroke")
statusStroke.Color = Color3.fromRGB(255, 255, 255)
statusStroke.Thickness = 1
statusStroke.Transparency = 0.7
statusStroke.Parent = statusBar

local statusText = Instance.new("TextLabel")
statusText.TextStrokeTransparency = 1
statusText.Size = UDim2.new(0, 120, 1, 0)
statusText.Position = UDim2.new(0, 10, 0, 0)
statusText.BackgroundTransparency = 1
statusText.Font = Enum.Font.GothamBold
statusText.TextSize = 11
statusText.TextColor3 = Color3.fromRGB(255, 255, 255)
statusText.TextXAlignment = Enum.TextXAlignment.Left
statusText.TextTruncate = Enum.TextTruncate.AtEnd
statusText.Text = T("info_status")
statusText.Parent = statusBar

local statusCount = Instance.new("TextLabel")
statusCount.TextStrokeTransparency = 1
statusCount.Size = UDim2.new(0, 120, 1, 0)
statusCount.Position = UDim2.new(0, 141, 0, 0)
statusCount.BackgroundTransparency = 1
statusCount.Font = Enum.Font.GothamBold
statusCount.TextSize = 11
statusCount.TextColor3 = Color3.fromRGB(255, 255, 255)
statusCount.TextXAlignment = Enum.TextXAlignment.Center
statusCount.TextTruncate = Enum.TextTruncate.AtEnd
statusCount.Text = T("info_scripts") .. "0"
statusCount.Parent = statusBar

local statusBrand = Instance.new("TextLabel")
statusBrand.TextStrokeTransparency = 1
statusBrand.Size = UDim2.new(0, 120, 1, 0)
statusBrand.Position = UDim2.new(0, 272, 0, 0)
statusBrand.BackgroundTransparency = 1
statusBrand.Font = Enum.Font.GothamBold
statusBrand.TextSize = 11
statusBrand.TextColor3 = Color3.fromRGB(255, 255, 255)
statusBrand.TextXAlignment = Enum.TextXAlignment.Right
statusBrand.TextTruncate = Enum.TextTruncate.AtEnd
statusBrand.Text = "★ STAR BABY"
statusBrand.Parent = statusBar

-- ============ PANEL DEL PROPIETARIO ============
-- Solo se abre con TU cuenta (el boton solo existe si tu UserId es el
-- del propietario) y con la contrasena correcta. La contrasena NUNCA
-- se guarda en el codigo: solo su huella (hash) en TU archivo local.
local ownerPanel = Instance.new("Frame")
ownerPanel.Size = UDim2.new(1, -36, 1, -124)
ownerPanel.Position = UDim2.new(0, 18, 0, 80)
ownerPanel.BackgroundColor3 = scriptsList.theme().card
ownerPanel.BorderSizePixel = 0
ownerPanel.Visible = false
ownerPanel.Parent = content

local ownerCorner = Instance.new("UICorner")
ownerCorner.CornerRadius = UDim.new(0, 10)
ownerCorner.Parent = ownerPanel

local ownerStroke = Instance.new("UIStroke")
ownerStroke.Color = Color3.fromRGB(255, 255, 255)
ownerStroke.Thickness = 1
ownerStroke.Transparency = 0.7
ownerStroke.Parent = ownerPanel

local ownerTitle = Instance.new("TextLabel")
ownerTitle.TextStrokeTransparency = 1
ownerTitle.Size = UDim2.new(1, -24, 0, 16)
ownerTitle.Position = UDim2.new(0, 12, 0, 12)
ownerTitle.BackgroundTransparency = 1
ownerTitle.Font = Enum.Font.GothamBold
ownerTitle.TextSize = 13
ownerTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
ownerTitle.TextXAlignment = Enum.TextXAlignment.Left
ownerTitle.Text = "PANEL DEL PROPIETARIO"
ownerTitle.Parent = ownerPanel

-- Fila de info del propietario: etiqueta a la izquierda, valor a la derecha
local function makeOwnerRow(y, labelText, valueText)
    local l = Instance.new("TextLabel")
    l.TextStrokeTransparency = 1
    l.Size = UDim2.new(0, 90, 0, 18)
    l.Position = UDim2.new(0, 12, 0, y)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.Gotham
    l.TextSize = 12
    l.TextColor3 = Color3.fromRGB(170, 170, 170)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Text = labelText
    l.Parent = ownerPanel
    local v = Instance.new("TextLabel")
    v.TextStrokeTransparency = 1
    v.Size = UDim2.new(1, -110, 0, 18)
    v.Position = UDim2.new(0, 102, 0, y)
    v.BackgroundTransparency = 1
    v.Font = Enum.Font.GothamBold
    v.TextSize = 12
    v.TextColor3 = Color3.fromRGB(255, 255, 255)
    v.TextXAlignment = Enum.TextXAlignment.Right
    v.Text = valueText
    v.Parent = ownerPanel
    return v
end

makeOwnerRow(36, "Propietario", "@" .. player.Name)
makeOwnerRow(56, "ID", tostring(player.UserId))

local ownerDivider = Instance.new("Frame")
ownerDivider.Size = UDim2.new(1, -24, 0, 1)
ownerDivider.Position = UDim2.new(0, 12, 0, 78)
ownerDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
ownerDivider.BackgroundTransparency = 0.75
ownerDivider.BorderSizePixel = 0
ownerDivider.Parent = ownerPanel

local changePassBtn = Instance.new("TextButton")
changePassBtn.TextStrokeTransparency = 1
changePassBtn.Size = UDim2.new(1, -16, 0, 28)
changePassBtn.Position = UDim2.new(0, 8, 0, 86)
changePassBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
changePassBtn.BorderSizePixel = 0
changePassBtn.Font = Enum.Font.GothamBold
changePassBtn.TextSize = 13
changePassBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
changePassBtn.Text = "Cambiar contraseña"
changePassBtn.Parent = ownerPanel

local changePassCorner = Instance.new("UICorner")
changePassCorner.CornerRadius = UDim.new(0, 8)
changePassCorner.Parent = changePassBtn

local resetBtn = Instance.new("TextButton")
resetBtn.TextStrokeTransparency = 1
resetBtn.Size = UDim2.new(1, -16, 0, 28)
resetBtn.Position = UDim2.new(0, 8, 0, 120)
resetBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
resetBtn.BorderSizePixel = 0
resetBtn.Font = Enum.Font.GothamBold
resetBtn.TextSize = 13
resetBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
resetBtn.Text = T("reset_data")
resetBtn.Parent = ownerPanel

local resetCorner = Instance.new("UICorner")
resetCorner.CornerRadius = UDim.new(0, 8)
resetCorner.Parent = resetBtn

local ownerBackBtn = Instance.new("TextButton")
ownerBackBtn.TextStrokeTransparency = 1
ownerBackBtn.Size = UDim2.new(1, -16, 0, 28)
ownerBackBtn.Position = UDim2.new(0, 8, 0, 154)
ownerBackBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
ownerBackBtn.BorderSizePixel = 0
ownerBackBtn.Font = Enum.Font.GothamBold
ownerBackBtn.TextSize = 13
ownerBackBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ownerBackBtn.Text = "Volver"
ownerBackBtn.Parent = ownerPanel

local ownerBackCorner = Instance.new("UICorner")
ownerBackCorner.CornerRadius = UDim.new(0, 8)
ownerBackCorner.Parent = ownerBackBtn

local ownerBackStroke = Instance.new("UIStroke")
ownerBackStroke.Color = Color3.fromRGB(255, 255, 255)
ownerBackStroke.Thickness = 1
ownerBackStroke.Transparency = 0.6
ownerBackStroke.Parent = ownerBackBtn

-- Ventana de la contrasena (se muestra encima del contenido)
local ownerLockFrame = Instance.new("Frame")
ownerLockFrame.Size = UDim2.new(1, -36, 1, -124)
ownerLockFrame.Position = UDim2.new(0, 18, 0, 80)
ownerLockFrame.BackgroundColor3 = Color3.fromRGB(16, 16, 19)
ownerLockFrame.BorderSizePixel = 0
ownerLockFrame.Visible = false
ownerLockFrame.Parent = content

local lockCorner = Instance.new("UICorner")
lockCorner.CornerRadius = UDim.new(0, 10)
lockCorner.Parent = ownerLockFrame

local lockStroke = Instance.new("UIStroke")
lockStroke.Color = Color3.fromRGB(255, 255, 255)
lockStroke.Thickness = 1
lockStroke.Transparency = 0.7
lockStroke.Parent = ownerLockFrame

local lockTitle = Instance.new("TextLabel")
lockTitle.TextStrokeTransparency = 1
lockTitle.Size = UDim2.new(1, -24, 0, 16)
lockTitle.Position = UDim2.new(0, 12, 0, 12)
lockTitle.BackgroundTransparency = 1
lockTitle.Font = Enum.Font.GothamBold
lockTitle.TextSize = 13
lockTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
lockTitle.TextXAlignment = Enum.TextXAlignment.Left
lockTitle.Text = "Contraseña del propietario"
lockTitle.Parent = ownerLockFrame

local lockPassBox = Instance.new("TextBox")
lockPassBox.Size = UDim2.new(1, -16, 0, 32)
lockPassBox.Position = UDim2.new(0, 8, 0, 44)
lockPassBox.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
lockPassBox.BorderSizePixel = 0
lockPassBox.Font = Enum.Font.Gotham
lockPassBox.TextSize = 12
lockPassBox.TextColor3 = Color3.fromRGB(255, 255, 255)
lockPassBox.TextXAlignment = Enum.TextXAlignment.Left
lockPassBox.TextStrokeTransparency = 1
lockPassBox.PlaceholderText = "Escribe tu contraseña"
lockPassBox.PlaceholderColor3 = Color3.fromRGB(160, 160, 160)
lockPassBox.Text = ""
lockPassBox.ClearTextOnFocus = false
lockPassBox.Parent = ownerLockFrame

local lockPassCorner = Instance.new("UICorner")
lockPassCorner.CornerRadius = UDim.new(0, 8)
lockPassCorner.Parent = lockPassBox

local lockPassStroke = Instance.new("UIStroke")
lockPassStroke.Color = Color3.fromRGB(255, 255, 255)
lockPassStroke.Thickness = 1
lockPassStroke.Transparency = 0.4
lockPassStroke.Parent = lockPassBox

local lockPassBox2 = Instance.new("TextBox")
lockPassBox2.Size = UDim2.new(1, -16, 0, 32)
lockPassBox2.Position = UDim2.new(0, 8, 0, 84)
lockPassBox2.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
lockPassBox2.BorderSizePixel = 0
lockPassBox2.Font = Enum.Font.Gotham
lockPassBox2.TextSize = 12
lockPassBox2.TextColor3 = Color3.fromRGB(255, 255, 255)
lockPassBox2.TextXAlignment = Enum.TextXAlignment.Left
lockPassBox2.TextStrokeTransparency = 1
lockPassBox2.PlaceholderText = "Repite la contraseña"
lockPassBox2.PlaceholderColor3 = Color3.fromRGB(160, 160, 160)
lockPassBox2.Text = ""
lockPassBox2.ClearTextOnFocus = false
lockPassBox2.Visible = false
lockPassBox2.Parent = ownerLockFrame

local lockPass2Corner = Instance.new("UICorner")
lockPass2Corner.CornerRadius = UDim.new(0, 8)
lockPass2Corner.Parent = lockPassBox2

local lockPass2Stroke = Instance.new("UIStroke")
lockPass2Stroke.Color = Color3.fromRGB(255, 255, 255)
lockPass2Stroke.Thickness = 1
lockPass2Stroke.Transparency = 0.4
lockPass2Stroke.Parent = lockPassBox2

local lockStatus = Instance.new("TextLabel")
lockStatus.TextStrokeTransparency = 1
lockStatus.Size = UDim2.new(1, -16, 0, 12)
lockStatus.Position = UDim2.new(0, 8, 0, 120)
lockStatus.BackgroundTransparency = 1
lockStatus.Font = Enum.Font.Gotham
lockStatus.TextSize = 11
lockStatus.TextColor3 = Color3.fromRGB(200, 200, 200)
lockStatus.TextXAlignment = Enum.TextXAlignment.Left
lockStatus.Text = ""
lockStatus.Parent = ownerLockFrame

local lockActionBtn = Instance.new("TextButton")
lockActionBtn.TextStrokeTransparency = 1
lockActionBtn.Size = UDim2.new(1, -16, 0, 30)
lockActionBtn.Position = UDim2.new(0, 8, 0, 138)
lockActionBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
lockActionBtn.BorderSizePixel = 0
lockActionBtn.Font = Enum.Font.GothamBold
lockActionBtn.TextSize = 13
lockActionBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
lockActionBtn.Text = "Entrar"
lockActionBtn.Parent = ownerLockFrame

local lockActionCorner = Instance.new("UICorner")
lockActionCorner.CornerRadius = UDim.new(0, 8)
lockActionCorner.Parent = lockActionBtn

local lockCancelBtn = Instance.new("TextButton")
lockCancelBtn.TextStrokeTransparency = 1
lockCancelBtn.Size = UDim2.new(1, -16, 0, 24)
lockCancelBtn.Position = UDim2.new(0, 8, 0, 174)
lockCancelBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
lockCancelBtn.BorderSizePixel = 0
lockCancelBtn.Font = Enum.Font.GothamBold
lockCancelBtn.TextSize = 12
lockCancelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
lockCancelBtn.Text = "Cancelar"
lockCancelBtn.Parent = ownerLockFrame

local lockCancelCorner = Instance.new("UICorner")
lockCancelCorner.CornerRadius = UDim.new(0, 8)
lockCancelCorner.Parent = lockCancelBtn

local lockCancelStroke = Instance.new("UIStroke")
lockCancelStroke.Color = Color3.fromRGB(255, 255, 255)
lockCancelStroke.Thickness = 1
lockCancelStroke.Transparency = 0.6
lockCancelStroke.Parent = lockCancelBtn

-- Logica del panel del propietario
local lockMode = "enter" -- "enter" | "set" | "change"
local lockReturn = "sugg" -- a donde volver al cancelar ("sugg" o "owner")

local function hideOwnerLock()
    ownerLockFrame.Visible = false
    lockPassBox.Text = ""
    lockPassBox2.Text = ""
    lockStatus.Text = ""
end

local function openOwnerPanel()
    ownerPanel.Visible = true
    suggPanel.Visible = false
    ownerLockFrame.Visible = false
    listScroll.Visible = false
    searchFrame.Visible = false
    homePanel.Visible = false
    infoPanel.Visible = false
end

local function closeOwnerPanel()
    ownerPanel.Visible = false
    suggPanel.Visible = true
end

local function showOwnerLock(mode, returnTo)
    lockMode = mode
    lockReturn = returnTo or "sugg"
    lockPassBox.Text = ""
    lockPassBox2.Text = ""
    lockStatus.Text = ""
    if mode == "enter" then
        lockTitle.Text = "Contraseña del propietario"
        lockPassBox.PlaceholderText = "Escribe tu contraseña"
        lockPassBox2.Visible = false
        lockActionBtn.Text = "Entrar"
    elseif mode == "set" then
        lockTitle.Text = "Crea tu contraseña"
        lockPassBox.PlaceholderText = "Nueva contraseña"
        lockPassBox2.PlaceholderText = "Repite la contraseña"
        lockPassBox2.Visible = true
        lockActionBtn.Text = "Guardar"
    elseif mode == "change" then
        lockTitle.Text = "Cambiar contraseña"
        lockPassBox.PlaceholderText = "Contraseña actual"
        lockPassBox2.PlaceholderText = "Nueva contraseña"
        lockPassBox2.Visible = true
        lockActionBtn.Text = "Cambiar"
    end
    ownerLockFrame.Visible = true
    suggPanel.Visible = false
    ownerPanel.Visible = false
    listScroll.Visible = false
    searchFrame.Visible = false
    homePanel.Visible = false
    infoPanel.Visible = false
end

lockActionBtn.MouseButton1Click:Connect(function()
    if lockMode == "enter" then
        if userData.ownerPassHash and hashPassword(lockPassBox.Text) == userData.ownerPassHash then
            hideOwnerLock()
            openOwnerPanel()
        else
            lockStatus.Text = "Contraseña incorrecta"
        end
    elseif lockMode == "set" then
        if lockPassBox.Text == "" then
            lockStatus.Text = "Escribe una contraseña"
        elseif lockPassBox.Text ~= lockPassBox2.Text then
            lockStatus.Text = "Las contraseñas no coinciden"
        else
            userData.ownerPassHash = hashPassword(lockPassBox.Text)
            saveUserData()
            hideOwnerLock()
            openOwnerPanel()
        end
    elseif lockMode == "change" then
        if not userData.ownerPassHash or hashPassword(lockPassBox.Text) ~= userData.ownerPassHash then
            lockStatus.Text = "La contraseña actual no es correcta"
        elseif lockPassBox2.Text == "" then
            lockStatus.Text = "Escribe la nueva contraseña"
        else
            userData.ownerPassHash = hashPassword(lockPassBox2.Text)
            saveUserData()
            hideOwnerLock()
            lockStatus.Text = ""
            ownerPanel.Visible = true
        end
    end
end)

lockCancelBtn.MouseButton1Click:Connect(function()
    hideOwnerLock()
    if lockReturn == "owner" then
        ownerPanel.Visible = true
    else
        suggPanel.Visible = true
    end
end)

changePassBtn.MouseButton1Click:Connect(function()
    showOwnerLock("change", "owner")
end)

ownerBackBtn.MouseButton1Click:Connect(function()
    closeOwnerPanel()
end)

-- Crear las filas de scripts
local rowFrames = {}
local favBtns = {}

-- Referencias a las etiquetas de cada fila (nombre, descripcion, boton,
-- etiqueta de key) para re-escribirlas cuando cambia el idioma: las
-- filas se crean una sola vez al cargar y refreshList() solo las
-- muestra/oculta, asi que sin esto las filas se quedaban en el idioma
-- viejo. Va en scriptsList para no gastar un local del chunk (limite 200).
scriptsList.rowLabels = {}
scriptsList.reported = {} -- scripts ya reportados en esta sesion (por nombre)

local function refreshList()
    local count = 0
    local q = searchText ~= "" and string.lower(searchText) or nil -- texto de busqueda, en minusculas
    -- Se recorren las dos listas (1 = scripts de Steal an Egg, 2 = juegos).
    -- Scripts solo se ve en Scripts/Favoritos, Juegos solo en Juegos/
    -- Favoritos; en Favoritos salen los favoritos de las dos listas. La
    -- busqueda filtra por nombre (ingles o traducido) en las tres vistas.
    for listIndex, list in ipairs({scriptsList, scriptsList.games}) do
        for _, info in ipairs(list) do
            local row = rowFrames[info.name]
            if row then
                local show = true
                if currentView == "Scripts" and listIndex == 2 then
                    show = false
                elseif currentView == "Juegos" and listIndex == 1 then
                    show = false
                elseif currentView == "Favoritos" and not favorites[info.name] then
                    show = false
                end
                if show and q and not string.find(string.lower(info.name), q, 1, true) and not string.find(string.lower(scriptsList.translateName(info.name)), q, 1, true) then
                    show = false
                end
                row.Visible = show
                if show then count = count + 1 end
            end
        end
    end
    -- Mensaje elegante segun la vista, solo cuando no hay nada que mostrar
    if count == 0 then
        emptyLabel.Visible = true
        if currentView == "Favoritos" then
            emptyLabel.Text = T("empty_nofav")
        elseif currentView == "Juegos" then
            emptyLabel.Text = T("empty_nogames")
        elseif #scriptsList == 0 then
            emptyLabel.Text = T("empty_noscripts_add")
        else
            emptyLabel.Text = T("empty_noresults")
        end
    else
        emptyLabel.Visible = false
    end
    statusCount.Text = T("info_scripts") .. tostring(#scriptsList)
end


-- ============ CHAT EN VIVO ============
-- Chat en vivo con la comunidad (Brandon 2026-12-05): los mensajes van
-- al servidor (Edge Function hub-api, chat-send / chat-get) y se guardan
-- en la tabla hub_chat de Supabase. Se muestra el nombre de usuario de
-- Roblox (igual que en Sugerencias); el UserId NO se manda al servidor.
-- Sin moderacion automatica: Brandon borra los mensajes malos desde la
-- tabla hub_chat en Supabase. Todo el estado vive en scriptsList
-- (0 locales nuevos del chunk principal, limite 200 de Lua).
do
    -- Estado del chat (campos de scriptsList, no locales del chunk).
    scriptsList.chatLastId = 0
    scriptsList.chatRows = {}
    scriptsList.chatMaxRows = 50
    scriptsList.chatMaxChars = 200

    -- Panel del chat (misma posicion y tamano que los demas paneles).
    local panel = Instance.new("Frame")
    panel.Size = UDim2.new(1, -36, 1, -124)
    panel.Position = UDim2.new(0, 18, 0, 80)
    panel.BackgroundColor3 = Color3.fromRGB(16, 16, 19)
    panel.BorderSizePixel = 0
    panel.Visible = false
    panel.Parent = content
    local panelCorner = Instance.new("UICorner")
    panelCorner.CornerRadius = UDim.new(0, 10)
    panelCorner.Parent = panel
    local panelStroke = Instance.new("UIStroke")
    panelStroke.Color = Color3.fromRGB(255, 255, 255)
    panelStroke.Thickness = 1
    panelStroke.Transparency = 0.7
    panelStroke.Parent = panel
    scriptsList.chatPanel = panel

    -- Lista de mensajes (scroll, los nuevos van abajo).
    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.new(1, -16, 0, 136)
    list.Position = UDim2.new(0, 8, 0, 8)
    list.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 4
    list.CanvasSize = UDim2.new(0, 0, 0, 0)
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.Parent = panel
    local listCorner = Instance.new("UICorner")
    listCorner.CornerRadius = UDim.new(0, 8)
    listCorner.Parent = list
    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 4)
    listLayout.Parent = list
    local listPad = Instance.new("UIPadding")
    listPad.PaddingTop = UDim.new(0, 6)
    listPad.PaddingBottom = UDim.new(0, 6)
    listPad.PaddingLeft = UDim.new(0, 8)
    listPad.PaddingRight = UDim.new(0, 8)
    listPad.Parent = list
    scriptsList.chatList = list

    -- Aviso cuando no hay mensajes todavia.
    local empty = Instance.new("TextLabel")
    empty.Size = UDim2.new(1, 0, 0, 16)
    empty.BackgroundTransparency = 1
    empty.Font = Enum.Font.Gotham
    empty.TextSize = 12
    empty.TextColor3 = Color3.fromRGB(170, 170, 170)
    empty.TextStrokeTransparency = 1
    empty.Text = T("chat_empty")
    empty.Parent = list
    scriptsList.chatEmptyLabel = empty

    -- Caja de texto para escribir.
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -92, 0, 28)
    box.Position = UDim2.new(0, 8, 0, 152)
    box.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    box.BorderSizePixel = 0
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.TextStrokeTransparency = 1
    box.PlaceholderText = T("chat_ph")
    box.PlaceholderColor3 = Color3.fromRGB(160, 160, 160)
    box.Text = ""
    box.ClearTextOnFocus = false
    box.Parent = panel
    local boxCorner = Instance.new("UICorner")
    boxCorner.CornerRadius = UDim.new(0, 8)
    boxCorner.Parent = box
    local boxStroke = Instance.new("UIStroke")
    boxStroke.Color = Color3.fromRGB(255, 255, 255)
    boxStroke.Thickness = 1
    boxStroke.Transparency = 0.6
    boxStroke.Parent = box
    scriptsList.chatBox = box

    -- Boton Enviar.
    local sendBtn = Instance.new("TextButton")
    sendBtn.TextStrokeTransparency = 1
    sendBtn.Size = UDim2.new(0, 76, 0, 28)
    sendBtn.Position = UDim2.new(1, -84, 0, 152)
    sendBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    sendBtn.BorderSizePixel = 0
    sendBtn.Font = Enum.Font.GothamBold
    sendBtn.TextSize = 12
    sendBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
    sendBtn.Text = T("chat_send")
    sendBtn.Parent = panel
    local sendCorner = Instance.new("UICorner")
    sendCorner.CornerRadius = UDim.new(0, 8)
    sendCorner.Parent = sendBtn
    scriptsList.chatSendBtn = sendBtn

    -- Estado (Enviado / error).
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -16, 0, 14)
    status.Position = UDim2.new(0, 8, 0, 184)
    status.BackgroundTransparency = 1
    status.Font = Enum.Font.Gotham
    status.TextSize = 11
    status.TextColor3 = Color3.fromRGB(170, 170, 170)
    status.TextStrokeTransparency = 1
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.Text = ""
    status.Parent = panel
    scriptsList.chatStatus = status

    -- Escapa texto para RichText (un mensaje con <b> no debe romper
    -- el formato de la fila).
    local function esc(s)
        s = tostring(s or "")
        s = string.gsub(s, "&", "&amp;")
        s = string.gsub(s, "<", "&lt;")
        s = string.gsub(s, ">", "&gt;")
        return s
    end

    -- Agrega UN mensaje a la lista (max 50 filas: se borra la mas vieja).
    scriptsList.chatAddMsg = function(m)
        local listEl = scriptsList.chatList
        if not listEl then return end
        if scriptsList.chatEmptyLabel then
            scriptsList.chatEmptyLabel.Visible = false
        end
        local row = Instance.new("TextLabel")
        row.Size = UDim2.new(1, 0, 0, 14)
        row.AutomaticSize = Enum.AutomaticSize.Y
        row.BackgroundTransparency = 1
        row.Font = Enum.Font.Gotham
        row.TextSize = 12
        row.TextColor3 = Color3.fromRGB(190, 190, 190)
        row.TextStrokeTransparency = 1
        row.TextXAlignment = Enum.TextXAlignment.Left
        row.TextYAlignment = Enum.TextYAlignment.Top
        row.TextWrapped = true
        row.RichText = true
        row.Text = "<b><font color=\"#FFFFFF\">@" .. esc(m.username) .. " (" .. esc(m.displayName) .. ")</font></b> <font color=\"#999999\">" .. (os.date("%I:%M %p")):gsub("^0", "") .. "</font>: " .. esc(m.message)
        row.Parent = listEl
        table.insert(scriptsList.chatRows, row)
        if #scriptsList.chatRows > scriptsList.chatMaxRows then
            local old = table.remove(scriptsList.chatRows, 1)
            if old then old:Destroy() end
        end
        -- Baja hasta el ultimo mensaje.
        listEl.CanvasPosition = Vector2.new(0, 999999)
    end

    -- Lee mensajes del servidor (afterId = solo los de id mayor; sin
    -- afterId trae los ultimos 50). Agrega solo los nuevos (por id).
    scriptsList.chatFetch = function(afterId)
        if not scriptsList.hubApi then return end
        local payload = {}
        if afterId and afterId > 0 then
            payload.afterId = afterId
        end
        local data = scriptsList.hubApi("chat-get", payload)
        if not data or not data.ok or type(data.messages) ~= "table" then
            return
        end
        for _, m in ipairs(data.messages) do
            if type(m) == "table" and type(m.id) == "number" and m.id > scriptsList.chatLastId then
                scriptsList.chatLastId = m.id
                scriptsList.chatAddMsg(m)
            end
        end
    end

    -- Envia el texto de la caja al servidor (max 200 caracteres).
    scriptsList.chatSend = function()
        local boxEl = scriptsList.chatBox
        local statusEl = scriptsList.chatStatus
        if not boxEl or not scriptsList.hubApi then return end
        local text = tostring(boxEl.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if text == "" then
            return
        end
        if #text > scriptsList.chatMaxChars then
            text = string.sub(text, 1, scriptsList.chatMaxChars)
        end
        if statusEl then statusEl.Text = "" end
        local data = scriptsList.hubApi("chat-send", {
            username = player.Name,
            displayName = player.DisplayName,
            message = text,
        })
        if data and data.ok then
            boxEl.Text = ""
            if statusEl then statusEl.Text = T("chat_sent") end
        else
            if statusEl then statusEl.Text = T("chat_error") end
        end
    end

    sendBtn.MouseButton1Click:Connect(function()
        scriptsList.chatSend()
    end)
    -- Enter en la caja tambien envia.
    box.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            scriptsList.chatSend()
        end
    end)
    -- Al escribir se borra el estado anterior.
    box:GetPropertyChangedSignal("Text"):Connect(function()
        if scriptsList.chatStatus then scriptsList.chatStatus.Text = "" end
    end)

    -- Sondeo cada 5s mientras la pestana Chat esta visible. Para cuando
    -- se cierra el hub (el panel ya no tiene Parent).
    task.spawn(function()
        while panel.Parent do
            if currentView == "Chat" then
                pcall(scriptsList.chatFetch, scriptsList.chatLastId)
            end
            task.wait(5)
        end
    end)
end


-- Encabezados de cada vista: ahora salen de LANGS (T("view_" .. view .. "_t") / T("view_" .. view .. "_s")).
local function setView(view)
    scriptsList.setView = setView
    currentView = view
    for n, b in pairs(navBtns) do
        if n == view then
            b.BackgroundColor3 = scriptsList.theme().accent
            b.BackgroundTransparency = 0
            b.TextColor3 = scriptsList.theme().darkText and Color3.fromRGB(20,16,18) or Color3.fromRGB(255, 255, 255)
            b.Text = (navIcons[n] or "") .. T("nav_" .. string.lower(n))
        else
            b.BackgroundColor3 = scriptsList.theme().accent
            b.BackgroundTransparency = 1
            b.TextColor3 = Color3.fromRGB(225, 215, 220)
            b.Text = (navIcons[n] or "") .. T("nav_" .. string.lower(n))
        end
    end
    -- Encabezado propio de cada vista
    headerTitle.Text = T("view_" .. view .. "_t")
    headerSub.Text = T("view_" .. view .. "_s")
    -- Etiqueta "Solo para Steal an Egg": solo en Scripts; el texto se
    -- pone aqui (como el subtitulo) para que cambie con el idioma
    -- (applyLang llama a setView al final).
    if scriptsList.saeLabel then
        scriptsList.saeLabel.Text = T("sae_only")
        scriptsList.saeLabel.Visible = (view == "Scripts")
    end
    -- Cierra el menu de idioma al cambiar de vista
    scriptsList.langDrop.Visible = false
    -- Mostrar solo el panel de la vista actual
    -- (el panel del propietario y la ventana de contrasena se cierran
    -- siempre que se cambia de vista)
    ownerPanel.Visible = false
    ownerLockFrame.Visible = false
    if view == "Inicio" then
        listScroll.Visible = false
        searchFrame.Visible = false
        homePanel.Visible = true
        suggPanel.Visible = false
        infoPanel.Visible = false
        scriptsList.chatPanel.Visible = false
        updateHome()
    elseif view == "Scripts" or view == "Favoritos" then
        listScroll.Visible = true
        searchFrame.Visible = (view == "Scripts") -- en Favoritos no hay buscador (Brandon 2026-12-04)
        if view == "Favoritos" then
            searchBox.Text = "" -- limpiar para que un texto viejo no filtre los favoritos
        end
        homePanel.Visible = false
        suggPanel.Visible = false
        infoPanel.Visible = false
        scriptsList.chatPanel.Visible = false
    elseif view == "Juegos" then
        listScroll.Visible = true
        searchFrame.Visible = true -- buscador en Juegos (Brandon 2026-12-04, 28 juegos)
        homePanel.Visible = false
        suggPanel.Visible = false
        infoPanel.Visible = false
        scriptsList.chatPanel.Visible = false
    elseif view == "Sugerencias" then
        listScroll.Visible = false
        searchFrame.Visible = false
        homePanel.Visible = false
        suggPanel.Visible = true
        suggPanel.CanvasPosition = Vector2.new(0, 0)
        infoPanel.Visible = false
        scriptsList.chatPanel.Visible = false
    elseif view == "Info" then
        listScroll.Visible = false
        searchFrame.Visible = false
        homePanel.Visible = false
        suggPanel.Visible = false
        infoPanel.Visible = true
        scriptsList.chatPanel.Visible = false
        infoScriptsValue.Text = tostring(#scriptsList)
    elseif view == "Chat" then
        listScroll.Visible = false
        searchFrame.Visible = false
        homePanel.Visible = false
        suggPanel.Visible = false
        infoPanel.Visible = false
        scriptsList.chatPanel.Visible = true
        -- Carga inicial (los ultimos 50) al abrir el chat; el sondeo
        -- de 5s trae los nuevos mientras la pestana esta visible.
        task.spawn(function()
            pcall(scriptsList.chatFetch, scriptsList.chatLastId)
        end)
    end
    refreshList()
end

-- Crea la fila de UN script o juego (misma fila para las dos listas:
-- estrella, nombre, descripcion, etiqueta SIN KEY, boton Ejecutar y
-- estrella de favorito). Se guarda como campo de scriptsList para no
-- gastar un local del chunk principal (limite 200 de Lua). El boton
-- Ejecutar corre el loadstring de info.url igual en los dos casos y
-- suma la ejecucion al contador (local y global, para el Top 3).
-- Fila de 100px en 3 ZONAS separadas (nada comparte zona, nada se tapa):
--   zona 1 (y 8..26): nombre (x 52..349) + nada mas ahi;
--   zona 2 (y 30..76): descripcion (x 52..310, 3 lineas, TextSize 13)
--     + Ejecutar y favorito centrados (y 37..63), con 8px de hueco
--     entre descripcion y Ejecutar;
--   zona 3 (y 80..96): etiquetas SIN KEY (x 52..114), NUEVO (x 118..152)
--     y Top 3 (#1/#2/#3, x 118 o 156, segun lleve NUEVO o no), y Reportar
--     a la derecha. La lista tiene 170px de alto y hace scroll.
-- La descripcion ocupa 3 lineas: las descripciones largas (85 caracteres,
-- ej. Robar con brazos de arana) se cortaban con la fila de 84px, por
-- eso la fila subio a 100px y las etiquetas bajaron a y=80.
scriptsList.gameIcons = {
    ["Land or Die!"] = 9312646406,
    ["Drain the Lake"] = 10267363348,
    ["Grow a Garden 2"] = 10200395747,
    ["Plants vs Brainrots"] = 8316902627,
    ["Find The Anomaly"] = 10774254581,
    ["Destroy Planets for Powers!"] = 10778768941,
    ["OpenCraft"] = 10779178117,
    ["100 Miles Down the River"] = 10770526777,
    ["Super Power Training Simulator"] = 767752328,
    ["Throw a Seed"] = 10775182046,
    ["Ability Arena"] = 10230942274,
    ["Build the Pyramid!"] = 10765012427,
    ["Road to Area 51"] = 10776816185,
    ["Hyper Realistic Ragdoll"] = 10773618503,
    ["Build an AI"] = 10776505075,
    ["Volleyball Legends"] = 6931042565,
    ["Catalog Avatar Creator"] = 2711375305,
    ["Practical Basketball"] = 7529591378,
    ["Ragdoll Soccer"] = 10770730129,
    ["untitled monkey game"] = 10777305926,
    ["Steal an Anime Pack"] = 10701622575,
    ["DON'T TRUST YOUR FRIENDS"] = 10773898062,
    ["LifeTogether RP"] = 4839802560,
    ["Half Punch"] = 10773149360,
    ["Huss Valley"] = 10764627709,
    ["Build a Bakery"] = 9469309118,
    ["Clean a Pool!"] = 10774538332,
    ["The Forge"] = 7671049560,
    ["Violence District"] = 6739698191,
    ["Voxel Wars"] = 10773416193,
    ["Illegal Soccer"] = 10155360168,
    ["Attack on Titan Revolution"] = 4658598196,
    ["Ability Craft"] = 10769419495,
    ["Squid Game X"] = 2936053166,
    ["Ink Game"] = 7008097940,
    ["Blue Lock: Rivals"] = 6325068386,
    ["RoChess!"] = 10773907070,
    ["Mega Fun Obby"] = 5215344,
    ["Slap Battles"] = 2380077519,
    ["Westbound"] = 873703865,
    ["Build A Boat For Treasure"] = 210851291,
    ["Your Bizarre Adventure"] = 1016936714,
    ["Flood Escape 2"] = 323675642,
    ["FIGHT 999999 NOOBS"] = 10775817418,
    ["Horror One Block [GUNS]"] = 10780095983,
    ["Build to Defend Loot"] = 9496852407,
    ["Eat 1 Million Cookies"] = 10775760200,
    ["Knife Ability Test"] = 254394801,
    ["Zombie: HyperLoot"] = 8558608973,
    ["SHARP: Murderers VS Sheriffs"] = 7996365376,
    ["Sell Lemons"] = 7395930870,
    ["Rainbow Friends"] = 3085257211,
    ["Piano Rhythm Tiles"] = 10766845655,
    ["50 Player Musical Chairs"] = 10774963532,
    ["Click the Flag"] = 1217298587,
    ["Pillar Chase"] = 9515324315,
    ["SNIPER BHOP"] = 6828750170,
    ["Cut To Fit"] = 10787551808,
    ["Color Mix"] = 10790264741,
    ["Pull an Animal"] = 10774891466,
    ["Eat Tiramisu!"] = 10782331009,
    ["Knife For Animals"] = 10781798986,
    ["Climb the Creepypasta Tower"] = 10773611097,
    ["Shred A Billion"] = 10773168221,
    ["Rancheria, Nuevo Leon"] = 5890877847,
    ["Feed Your Head"] = 10781810773,
    ["Dragon Ball Rage"] = 98929893,
    ["Charge Your Phone With Potatoes"] = 10774737741,
    ["Real Plane Damage"] = 10778312932,
    ["BloxNG"] = 10770604649,
    ["Survive Your Ideas"] = 10769671316,
    ["Free Fire Zone (MAX)"] = 10778274769,
    ["+1 Speed Keyboard Escape"] = 9584852943,
    ["Realistic Bike Crashes"] = 10778887318,
    ["Hypershot"] = 5995470825,
    ["+1 Power Fruit Evolution"] = 10767749891,
    ["Kings of the Path"] = 10787278834,
    ["Natural Disaster Survival"] = 65241,
    ["Flood a House"] = 10774945867,
    ["Huss For Eggs"] = 10777966915,
    ["Fish for Secret Animals!"] = 10774303559,
    ["Kick a Lucky Block"] = 10004244222,
    ["Toilet Tower Defense"] = 4778845442,
    ["Skibidi Astro Tower Defense"] = 10772478335,
    ["SAB RNG"] = 10779357107,
    ["Find A Secret Room"] = 10773593093,
    ["CHASING MEMES!"] = 10778289939,
    ["Bed Battles"] = 10777878094,
    ["Net a Fish!"] = 10771053183,
    ["Keyboard Wars"] = 10310563053,
    ["Pixel Blade"] = 6161049307,
    ["Blade Ball"] = 4777817887,
    ["Throw An Egg Into Space"] = 10775691788,
    ["Melt & Steal an Egg"] = 10772158628,
    ["Grow Wings!"] = 10775233577,
    ["Melt Ice for Dinos"] = 10766176458,
    ["Throw a Friend for Monsters"] = 10774497765,
    ["Slay and Steal an Egg"] = 10769180580,
    ["Chop a Tree and Grow an Egg"] = 10774649708,
    ["Giftsplosion"] = 10787667405,
    ["Build Your WaterPark"] = 10778517716,
    ["Anime Pixel Legends"] = 10774764208,
    ["Dead Rails"] = 7018190066,
    ["DOORS"] = 2440500124,
    ["Evolve A Pet"] = 10772162465,
    ["Name Them All"] = 10774657974,
    ["BlockSpin"] = 6765805766,
    ["BedWars"] = 2619619496,
    ["Hoodside"] = 10769704026,
    ["Steal a Brainrot"] = 7709344486,
    ["The Fortress"] = 10776249847,
    ["Street Life Remastered"] = 6726637224,
    ["Wheelie District"] = 9765324104,
    ["Murderers VS Sheriffs DUELS"] = 4348829796,
    ["Steal with Spider Arms"] = 10776408857,
    ["Snipe For Animals"] = 10776692342,
    ["RIVALS"] = 6035872082,
    ["Throw Food For Animals"] = 10766972131,
    ["Jujutsu Shenanigans"] = 3508322461,
    ["Anime Crusaders X"] = 7660436108,
    ["Fisch"] = 5750914919,
    ["Dandy's World"] = 5569032992,
    ["Anime Adventures"] = 3183403065,
    ["The Strongest Battlegrounds"] = 3808081382,
    ["Bee Swarm Simulator"] = 601130232,
    ["Evade"] = 3647333358,
    ["Forsaken"] = 6331902150,
    ["King Legacy"] = 1451439645,
    ["Tower of Hell"] = 703124385,
    ["Driving Empire"] = 1202096104,
    ["Dress To Impress"] = 5203828273,
    ["Blox Fruits"] = 994732206,
    ["Adopt Me"] = 383310974,
    ["Brookhaven RP"] = 1686885941,
    ["99 Nights in the Forest"] = 7326934954,
    ["Murder Mystery 2"] = 66654135,
    ["Pet Simulator 99"] = 3317771874,
    ["Grow a Garden"] = 7436755782,
    ["Break and Steal an Egg"] = 10765288803,
}
scriptsList.makeRow = function(info)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 100)
    row.BackgroundColor3 = scriptsList.theme().card
    row.BackgroundTransparency = 0.12
    row.BorderSizePixel = 0
    row.Parent = listScroll

    local rowCorner = Instance.new("UICorner")
    rowCorner.CornerRadius = UDim.new(0, 14)
    rowCorner.Parent = row

    local rowStroke = Instance.new("UIStroke")
    rowStroke.Color = scriptsList.theme().accent
    rowStroke.Thickness = 1
    rowStroke.Transparency = 0.72
    rowStroke.Parent = row

    local icon = Instance.new("ImageLabel")
    icon.Size = UDim2.new(0, 36, 0, 36)
    icon.Position = UDim2.new(0, 8, 0, 8)
    icon.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    icon.BorderSizePixel = 0
    local uid = scriptsList.gameIcons[info.name] or 10563114921
    icon.Image = "rbxthumb://type=GameIcon&id=" .. tostring(uid) .. "&w=150&h=150"
    icon.ScaleType = Enum.ScaleType.Crop
    icon.Parent = row

    local iconCorner = Instance.new("UICorner")
    iconCorner.CornerRadius = UDim.new(0, 8)
    iconCorner.Parent = icon

    local nameLabel = Instance.new("TextLabel")
    nameLabel.TextStrokeTransparency = 1
    nameLabel.Size = UDim2.new(1, -100, 0, 18)
    nameLabel.Position = UDim2.new(0, 52, 0, 8)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 14
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.Text = scriptsList.translateName(info.name)
    nameLabel.Parent = row

    -- Etiqueta de KEY (SIN KEY = no pide key, KEY = si pide key).
    -- Va en la zona 3 (fila de etiquetas, abajo), no junto al nombre:
    -- antes estaba en (1,-212, 0, 8) y el nombre pasaba por debajo de ella.
    local keyBadge = Instance.new("TextLabel")
    keyBadge.TextStrokeTransparency = 1
    keyBadge.Size = UDim2.new(0, 62, 0, 16)
    keyBadge.Position = UDim2.new(0, 52, 0, 80)
    keyBadge.BorderSizePixel = 0
    keyBadge.Font = Enum.Font.GothamBold
    keyBadge.TextSize = 10
    keyBadge.Text = (info.key == "SIN KEY") and T("badge_nokey") or (info.key or "")
    keyBadge.Visible = info.key ~= nil
    if info.key == "SIN KEY" then
        keyBadge.BackgroundColor3 = scriptsList.theme().accent
        keyBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
    else
        keyBadge.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        keyBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
    end
    keyBadge.Parent = row

    local keyCorner = Instance.new("UICorner")
    keyCorner.CornerRadius = UDim.new(0, 8)
    keyCorner.Parent = keyBadge

    local keyStroke = Instance.new("UIStroke")
    keyStroke.Color = Color3.fromRGB(255, 255, 255)
    keyStroke.Thickness = 1
    keyStroke.Transparency = 0.6
    keyStroke.Parent = keyBadge

    local descLabel = Instance.new("TextLabel")
    descLabel.TextStrokeTransparency = 1
    descLabel.Size = UDim2.new(1, -172, 0, 46)
    descLabel.Position = UDim2.new(0, 52, 0, 30)
    descLabel.BackgroundTransparency = 1
    descLabel.Font = Enum.Font.Gotham
    descLabel.TextSize = 13
    descLabel.TextColor3 = Color3.fromRGB(190, 190, 190)
    descLabel.TextXAlignment = Enum.TextXAlignment.Left
    descLabel.TextYAlignment = Enum.TextYAlignment.Top
    descLabel.TextWrapped = true
    descLabel.Text = scriptsList.translateDesc(info.desc)
    descLabel.Parent = row

    local runBtn = Instance.new("TextButton")
    runBtn.TextStrokeTransparency = 1
    runBtn.Size = UDim2.new(0, 72, 0, 26)
    runBtn.Position = UDim2.new(1, -112, 0, 37)
    runBtn.BackgroundColor3 = scriptsList.theme().accent
    runBtn.BorderSizePixel = 0
    runBtn.Font = Enum.Font.GothamBold
    runBtn.TextSize = 11
    runBtn.TextColor3 = scriptsList.theme().darkText and Color3.fromRGB(20,16,18) or Color3.fromRGB(255, 255, 255)
    runBtn.Text = T("btn_run")
    runBtn.Parent = row

    local runCorner = Instance.new("UICorner")
    runCorner.CornerRadius = UDim.new(0, 8)
    runCorner.Parent = runBtn

    local favBtn = Instance.new("TextButton")
    favBtn.TextStrokeTransparency = 1
    favBtn.Size = UDim2.new(0, 26, 0, 26)
    favBtn.Position = UDim2.new(1, -34, 0, 37)
    favBtn.BackgroundColor3 = scriptsList.theme().bg2
    favBtn.BorderSizePixel = 0
    favBtn.Font = Enum.Font.GothamBold
    favBtn.TextSize = 14
    favBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    favBtn.Text = favorites[info.name] and "★" or "☆"
    favBtn.Parent = row

    local favCorner = Instance.new("UICorner")
    favCorner.CornerRadius = UDim.new(0, 8)
    favCorner.Parent = favBtn

    local favStroke = Instance.new("UIStroke")
    favStroke.Color = Color3.fromRGB(255, 255, 255)
    favStroke.Thickness = 1
    favStroke.Transparency = 0.6
    favStroke.Parent = favBtn

    -- Boton Reportar: va en la zona 3, debajo de Ejecutar.
    local reportBtn = Instance.new("TextButton")
    reportBtn.TextStrokeTransparency = 1
    reportBtn.Size = UDim2.new(0, 72, 0, 16)
    reportBtn.Position = UDim2.new(1, -112, 0, 80)
    reportBtn.BackgroundColor3 = scriptsList.theme().bg2
    reportBtn.BorderSizePixel = 0
    reportBtn.Font = Enum.Font.GothamBold
    reportBtn.TextSize = 11
    reportBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    reportBtn.Text = T("btn_report")
    reportBtn.Parent = row

    local reportCorner = Instance.new("UICorner")
    reportCorner.CornerRadius = UDim.new(0, 8)
    reportCorner.Parent = reportBtn

    local reportStroke = Instance.new("UIStroke")
    reportStroke.Color = Color3.fromRGB(255, 255, 255)
    reportStroke.Thickness = 1
    reportStroke.Transparency = 0.6
    reportStroke.Parent = reportBtn

    reportBtn.MouseButton1Click:Connect(function()
        if scriptsList.reported[info.name] then
            return
        end
        -- Ventana para escribir que no jala del script.
        if scriptsList.reportPopup then
            scriptsList.reportPopup:Destroy()
            scriptsList.reportPopup = nil
        end
        local pop = Instance.new("Frame")
        pop.Name = "ReportPopup"
        pop.Size = UDim2.new(0, 320, 0, 190)
        pop.Position = UDim2.new(0.5, -160, 0.5, -95)
        pop.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
        pop.BorderSizePixel = 0
        pop.ZIndex = 50
        pop.Parent = gui
        scriptsList.reportPopup = pop
        local popCorner = Instance.new("UICorner")
        popCorner.CornerRadius = UDim.new(0, 12)
        popCorner.Parent = pop
        local popStroke = Instance.new("UIStroke")
        popStroke.Color = Color3.fromRGB(139, 92, 246)
        popStroke.Thickness = 2
        popStroke.Parent = pop
        local popTitle = Instance.new("TextLabel")
        popTitle.TextStrokeTransparency = 1
        popTitle.Size = UDim2.new(1, -20, 0, 26)
        popTitle.Position = UDim2.new(0, 10, 0, 10)
        popTitle.BackgroundTransparency = 1
        popTitle.Font = Enum.Font.GothamBold
        popTitle.TextSize = 16
        popTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
        popTitle.TextXAlignment = Enum.TextXAlignment.Left
        popTitle.Text = T("report_title") .. info.name
        popTitle.ZIndex = 51
        popTitle.Parent = pop
        local popBox = Instance.new("TextBox")
        popBox.TextStrokeTransparency = 1
        popBox.Size = UDim2.new(1, -20, 0, 80)
        popBox.Position = UDim2.new(0, 10, 0, 44)
        popBox.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
        popBox.BorderSizePixel = 0
        popBox.Font = Enum.Font.Gotham
        popBox.TextSize = 14
        popBox.TextColor3 = Color3.fromRGB(255, 255, 255)
        popBox.PlaceholderText = T("report_ph")
        popBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 160)
        popBox.Text = ""
        popBox.TextWrapped = true
        popBox.TextXAlignment = Enum.TextXAlignment.Left
        popBox.TextYAlignment = Enum.TextYAlignment.Top
        popBox.ClearTextOnFocus = false
        popBox.ZIndex = 51
        popBox.Parent = pop
        local popBoxCorner = Instance.new("UICorner")
        popBoxCorner.CornerRadius = UDim.new(0, 8)
        popBoxCorner.Parent = popBox
        local sendBtn2 = Instance.new("TextButton")
        sendBtn2.TextStrokeTransparency = 1
        sendBtn2.Size = UDim2.new(0, 140, 0, 36)
        sendBtn2.Position = UDim2.new(0, 10, 1, -50)
        sendBtn2.BackgroundColor3 = Color3.fromRGB(139, 92, 246)
        sendBtn2.BorderSizePixel = 0
        sendBtn2.Font = Enum.Font.GothamBold
        sendBtn2.TextSize = 14
        sendBtn2.TextColor3 = Color3.fromRGB(255, 255, 255)
        sendBtn2.Text = T("report_send")
        sendBtn2.ZIndex = 51
        sendBtn2.Parent = pop
        local sendCorner2 = Instance.new("UICorner")
        sendCorner2.CornerRadius = UDim.new(0, 8)
        sendCorner2.Parent = sendBtn2
        local cancelBtn2 = Instance.new("TextButton")
        cancelBtn2.TextStrokeTransparency = 1
        cancelBtn2.Size = UDim2.new(0, 140, 0, 36)
        cancelBtn2.Position = UDim2.new(1, -150, 1, -50)
        cancelBtn2.BackgroundColor3 = Color3.fromRGB(60, 60, 68)
        cancelBtn2.BorderSizePixel = 0
        cancelBtn2.Font = Enum.Font.GothamBold
        cancelBtn2.TextSize = 14
        cancelBtn2.TextColor3 = Color3.fromRGB(255, 255, 255)
        cancelBtn2.Text = T("report_cancel")
        cancelBtn2.ZIndex = 51
        cancelBtn2.Parent = pop
        local cancelCorner2 = Instance.new("UICorner")
        cancelCorner2.CornerRadius = UDim.new(0, 8)
        cancelCorner2.Parent = cancelBtn2
        cancelBtn2.MouseButton1Click:Connect(function()
            pop:Destroy()
            scriptsList.reportPopup = nil
        end)
        sendBtn2.MouseButton1Click:Connect(function()
            local detail = popBox.Text
            if #detail > 400 then
                detail = string.sub(detail, 1, 400)
            end
            local text = T("report_text") .. info.name
            if detail ~= "" then
                text = text .. " — " .. detail
            end
            local sug = {
                id = "SB-" .. tostring(os.time()) .. "-" .. tostring(math.random(100, 999)),
                category = "Reportar error",
                text = text,
                scriptName = info.name,
                date = os.date("%d/%m/%Y %H:%M"),
                status = "PENDIENTE",
            }
            local sent = sendSuggestionToDiscord(sug)
            if sent then
                sug.status = "ENVIADA"
            else
                sug.status = "PENDIENTE"
            end
            table.insert(mySuggestions, 1, sug)
            saveSuggestions()
            refreshMySuggestions()
            scriptsList.reported[info.name] = true
            reportBtn.Text = T("report_done")
            reportBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
            reportBtn.Active = false
            pop:Destroy()
            scriptsList.reportPopup = nil
        end)
    end)

    runBtn.MouseButton1Click:Connect(function()
        if info.url then
            -- Script externo: corre su loadstring y abre su propio menu
            -- (scriptsList.executeInfo, con host autorizado + compila).
            if scriptsList.executeInfo(info) then
                runBtn.Text = T("btn_open")
                runBtn.BackgroundColor3 = scriptsList.theme().accent
            end
        else
            local on = not running[info.name]
            running[info.name] = on
            local fn = scriptFuncs[info.name]
            if fn then
                pcall(fn, on)
            end
            if on then
                onScriptExecuted(info.name)
                runBtn.Text = T("btn_stop")
                runBtn.BackgroundColor3 = Color3.fromRGB(180, 180, 180)
            else
                runBtn.Text = T("btn_run")
                runBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            end
        end
    end)

    favBtn.MouseButton1Click:Connect(function()
        favorites[info.name] = not favorites[info.name]
        if favorites[info.name] then
            favBtn.Text = "★"
        else
            favBtn.Text = "☆"
        end
        saveUserData()
        updateHome()
        refreshList()
    end)

    scriptsList.rowLabels[info.name] = {name = nameLabel, desc = descLabel, run = runBtn, key = keyBadge, report = reportBtn, info = info}
    rowFrames[info.name] = row
    favBtns[info.name] = favBtn
end

for _, info in ipairs(scriptsList) do
    scriptsList.makeRow(info)
end
for _, info in ipairs(scriptsList.games) do
    scriptsList.makeRow(info)
end

-- Etiqueta NUEVO: se agrega en un segundo recorrido y NO dentro del
-- bloque que crea las filas, porque el chunk principal esta al limite
-- de 200 locales de Lua y dos locales mas lo rompen. Solo el script
-- mas nuevo la lleva (isNew en scriptsList o scriptsList.games, arriba). El
-- recorrido cubre las dos listas para que el juego nuevo tambien la
-- lleve. Va en la zona 3 (fila de etiquetas, abajo), a la derecha de
-- SIN KEY: pastilla blanca, texto negro en negrita, sin tocar el nombre,
-- la descripcion ni el favorito.
for _, list in ipairs({scriptsList, scriptsList.games}) do
    for _, info in ipairs(list) do
        if info.isNew then
            local row = rowFrames[info.name]
            if row then
                local newBadge = Instance.new("TextLabel")
                newBadge.TextStrokeTransparency = 1
                newBadge.Size = UDim2.new(0, 34, 0, 16)
                newBadge.Position = UDim2.new(0, 118, 0, 80)
                newBadge.BorderSizePixel = 0
                newBadge.Font = Enum.Font.GothamBold
                newBadge.TextSize = 9
                newBadge.Text = T("badge_new")
                newBadge.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                newBadge.TextColor3 = Color3.fromRGB(0, 0, 0)
                newBadge.Parent = row
                local labels = scriptsList.rowLabels[info.name]
                if labels then labels.new = newBadge end

                local newCorner = Instance.new("UICorner")
                newCorner.CornerRadius = UDim.new(0, 8)
                newCorner.Parent = newBadge
            end
        end
    end
end

-- Top 3: los 3 scripts con mas ejecuciones entre TODOS los usuarios
-- (tabla script_stats en Supabase, se lee cada 30s junto a EN LINEA).
-- REGLA (Brandon 2026-12-03, Top 3 2026-12-11): SOLO para Scripts
-- (Steal an Egg): el ranking se busca solo entre scriptsList y las
-- etiquetas nunca se dibujan en un juego de scriptsList.games, por
-- muchas ejecuciones que tenga. Solo se muestra si hay ejecuciones
-- > 0; si la tabla esta vacia o la lectura falla, no hay ranking
-- (nunca se inventa uno). Las etiquetas son "#1", "#2", "#3" (numeros,
-- no necesitan traduccion). Van en la zona 3 (fila de etiquetas,
-- abajo), a la derecha de SIN KEY (y de NUEVO si el script tambien
-- la lleva): pastilla negra, texto blanco en negrita, con borde
-- blanco. Se dibujan con una funcion guardada en scriptsList para
-- que el bloque de presencia las pueda actualizar cuando llegue el
-- ranking (las filas se crean una sola vez al cargar).
scriptsList.applyTop3 = function()
    local top = scriptsList.top3Names or {}
    -- Si el top 3 no cambio, no redibujar.
    local same = true
    if #(scriptsList._top3Names or {}) ~= #top then
        same = false
    else
        for i, name in ipairs(top) do
            if (scriptsList._top3Names or {})[i] ~= name then
                same = false
                break
            end
        end
    end
    if same and scriptsList._top3Badges then
        return
    end
    -- Borrar las etiquetas viejas.
    if scriptsList._top3Badges then
        for _, b in pairs(scriptsList._top3Badges) do
            pcall(function() b:Destroy() end)
        end
    end
    scriptsList._top3Badges = {}
    scriptsList._top3Names = {}
    for rank, name in ipairs(top) do
        -- Segunda barrera: aunque top3Names trajera un juego (dato
        -- viejo o un cambio futuro), la etiqueta NUNCA se dibuja en una
        -- fila que no sea de scriptsList (Steal an Egg). El Top 3 es
        -- solo para Scripts (Brandon 2026-12-03).
        local isScript = false
        for _, info in ipairs(scriptsList) do
            if info.name == name then
                isScript = true
                break
            end
        end
        if isScript then
            local row = rowFrames[name]
            if row then
                local isNew = false
                for _, info in ipairs(scriptsList) do
                    if info.name == name then
                        isNew = info.isNew == true
                        break
                    end
                end
                local badge = Instance.new("TextLabel")
                badge.TextStrokeTransparency = 1
                badge.Size = UDim2.new(0, 40, 0, 18)
                badge.Position = UDim2.new(0, isNew and 156 or 118, 0, 79)
                badge.BorderSizePixel = 0
                badge.Font = Enum.Font.GothamBold
                badge.TextSize = 12
                badge.Text = "#" .. tostring(rank)
                badge.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                badge.TextColor3 = Color3.fromRGB(255, 255, 255)
                badge.Parent = row
                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(0, 8)
                corner.Parent = badge
                local stroke = Instance.new("UIStroke")
                stroke.Color = Color3.fromRGB(255, 255, 255)
                stroke.Thickness = 1
                stroke.Transparency = 0.3
                stroke.Parent = badge
                scriptsList._top3Badges[rank] = badge
                scriptsList._top3Names[rank] = name
            end
        end
    end
end
scriptsList.applyTop3()

-- Restablecer mis datos (panel del propietario): borra el archivo y reinicia todo
-- (incluye la contrasena del propietario: habria que crearla de nuevo)
resetBtn.MouseButton1Click:Connect(function()
    pcall(function() delfile(DATA_FILE) end)
    userData.firstUse = os.time()
    userData.executed = 0
    userData.ownerPassHash = nil
    userData.key = nil
    userData.keyFirstUse = nil
    userData.keyRemaining = nil
    userData.keyValidatedAt = nil
    userData.keyPermanent = false
    userData.theme = "starlight"
    userData.onboardingDone = true
    for name, _ in pairs(favorites) do
        favorites[name] = nil
    end
    for _, fb in pairs(favBtns) do
        fb.Text = "☆"
    end
    saveUserData()
    updateHome()
    refreshList()
    resetBtn.Text = T("reset_done")
    task.delay(1.5, function()
        resetBtn.Text = T("reset_data")
    end)
end)

for n, b in pairs(navBtns) do
    b.MouseButton1Click:Connect(function()
        setView(n)
    end)
end

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    searchText = searchBox.Text
    refreshList()
end)

-- ============ KEY DEL HUB (pantalla de entrada) ============
-- Si no hay una key valida guardada (o ya pasaron 24h), el hub no se
-- muestra: sale esta pantalla y solo se abre al poner una key valida.
-- Migracion (fase 2): si hay una key guardada del sistema viejo (sin
-- tiempo del servidor), se valida una vez con el servidor al abrir.
-- Si el servidor dice que sigue valida, se guarda su tiempo y el hub
-- abre normal. Si el servidor no responde, se usa el tiempo local viejo
-- para no dejar fuera a nadie sin internet (el servidor corrige el
-- tiempo en cuanto vuelve la conexion).
if userData.key and userData.key ~= "" and not userData.keyRemaining and not userData.keyPermanent then
    local ok, err = validateKeyWithServer(userData.key)
    if not ok and (err == "network" or err == "no_api") and userData.keyFirstUse and type(userData.keyFirstUse) == "number" then
        local dur = 86400
        if string.find(normalizeKey(userData.key), "PERM", 1, true) then
            dur = 100 * 365 * 86400
        end
        if (os.time() - userData.keyFirstUse) < dur then
            userData.keyRemaining = dur - (os.time() - userData.keyFirstUse)
            userData.keyValidatedAt = os.time()
            userData.keyPermanent = dur > 365 * 86400
            saveUserData()
        end
    end
end
if not isKeyValid() then
    main.Visible = false
    floatBtn.Visible = false

    local keyGui = Instance.new("ScreenGui")
    keyGui.Name = "StarBabyKey"
    keyGui.ResetOnSpawn = false
    keyGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    keyGui.Parent = parent

    local keyBox = Instance.new("Frame")
    keyBox.Size = UDim2.new(0, 380, 0, 260)
    keyBox.Position = UDim2.new(0.5, -190, 0.5, -130)
    keyBox.BackgroundColor3 = scriptsList.theme().bg
    keyBox.BorderSizePixel = 0
    keyBox.Active = true
    keyBox.ClipsDescendants = true
    keyBox.Parent = keyGui
    do
        local bg = Instance.new("ImageLabel")
        bg.Size = UDim2.new(1, 0, 1, 0)
        bg.BackgroundTransparency = 1
        bg.BorderSizePixel = 0
        bg.Image = "rbxassetid://112005693878234"
        bg.ScaleType = Enum.ScaleType.Crop
        bg.ZIndex = 0
        bg.Parent = keyBox
        local bgCorner = Instance.new("UICorner")
        bgCorner.CornerRadius = UDim.new(0, 12)
        bgCorner.Parent = bg
        local veil = Instance.new("Frame")
        veil.Size = UDim2.new(1, 0, 1, 0)
        veil.BackgroundColor3 = scriptsList.theme().bg2
        veil.BackgroundTransparency = 0.35
        veil.BorderSizePixel = 0
        veil.ZIndex = 0
        veil.Parent = keyBox
        local veilCorner = Instance.new("UICorner")
        veilCorner.CornerRadius = UDim.new(0, 12)
        veilCorner.Parent = veil
    end
    -- Pixeles enteros (ver ventana main): con escala 0.5 y viewport impar
    -- el centro cae en medio pixel y el texto se ve borroso.
    local vp = workspace and workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
    if vp then
        keyBox.Position = UDim2.new(0, math.floor((vp.X - 380) / 2 + 0.5), 0, math.floor((vp.Y - 260) / 2 + 0.5))
    end

    do
        local keyBoxCorner = Instance.new("UICorner")
        keyBoxCorner.CornerRadius = UDim.new(0, 12)
        keyBoxCorner.Parent = keyBox
        local keyBoxStroke = Instance.new("UIStroke")
        keyBoxStroke.Color = scriptsList.theme().accent
        keyBoxStroke.Thickness = 1
        keyBoxStroke.Parent = keyBox
    end

    -- Sin emojis y movible (Brandon 2026-12-17): se arrastra desde
    -- la barra del titulo, con dedo o mouse. La X solo cierra esta
    -- ventana, el hub sigue bloqueado sin key.
    do
        local dragBar = Instance.new("TextButton")
        dragBar.TextStrokeTransparency = 1
        dragBar.Size = UDim2.new(1, -44, 0, 42)
        dragBar.Position = UDim2.new(0, 0, 0, 0)
        dragBar.BackgroundTransparency = 1
        dragBar.Text = ""
        dragBar.AutoButtonColor = false
        dragBar.ZIndex = 5
        dragBar.Parent = keyBox
        local dragging = false
        local dragStart = nil
        local boxStart = nil
        dragBar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                boxStart = keyBox.Position
            end
        end)
        game:GetService("UserInputService").InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                keyBox.Position = UDim2.new(boxStart.X.Scale, boxStart.X.Offset + delta.X, boxStart.Y.Scale, boxStart.Y.Offset + delta.Y)
            end
        end)
        game:GetService("UserInputService").InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)

        local xbtn = Instance.new("TextButton")
        xbtn.TextStrokeTransparency = 1
        xbtn.Size = UDim2.new(0, 26, 0, 26)
        xbtn.Position = UDim2.new(1, -35, 0, 6)
        xbtn.BackgroundTransparency = 1
        xbtn.Font = Enum.Font.GothamBold
        xbtn.TextSize = 20
        xbtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        xbtn.Text = "X"
        xbtn.Parent = keyBox
        xbtn.MouseButton1Click:Connect(function()
            keyGui:Destroy()
        end)
    end

    do
        local keyTitle = Instance.new("TextLabel")
        keyTitle.TextStrokeTransparency = 1
        keyTitle.Size = UDim2.new(1, -20, 0, 22)
        keyTitle.Position = UDim2.new(0, 10, 0, 6)
        keyTitle.BackgroundTransparency = 1
        keyTitle.Font = Enum.Font.GothamBold
        keyTitle.TextSize = 18
        keyTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
        keyTitle.Text = "STAR BABY SCRIPTS"
        keyTitle.Parent = keyBox
        local keySub = Instance.new("TextLabel")
        keySub.TextStrokeTransparency = 1
        keySub.Size = UDim2.new(1, -20, 0, 14)
        keySub.Position = UDim2.new(0, 10, 0, 28)
        keySub.BackgroundTransparency = 1
        keySub.Font = Enum.Font.Gotham
        keySub.TextSize = 10
        keySub.TextColor3 = Color3.fromRGB(200, 200, 200)
        keySub.Text = T("key_sub")
        keySub.Parent = keyBox
    end

    local keyInput = Instance.new("TextBox")
    keyInput.TextStrokeTransparency = 1
    keyInput.Size = UDim2.new(1, -32, 0, 32)
    keyInput.Position = UDim2.new(0, 16, 0, 44)
    keyInput.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    keyInput.Font = Enum.Font.GothamBold
    keyInput.TextSize = 13
    keyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
    keyInput.PlaceholderText = T("key_ph")
    keyInput.PlaceholderColor3 = Color3.fromRGB(180, 180, 180)
    keyInput.Text = ""
    keyInput.ClearTextOnFocus = false
    keyInput.Parent = keyBox

    do
        local keyInputCorner = Instance.new("UICorner")
        keyInputCorner.CornerRadius = UDim.new(0, 6)
        keyInputCorner.Parent = keyInput
        local keyInputStroke = Instance.new("UIStroke")
        keyInputStroke.Color = Color3.fromRGB(255, 255, 255)
        keyInputStroke.Thickness = 1
        keyInputStroke.Parent = keyInput
    end

    -- Botones estilo sportsclub: Continue (azul) + Get Key, y Join Discord.
    local keyEnterBtn = Instance.new("TextButton")
    keyEnterBtn.TextStrokeTransparency = 1
    keyEnterBtn.Size = UDim2.new(0, 170, 0, 34)
    keyEnterBtn.Position = UDim2.new(0, 16, 0, 142)
    keyEnterBtn.BackgroundColor3 = scriptsList.theme().accent
    keyEnterBtn.Font = Enum.Font.GothamBold
    keyEnterBtn.TextSize = 15
    keyEnterBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    keyEnterBtn.Text = T("key_enter")
    keyEnterBtn.Parent = keyBox

    local keyEnterCorner = Instance.new("UICorner")
    keyEnterCorner.CornerRadius = UDim.new(0, 6)
    keyEnterCorner.Parent = keyEnterBtn

    -- Get Key y Join Discord (estilo sportsclub): todo en do-block para
    -- no sumar locales al chunk principal (limite 200).
    do
        local keyGetBtn = Instance.new("TextButton")
        keyGetBtn.TextStrokeTransparency = 1
        keyGetBtn.Size = UDim2.new(0, 170, 0, 34)
        keyGetBtn.Position = UDim2.new(0, 194, 0, 142)
        keyGetBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        keyGetBtn.Font = Enum.Font.GothamBold
        keyGetBtn.TextSize = 15
        keyGetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        keyGetBtn.Text = T("key_getkey")
        keyGetBtn.Parent = keyBox

        local keyGetCorner = Instance.new("UICorner")
        keyGetCorner.CornerRadius = UDim.new(0, 6)
        keyGetCorner.Parent = keyGetBtn

        local keyJoinBtn = Instance.new("TextButton")
        keyJoinBtn.TextStrokeTransparency = 1
        keyJoinBtn.Size = UDim2.new(1, -32, 0, 34)
        keyJoinBtn.Position = UDim2.new(0, 16, 0, 180)
        keyJoinBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        keyJoinBtn.Font = Enum.Font.GothamBold
        keyJoinBtn.TextSize = 15
        keyJoinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        keyJoinBtn.Text = T("key_joindiscord")
        keyJoinBtn.Parent = keyBox

        local keyJoinCorner = Instance.new("UICorner")
        keyJoinCorner.CornerRadius = UDim.new(0, 6)
        keyJoinCorner.Parent = keyJoinBtn

        local DISCORD_URL = "https://discord.gg/UHyqnW2cE7"
        local function copyInvite(btn, label)
            local ok = false
            pcall(function()
                if setclipboard then
                    setclipboard(DISCORD_URL)
                    ok = true
                end
            end)
            if ok then
                btn.Text = T("info_copied")
            else
                btn.Text = T("info_nocopy")
            end
            task.delay(1.5, function()
                btn.Text = label
            end)
        end
        keyGetBtn.MouseButton1Click:Connect(function()
            copyInvite(keyGetBtn, T("key_getkey"))
        end)
        keyJoinBtn.MouseButton1Click:Connect(function()
            copyInvite(keyJoinBtn, T("key_joindiscord"))
        end)
    end

    -- Aviso de key incorrecta: pastilla chica y bonita (Brandon 2026-12-16)
    local keyStatus = Instance.new("TextLabel")
    keyStatus.TextStrokeTransparency = 1
    keyStatus.AnchorPoint = Vector2.new(0.5, 0)
    keyStatus.Size = UDim2.new(0, 240, 0, 16)
    keyStatus.Position = UDim2.new(0.5, 0, 0, 78)
    keyStatus.BackgroundColor3 = Color3.fromRGB(38, 38, 38)
    keyStatus.BorderSizePixel = 0
    keyStatus.Font = Enum.Font.GothamBold
    keyStatus.TextSize = 10
    keyStatus.TextColor3 = Color3.fromRGB(230, 230, 230)
    keyStatus.Text = ""
    keyStatus.Visible = false
    keyStatus.Parent = keyBox
    local keyStatusCorner = Instance.new("UICorner")
    keyStatusCorner.CornerRadius = UDim.new(0, 10)
    keyStatusCorner.Parent = keyStatus
    local keyStatusStroke = Instance.new("UIStroke")
    keyStatusStroke.Color = Color3.fromRGB(255, 255, 255)
    keyStatusStroke.Thickness = 1
    keyStatusStroke.Transparency = 0.75
    keyStatusStroke.Parent = keyStatus

    -- Tarjeta del juego actual, estilo sportsclub: icono + nombre + estado.
    -- Todo en do-block para no sumar locales al chunk principal.
    do
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, -32, 0, 40)
        card.Position = UDim2.new(0, 16, 0, 96)
        card.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        card.BorderSizePixel = 0
        card.Parent = keyBox
        local cc = Instance.new("UICorner")
        cc.CornerRadius = UDim.new(0, 8)
        cc.Parent = card
        local cs = Instance.new("UIStroke")
        cs.Color = Color3.fromRGB(255, 255, 255)
        cs.Thickness = 1
        cs.Transparency = 0.7
        cs.Parent = card
        local thumb = Instance.new("ImageLabel")
        thumb.Size = UDim2.new(0, 32, 0, 32)
        thumb.Position = UDim2.new(0, 4, 0, 4)
        thumb.BackgroundTransparency = 1
        thumb.ScaleType = Enum.ScaleType.Fit
        thumb.Image = "rbxthumb://type=GameIcon&id=" .. tostring(game.PlaceId or 0) .. "&w=150&h=150"
        thumb.Parent = card
        local tc = Instance.new("UICorner")
        tc.CornerRadius = UDim.new(0, 6)
        tc.Parent = thumb
        local gname = "Roblox"
        pcall(function()
            local info = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
            if info and type(info.Name) == "string" and info.Name ~= "" then
                gname = info.Name
            end
        end)
        if type(gname) ~= "string" then gname = "Roblox" end
        -- Sin emojis en el nombre del juego (Brandon 2026-12-17)
        gname = string.gsub(gname, "[%z\1-\31\127-\255]", "")
        gname = string.gsub(gname, "%[%s*%]", "")
        gname = string.gsub(gname, "%s+", " ")
        -- Soportado = el PlaceId esta en la tabla completa de
        -- deteccion (todos los sub-lugares) o el nombre en
        -- ingles/espanol pega con una fila (auditoria 2026-12-18).
        local supported = scriptsList.detectRowCurrent(gname) ~= nil
        local gtitle = Instance.new("TextLabel")
        gtitle.TextStrokeTransparency = 1
        gtitle.Size = UDim2.new(1, -52, 0, 18)
        gtitle.Position = UDim2.new(0, 44, 0, 4)
        gtitle.BackgroundTransparency = 1
        gtitle.Font = Enum.Font.GothamBold
        gtitle.TextSize = 12
        gtitle.TextColor3 = Color3.fromRGB(255, 255, 255)
        gtitle.TextXAlignment = Enum.TextXAlignment.Left
        gtitle.Text = T("key_game") .. " " .. gname
        gtitle.Parent = card
        local gstatus = Instance.new("TextLabel")
        gstatus.TextStrokeTransparency = 1
        gstatus.Size = UDim2.new(1, -52, 0, 16)
        gstatus.Position = UDim2.new(0, 44, 0, 22)
        gstatus.BackgroundTransparency = 1
        gstatus.Font = Enum.Font.Gotham
        gstatus.TextSize = 11
        gstatus.TextXAlignment = Enum.TextXAlignment.Left
        if supported then
            gstatus.Text = "Status: " .. T("key_supported")
            gstatus.TextColor3 = Color3.fromRGB(80, 200, 120)
        else
            gstatus.Text = "Status: " .. T("key_hubonly")
            gstatus.TextColor3 = Color3.fromRGB(200, 200, 200)
        end
        gstatus.Parent = card
    end

    -- Fila de confianza en pastilla con borde (como en la foto)
    do
        local pill = Instance.new("Frame")
        pill.Size = UDim2.new(1, -32, 0, 20)
        pill.Position = UDim2.new(0, 16, 0, 218)
        pill.BackgroundColor3 = Color3.fromRGB(16, 16, 19)
        pill.BorderSizePixel = 0
        pill.Parent = keyBox

        local pillCorner = Instance.new("UICorner")
        pillCorner.CornerRadius = UDim.new(0, 10)
        pillCorner.Parent = pill

        local pillStroke = Instance.new("UIStroke")
        pillStroke.Color = Color3.fromRGB(255, 255, 255)
        pillStroke.Thickness = 1
        pillStroke.Transparency = 0.5
        pillStroke.Parent = pill

        local trust = Instance.new("TextLabel")
        trust.TextStrokeTransparency = 1
        trust.Size = UDim2.new(1, -16, 1, 0)
        trust.Position = UDim2.new(0, 8, 0, 0)
        trust.BackgroundTransparency = 1
        trust.Font = Enum.Font.Gotham
        trust.TextSize = 10
        trust.TextColor3 = Color3.fromRGB(200, 200, 200)
        trust.Text = T("key_trust")
        trust.Parent = pill
    end

    -- Link del Discord con la invitacion en morado (como en la foto)
    do
        local dpre = Instance.new("TextLabel")
        dpre.TextStrokeTransparency = 1
        dpre.Size = UDim2.new(0, 160, 0, 14)
        dpre.Position = UDim2.new(0.5, -160, 0, 240)
        dpre.BackgroundTransparency = 1
        dpre.Font = Enum.Font.Gotham
        dpre.TextSize = 11
        dpre.TextColor3 = Color3.fromRGB(255, 255, 255)
        dpre.TextXAlignment = Enum.TextXAlignment.Right
        dpre.Text = T("key_join")
        dpre.Parent = keyBox

        local dinv = Instance.new("TextLabel")
        dinv.TextStrokeTransparency = 1
        dinv.Size = UDim2.new(0, 160, 0, 14)
        dinv.Position = UDim2.new(0.5, 0, 0, 240)
        dinv.BackgroundTransparency = 1
        dinv.Font = Enum.Font.GothamBold
        dinv.TextSize = 11
        dinv.TextColor3 = Color3.fromRGB(168, 85, 247)
        dinv.TextXAlignment = Enum.TextXAlignment.Left
        dinv.Text = "discord.gg/UHyqnW2cE7"
        dinv.Parent = keyBox
    end

    keyEnterBtn.MouseButton1Click:Connect(function()
        local entered = normalizeKey(keyInput.Text)
        if entered == "" then
            keyStatus.Visible = true; keyStatus.Text = T("key_wrong")
            return
        end
        local ok, remaining, permanent = validateKeyWithServer(entered)
        if ok then
            keyGui:Destroy()
            main.Visible = true
            -- Refresca el tiempo de la key al entrar (el loop lo actualiza
            -- cada 30s, esto es para que se vea bien desde el primer segundo)
            local kl = content:FindFirstChild("KeyTimeLabel")
            if kl then
                if permanent then
                    kl.Text = "KEY: " .. T("key_perm")
                elseif remaining and remaining > 0 then
                    local left = remaining
                    if left > 86400 then
                        kl.Text = string.format("KEY: %dd %02dh", math.floor(left / 86400), math.floor((left % 86400) / 3600))
                    else
                        kl.Text = string.format("KEY: %dh %02dm", math.floor(left / 3600), math.floor((left % 3600) / 60))
                    end
                else
                    kl.Text = T("key_expired")
                end
            end
        else
            keyStatus.Visible = true; keyStatus.Text = T("key_wrong")
        end
    end)
end

-- Aplica el idioma actual a toda la interfaz (se llama al cambiar de
-- idioma desde el boton ES/EN/PT). Es campo de scriptsList para no
-- gastar un local del chunk principal. La pantalla de la key NO se
-- actualiza aqui: sus textos se ponen con T() al crearla (el hub esta
-- bloqueado mientras se ve, asi que ahi no se puede cambiar el idioma);
-- EN LINEA y el tiempo de la key se refrescan al instante con
-- scriptsList.refreshOnline / refreshKey (sus loops tambien leen T()
-- cada 30s, pero eso tardaba hasta 30s en verse).
-- Re-escribe el texto de TODAS las filas en el idioma actual (nombre,
-- descripcion, boton Ejecutar/Detener, etiqueta SIN KEY, NUEVO y
-- Top 3). Las filas se crean una sola vez al cargar y refreshList()
-- solo las muestra/oculta, asi que sin esto las filas se quedaban en el
-- idioma viejo al cambiar de idioma (el resto del hub si se actualizaba).
-- No destruye las filas: conserva el estado (si un script esta corriendo,
-- el boton sigue diciendo Detener). Se llama desde applyLang.
scriptsList.retextRows = function()
    for _, labels in pairs(scriptsList.rowLabels) do
        local info = labels.info
        if info then
            labels.name.Text = scriptsList.translateName(info.name)
            labels.desc.Text = scriptsList.translateDesc(info.desc)
            if running[info.name] then
                labels.run.Text = T("btn_stop")
                labels.run.BackgroundColor3 = Color3.fromRGB(180, 180, 180)
            else
                labels.run.Text = T("btn_run")
                labels.run.BackgroundColor3 = scriptsList.theme().accent
            end
            if info.key == "SIN KEY" then
                labels.key.Text = T("badge_nokey")
            else
                labels.key.Text = info.key or ""
            end
            if labels.new then
                labels.new.Text = T("badge_new")
            end
            if labels.report then
                labels.report.Text = scriptsList.reported[info.name] and T("report_done") or T("btn_report")
            end
        end
    end
    -- Las etiquetas del Top 3 ("#1", "#2", "#3") son numeros y no
    -- necesitan traduccion, asi que no se re-escriben al cambiar idioma.
end

scriptsList.applyLang = function()
    for n, b in pairs(navBtns) do
        b.Text = (navIcons[n] or "") .. T("nav_" .. string.lower(n))
    end
    commSub.Text = T("comm_sub")
    scriptsList.langBtn.Text = "◎ " .. string.upper(userData.lang or "es")
    searchBox.PlaceholderText = T("search_ph")
    homeTitle.Text = T("home_title")
    homeSince.Text = T("home_since") .. os.date("%d/%m/%Y", userData.firstUse)
    local execCap = homeExecuted.Parent:FindFirstChild("Caption")
    if execCap then execCap.Text = T("home_exec") end
    local favCap = homeFavs.Parent:FindFirstChild("Caption")
    if favCap then favCap.Text = T("home_fav") end
    suggCatLabel.Text = T("sugg_cat")
    suggTextLabel.Text = T("sugg_yours")
    suggTextBox.PlaceholderText = T("sugg_ph")
    suggSendBtn.Text = T("sugg_send")
    suggMineLabel.Text = T("sugg_mine")
    suggEmptyLabel.Text = T("sugg_none")
    suggHelpLabel.Text = T("sugg_help")
    if scriptsList.chatBox then scriptsList.chatBox.PlaceholderText = T("chat_ph") end
    if scriptsList.chatSendBtn then scriptsList.chatSendBtn.Text = T("chat_send") end
    if scriptsList.chatEmptyLabel then scriptsList.chatEmptyLabel.Text = T("chat_empty") end
    if scriptsList.suggPrivacyLabel then scriptsList.suggPrivacyLabel.Text = T("sugg_privacy") end
    updateCatBtns()
    refreshMySuggestions()
    infoPageLabel.Text = T("info_page")
    copyPageBtn.Text = T("info_copy_page")
    if scriptsList.copyDiscordBtn then scriptsList.copyDiscordBtn.Text = T("info_copy_discord") end
    statusText.Text = T("info_status")
    statusCount.Text = T("info_scripts") .. tostring(#scriptsList)
    if scriptsList.infoVersionLabel then scriptsList.infoVersionLabel.Text = T("info_version") end
    if scriptsList.infoStateLabel then scriptsList.infoStateLabel.Text = T("info_state") end
    if scriptsList.infoScriptsLabel then scriptsList.infoScriptsLabel.Text = T("info_scripts_row") end
    resetBtn.Text = T("reset_data")
    if scriptsList.refreshOnline then scriptsList.refreshOnline() end
    if scriptsList.refreshKey then scriptsList.refreshKey() end
    if scriptsList.retextRows then scriptsList.retextRows() end
    setView(currentView)
    refreshList()
end

setView("Inicio")

-- ===== ONBOARDING + PERFIL estilo Moondiety (videos Brandon) =====
-- Bienvenido / Idioma / Theme / Botones / Listo con Saltar-Atras-
-- Siguiente y puntitos; perfil STAR con tabs Inicio/My Stats/Alts/
-- Juegos, cards de stats reales y lista de juegos real. Todo en un
-- do-block: 0 locales nuevos del chunk principal. No toca la key.
do
    local function th() return scriptsList.theme() end
    local function corner(o, r)
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 12); c.Parent = o; return c
    end
    local function stroke(o, col, tr)
        local st = Instance.new("UIStroke"); st.Color = col or th().accent
        st.Thickness = 1; st.Transparency = tr or 0.65; st.Parent = o; return st
    end
    local function label(parent, text, size, pos, ts, bold, col)
        local l = Instance.new("TextLabel")
        l.TextStrokeTransparency = 1; l.Size = size; l.Position = pos
        l.BackgroundTransparency = 1
        l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
        l.TextSize = ts or 13; l.TextColor3 = col or Color3.fromRGB(255,255,255)
        l.TextXAlignment = Enum.TextXAlignment.Left; l.TextWrapped = true
        l.Text = text; l.Parent = parent; return l
    end
    local function button(parent, text, size, pos, primary)
        local b = Instance.new("TextButton")
        b.TextStrokeTransparency = 1; b.Size = size; b.Position = pos
        b.BackgroundColor3 = primary and th().accent or th().card
        b.BorderSizePixel = 0; b.Font = Enum.Font.GothamBold; b.TextSize = 14
        b.TextColor3 = (primary and th().darkText) and Color3.fromRGB(20,16,18) or Color3.fromRGB(255,255,255); b.Text = text; b.Parent = parent
        corner(b, 12); if not primary then stroke(b) end
        return b
    end
    local function card(parent, size, pos)
        local f = Instance.new("Frame")
        f.Size = size; f.Position = pos; f.BackgroundColor3 = th().card
        f.BackgroundTransparency = 0.12; f.BorderSizePixel = 0; f.Parent = parent
        corner(f, 14); stroke(f); return f
    end
    scriptsList.ui = {th=th, corner=corner, stroke=stroke, label=label, button=button, card=card}
    local function copyText(btn, text, doneText)
        local ok = false
        pcall(function() if setclipboard then setclipboard(text); ok = true end end)
        local old = btn.Text
        btn.Text = ok and (doneText or "Copiado") or "No se pudo copiar"
        task.delay(1.5, function() if btn.Parent then btn.Text = old end end)
    end

    -- Aplica el theme elegido a las superficies principales y cards.
    scriptsList.ui.copyText = copyText
    scriptsList.applyTheme = function()
        local t = th()
        if scriptsList.mainFrame then scriptsList.mainFrame.BackgroundColor3 = t.bg end
        if scriptsList.mainStroke then scriptsList.mainStroke.Color = t.accent end
        if scriptsList.bgVeil then scriptsList.bgVeil.BackgroundColor3 = t.bg2 end
        if scriptsList.sidebarFrame then scriptsList.sidebarFrame.BackgroundColor3 = t.side end
        if scriptsList.logoSub then scriptsList.logoSub.TextColor3 = t.accent end
        if scriptsList.floatStroke then scriptsList.floatStroke.Color = t.accent end
        if scriptsList.langBtn then scriptsList.langBtn.BackgroundColor3 = t.accent end
        if scriptsList.langDrop then scriptsList.langDrop.BackgroundColor3 = t.card end
        commSub.TextColor3 = t.accent
        if scriptsList.profileBtn then scriptsList.profileBtn.BackgroundColor3 = t.accent end
        homePanel.BackgroundColor3 = t.card
        suggPanel.BackgroundColor3 = t.card
        infoPanel.BackgroundColor3 = t.card
        searchFrame.BackgroundColor3 = t.card
        for _, row in pairs(rowFrames) do
            row.BackgroundColor3 = t.card
            for _, ch in ipairs(row:GetChildren()) do
                if ch:IsA("UIStroke") then ch.Color = t.accent end
            end
        end
        for _, labels in pairs(scriptsList.rowLabels) do
            if labels.run and not running[labels.info.name] then
                labels.run.BackgroundColor3 = t.accent
            end
            if labels.key and labels.info.key == "SIN KEY" then
                labels.key.BackgroundColor3 = t.accent
            end
        end
        setView(currentView)
    end

end
do
    local th, corner, stroke, label, button, card = scriptsList.ui.th, scriptsList.ui.corner, scriptsList.ui.stroke, scriptsList.ui.label, scriptsList.ui.button, scriptsList.ui.card
    -- ---------- ONBOARDING ----------
    local steps = {"Bienvenido", "Idioma", "Theme", "Botones", "Listo"}
    local ob, obSide, obBody, obDots, obBack, obNext, obBtns
    local step = 1
    local function finishOb()
        userData.onboardingDone = true
        saveUserData()
        if ob then ob:Destroy(); ob = nil end
    end
    local function showStep(n)
        step = math.max(1, math.min(#steps, n))
        for i, b in ipairs(obBtns) do
            b.BackgroundColor3 = th().accent
            b.BackgroundTransparency = (i == step) and 0 or 1
            b.TextColor3 = (i == step) and (th().darkText and Color3.fromRGB(20,16,18) or Color3.fromRGB(255,255,255)) or Color3.fromRGB(225,215,220)
        end
        for i, d in ipairs(obDots) do
            d.BackgroundColor3 = (i == step) and th().accent or Color3.fromRGB(120,110,115)
        end
        obBack.Text = (step == 1) and "Saltar" or "Atrás"
        obNext.Text = (step == #steps) and "¡Vamos!" or "Siguiente"
        obNext.BackgroundColor3 = th().accent
        for _, ch in ipairs(obBody:GetChildren()) do ch:Destroy() end
        if step == 1 then
            label(obBody, "Bienvenido a STAR BABY :)", UDim2.new(1,-8,0,30), UDim2.new(0,4,0,2), 22, true)
            label(obBody, "¡Qué bueno que estás aquí! Scripts y juegos en un solo lugar. Échale un vistazo rápido, solo toma un minuto.", UDim2.new(1,-8,0,36), UDim2.new(0,4,0,34), 13, false, Color3.fromRGB(230,220,225))
            local logo = Instance.new("ImageLabel")
            logo.Size = UDim2.new(0,84,0,84); logo.Position = UDim2.new(0.5,-42,0,74)
            logo.BackgroundTransparency = 1; logo.BorderSizePixel = 0
            logo.Image = "rbxassetid://133893797792932"; logo.ScaleType = Enum.ScaleType.Fit
            logo.Parent = obBody
            local total = #scriptsList + #(scriptsList.games or {})
            local stats = {{tostring(total) .. "+", "Scripts y juegos"}, {"30+", "Idiomas"}, {"12", "Themes"}, {"Free", "Sin pagar"}}
            for i, st in ipairs(stats) do
                local c = card(obBody, UDim2.new(0.25,-10,0,58), UDim2.new((i-1)*0.25, 4, 0, 168))
                local v = label(c, st[1], UDim2.new(1,0,0,24), UDim2.new(0,0,0,7), 18, true)
                v.TextXAlignment = Enum.TextXAlignment.Center
                local cap = label(c, st[2], UDim2.new(1,-6,0,18), UDim2.new(0,3,0,33), 11, false, Color3.fromRGB(215,205,212))
                cap.TextXAlignment = Enum.TextXAlignment.Center
            end
            for i = 1, math.min(7, #(scriptsList.games or {})) do
                local info = scriptsList.games[i]
                local icon = Instance.new("ImageLabel")
                icon.Size = UDim2.new(0,44,0,44)
                icon.Position = UDim2.new(0, 4 + (i-1)*52, 0, 238)
                icon.BackgroundColor3 = th().card; icon.BorderSizePixel = 0
                local uid = scriptsList.gameIcons[info.name] or 10563114921
                icon.Image = "rbxthumb://type=GameIcon&id=" .. tostring(uid) .. "&w=150&h=150"
                icon.ScaleType = Enum.ScaleType.Crop; icon.Parent = obBody
                corner(icon, 10)
            end
        elseif step == 2 then
            label(obBody, "Elige tu idioma", UDim2.new(1,-8,0,30), UDim2.new(0,4,0,2), 22, true)
            label(obBody, "Toca uno y todo el hub cambia a ese idioma.", UDim2.new(1,-8,0,24), UDim2.new(0,4,0,34), 13, false, Color3.fromRGB(230,220,225))
            local langs = {{"es","Español","Todo el hub en español"}, {"en","English","The whole hub in English"}, {"pt","Português","Todo o hub em português"}}
            for i, pair in ipairs(langs) do
                local sel = (userData.lang == pair[1])
                local b = button(obBody, "", UDim2.new(1,-12,0,64), UDim2.new(0,4,0,66+(i-1)*74), sel)
                label(b, pair[2], UDim2.new(1,-20,0,24), UDim2.new(0,16,0,10), 17, true)
                label(b, pair[3], UDim2.new(1,-20,0,20), UDim2.new(0,16,0,36), 12, false, Color3.fromRGB(235,228,232))
                if sel then
                    local dot = label(b, "●", UDim2.new(0,24,0,24), UDim2.new(1,-36,0,20), 16, true)
                    dot.TextXAlignment = Enum.TextXAlignment.Center
                end
                b.MouseButton1Click:Connect(function()
                    userData.lang = pair[1]; saveUserData()
                    scriptsList.langBtn.Text = "◎ " .. string.upper(pair[1])
                    scriptsList.applyLang()
                    showStep(2)
                end)
            end
        elseif step == 3 then
            label(obBody, "Elige tu look", UDim2.new(1,-8,0,30), UDim2.new(0,4,0,2), 22, true)
            label(obBody, "Toca uno y todo el menú cambia de color.", UDim2.new(1,-8,0,24), UDim2.new(0,4,0,34), 13, false, Color3.fromRGB(230,220,225))
            for i, t in ipairs(scriptsList.themes) do
                local col = (i-1) % 4
                local rowI = math.floor((i-1) / 4)
                local b = Instance.new("TextButton")
                b.TextStrokeTransparency = 1
                b.Size = UDim2.new(0.25,-10,0,66)
                b.Position = UDim2.new(col*0.25, 4, 0, 64 + rowI*74)
                b.BackgroundColor3 = t.bg; b.BorderSizePixel = 0; b.Text = ""
                b.Parent = obBody; corner(b, 12)
                stroke(b, (userData.theme == t.id) and Color3.fromRGB(255,255,255) or t.accent, (userData.theme == t.id) and 0 or 0.55)
                local bar = Instance.new("Frame")
                bar.Size = UDim2.new(0.62,0,0,10); bar.Position = UDim2.new(0.3,0,0,12)
                bar.BackgroundColor3 = t.accent; bar.BorderSizePixel = 0; bar.Parent = b
                corner(bar, 5)
                local bar2 = Instance.new("Frame")
                bar2.Size = UDim2.new(0.45,0,0,8); bar2.Position = UDim2.new(0.3,0,0,27)
                bar2.BackgroundColor3 = Color3.fromRGB(255,255,255); bar2.BackgroundTransparency = 0.55
                bar2.BorderSizePixel = 0; bar2.Parent = b; corner(bar2, 4)
                label(b, t.name, UDim2.new(1,-12,0,18), UDim2.new(0,10,1,-24), 12, true)
                if userData.theme == t.id then
                    label(b, "●", UDim2.new(0,20,0,18), UDim2.new(1,-28,1,-24), 12, true)
                end
                b.MouseButton1Click:Connect(function()
                    userData.theme = t.id; saveUserData()
                    scriptsList.applyTheme()
                    -- recolorea el propio onboarding
                    if ob then ob.BackgroundColor3 = th().bg end
                    if obSide then obSide.BackgroundColor3 = th().side end
                    showStep(3)
                end)
            end
        elseif step == 4 then
            label(obBody, "¿Qué son estos botones?", UDim2.new(1,-8,0,30), UDim2.new(0,4,0,2), 22, true)
            label(obBody, "Están arriba y en la barra del menú. Esto hace cada uno.", UDim2.new(1,-8,0,24), UDim2.new(0,4,0,34), 13, false, Color3.fromRGB(230,220,225))
            local items = {
                {"Inicio", "Tu perfil, stats y juego actual"},
                {"Scripts", "Scripts de Steal an Egg, sin key"},
                {"Juegos", "Scripts de muchos juegos"},
                {"Favoritos", "Los que marques con estrella"},
                {"Idioma", "Muchos idiomas, buscables"},
                {"—  Ocultar", "Oculta el menú, queda el logo"},
                {"X  Cerrar", "Cierra el hub por completo"},
                {"Buscar", "Encuentra cualquier script rápido"},
            }
            for i, it in ipairs(items) do
                local col = (i-1) % 2
                local rowI = math.floor((i-1) / 2)
                local c = card(obBody, UDim2.new(0.5,-10,0,52), UDim2.new(col*0.5, 4, 0, 64 + rowI*60))
                local chip = Instance.new("Frame")
                chip.Size = UDim2.new(0,36,0,36); chip.Position = UDim2.new(0,8,0,8)
                chip.BackgroundColor3 = th().accent; chip.BackgroundTransparency = 0.25
                chip.BorderSizePixel = 0; chip.Parent = c; corner(chip, 10)
                local star = label(chip, "★", UDim2.new(1,0,1,0), UDim2.new(0,0,0,0), 16, true)
                star.TextXAlignment = Enum.TextXAlignment.Center
                star.TextYAlignment = Enum.TextYAlignment.Center
                label(c, it[1], UDim2.new(1,-56,0,20), UDim2.new(0,52,0,7), 14, true)
                label(c, it[2], UDim2.new(1,-56,0,20), UDim2.new(0,52,0,28), 11, false, Color3.fromRGB(215,205,212))
            end
        else
            label(obBody, "¡Ya estás listo!", UDim2.new(1,-8,0,30), UDim2.new(0,4,0,2), 22, true)
            label(obBody, "Tu idioma y tu theme ya quedaron guardados. Puedes cambiarlos cuando quieras desde tu perfil, tocando tu nombre abajo en el menú.", UDim2.new(1,-8,0,44), UDim2.new(0,4,0,36), 13, false, Color3.fromRGB(230,220,225))
            local logo = Instance.new("ImageLabel")
            logo.Size = UDim2.new(0,110,0,110); logo.Position = UDim2.new(0.5,-55,0,96)
            logo.BackgroundTransparency = 1; logo.BorderSizePixel = 0
            logo.Image = "rbxassetid://133893797792932"; logo.ScaleType = Enum.ScaleType.Fit
            logo.Parent = obBody
            local nm = label(obBody, "STAR BABY SCRIPTS", UDim2.new(1,0,0,24), UDim2.new(0,0,0,216), 17, true)
            nm.TextXAlignment = Enum.TextXAlignment.Center
        end
    end
    scriptsList.showOnboarding = function()
        if ob then ob:Destroy() end
        ob = Instance.new("Frame")
        ob.Name = "Onboarding"
        ob.Size = UDim2.new(1,0,1,0); ob.Position = UDim2.new(0,0,0,0)
        ob.BackgroundColor3 = th().bg; ob.BorderSizePixel = 0
        ob.ClipsDescendants = true; ob.ZIndex = 80; ob.Parent = main
        corner(ob, 18)
        obSide = Instance.new("Frame")
        obSide.Size = UDim2.new(0.24,-8,1,-16); obSide.Position = UDim2.new(0,8,0,8)
        obSide.BackgroundColor3 = th().side; obSide.BorderSizePixel = 0
        obSide.ZIndex = 81; obSide.Parent = ob; corner(obSide, 14); stroke(obSide)
        local logo = Instance.new("ImageLabel")
        logo.Size = UDim2.new(0,30,0,30); logo.Position = UDim2.new(0,12,0,14)
        logo.BackgroundTransparency = 1; logo.BorderSizePixel = 0
        logo.Image = "rbxassetid://133893797792932"; logo.ScaleType = Enum.ScaleType.Fit
        logo.ZIndex = 82; logo.Parent = obSide
        local bn = label(obSide, "STAR BABY", UDim2.new(1,-52,0,22), UDim2.new(0,48,0,18), 15, true)
        bn.ZIndex = 82
        obBtns = {}
        for i, name in ipairs(steps) do
            local b = button(obSide, name, UDim2.new(1,-16,0,40), UDim2.new(0,8,0,60+(i-1)*48), false)
            b.TextXAlignment = Enum.TextXAlignment.Left; b.ZIndex = 82
            local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0,14); pad.Parent = b
            b.MouseButton1Click:Connect(function() showStep(i) end)
            obBtns[i] = b
        end
        local foot = label(obSide, "Hecho con amor por STAR BABY", UDim2.new(1,-20,0,28), UDim2.new(0,12,1,-36), 10, false, Color3.fromRGB(180,168,175))
        foot.ZIndex = 82
        obBody = Instance.new("ScrollingFrame")
        obBody.Size = UDim2.new(0.76,-28,1,-86); obBody.Position = UDim2.new(0.24,12,0,16)
        obBody.BackgroundTransparency = 1; obBody.BorderSizePixel = 0
        obBody.ScrollBarThickness = 3; obBody.ScrollBarImageColor3 = th().accent
        obBody.ScrollingDirection = Enum.ScrollingDirection.Y
        obBody.CanvasSize = UDim2.new(0,0,0,360)
        obBody.ZIndex = 81; obBody.Parent = ob
        obBack = button(ob, "Saltar", UDim2.new(0,120,0,44), UDim2.new(0.24,16,1,-60), false)
        obBack.ZIndex = 82
        obNext = button(ob, "Siguiente", UDim2.new(0,140,0,44), UDim2.new(1,-156,1,-60), true)
        obNext.ZIndex = 82
        obDots = {}
        for i = 1, #steps do
            local d = Instance.new("Frame")
            d.Size = UDim2.new(0,8,0,8)
            d.Position = UDim2.new(0.5, -((#steps*14)/2) + (i-1)*14 + 40, 1, -42)
            d.BackgroundColor3 = Color3.fromRGB(120,110,115); d.BorderSizePixel = 0
            d.ZIndex = 82; d.Parent = ob; corner(d, 4)
            obDots[i] = d
        end
        obBack.MouseButton1Click:Connect(function()
            if step == 1 then finishOb() else showStep(step-1) end
        end)
        obNext.MouseButton1Click:Connect(function()
            if step >= #steps then finishOb() else showStep(step+1) end
        end)
        showStep(1)
    end

end
do
    local th, corner, stroke, label, button, card, copyText = scriptsList.ui.th, scriptsList.ui.corner, scriptsList.ui.stroke, scriptsList.ui.label, scriptsList.ui.button, scriptsList.ui.card, scriptsList.ui.copyText
    -- ---------- PERFIL STAR ----------
    local prof, profPages, profTabs
    local function showProfTab(name)
        for n, pg in pairs(profPages) do pg.Visible = (n == name) end
        for n, b in pairs(profTabs) do
            b.BackgroundColor3 = th().accent
            b.BackgroundTransparency = (n == name) and 0 or 1
            b.TextColor3 = (n == name) and (th().darkText and Color3.fromRGB(20,16,18) or Color3.fromRGB(255,255,255)) or Color3.fromRGB(215,205,212)
        end
    end
    scriptsList.showProfile = function()
        if prof then prof:Destroy() end
        prof = Instance.new("Frame")
        prof.Name = "Profile"
        prof.AnchorPoint = Vector2.new(0.5,0.5)
        prof.Size = UDim2.new(0.88,0,0.86,0); prof.Position = UDim2.new(0.5,0,0.5,0)
        prof.BackgroundColor3 = th().bg; prof.BorderSizePixel = 0
        prof.ClipsDescendants = true; prof.ZIndex = 90; prof.Parent = gui
        corner(prof, 18); stroke(prof, th().accent, 0.35)
        local av = Instance.new("ImageLabel")
        av.Size = UDim2.new(0,58,0,58); av.Position = UDim2.new(0,16,0,14)
        av.BackgroundColor3 = th().card; av.BorderSizePixel = 0; av.ZIndex = 91
        av.Image = ""; av.ScaleType = Enum.ScaleType.Crop; av.Parent = prof
        corner(av, 14); stroke(av, th().accent, 0.2)
        task.spawn(function()
            local ok, thumb = pcall(function()
                return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if ok and thumb and av.Parent then av.Image = thumb end
        end)
        local dot = Instance.new("Frame")
        dot.Size = UDim2.new(0,14,0,14); dot.Position = UDim2.new(0,62,0,60)
        dot.BackgroundColor3 = Color3.fromRGB(46,204,113); dot.BorderSizePixel = 0
        dot.ZIndex = 92; dot.Parent = prof; corner(dot, 7)
        local nm = label(prof, player.DisplayName or player.Name, UDim2.new(0.5,0,0,28), UDim2.new(0,86,0,16), 22, true)
        nm.ZIndex = 91
        local un = label(prof, "@" .. player.Name, UDim2.new(0,180,0,20), UDim2.new(0,86,0,48), 13, false, Color3.fromRGB(220,210,216))
        un.ZIndex = 91
        local free = label(prof, "  Free  ", UDim2.new(0,52,0,20), UDim2.new(0,196,0,48), 11, true)
        free.BackgroundTransparency = 0; free.BackgroundColor3 = th().card
        free.TextXAlignment = Enum.TextXAlignment.Center; free.ZIndex = 91
        corner(free, 8); stroke(free)
        local ver = button(prof, "v" .. tostring(HUB_VERSION), UDim2.new(0,64,0,34), UDim2.new(1,-124,0,18), false)
        ver.ZIndex = 91
        local x = button(prof, "X", UDim2.new(0,40,0,34), UDim2.new(1,-52,0,18), false)
        x.ZIndex = 91
        x.MouseButton1Click:Connect(function() prof:Destroy(); prof = nil end)
        -- tabs
        local tabBar = Instance.new("Frame")
        tabBar.Size = UDim2.new(1,-32,0,46); tabBar.Position = UDim2.new(0,16,0,86)
        tabBar.BackgroundColor3 = th().side; tabBar.BackgroundTransparency = 0.25
        tabBar.BorderSizePixel = 0; tabBar.ZIndex = 91; tabBar.Parent = prof
        corner(tabBar, 14); stroke(tabBar)
        local tabNames = {"Inicio", "My Stats", "Alts", "Juegos"}
        profTabs = {}; profPages = {}
        for i, name in ipairs(tabNames) do
            local txt = name
            if name == "Juegos" then txt = "Juegos (" .. tostring(#(scriptsList.games or {})) .. ")" end
            local b = button(tabBar, txt, UDim2.new(0.25,-8,0,36), UDim2.new((i-1)*0.25,4,0,5), false)
            b.ZIndex = 92
            b.MouseButton1Click:Connect(function() showProfTab(name) end)
            profTabs[name] = b
            local pg = Instance.new("ScrollingFrame")
            pg.Size = UDim2.new(1,-32,1,-156); pg.Position = UDim2.new(0,16,0,142)
            pg.BackgroundTransparency = 1; pg.BorderSizePixel = 0
            pg.ScrollBarThickness = 3; pg.ScrollBarImageColor3 = th().accent
            pg.ScrollingDirection = Enum.ScrollingDirection.Y
            pg.CanvasSize = UDim2.new(0,0,0,0); pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
            pg.ZIndex = 91; pg.Visible = false; pg.Parent = prof
            profPages[name] = pg
        end
        -- Inicio
        do
            local pg = profPages["Inicio"]
            local h1 = label(pg, "TU STAR BABY", UDim2.new(1,0,0,18), UDim2.new(0,2,0,2), 12, true, th().accent); h1.ZIndex = 92
            local c1 = card(pg, UDim2.new(1,-4,0,72), UDim2.new(0,2,0,24)); c1.ZIndex = 92
            label(c1, "My Stats", UDim2.new(0.6,0,0,24), UDim2.new(0,16,0,12), 16, true).ZIndex = 93
            label(c1, tostring(userData.executed or 0) .. " ejecuciones · " .. tostring(favoritesCount()) .. " favoritos", UDim2.new(0.6,0,0,20), UDim2.new(0,16,0,38), 12, false, Color3.fromRGB(215,205,212)).ZIndex = 93
            local vb = button(c1, "Ver todo", UDim2.new(0,120,0,40), UDim2.new(1,-136,0,16), true); vb.ZIndex = 93
            vb.MouseButton1Click:Connect(function() showProfTab("My Stats") end)
            local h2 = label(pg, "VEN A SALUDAR", UDim2.new(1,0,0,18), UDim2.new(0,2,0,108), 12, true, th().accent); h2.ZIndex = 92
            local c2 = card(pg, UDim2.new(1,-4,0,72), UDim2.new(0,2,0,130)); c2.ZIndex = 92
            label(c2, "Nuestro Discord", UDim2.new(0.6,0,0,24), UDim2.new(0,16,0,12), 16, true).ZIndex = 93
            label(c2, "discord.gg/UHyqnW2cE7", UDim2.new(0.6,0,0,20), UDim2.new(0,16,0,38), 12, false, Color3.fromRGB(215,205,212)).ZIndex = 93
            local jb = button(c2, "Unirse", UDim2.new(0,120,0,40), UDim2.new(1,-136,0,16), true); jb.ZIndex = 93
            jb.MouseButton1Click:Connect(function() copyText(jb, "https://discord.gg/UHyqnW2cE7") end)
            local c3 = card(pg, UDim2.new(1,-4,0,72), UDim2.new(0,2,0,212)); c3.ZIndex = 92
            label(c3, "Nuestra página", UDim2.new(0.6,0,0,24), UDim2.new(0,16,0,12), 16, true).ZIndex = 93
            label(c3, "star-baby-delta.netlify.app", UDim2.new(0.6,0,0,20), UDim2.new(0,16,0,38), 12, false, Color3.fromRGB(215,205,212)).ZIndex = 93
            local cb = button(c3, "Copiar", UDim2.new(0,120,0,40), UDim2.new(1,-136,0,16), false); cb.ZIndex = 93
            cb.MouseButton1Click:Connect(function() copyText(cb, "https://star-baby-delta.netlify.app") end)
            local ob2 = button(pg, "Ver bienvenida otra vez", UDim2.new(1,-4,0,44), UDim2.new(0,2,0,296), false); ob2.ZIndex = 92
            ob2.MouseButton1Click:Connect(function()
                prof:Destroy(); prof = nil
                scriptsList.showOnboarding()
            end)
            pg.CanvasSize = UDim2.new(0,0,0,352)
        end
        -- My Stats (reales, sin inventar badges ni ranking)
        do
            local pg = profPages["My Stats"]
            local keyTxt = userData.keyPermanent and "Permanente" or (isKeyValid() and "Activa" or "Sin key")
            local stats = {
                {"Ejecuciones", tostring(userData.executed or 0)},
                {"Favoritos", tostring(favoritesCount())},
                {"Scripts", tostring(#scriptsList)},
                {"Juegos", tostring(#(scriptsList.games or {}))},
                {"Desde", os.date("%d/%m/%Y", userData.firstUse)},
                {"Key", keyTxt},
                {"Idioma", string.upper(userData.lang or "es")},
                {"Theme", th().name},
            }
            for i, st in ipairs(stats) do
                local col = (i-1) % 4
                local rowI = math.floor((i-1) / 4)
                local c = card(pg, UDim2.new(0.25,-8,0,72), UDim2.new(col*0.25,2,0,rowI*82))
                c.ZIndex = 92
                label(c, st[1], UDim2.new(1,-16,0,18), UDim2.new(0,12,0,10), 11, false, Color3.fromRGB(215,205,212)).ZIndex = 93
                label(c, st[2], UDim2.new(1,-16,0,28), UDim2.new(0,12,0,30), 19, true).ZIndex = 93
            end
            local c = card(pg, UDim2.new(1,-4,0,96), UDim2.new(0,2,0,172)); c.ZIndex = 92
            label(c, "STAR BABY", UDim2.new(0.65,0,0,26), UDim2.new(0,16,0,14), 17, true).ZIndex = 93
            label(c, "Hub v" .. tostring(HUB_VERSION) .. " · " .. tostring(#scriptsList + #(scriptsList.games or {})) .. " scripts y juegos", UDim2.new(0.65,0,0,20), UDim2.new(0,16,0,42), 12, false, Color3.fromRGB(215,205,212)).ZIndex = 93
            local bar = Instance.new("Frame")
            bar.Size = UDim2.new(1,-32,0,6); bar.Position = UDim2.new(0,16,0,74)
            bar.BackgroundColor3 = th().accent; bar.BorderSizePixel = 0; bar.ZIndex = 93
            bar.Parent = c; corner(bar, 3)
            local tb = button(c, "Cambiar theme", UDim2.new(0,140,0,40), UDim2.new(1,-156,0,16), true); tb.ZIndex = 93
            tb.MouseButton1Click:Connect(function()
                prof:Destroy(); prof = nil
                scriptsList.showOnboarding()
            end)
            pg.CanvasSize = UDim2.new(0,0,0,282)
        end
        -- Alts (honesto: no hay sistema de alts conectado)
        do
            local pg = profPages["Alts"]
            local c = card(pg, UDim2.new(1,-4,0,120), UDim2.new(0,2,0,2)); c.ZIndex = 92
            label(c, "Sin alts conectados", UDim2.new(1,-32,0,28), UDim2.new(0,16,0,14), 18, true).ZIndex = 93
            label(c, "STAR BABY no conecta cuentas alt. En cada cuenta ejecutas el mismo script y pones la misma key permanente.", UDim2.new(1,-32,0,44), UDim2.new(0,16,0,46), 13, false, Color3.fromRGB(215,205,212)).ZIndex = 93
            local cb = button(pg, "Copiar script principal", UDim2.new(1,-4,0,48), UDim2.new(0,2,0,134), true); cb.ZIndex = 92
            cb.MouseButton1Click:Connect(function()
                copyText(cb, 'loadstring(game:HttpGet("https://raw.githubusercontent.com/sepa12/star-baby-scripts/main/star-baby-scripts-hub.lua"))()')
            end)
            pg.CanvasSize = UDim2.new(0,0,0,196)
        end
        -- Juegos (lista real del hub)
        do
            local pg = profPages["Juegos"]
            local games = scriptsList.games or {}
            for i, info in ipairs(games) do
                local b = button(pg, "", UDim2.new(1,-4,0,62), UDim2.new(0,2,0,(i-1)*70), false)
                b.ZIndex = 92
                local icon = Instance.new("ImageLabel")
                icon.Size = UDim2.new(0,44,0,44); icon.Position = UDim2.new(0,10,0,9)
                icon.BackgroundColor3 = th().bg2; icon.BorderSizePixel = 0; icon.ZIndex = 93
                local uid = scriptsList.gameIcons[info.name] or 10563114921
                icon.Image = "rbxthumb://type=GameIcon&id=" .. tostring(uid) .. "&w=150&h=150"
                icon.ScaleType = Enum.ScaleType.Crop; icon.Parent = b; corner(icon, 10)
                label(b, scriptsList.translateName(info.name), UDim2.new(1,-190,0,22), UDim2.new(0,66,0,10), 15, true).ZIndex = 93
                local kl = label(b, "● " .. (info.key or ""), UDim2.new(1,-190,0,18), UDim2.new(0,66,0,34), 12, false, Color3.fromRGB(160,230,180))
                kl.ZIndex = 93
                local go = label(b, "Ver  ›", UDim2.new(0,70,0,22), UDim2.new(1,-82,0,20), 13, true, th().accent)
                go.TextXAlignment = Enum.TextXAlignment.Right; go.ZIndex = 93
                b.MouseButton1Click:Connect(function()
                    prof:Destroy(); prof = nil
                    setView("Juegos")
                    searchBox.Text = info.name
                end)
            end
            pg.CanvasSize = UDim2.new(0,0,0,#games*70+8)
        end
        showProfTab("Inicio")
    end

    -- Boton Perfil arriba (como el avatar de Moondiety)
    do
        local pb = button(content, "Perfil", UDim2.new(0,64,0,30), UDim2.new(1,-132,0,10), true)
        scriptsList.profileBtn = pb
        pb.MouseButton1Click:Connect(function() scriptsList.showProfile() end)
    end

    if not userData.onboardingDone then
        scriptsList.showOnboarding()
    end
end


-- Al abrir el hub: muestra mis sugerencias guardadas y reintenta enviar
-- las que quedaron PENDIENTES (si ya hay webhook configurado).
refreshMySuggestions()
task.spawn(function()
    task.wait(2)
    local changed = false
    for _, sug in ipairs(mySuggestions) do
        if sug.status == "PENDIENTE" then
            if sendSuggestionToDiscord(sug) then
                sug.status = "ENVIADA"
                changed = true
            end
        end
    end
    if changed then
        saveSuggestions()
        refreshMySuggestions()
    end
end)


-- ===== TOP ICONS + IDIOMAS + SETTINGS + CREADOR (video Moondiety) =====
do
    local th, corner, stroke, label, button, card, copyText = scriptsList.ui.th, scriptsList.ui.corner, scriptsList.ui.stroke, scriptsList.ui.label, scriptsList.ui.button, scriptsList.ui.card, scriptsList.ui.copyText
    local function panel(name, title)
        local f = Instance.new("Frame")
        f.Name = name; f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Size = UDim2.new(0.88, 0, 0.86, 0); f.Position = UDim2.new(0.5, 0, 0.5, 0)
        f.BackgroundColor3 = th().bg; f.BorderSizePixel = 0; f.ClipsDescendants = true
        f.ZIndex = 95; f.Parent = gui; corner(f, 18); stroke(f, th().accent, 0.35)
        local t = label(f, title, UDim2.new(1, -90, 0, 30), UDim2.new(0, 18, 0, 14), 20, true); t.ZIndex = 96
        local x = button(f, "X", UDim2.new(0, 40, 0, 34), UDim2.new(1, -54, 0, 14), false); x.ZIndex = 96
        x.MouseButton1Click:Connect(function() f:Destroy() end)
        local body = Instance.new("ScrollingFrame")
        body.Size = UDim2.new(1, -32, 1, -72); body.Position = UDim2.new(0, 16, 0, 58)
        body.BackgroundTransparency = 1; body.BorderSizePixel = 0; body.ScrollBarThickness = 3
        body.ScrollBarImageColor3 = th().accent; body.ScrollingDirection = Enum.ScrollingDirection.Y
        body.CanvasSize = UDim2.new(0, 0, 0, 0); body.AutomaticCanvasSize = Enum.AutomaticSize.Y
        body.ZIndex = 96; body.Parent = f
        return f, body
    end
    -- Idiomas: ES/EN/PT reales; el resto cambia la eleccion guardada (UI)
    local LANGS_ALL = {
        {"es","Español",true},{"en","English",true},{"pt","Português",true},
        {"fr","Français"},{"de","Deutsch"},{"it","Italiano"},{"nl","Nederlands"},
        {"pl","Polski"},{"tr","Türkçe"},{"ru","Русский"},{"uk","Українська"},
        {"ar","العربية"},{"hi","हिन्दी"},{"id","Bahasa Indonesia"},{"vi","Tiếng Việt"},
        {"th","ไทย"},{"ja","日本語"},{"ko","한국어"},{"zh","中文"},{"tw","繁體中文"},
        {"sv","Svenska"},{"da","Dansk"},{"no","Norsk"},{"fi","Suomi"},{"cs","Čeština"},
        {"hu","Magyar"},{"ro","Română"},{"el","Ελληνικά"},{"he","עברית"},{"fa","فارسی"},
        {"ur","اردو"},{"bn","বাংলা"},{"tl","Filipino"},{"ms","Bahasa Melayu"},
    }
    scriptsList.showLanguages = function()
        local f, body = panel("Languages", "Elige tu idioma")
        local search = Instance.new("TextBox")
        search.Size = UDim2.new(1, -4, 0, 42); search.Position = UDim2.new(0, 2, 0, 0)
        search.BackgroundColor3 = th().card; search.BorderSizePixel = 0
        search.Font = Enum.Font.Gotham; search.TextSize = 15; search.Text = ""
        search.PlaceholderText = "Buscar idioma..."; search.TextColor3 = Color3.fromRGB(255,255,255)
        search.PlaceholderColor3 = Color3.fromRGB(190,175,182); search.ZIndex = 97; search.Parent = body
        corner(search, 12); stroke(search)
        local note = label(body, "Español, English y Português traducen todo el hub. Los demás quedan guardados como tu elección.", UDim2.new(1, -4, 0, 34), UDim2.new(0, 2, 0, 48), 12, false, Color3.fromRGB(220,208,214))
        note.ZIndex = 97
        local rows = {}
        for i, pair in ipairs(LANGS_ALL) do
            local sel = (userData.langChoice or userData.lang) == pair[1]
            local b = button(body, "", UDim2.new(1, -4, 0, 52), UDim2.new(0, 2, 0, 88 + (i-1)*58), sel)
            b.ZIndex = 97
            local code = label(b, string.upper(pair[1]), UDim2.new(0, 52, 0, 24), UDim2.new(0, 14, 0, 14), 13, true); code.ZIndex = 98
            local nm = label(b, pair[2], UDim2.new(1, -150, 0, 24), UDim2.new(0, 72, 0, 14), 16, true); nm.ZIndex = 98
            if sel then local d = label(b, "●", UDim2.new(0, 30, 0, 24), UDim2.new(1, -42, 0, 14), 15, true); d.ZIndex = 98 end
            b.MouseButton1Click:Connect(function()
                userData.langChoice = pair[1]
                if pair[3] then userData.lang = pair[1] end
                saveUserData()
                scriptsList.langBtn.Text = "◎ " .. string.upper(pair[1])
                if pair[3] then scriptsList.applyLang() end
                f:Destroy()
            end)
            rows[i] = {btn = b, name = string.lower(pair[2] .. " " .. pair[1])}
        end
        search:GetPropertyChangedSignal("Text"):Connect(function()
            local q = string.lower(search.Text); local y = 88
            for _, r in ipairs(rows) do
                local show = q == "" or string.find(r.name, q, 1, true) ~= nil
                r.btn.Visible = show
                if show then r.btn.Position = UDim2.new(0, 2, 0, y); y = y + 58 end
            end
        end)
    end
    -- Settings: theme, foto, bienvenida, datos
    scriptsList.showSettings = function()
        local f, body = panel("Settings", "Settings")
        local h = label(body, "Tema y color", UDim2.new(1, 0, 0, 22), UDim2.new(0, 2, 0, 0), 15, true, th().accent); h.ZIndex = 97
        for i, t in ipairs(scriptsList.themes) do
            local col = (i-1) % 4; local rowI = math.floor((i-1) / 4)
            local b = Instance.new("TextButton")
            b.TextStrokeTransparency = 1; b.Size = UDim2.new(0.25, -8, 0, 58)
            b.Position = UDim2.new(col*0.25, 2, 0, 28 + rowI*66)
            b.BackgroundColor3 = t.bg; b.BorderSizePixel = 0; b.Text = ""; b.ZIndex = 97; b.Parent = body
            corner(b, 12); stroke(b, userData.theme == t.id and Color3.fromRGB(255,255,255) or t.accent, userData.theme == t.id and 0 or 0.5)
            local bar = Instance.new("Frame"); bar.Size = UDim2.new(0.6, 0, 0, 9); bar.Position = UDim2.new(0.3, 0, 0, 10)
            bar.BackgroundColor3 = t.accent; bar.BorderSizePixel = 0; bar.ZIndex = 98; bar.Parent = b; corner(bar, 4)
            local nm = label(b, t.name, UDim2.new(1, -12, 0, 18), UDim2.new(0, 8, 1, -23), 12, true); nm.ZIndex = 98
            b.MouseButton1Click:Connect(function()
                userData.theme = t.id; saveUserData(); scriptsList.applyTheme(); f:Destroy(); scriptsList.showSettings()
            end)
        end
        local y = 28 + 3*66 + 12
        local function toggleRow(text, get, set)
            local c = card(body, UDim2.new(1, -4, 0, 56), UDim2.new(0, 2, 0, y)); c.ZIndex = 97
            local l = label(c, text, UDim2.new(1, -90, 0, 24), UDim2.new(0, 16, 0, 16), 15, true); l.ZIndex = 98
            local tg = button(c, get() and "ON" or "OFF", UDim2.new(0, 62, 0, 34), UDim2.new(1, -78, 0, 11), get()); tg.ZIndex = 98
            tg.MouseButton1Click:Connect(function() set(not get()); saveUserData(); tg.Text = get() and "ON" or "OFF" end)
            y = y + 64
        end
        toggleRow("Foto de fondo", function() return not userData.hidePhoto end, function(v)
            userData.hidePhoto = not v
            if scriptsList.bgPhoto then scriptsList.bgPhoto.Visible = v end
        end)
        local ob = button(body, "Ver bienvenida otra vez", UDim2.new(1, -4, 0, 48), UDim2.new(0, 2, 0, y), false); ob.ZIndex = 97; y = y + 56
        ob.MouseButton1Click:Connect(function() f:Destroy(); scriptsList.showOnboarding() end)
        local lg = button(body, "Idioma: " .. string.upper(userData.langChoice or userData.lang or "es"), UDim2.new(1, -4, 0, 48), UDim2.new(0, 2, 0, y), true); lg.ZIndex = 97
        lg.MouseButton1Click:Connect(function() f:Destroy(); scriptsList.showLanguages() end)
    end
    -- Creador
    scriptsList.showCreator = function()
        local f, body = panel("Creator", "Creador")
        local c = card(body, UDim2.new(1, -4, 0, 110), UDim2.new(0, 2, 0, 0)); c.ZIndex = 97
        local logo = Instance.new("ImageLabel")
        logo.Size = UDim2.new(0, 72, 0, 72); logo.Position = UDim2.new(0, 16, 0, 18)
        logo.BackgroundTransparency = 1; logo.BorderSizePixel = 0; logo.ZIndex = 98
        logo.Image = "rbxassetid://133893797792932"; logo.ScaleType = Enum.ScaleType.Fit; logo.Parent = c
        label(c, "STAR BABY", UDim2.new(1, -120, 0, 28), UDim2.new(0, 104, 0, 22), 20, true).ZIndex = 98
        label(c, "Scripts y juegos gratis, sin pagar. Hecho para la comunidad.", UDim2.new(1, -120, 0, 40), UDim2.new(0, 104, 0, 52), 13, false, Color3.fromRGB(220,208,214)).ZIndex = 98
        local items = {
            {"Discord STAR BABY SCRIPTS", "discord.gg/UHyqnW2cE7", "https://discord.gg/UHyqnW2cE7", "Unirse"},
            {"Página de Delta", "star-baby-delta.netlify.app", "https://star-baby-delta.netlify.app", "Copiar"},
            {"Página del hub", "sepa12.github.io/star-baby-scripts", PAGE_URL, "Copiar"},
        }
        for i, it in ipairs(items) do
            local cc = card(body, UDim2.new(1, -4, 0, 72), UDim2.new(0, 2, 0, 122 + (i-1)*82)); cc.ZIndex = 97
            label(cc, it[1], UDim2.new(0.62, 0, 0, 24), UDim2.new(0, 16, 0, 12), 16, true).ZIndex = 98
            label(cc, it[2], UDim2.new(0.62, 0, 0, 20), UDim2.new(0, 16, 0, 38), 12, false, Color3.fromRGB(215,205,212)).ZIndex = 98
            local b = button(cc, it[4], UDim2.new(0, 120, 0, 40), UDim2.new(1, -136, 0, 16), true); b.ZIndex = 98
            b.MouseButton1Click:Connect(function() copyText(b, it[3]) end)
        end
    end
    -- Top icons: creador / settings / idioma (perfil ya existe)
    local cb = button(content, "★", UDim2.new(0, 34, 0, 30), UDim2.new(1, -210, 0, 10), false)
    local sb = button(content, "⚙", UDim2.new(0, 34, 0, 30), UDim2.new(1, -172, 0, 10), false)
    cb.MouseButton1Click:Connect(function() scriptsList.showCreator() end)
    sb.MouseButton1Click:Connect(function() scriptsList.showSettings() end)
    scriptsList.langBtn.MouseButton1Click:Connect(function()
        scriptsList.langDrop.Visible = false
        scriptsList.showLanguages()
    end)
    if scriptsList.bgPhoto and userData.hidePhoto then scriptsList.bgPhoto.Visible = false end
end

print("STAR BABY SCRIPTS Hub v" .. tostring(HUB_VERSION) .. " cargado.")
