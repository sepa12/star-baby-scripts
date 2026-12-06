-- STAR BABY SCRIPTS | Hub v11 (con KEY del hub)
-- Para Delta Executor en iPhone.
-- Version 4: Sena Hub VUELVE (2026-11-29). Brandon paso el loader nuevo
-- (https://senahub.xyz/senaexclusive, verificado: da 200 con UA de Roblox,
-- el servidor bloquea navegadores con 404). Va ABAJO DE CHILLI HUB, como
-- pidio Brandon. El hub queda con 7 scripts.
-- Contador de usuarios (2026-11-29): arriba junto a la key dice
-- "USUARIOS: N" (contador gratis Abacus, cada persona se cuenta una
-- sola vez, guardado en userdata.json como "counted"). Es un cambio
-- de diseno, la version sigue en 4.
-- Presencia EN LINEA (2026-11-29): el contador acumulado (Abacus) se
-- cambio por presencia en vivo con Supabase (proyecto gratis
-- star-baby-presence, tabla presence). El encabezado ahora dice
-- "EN LÍNEA: N": cada hub avisa cada 30s y se cuentan los que
-- avisaron en los ultimos 90s; al salir desaparecen en ~1 min.
-- Posicion (2026-11-29): "EN LÍNEA" va a la derecha, pegado a la key
-- (antes chocaba con el titulo SUGERENCIAS); la key se angosto de
-- 160 a 120 para hacerle lugar (su texto sigue alineado a la derecha,
-- no se mueve). La version sigue en 4 (cambio de diseno).
-- Borrar sugerencia (2026-11-29): cada sugerencia en MIS SUGERENCIAS
-- tiene una X a la derecha para borrarla de la lista (solo de ahi:
-- lo que ya se mando al Discord se queda). El lapiz no se ve en
-- Roblox, por eso es una X.
-- Version 3: Brandon pidio BORRAR Axur Hub, Goha Hub y ZWARE
-- (2026-11-29, los probo en el juego y no los quiere). NUNCA volver
-- a ponerlos. El hub queda con 6 scripts.
-- Version 2 habia agregado esos 3 (todos SIN KEY, HTTP 200).
-- La version sube a v4 porque CAMBIO EL SCRIPT (se agrego Sena),
-- como dijo Brandon: el numero solo sube cuando cambia el script.
-- Todo lo demas igual que v1 (aviso de actualizacion con version.txt,
-- aviso que copia el link de la pagina, Sugerencias a Discord).
-- CAMBIO v9 (INICIO = INFORMACION DEL USUARIO): panel con avatar,
-- nombre, Display Name, ID, fecha de primera vez, ejecutados y
-- favoritos, guardados en StarBabyHub/userdata.json.
-- CAMBIO v8 (link de la pagina en el hub): vista Info con PAGE_URL y
-- boton "Copiar link de la pagina".
-- CAMBIO KEY (2026-11-29): el hub pide una KEY para abrirse. La key se
-- consigue en Discord con /key. Hay 50 keys validas; cada key le dura 24h
-- a quien la usa (el hub guarda la key + la hora de primer uso en
-- userdata.json). Si pasan 24h, pide otra key (puede ser la misma: al
-- volver a ponerla se reinicia el timer).
-- (Desde v11, fase 2: las keys ya NO viven en este archivo, se validan
-- en el servidor; el webhook de Discord tampoco esta aqui.)
-- CAMBIO v11 (fase 2, servidor, 2026-12-04): las keys y el webhook ya
-- NO estan en este archivo publico. El hub valida la key, manda las
-- sugerencias, cuenta EN LINEA y ejecuciones a traves del servidor
-- (Supabase Edge Function hub-api). Version sube a v11 para que el
-- hub v10 viejo deje de servir (aviso de actualizacion).
-- La version es v10: se agregaron a Juegos 16 juegos mas de la lista
-- de Brandon (2026-12-04: los juegos mas famosos). Cada fila lleva EL
-- NOMBRE DEL JUEGO y un script SIN KEY verificado en ScriptBlox
-- (keyless + verificado + no parchado, el de mas ejecuciones de cada
-- juego): Snipe For Animals (mystrix), RIVALS (Korax, 2.5M), Throw Food
-- For Animals (imshrak, Perfect Auto Throw), Jujutsu Shenanigans
-- (Moondiety), Anime Crusaders X (Rift), Fisch (VIXIE), Dandy's World
-- (Axonic), Anime Adventures (Mythios), The Strongest Battlegrounds
-- (Moondiety), Bee Swarm Simulator (Kron Hub), Evade (Moondiety),
-- Forsaken (Forsaken Plus, 702K), King Legacy (IRIDIUM HUB), Tower of
-- Hell (mystrix), Driving Empire (mystrix), Dress To Impress (Advanced
-- Money ESP, por Pastebin — el script principal de DTI daba 404).
-- OJO: varios juegos comparten el mismo loader (Moondiety sirve
-- Adopt Me, Jujutsu, TSB y Evade; mystrix sirve Snipe, Tower of Hell
-- y Driving Empire) — la fila lleva el nombre del juego y el loader
-- carga el script de ese juego por dentro, igual que Sena y Adopt Me.
-- Ninguno de estos 16 esta probado dentro del juego (igual que los 7
-- de v9): Brandon tiene que probarlos y avisar si alguno no funciona
-- para cambiarlo. NO se agregaron 7 juegos porque no tienen ningun
-- script keyless VERIFICADO en ScriptBlox: Steal a Brainrot (otra vez),
-- Hyper Realistic Ragdoll, Fish It!, Catalog Avatar Creator, Sol's RNG,
-- Volleyball Legends y Murderers VS Sheriffs. El isNew se movio a Steal with Spider Arms.
-- Idiomas (2026-12-04, SIN subir version: es solo diseno): boton ES/EN/PT en el encabezado traduce la interfaz del hub (espanol, ingles, portugues). El idioma se guarda en userdata.json (userData.lang) y se aplica con T().
-- Arreglo idiomas (2026-12-04, SIN subir version): el boton se movio a la fila del subtitulo (la fila del titulo estaba llena y tapaba "SUGERENCIAS"); la navegacion usaba T("nav_Inicio") con mayuscula y LANGS tiene "nav_inicio" en minuscula, por eso salian las claves en crudo; se tradujeron tambien las categorias, el placeholder de sugerencias, las filas de MIS SUGERENCIAS y las filas de Info (la version decia "v7", ahora es "v" .. HUB_VERSION); EN LINEA y la key se refrescan al instante al cambiar de idioma (antes tardaban hasta 30s).
-- La version es v9: se agregaron a Juegos los 7 juegos mas jugados y
-- famosos de Roblox (2026-12-04, Brandon lo pidio: "los juegos mas
-- jugados y mas famosos... que no se repitan el de steal an egg"). Cada
-- fila lleva EL NOMBRE DEL JUEGO y un script SIN KEY verificado en
-- ScriptBlox (keyless + verificado + no parchado, el de mas ejecuciones
-- de cada juego): Blox Fruits (Axonic, 384K), Adopt Me (Moondiety,
-- el de Auto Farms), Brookhaven RP (Sander XY, 676K), 99 Nights in the
-- Forest (VOIDWARE, 3M), Murder Mystery 2 (rattex, 978K), Pet Simulator
-- 99 (6FootScripts, 51K), Grow a Garden (ZapHub). Steal an Egg NO se
-- repite en Juegos: ya esta en Scripts. Steal a Brainrot NO se agrego:
-- en ScriptBlox (paginas 1-4) no hay ningun script keyless VERIFICADO
-- para ese juego, asi que no se puso uno sin verificar. ZWARE tampoco:
-- esta prohibido para siempre (v3). OJO: ZeroPoint para Adopt Me se
-- DESCARTO aunque ScriptBlox lo marca keyless: su codigo tiene un
-- sistema de key (FlowAuth + Linkvertise) y Adopt Me no esta en su
-- lista de juegos gratis, asi que pediria key en el juego. Los scripts
-- de Juegos son reales y sin key segun ScriptBlox, pero NO estan
-- probados dentro del juego (igual que Syntaxis y CloutHub): Brandon
-- tiene que probarlos y avisar si alguno no funciona para cambiarlo.
-- El isNew se movio a Blox Fruits (el mas nuevo de la lista).
-- La version es v8: se borro el script de STAR BABY para Throw An Egg
-- de Juegos (2026-12-04, Brandon lo pidio) y la entrada de Sena ahora
-- lleva el nombre del juego. Sena solo tiene 2 juegos oficiales (Steal
-- an Egg y Break Steal An Egg, segun senahub.xyz revisado 2026-12-04),
-- asi que en Juegos queda solo Sena Hub - Break Steal An Egg. El loader
-- de Sena es el mismo link de siempre y detecta el juego solo por dentro;
-- lo que cambio es que el hub muestra el nombre del juego en vez de un
-- solo boton generico. El script de STAR BABY para Throw An Egg sigue
-- existiendo en el repo y en el Universal loader, solo salio del hub.
-- La version es v7: se agrego el loader universal de Sena Hub a Juegos
-- (2026-12-03). Brandon ya no quiere hacer scripts el mismo: un solo
-- loader de Sena cubre todos sus juegos porque detecta el juego solo.
-- La version es v6: se agrego la vista Juegos con el script de STAR BABY
-- para Throw An Egg Into Space (2026-12-03). La regla de Brandon es que
-- el numero solo sube cuando cambia un SCRIPT (se agrega/quita/cambia).
-- (v5 agrego Syntaxis el 2026-12-01.)
-- Arreglo visual 2026-12-03 (SIN subir version, es solo diseno): botones
-- del menu con hueco entre ellos, filas de 78px en 3 zonas (nombre /
-- descripcion + Ejecutar / etiquetas) para que nada se tape ni se corte,
-- y las ventanas se colocan con pixeles enteros para que el texto no se
-- vea borroso en el celular.
-- NO PROBADO en el juego todavia.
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
local HUB_VERSION = 16
-- "?v=16" contra el cache (S3, v16): GitHub puede servir version.txt
-- viejo por minutos despues de subir; con el numero de version en la
-- URL cada version pide un archivo distinto y el aviso sale de
-- inmediato. Al subir una version nueva, subir tambien este ?v= con
-- ese numero. Si la descarga falla o viene basura, el hub carga igual
-- sin aviso (el fail-safe no cambia).
local VERSION_URL = "https://raw.githubusercontent.com/sepa12/star-baby-scripts/main/version.txt?v=16"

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
--           key = "SIN KEY" o "KEY", url = "https://...",
--           category = "Simuladores" | "Roleplay" | "Peleas" |
--           "Competitivos" | "Herramientas" | "Otros",
--           updated = "v12" (version en que se agrego o cambio el
--           script por ultima vez; "v11" = presente desde v11 o antes,
--           sin cambio registrado desde entonces)}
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
    {name = "Chilli Hub", desc = "Auto Steal, Instant Steal, ESP, Fly y mas.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/tienkhanh1/spicy/main/Chilli.lua", category = "Herramientas", updated = "v11"},
    {name = "Sena Hub", desc = "Auto Steal, Botting Mode, Rift, Auto Hatch y mas.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive", category = "Herramientas", updated = "v4"},
    {name = "Zeroin Hub", desc = "Auto Steal, Steal por valor, Auto Hatch y mas.", icon = "★", key = "SIN KEY", url = "https://zeroinhub.com/api/script", category = "Herramientas", updated = "v11"},
    {name = "Monarch Hub", desc = "Auto Steal Eggs, Auto Farm, Auto Place.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/nobuxy/monarch.win/refs/heads/main/Monarch.lua", category = "Herramientas", updated = "v11"},
    {name = "FoxName Hub", desc = "Auto Steal, God Mode, Auto Upgrade Base, Fuse.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/caomod2077/Script/refs/heads/main/Fn-stealanegg.lua", category = "Herramientas", updated = "v11"},
    {name = "BigFroot", desc = "Auto Steal Eggs, Auto Hatch, Anti-Ban.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/hanniii1/Loader/refs/heads/main/BFLoader.lua", category = "Herramientas", updated = "v11"},
    {name = "CloutHub", desc = "Egg Sniper, Auto Steal, God Mode, Auto Claim.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/ClouthubOnTop/Loader/main/main.lua", category = "Herramientas", updated = "v11"},
    {name = "Syntaxis", desc = "Auto Steal, Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/quantumdingle123/Syntaxis/main/BiteBySyntax", category = "Herramientas", updated = "v5"},
}

-- JUEGOS (otros juegos, no Steal an Egg): misma forma que scriptsList
-- (name, desc, icon, key, url). Vive como campo de scriptsList para no
-- gastar un local del chunk principal (limite 200 de Lua, el hub ya
-- esta al limite: este cambio suma 0 locales netos). El isNew la lleva
-- solo UN script a la vez y es el mas nuevo (ahora: Street Life Remastered). Cada
-- fila lleva EL NOMBRE DEL JUEGO (Brandon 2026-12-04: no un solo boton
-- generico que detecte el juego solo) y un script sin key verificado
-- en ScriptBlox para ese juego. Steal an Egg NO esta aqui: ya esta en
-- Scripts. El script de STAR BABY para Throw An Egg Into Space salio
-- de esta lista en v8 (Brandon lo pidio); sigue en el repo y en el
-- Universal loader.
scriptsList.games = {
    {name = "Street Life Remastered", desc = "Vida de calle: roba bancos, pelea por territorios y compra carros exóticos.", icon = "★", key = "SIN KEY", isNew = true, url = "https://raw.githubusercontent.com/ljjdwawdwd/StreetLifeMain/refs/heads/main/Slr.lua", category = "Roleplay", updated = "v15"}, -- PlaceId 71600459831333, flipsy's games
    {name = "Wheelie District", desc = "Haz caballitos en moto y bici por la ciudad y arma combos para ganar cash.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/GZSSF/Wheelie-District/main/Wheelie-District", category = "Simuladores", updated = "v15"}, -- PlaceId 89490838554710, Wheelie District Studios
    {name = "Murderers VS Sheriffs DUELS", desc = "Duelos de cuchillo contra pistola, 1v1 a 4v4. Elimina al otro equipo para ganar.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/rysted-rbx/free/main/dmvs", category = "Peleas", updated = "v14"}, -- PlaceId 12355337193, Red21 Games
    {name = "Steal with Spider Arms", desc = "Roba huevos de criaturas dormidas y escapa trepando paredes con tus brazos de araña.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/gumanba/Scripts/main/StealwithSpiderArms", category = "Simuladores", updated = "v12"}, -- PlaceId 120413462077800, Myth Records
    {name = "Snipe For Animals", desc = "Mystrix Hub | Instant Snipe, Auto Farm, Auto Train y mas.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/ummarxfarooq/mystrix-hub/refs/heads/main/loader", category = "Simuladores", updated = "v11"},
    {name = "RIVALS", desc = "Korax.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/imshrak/rivals/refs/heads/main/main", category = "Competitivos", updated = "v11"},
    {name = "Throw Food For Animals", desc = "Perfect Auto Throw.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/imshrak/small/refs/heads/main/tffa", category = "Simuladores", updated = "v11"},
    {name = "Jujutsu Shenanigans", desc = "Moondiety | Auto Farm, Combat y mas.", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader", category = "Peleas", updated = "v11"},
    {name = "Anime Crusaders X", desc = "Rift | Auto Farm, Match Bot, ESP y mas.", icon = "★", key = "SIN KEY", url = "https://rifton.top/loader.lua", category = "Simuladores", updated = "v11"},
    {name = "Fisch", desc = "VIXIE | Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://scriptblox.com/raw/FischEVENT-VIXIE-FREE-OP-FISH-AUTOFARM-KEYLESS-32193", category = "Simuladores", updated = "v11"},
    {name = "Dandy's World", desc = "Axonic.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/Kenniel123/Dandy-World/refs/heads/main/Dandy%20World", category = "Otros", updated = "v11"},
    {name = "Anime Adventures", desc = "Mythios | Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://mythios.online/api/freemium", category = "Simuladores", updated = "v11"},
    {name = "The Strongest Battlegrounds", desc = "Moondiety | Auto Farm, Invisibilidad y mas.", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader", category = "Peleas", updated = "v11"},
    {name = "Bee Swarm Simulator", desc = "Kron Hub.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/DevKron/Kron_Hub/refs/heads/main/version_1.0", category = "Simuladores", updated = "v11"},
    {name = "Evade", desc = "Moondiety | Auto Farm, Fly, Troll y mas.", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader", category = "Otros", updated = "v11"},
    {name = "Forsaken", desc = "Forsaken Plus | Autogen, Anim Changer y mas.", icon = "★", key = "SIN KEY", url = "https://naikoscripts.pages.dev/ForsakenPlus", category = "Otros", updated = "v11"},
    {name = "King Legacy", desc = "IRIDIUM HUB.", icon = "★", key = "SIN KEY", url = "https://iridiumon.top/loader", category = "Simuladores", updated = "v11"},
    {name = "Tower of Hell", desc = "Mystrix Hub | God Mode, Auto Win y mas.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/ummarxfarooq/mystrix-hub/refs/heads/main/loader", category = "Competitivos", updated = "v11"},
    {name = "Driving Empire", desc = "Mystrix Hub | Auto Farm, Auto Races y mas.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/ummarxfarooq/mystrix-hub/refs/heads/main/loader", category = "Simuladores", updated = "v11"},
    {name = "Dress To Impress", desc = "Advanced Money ESP.", icon = "★", key = "SIN KEY", url = "https://pastebin.com/raw/fvnaQ0a8", category = "Otros", updated = "v11"},
    {name = "Blox Fruits", desc = "Axonic | Level Farm y mas.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/Kenniel123/BloxFruits/refs/heads/main/BloxFruits", category = "Simuladores", updated = "v11"},
    {name = "Adopt Me", desc = "Moondiety | Auto Farm y mas.", icon = "★", key = "SIN KEY", url = "https://moondiety.com/loader", category = "Roleplay", updated = "v11"},
    {name = "Brookhaven RP", desc = "Sander XY.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/kigredns/testUIDK/refs/heads/main/panel.lua", category = "Roleplay", updated = "v11"},
    {name = "99 Nights in the Forest", desc = "VOIDWARE.", icon = "★", key = "SIN KEY", url = "https://files.vapevoidware.xyz/VapeVoidware/VW-Add/main/loader.lua", category = "Simuladores", updated = "v11"},
    {name = "Murder Mystery 2", desc = "rattex.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/imshrak/mm2/refs/heads/main/rattex", category = "Competitivos", updated = "v11"},
    {name = "Pet Simulator 99", desc = "6FootScripts | Auto Rank y mas.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/SlamminPig/6FootScripts/main/Scripts/PetSimulator99.lua", category = "Simuladores", updated = "v11"},
    {name = "Grow a Garden", desc = "ZapHub.", icon = "★", key = "SIN KEY", url = "https://zaphub.xyz/Exec", category = "Simuladores", updated = "v11"},
    {name = "Sena Hub - Break Steal An Egg", desc = "Sena Hub para Break Steal An Egg.", icon = "★", key = "SIN KEY", url = "https://senahub.xyz/senaexclusive", category = "Herramientas", updated = "v11"},
}

-- ============ v16 (Worker C): FILTROS, ICONOS, TEMA ============
-- Todo vive en campos de scriptsList (0 locales nuevos del chunk).
-- Categorias (valor guardado en espanol en cada fila, campo category):
-- Simuladores, Roleplay, Peleas, Competitivos, Herramientas, Otros.
-- updated = version en que la fila se agrego o cambio por ultima vez.
-- Filtros: catFilter/indFilter ("Todos" = sin filtro); opened = scripts
-- con url ya abiertos en esta sesion (para que "Abierto" sobreviva al
-- cambio de idioma, P2-6). ROW_ICONS: assetId de Roblox por fila cuando
-- Brandon pase los logos; nil = letra elegante (P3-1). THEME: presets
-- solo grises/blanco (P3-2); userData.theme guarda el elegido.
scriptsList.CATEGORIES = {"Todos", "Simuladores", "Roleplay", "Peleas", "Competitivos", "Herramientas", "Otros"}
scriptsList.IND_FILTERS = {"Todos", "Populares", "Nuevos", "Actualizados", "Recomendados"}
scriptsList.catFilter = "Todos"
scriptsList.indFilter = "Todos"
scriptsList.opened = {}
scriptsList.ROW_ICONS = {}
scriptsList.THEME = {
    order = {"clasico", "gris", "suave"},
    presets = {
        clasico = {main = {12, 12, 12}, sidebar = {10, 16, 32}, panel = {25, 25, 25}, row = {35, 35, 35}, surface = {45, 45, 45}},
        gris = {main = {40, 40, 40}, sidebar = {10, 16, 32}, panel = {55, 55, 55}, row = {65, 65, 65}, surface = {80, 80, 80}},
        suave = {main = {70, 70, 70}, sidebar = {10, 16, 32}, panel = {95, 95, 95}, row = {110, 110, 110}, surface = {130, 130, 130}},
    },
}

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
-- El archivo vive en el executor (Delta): StarBabyHub/userdata_<UserId>.json
-- (v16: uno por cuenta; userdata.json es el viejo, solo para migrar).
-- Todo va en pcall: si el executor no deja guardar archivos, el hub
-- sigue jalando, solo que los datos no se guardan al cerrar.
local DATA_FOLDER = "StarBabyHub"
local DATA_FILE = DATA_FOLDER .. "/userdata.json"
local userData = { firstUse = os.time(), executed = 0, ownerPassHash = nil, key = nil, keyFirstUse = nil, keyRemaining = nil, keyValidatedAt = nil, keyPermanent = false, counted = false, lang = "es", counts = {}, views = {}, theme = "clasico" }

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
            keyRemaining = userData.keyRemaining,
            keyValidatedAt = userData.keyValidatedAt,
            keyPermanent = userData.keyPermanent,
            counted = userData.counted,
            lang = userData.lang,
            counts = userData.counts,
            views = userData.views,
            theme = userData.theme,
        }
        -- v16 (P2-7): se guarda en el archivo por UserId.
        local path = scriptsList.userDataPath or (DATA_FOLDER .. "/userdata_" .. tostring(player.UserId) .. ".json")
        writefile(path, HttpService:JSONEncode(data))
    end)
end

local function loadUserData()
    -- v16 (P2-7): datos por UserId. El archivo nuevo es
    -- StarBabyHub/userdata_<UserId>.json; el viejo userdata.json solo se
    -- lee para MIGRAR (una vez) si es del mismo usuario. Si el viejo es
    -- de otra cuenta, se ignora: cada cuenta tiene sus datos.
    local perUserFile = DATA_FOLDER .. "/userdata_" .. tostring(player.UserId) .. ".json"
    scriptsList.userDataPath = perUserFile
    local function tryLoad(path)
        local ok, content = pcall(function() return readfile(path) end)
        if ok and content and content ~= "" then
            local ok2, data = pcall(function() return HttpService:JSONDecode(content) end)
            if ok2 and type(data) == "table" and data.userId == player.UserId then
                return data
            end
        end
        return nil
    end
    local data = tryLoad(perUserFile)
    local migrated = false
    if not data then
        data = tryLoad(DATA_FILE)
        migrated = data ~= nil
    end
    if data then
        -- v16 (P2-15): firstUse solo se toma del archivo si es un numero
        -- valido; nunca se inventa ni se sobreescribe con "hoy" si ya
        -- existia una fecha guardada.
        if type(data.firstUse) == "number" and data.firstUse > 0 then
            userData.firstUse = data.firstUse
        end
        userData.executed = data.executed or 0
        userData.ownerPassHash = data.ownerPassHash
        userData.key = data.key
        userData.keyFirstUse = data.keyFirstUse
        userData.keyRemaining = data.keyRemaining
        userData.keyValidatedAt = data.keyValidatedAt
        userData.keyPermanent = data.keyPermanent == true
        userData.counted = data.counted or false
        if data.lang == "es" or data.lang == "en" or data.lang == "pt" then
            userData.lang = data.lang
        else
            userData.lang = "es"
        end
        if type(data.counts) == "table" then
            userData.counts = data.counts
        end
        if type(data.views) == "table" then
            userData.views = data.views
        end
        if data.theme == "clasico" or data.theme == "gris" or data.theme == "suave" then
            userData.theme = data.theme
        end
        if type(data.favorites) == "table" then
            -- v16 (P2-7): poda de favoritos fantasma: solo se aceptan
            -- nombres que todavia existen entre las 36 filas.
            local known = {}
            for _, info in ipairs(scriptsList) do
                known[info.name] = true
            end
            for _, info in ipairs(scriptsList.games) do
                known[info.name] = true
            end
            for _, name in ipairs(data.favorites) do
                if known[name] then
                    favorites[name] = true
                end
            end
        end
        if migrated then
            saveUserData()
        end
        return
    end
    -- Usuario nuevo (o no hay archivo): la primera vez es ahora
    userData.firstUse = os.time()
    userData.executed = 0
    userData.ownerPassHash = nil
    userData.key = nil
    userData.keyFirstUse = nil
    userData.keyRemaining = nil
    userData.keyValidatedAt = nil
    userData.keyPermanent = false
    userData.counted = false
    userData.lang = "es"
    userData.counts = {}
    userData.views = {}
    userData.theme = "clasico"
    saveUserData()
end

loadUserData()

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
        btn_run = "▶ Ejecutar", btn_open = "Abierto", btn_stop = "■ Detener", btn_report = "Reportar", report_text = "No funciona: ", report_done = "Reportado",
        badge_nokey = "SIN KEY", badge_new = "NUEVO", badge_rec = "RECOMENDADO",
        online = "EN LÍNEA", key_expired = "KEY EXPIRADA", key_perm = "PERMANENTE",
        home_title = "★ INFORMACIÓN DEL USUARIO", home_since = "Desde: ", event_tag = "★ EVENTO • HOY", event_date = "Sáb 5 dic • ", count_left = "Faltan ", count_live = "¡Ya empezó!", admin_tag = "★ PRÓXIMO ADMIN ABUSE", admin_date = "Sáb 12 dic",
        home_exec = "EJECUTADOS", home_fav = "★ FAVORITOS", home_sug = "SUGERENCIAS",
        home_welcome = "Bienvenido a STAR BABY SCRIPTS", home_key_cap = "Tu key", home_renew = "Renovar", home_news = "Novedades", home_view_all = "Ver todas", home_news_t = "v16 - Gran Actualización", home_events = "Eventos",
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
        upd_msg = "Estás usando la versión v%d y ya salió la v%d. Esta versión ya no funciona, así que la desactivamos para que nadie tenga problemas.\n\nLa versión más nueva ya está en nuestro Discord. Entra, agarra el hub nuevo y en un minuto ya estás de vuelta.\n\nCopia el link de abajo, ábrelo en tu navegador y vuelve a entrar al juego. Si lo pegas en el chat de Roblox te lo van a filtrar, así que usa el navegador.\n\nSi cierras este aviso, el hub se cierra: actualiza desde Discord para seguir usándolo.",
        upd_copy = "Copiar link de Discord",
        upd_copied = "¡Copiado! Únete a nuestro Discord", upd_close = "Cerrar",
        key_sub = "Pon tu key para entrar al hub",
        key_ph = "🔑  Ingresa tu key...", key_enter = "🚀  ENTRAR",
        key_discord = "ÚNETE A NUESTRO DISCORD",
        key_discord_sub = "Obtén tu key con /key, te dura 24 horas",
        key_trust = "🛡️ 100% Seguro  |  ⚡ Scripts Actualizados  |  📱 Compatible con Móvil",
        key_join = "Únete a nuestro Discord: ",
        key_wrong = "Key incorrecta, revisa y prueba otra vez.",
        key_err_expired = "Tu key ya venció, consigue una nueva en Discord con /key.",
        key_err_claimed = "Esta key ya la está usando otro jugador, consigue una en Discord con /key.",
        key_err_rate = "Demasiados intentos, espera un poco y prueba otra vez.",
        key_err_offline = "Sin conexión, revisa tu internet y prueba otra vez.",
        key_err_server = "El servidor no respondió, prueba otra vez en un momento.",
        reset_data = "Restablecer mis datos", reset_done = "¡Datos restablecidos!",
        comm_sub = "Unete a nuestro servidor",
        cat_new_idea = "Nueva idea", cat_new_script = "Nuevo script",
        cat_new_feature = "Nueva función", cat_report = "Reportar error",
        sugg_ph = "Escribe tu idea, el script que quieres o el error que encontraste...",
        chat_ph = "Escribe un mensaje...", chat_send = "ENVIAR", chat_sent = "¡Enviado!", chat_empty = "Aún no hay mensajes. ¡Sé el primero en escribir!", chat_error = "No se pudo enviar, intenta de nuevo.",
        chat_too_long = "Máx. 200 caracteres", chat_write_first = "Escribe algo primero.", chat_wait = "Espera unos segundos antes de enviar otro mensaje.", chat_load_error = "No se pudo cargar el chat.",
        chat_reported = "Mensaje reportado. Gracias.", chat_report_saved = "Reporte guardado, se enviará luego.", chat_pinned = "Mensaje fijado.", chat_pin_denied = "Solo el dueño puede fijar mensajes.", chat_pin_error = "No se pudo fijar el mensaje.",
        sugg_failed = "No se pudo enviar la sugerencia.", report_saved = "Guardado…",
        status_pending = "PENDIENTE", status_sent = "ENVIADA",
        info_version = "Versión", info_state = "Estado", info_scripts_row = "Scripts",
        info_updated = "Actualizado", info_updated_date = "6 dic 2026",
        info_changelog_t = "Cambios en v16",
        info_changelog = "La key se revisa de nuevo mientras usas el hub. Estado del servidor real (Online/OFFLINE). Buscador en Favoritos, filtros por categoría, íconos con letras y arreglos del chat.",
        info_faq_t = "Preguntas frecuentes",
        info_faq = "¿Cómo consigo una key? En Discord, usa /key en #consigue-tu-key (dura 24 horas). También hay una key de bienvenida en la página.\n\n¿Los scripts piden key? No: los 8 scripts son SIN KEY dentro del hub; solo el hub pide key para entrar.\n\n¿Qué es el aviso de versión nueva? Salió una versión más nueva: descárgala desde Discord, la vieja deja de funcionar.\n\n¿Cómo reporto un script que no funciona? Toca Reportar en su fila, o manda una sugerencia con la categoría Reportar error.\n\n¿Cómo funciona el chat? Es un chat en vivo: los mensajes se actualizan cada pocos segundos, 200 caracteres máximo.\n\n¿Qué versión es esta? La v%d.\n\n¿Dónde consigo ayuda? En Discord discord.gg/UHyqnW2cE7 o en Sugerencias.",
        info_owner = "Dueño", info_not_owner = "No autorizado",
        copy_id = "Copiar",
        cat_todos = "Todos", cat_simuladores = "Simuladores", cat_roleplay = "Roleplay", cat_peleas = "Peleas", cat_competitivos = "Competitivos", cat_herramientas = "Herramientas", cat_otros = "Otros",
        ind_todos = "Todos", ind_populares = "Populares", ind_nuevos = "Nuevos", ind_actualizados = "Actualizados", ind_recomendados = "Recomendados",
        btn_error = "Error",
        theme_label = "Tema", theme_clasico = "Clásico", theme_gris = "Gris", theme_suave = "Suave",
        home_ach = "LOGROS", ach_title = "LOGROS",
        ach_1 = "Primera ejecución", ach_2 = "10 ejecuciones", ach_3 = "50 ejecuciones", ach_4 = "Primer favorito", ach_5 = "5 favoritos", ach_6 = "Explorador total",
        ach_done = "Listo",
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
        btn_run = "▶ Run", btn_open = "Open", btn_stop = "■ Stop", btn_report = "Report", report_text = "Not working: ", report_done = "Reported",
        badge_nokey = "NO KEY", badge_new = "NEW", badge_rec = "RECOMMENDED",
        online = "ONLINE", key_expired = "KEY EXPIRED", key_perm = "PERMANENT",
        home_title = "★ USER INFORMATION", home_since = "Since: ", event_tag = "★ EVENT • TODAY", event_date = "Sat Dec 5 • ", count_left = "Starts in ", count_live = "Live now!", admin_tag = "★ NEXT ADMIN ABUSE", admin_date = "Sat Dec 12",
        home_exec = "RUN", home_fav = "★ FAVORITES", home_sug = "SUGGESTIONS",
        home_welcome = "Welcome to STAR BABY SCRIPTS", home_key_cap = "Your key", home_renew = "Renew", home_news = "News", home_view_all = "See all", home_news_t = "v16 - Big Update", home_events = "Events",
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
        upd_msg = "You're using version v%d and v%d is already out. This version no longer works, so we disabled it to keep everyone safe.\n\nThe latest version is already in our Discord. Join, grab the new hub and you're back in within a minute.\n\nCopy the link below, open it in your browser, and rejoin the game. If you paste it into Roblox chat it will be filtered, so use a browser.\n\nIf you close this notice, the hub closes: update from Discord to keep using the hub.",
        upd_copy = "Copy Discord link",
        upd_copied = "Copied! Join our Discord", upd_close = "Close",
        key_sub = "Enter your key to access the hub",
        key_ph = "🔑 Enter your key...", key_enter = "🚀  ENTER",
        key_discord = "JOIN OUR DISCORD",
        key_discord_sub = "Get your key with /key, it lasts 24 hours",
        key_trust = "🛡️ 100% Safe  |  ⚡ Updated Scripts  |  📱 Mobile Compatible",
        key_join = "Join our Discord: ",
        key_wrong = "Wrong key, check and try again.",
        key_err_expired = "Your key already expired, get a new one on Discord with /key.",
        key_err_claimed = "This key is already being used by another player, get one on Discord with /key.",
        key_err_rate = "Too many tries, wait a bit and try again.",
        key_err_offline = "No connection, check your internet and try again.",
        key_err_server = "The server didn't answer, try again in a moment.",
        reset_data = "Reset my data", reset_done = "Data reset!",
        comm_sub = "Join our server",
        cat_new_idea = "New idea", cat_new_script = "New script",
        cat_new_feature = "New feature", cat_report = "Report bug",
        sugg_ph = "Write your idea, the script you want, or the error you found...",
        chat_ph = "Write a message...", chat_send = "SEND", chat_sent = "Sent!", chat_empty = "No messages yet. Be the first to write!", chat_error = "Couldn't send, try again.",
        chat_too_long = "Max 200 characters", chat_write_first = "Write something first.", chat_wait = "Wait a few seconds before sending another message.", chat_load_error = "Couldn't load the chat.",
        chat_reported = "Message reported. Thanks.", chat_report_saved = "Report saved, it will be sent later.", chat_pinned = "Message pinned.", chat_pin_denied = "Only the owner can pin messages.", chat_pin_error = "Couldn't pin the message.",
        sugg_failed = "Couldn't send the suggestion.", report_saved = "Saved…",
        status_pending = "PENDING", status_sent = "SENT",
        info_version = "Version", info_state = "Status", info_scripts_row = "Scripts",
        info_updated = "Updated", info_updated_date = "Dec 6, 2026",
        info_changelog_t = "Changes in v16",
        info_changelog = "Your key is re-checked while you use the hub. Real server status (Online/OFFLINE). Favorites search, category filters, letter icons and chat fixes.",
        info_faq_t = "FAQ",
        info_faq = "How do I get a key? On Discord, use /key in #consigue-tu-key (lasts 24 hours). There is also a welcome key on the page.\n\nDo the scripts need a key? No: all 8 scripts are NO KEY inside the hub; only the hub asks for a key to enter.\n\nWhat is the new version notice? A newer version is out: get it from Discord, the old one stops working.\n\nHow do I report a broken script? Tap Report on its row, or send a suggestion with the Report bug category.\n\nHow does the chat work? It is a live chat: messages refresh every few seconds, 200 characters max.\n\nWhat version is this? v%d.\n\nWhere do I get help? On Discord discord.gg/UHyqnW2cE7 or in Suggestions.",
        info_owner = "Owner", info_not_owner = "Not authorized",
        copy_id = "Copy",
        cat_todos = "All", cat_simuladores = "Simulators", cat_roleplay = "Roleplay", cat_peleas = "Fights", cat_competitivos = "Competitive", cat_herramientas = "Tools", cat_otros = "Other",
        ind_todos = "All", ind_populares = "Popular", ind_nuevos = "New", ind_actualizados = "Updated", ind_recomendados = "Recommended",
        btn_error = "Error",
        theme_label = "Theme", theme_clasico = "Classic", theme_gris = "Gray", theme_suave = "Soft",
        home_ach = "ACHIEVEMENTS", ach_title = "ACHIEVEMENTS",
        ach_1 = "First run", ach_2 = "10 runs", ach_3 = "50 runs", ach_4 = "First favorite", ach_5 = "5 favorites", ach_6 = "Full explorer",
        ach_done = "Done",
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
        btn_run = "▶ Executar", btn_open = "Aberto", btn_stop = "■ Parar", btn_report = "Reportar", report_text = "Não funciona: ", report_done = "Reportado",
        badge_nokey = "SEM CHAVE", badge_new = "NOVO", badge_rec = "RECOMENDADO",
        online = "ONLINE", key_expired = "CHAVE EXPIRADA", key_perm = "PERMANENTE",
        home_title = "★ INFORMAÇÕES DO USUÁRIO", home_since = "Desde: ", event_tag = "★ EVENTO • HOJE", event_date = "Sáb 5 dez • ", count_left = "Faltam ", count_live = "Já começou!", admin_tag = "★ PRÓXIMO ADMIN ABUSE", admin_date = "Sáb 12 dez",
        home_exec = "EXECUTADOS", home_fav = "★ FAVORITOS", home_sug = "SUGESTÕES",
        home_welcome = "Bem-vindo ao STAR BABY SCRIPTS", home_key_cap = "Sua chave", home_renew = "Renovar", home_news = "Novidades", home_view_all = "Ver todas", home_news_t = "v16 - Grande Atualização", home_events = "Eventos",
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
        upd_msg = "Você está usando a versão v%d e a v%d já saiu. Esta versão não funciona mais, então a desativamos para ninguém ter problemas.\n\nA versão mais nova já está no nosso Discord. Entre, pegue o hub novo e em um minuto você já está de volta.\n\nCopie o link abaixo, abra no seu navegador e volte a entrar no jogo. Se colar no chat do Roblox ele será filtrado, então use o navegador.\n\nSe você fechar este aviso, o hub fecha: atualize pelo Discord para continuar usando o hub.",
        upd_copy = "Copiar link do Discord",
        upd_copied = "Copiado! Entre no nosso Discord", upd_close = "Fechar",
        key_sub = "Digite sua chave para entrar no hub",
        key_ph = "🔑 Digite sua chave...", key_enter = "🚀  ENTRAR",
        key_discord = "ENTRE NO NOSSO DISCORD",
        key_discord_sub = "Pegue sua chave com /key, dura 24 horas",
        key_trust = "🛡️ 100% Seguro  |  ⚡ Scripts Atualizados  |  📱 Compatível com Celular",
        key_join = "Entre no nosso Discord: ",
        key_wrong = "Chave incorreta, confira e tente novamente.",
        key_err_expired = "Sua chave já venceu, pegue uma nova no Discord com /key.",
        key_err_claimed = "Esta chave já está sendo usada por outro jogador, pegue uma no Discord com /key.",
        key_err_rate = "Muitas tentativas, espere um pouco e tente novamente.",
        key_err_offline = "Sem conexão, confira sua internet e tente novamente.",
        key_err_server = "O servidor não respondeu, tente novamente em um momento.",
        reset_data = "Redefinir meus dados", reset_done = "Dados redefinidos!",
        comm_sub = "Entre no nosso servidor",
        cat_new_idea = "Nova ideia", cat_new_script = "Novo script",
        cat_new_feature = "Nova função", cat_report = "Reportar erro",
        sugg_ph = "Escreva sua ideia, o script que você quer ou o erro que encontrou...",
        chat_ph = "Escreva uma mensagem...", chat_send = "ENVIAR", chat_sent = "Enviado!", chat_empty = "Ainda não há mensagens. Seja o primeiro a escrever!", chat_error = "Não foi possível enviar, tente novamente.",
        chat_too_long = "Máx. 200 caracteres", chat_write_first = "Escreva algo primeiro.", chat_wait = "Espere alguns segundos antes de enviar outra mensagem.", chat_load_error = "Não foi possível carregar o chat.",
        chat_reported = "Mensagem denunciada. Obrigado.", chat_report_saved = "Denúncia salva, será enviada depois.", chat_pinned = "Mensagem fixada.", chat_pin_denied = "Somente o dono pode fixar mensagens.", chat_pin_error = "Não foi possível fixar a mensagem.",
        sugg_failed = "Não foi possível enviar a sugestão.", report_saved = "Salvo…",
        status_pending = "PENDENTE", status_sent = "ENVIADA",
        info_version = "Versão", info_state = "Estado", info_scripts_row = "Scripts",
        info_updated = "Atualizado", info_updated_date = "6 dez 2026",
        info_changelog_t = "Novidades da v16",
        info_changelog = "Sua chave é verificada de novo enquanto você usa o hub. Status real do servidor (Online/OFFLINE). Busca em Favoritos, filtros por categoria, ícones com letras e correções do chat.",
        info_faq_t = "Perguntas frequentes",
        info_faq = "Como consigo uma chave? No Discord, use /key em #consigue-tu-key (dura 24 horas). Também há uma chave de boas-vindas na página.\n\nOs scripts pedem chave? Não: os 8 scripts são SEM CHAVE dentro do hub; só o hub pede chave para entrar.\n\nO que é o aviso de versão nova? Saiu uma versão mais nova: baixe no Discord, a antiga para de funcionar.\n\nComo denuncio um script que não funciona? Toque em Reportar na linha dele, ou envie uma sugestão com a categoria Reportar erro.\n\nComo funciona o chat? É um chat ao vivo: as mensagens atualizam a cada poucos segundos, 200 caracteres no máximo.\n\nQue versão é esta? A v%d.\n\nOnde consigo ajuda? No Discord discord.gg/UHyqnW2cE7 ou em Sugestões.",
        info_owner = "Dono", info_not_owner = "Não autorizado",
        copy_id = "Copiar",
        cat_todos = "Todos", cat_simuladores = "Simuladores", cat_roleplay = "Roleplay", cat_peleas = "Lutas", cat_competitivos = "Competitivos", cat_herramientas = "Ferramentas", cat_otros = "Outros",
        ind_todos = "Todos", ind_populares = "Populares", ind_nuevos = "Novos", ind_actualizados = "Atualizados", ind_recomendados = "Recomendados",
        btn_error = "Erro",
        theme_label = "Tema", theme_clasico = "Clássico", theme_gris = "Cinza", theme_suave = "Suave",
        home_ach = "CONQUISTAS", ach_title = "CONQUISTAS",
        ach_1 = "Primeira execução", ach_2 = "10 execuções", ach_3 = "50 execuções", ach_4 = "Primeiro favorito", ach_5 = "5 favoritos", ach_6 = "Explorador total",
        ach_done = "Feito",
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
        desc = string.gsub(desc, "Duelos de cuchillo contra pistola, 1v1 a 4v4%. Elimina al otro equipo para ganar%.", "Knife vs revolver duels, 1v1 to 4v4. Eliminate the other team to win.")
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
    ["Sena Hub - Break Steal An Egg"] = {es = "Sena Hub - Break Roba un Huevo", pt = "Sena Hub - Break Roube um Ovo"},
    ["Street Life Remastered"] = {es = "Vida de Calle Remasterizada", pt = "Vida na Rua Remasterizada"},
    ["Wheelie District"] = {es = "Distrito de Wheelie", pt = "Distrito de Wheelie"},
    ["Murderers VS Sheriffs DUELS"] = {es = "Asesinos VS Sheriffs DUELOS", pt = "Assassinos VS Xerifes DUELOS"},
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
        box.Size = UDim2.new(0, 380, 0, 322)
        box.Position = UDim2.new(0.5, -190, 0.5, -161)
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
            box.Position = UDim2.new(0, math.floor((vp.X - 380) / 2 + 0.5), 0, math.floor((vp.Y - 322) / 2 + 0.5))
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
        msg.Size = UDim2.new(1, -24, 0, 170)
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
        discBox.Position = UDim2.new(0, 12, 0, 224)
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
        copyBtn.Position = UDim2.new(0, 12, 0, 272)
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
        closeBtn.Position = UDim2.new(0, 250, 0, 272)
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
-- El hub pide una key para abrirse. La key se consigue en Discord con /key.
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
-- NOTA v16: la entrada al panel de dueño ya NO usa la contraseña local.
-- Se verifica en el servidor (hub-api, accion owner-check) con la key
-- del usuario. El hash local (hashPassword) quedo como legado dentro del
-- panel y NO es una barrera de seguridad: sin pasar owner-check no se
-- abre el panel. No hay UserIds ni secretos en este archivo.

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
-- la guarda y la manda al Discord de Brandon. Contrato v16 (P1-3):
--   {ok=true, delivered=true}            Discord lo confirmo.
--   {ok=true, delivered=false, saved=true} guardada en BD, Discord fallo
--     (reintentable con el mismo id; el servidor reintenta Discord).
--   {ok=true, delivered=true, duplicate=true} ese id ya se entrego antes.
--   {ok=false, error="..."}               otro fallo.
-- Devuelve una tabla {ok=bool, delivered=bool, error=string|nil}.
-- FAIL SAFE: si la respuesta NO trae el campo delivered, se trata como
-- delivered=false (nunca se promete una entrega que no se confirmo).
-- EXCEPCION: duplicate=true significa que ese id YA se entrego, asi que
-- si cuenta como entregado aunque no traiga delivered.
local function sendSuggestionToDiscord(sug)
    if not scriptsList.hubApi then
        return {ok = false, delivered = false, error = "no_api"}
    end
    local data = scriptsList.hubApi("suggest", {
        username = player.Name,
        displayName = player.DisplayName,
        category = sug.category,
        id = sug.id,
        date = sug.date,
        text = sug.text,
    })
    if not data then
        return {ok = false, delivered = false}
    end
    if data.ok ~= true then
        return {ok = false, delivered = false, error = data.error}
    end
    if data.delivered == true or data.duplicate == true then
        return {ok = true, delivered = true, duplicate = data.duplicate == true}
    end
    return {ok = true, delivered = false, saved = data.saved == true}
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
main.Size = UDim2.new(0, 560, 0, 380)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 14)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(60, 140, 255)
mainStroke.Thickness = 2
mainStroke.Transparency = 0.25
mainStroke.Parent = main

-- La ventana se centra con AnchorPoint (0.5, 0.5): Position es el
-- CENTRO en pixeles enteros segun el tamano real de la pantalla (en
-- celulares con viewport de alto impar el centro caia en medio pixel
-- y TODO el texto se veia borroso). Se vuelve a ajustar al girar el
-- celular o al soltar un arrastre (sin re-centrar: conserva donde la
-- dejo el usuario) y se mantiene DENTRO del viewport.
-- Pantallas angostas (P1-4): si el viewport es mas angosto que la
-- ventana (560px), un UIScale achica todo el hub (scale = ancho/560,
-- maximo 1). En PC queda 560x380. El AnchorPoint centrado hace que la
-- escala no mueva la ventana del centro.
do
    local uiScale = Instance.new("UIScale")
    uiScale.Scale = 1
    uiScale.Parent = main
    scriptsList.mainScale = uiScale
    local function mainScaleFor(vpX)
        if vpX and vpX < 560 then
            return vpX / 560
        end
        return 1
    end
    scriptsList.mainScaleFor = mainScaleFor
    local function snapMain()
        if not workspace then return end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        local scale = mainScaleFor(vp.X)
        uiScale.Scale = scale
        local cx = math.floor(main.Position.X.Scale * vp.X + main.Position.X.Offset + 0.5)
        local cy = math.floor(main.Position.Y.Scale * vp.Y + main.Position.Y.Offset + 0.5)
        -- Mitad del tamano real (con escala): el centro no puede salir
        -- de estos limites o la ventana se saldria del viewport.
        local hw = 280 * scale
        local hh = 190 * scale
        local minX, maxX = hw, vp.X - hw
        if maxX < minX then maxX = minX end
        local minY, maxY = hh, vp.Y - hh
        if maxY < minY then maxY = minY end
        if cx < minX then cx = minX elseif cx > maxX then cx = maxX end
        if cy < minY then cy = minY elseif cy > maxY then cy = maxY end
        main.Position = UDim2.new(0, cx, 0, cy)
    end
    snapMain()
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
sidebar.Size = UDim2.new(0, 130, 1, 0)
sidebar.BackgroundColor3 = Color3.fromRGB(10, 16, 32)
sidebar.BorderSizePixel = 0
sidebar.ClipsDescendants = true
sidebar.Parent = main

local sideCorner = Instance.new("UICorner")
sideCorner.CornerRadius = UDim.new(0, 14)
sideCorner.Parent = sidebar

-- Borde neon azul de la barra lateral (estilo foto).
do
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(60, 140, 255)
    s.Thickness = 1
    s.Transparency = 0.6
    s.Parent = sidebar
end

-- Estrellas que se mueven en el fondo de la barra lateral (pocas)
makeStars(sidebar, 4)

-- Logo: estrella + STAR BABY SCRIPTS
local logoStar = Instance.new("TextLabel")
logoStar.TextStrokeTransparency = 1
logoStar.Size = UDim2.new(1, 0, 0, 28)
logoStar.Position = UDim2.new(0, 0, 0, 8)
logoStar.BackgroundTransparency = 1
logoStar.Font = Enum.Font.GothamBold
logoStar.TextSize = 22
logoStar.TextColor3 = Color3.fromRGB(150, 200, 255)
logoStar.Text = "★"
logoStar.Parent = sidebar

local logoStarTween = TweenService:Create(logoStar, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {TextTransparency = 0.6})
logoStarTween:Play()

local logoName = Instance.new("TextLabel")
logoName.TextStrokeTransparency = 1
logoName.Size = UDim2.new(1, 0, 0, 18)
logoName.Position = UDim2.new(0, 0, 0, 36)
logoName.BackgroundTransparency = 1
logoName.Font = Enum.Font.GothamBold
logoName.TextSize = 14
logoName.TextColor3 = Color3.fromRGB(255, 255, 255)
logoName.Text = "STAR BABY"
logoName.Parent = sidebar

local logoSub = Instance.new("TextLabel")
logoSub.TextStrokeTransparency = 1
logoSub.Size = UDim2.new(1, 0, 0, 14)
logoSub.Position = UDim2.new(0, 0, 0, 54)
logoSub.BackgroundTransparency = 1
logoSub.Font = Enum.Font.GothamBold
logoSub.TextSize = 12
logoSub.TextColor3 = Color3.fromRGB(60, 140, 255)
logoSub.Text = "SCRIPTS"
logoSub.Parent = sidebar

-- Botones de navegacion (barra lateral)
-- 7 botones de 24px con paso 25 (hueco de 1px entre botones, para que no
-- se vean como un solo bloque pegado): 70, 95, 120, 145, 170, 195, 220.
-- El ultimo termina en 244 y el bloque de abajo (★ STAR BABY) empieza en
-- 248: quedan 4px libres. Sin borde blanco: la separacion la dan el hueco
-- y el contraste con la barra lateral (el borde fino se veia borroso en
-- el celular). Texto 13 para que se lea bien en el telefono.
local navNames = {"Inicio", "Scripts", "Juegos", "Favoritos", "Sugerencias", "Chat", "Info"}
local navBtns = {}
local navY = 70
for _, n in ipairs(navNames) do
    local b = Instance.new("TextButton")
    b.TextStrokeTransparency = 1
    b.Size = UDim2.new(1, -16, 0, 24)
    b.Position = UDim2.new(0, 8, 0, navY)
    b.BackgroundColor3 = Color3.fromRGB(18, 32, 64)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = T("nav_" .. string.lower(n))
    b.Parent = sidebar
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = b
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(60, 140, 255)
    s.Thickness = 1
    s.Transparency = 0.6
    s.Parent = b
    navBtns[n] = b
    navY = navY + 25
end

-- Parte baja de la barra lateral: comunidad
local commStar = Instance.new("TextLabel")
commStar.TextStrokeTransparency = 1
commStar.Size = UDim2.new(1, 0, 0, 16)
commStar.Position = UDim2.new(0, 0, 1, -52)
commStar.BackgroundTransparency = 1
commStar.Font = Enum.Font.GothamBold
commStar.TextSize = 14
commStar.TextColor3 = Color3.fromRGB(150, 200, 255)
commStar.Text = "★"
commStar.Parent = sidebar

local commName = Instance.new("TextLabel")
commName.TextStrokeTransparency = 1
commName.Size = UDim2.new(1, 0, 0, 14)
commName.Position = UDim2.new(0, 0, 1, -36)
commName.BackgroundTransparency = 1
commName.Font = Enum.Font.GothamBold
commName.TextSize = 11
commName.TextColor3 = Color3.fromRGB(255, 255, 255)
commName.Text = "STAR BABY"
commName.Parent = sidebar

local commSub = Instance.new("TextLabel")
commSub.TextStrokeTransparency = 1
commSub.Size = UDim2.new(1, 0, 0, 14)
commSub.Position = UDim2.new(0, 0, 1, -20)
commSub.BackgroundTransparency = 1
commSub.Font = Enum.Font.Gotham
commSub.TextSize = 9
commSub.TextColor3 = Color3.fromRGB(150, 190, 255)
commSub.Text = T("comm_sub")
commSub.Parent = sidebar

-- ---------- Area de contenido (derecha) ----------
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -130, 1, 0)
content.Position = UDim2.new(0, 130, 0, 0)
content.BackgroundTransparency = 1
content.ClipsDescendants = true
content.Parent = main

-- Estrellas que se mueven en el fondo del area de contenido (pocas)
makeStars(content, 6)

-- Botones minimizar / cerrar (arriba a la derecha)
local minBtn = Instance.new("TextButton")
minBtn.TextStrokeTransparency = 1
minBtn.Size = UDim2.new(0, 24, 0, 24)
minBtn.Position = UDim2.new(1, -56, 0, 6)
minBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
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
closeBtn.Position = UDim2.new(1, -30, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
closeBtn.Text = "X"
closeBtn.Parent = content

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeBtn

-- Boton flotante para reabrir (arriba a la izquierda, no tapa el centro)
local floatBtn = Instance.new("TextButton")
floatBtn.TextStrokeTransparency = 1
floatBtn.Name = "FloatBtn"
floatBtn.Size = UDim2.new(0, 80, 0, 32)
floatBtn.Position = UDim2.new(0, 10, 0, 60)
floatBtn.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
floatBtn.BorderSizePixel = 0
floatBtn.Font = Enum.Font.GothamBold
floatBtn.TextSize = 12
floatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
floatBtn.Text = "★ STAR BABY"
floatBtn.Visible = false
floatBtn.Active = true
floatBtn.Draggable = true
floatBtn.Parent = gui

local floatCorner = Instance.new("UICorner")
floatCorner.CornerRadius = UDim.new(0, 12)
floatCorner.Parent = floatBtn

local floatStroke = Instance.new("UIStroke")
floatStroke.Color = Color3.fromRGB(255, 255, 255)
floatStroke.Thickness = 2
floatStroke.Transparency = 0.3
floatStroke.Parent = floatBtn

local function hideHub()
    main.Visible = false
    floatBtn.Visible = true
end

local function showHub()
    main.Visible = true
    floatBtn.Visible = false
end

closeBtn.MouseButton1Click:Connect(hideHub)
minBtn.MouseButton1Click:Connect(hideHub)
-- Si la key no es valida, el boton flotante reabre la pantalla de la
-- key (no el hub): asi la X de la pantalla de la key nunca deja el hub
-- sin forma de reabrirlo y nunca se salta la key (S1, v16).
floatBtn.MouseButton1Click:Connect(function()
    if scriptsList.showKeyScreen and not isKeyValid() then
        scriptsList.showKeyScreen()
    else
        showHub()
    end
end)

-- Encabezado (titulo y subtitulo cambian en cada vista). El titulo es
-- angosto (x 14..138) con recorte al final para no chocar con EN LINEA
-- (x 140..240): un titulo largo se corta con "..." en vez de encimarse.
local headerTitle = Instance.new("TextLabel")
headerTitle.TextStrokeTransparency = 1
headerTitle.Size = UDim2.new(1, -306, 0, 26)
headerTitle.Position = UDim2.new(0, 14, 0, 6)
headerTitle.BackgroundTransparency = 1
headerTitle.Font = Enum.Font.GothamBold
headerTitle.TextSize = 20
headerTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
headerTitle.TextXAlignment = Enum.TextXAlignment.Left
headerTitle.TextTruncate = Enum.TextTruncate.AtEnd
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
headerSub.Size = UDim2.new(1, -20, 0, 14)
headerSub.Position = UDim2.new(0, 14, 0, 32)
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
scriptsList.saeLabel.Size = UDim2.new(0, 250, 0, 18)
scriptsList.saeLabel.Position = UDim2.new(0, 14, 0, 56)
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
scriptsList.langBtn.Size = UDim2.new(0, 60, 0, 22)
scriptsList.langBtn.Position = UDim2.new(1, -200, 0, 28)
scriptsList.langBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
scriptsList.langBtn.BorderSizePixel = 0
scriptsList.langBtn.Font = Enum.Font.GothamBold
scriptsList.langBtn.TextSize = 12
scriptsList.langBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
scriptsList.langBtn.Text = string.upper(userData.lang or "es")
scriptsList.langBtn.Parent = content

do
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = scriptsList.langBtn
end

-- Menu desplegable con los 3 idiomas (nombres en su propio idioma).
scriptsList.langDrop = Instance.new("Frame")
scriptsList.langDrop.Size = UDim2.new(0, 110, 0, 78)
scriptsList.langDrop.Position = UDim2.new(1, -200, 0, 52)
scriptsList.langDrop.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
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
            scriptsList.langBtn.Text = string.upper(pair[1])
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
    lbl.Size = UDim2.new(0, 120, 0, 24)
    lbl.Position = UDim2.new(1, -182, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.TextXAlignment = Enum.TextXAlignment.Right
    lbl.Text = fmtKeyLeft()
    lbl.Parent = content

    -- Actualiza el tiempo que le queda a la key (cada 30 segundos)
    task.spawn(function()
        while lbl.Parent do
            lbl.Text = fmtKeyLeft()
            if scriptsList.updateEventBanner then scriptsList.updateEventBanner() end
            task.wait(30)
        end
    end)

    -- Refresco inmediato al cambiar de idioma (applyLang lo llama; el
    -- loop de arriba solo lo actualiza cada 30s).
    scriptsList.refreshKey = function()
        lbl.Text = fmtKeyLeft()
        if scriptsList.homeKeyValue then
            scriptsList.homeKeyValue.Text = fmtKeyLeft()
        end
        if scriptsList.updateEventBanner then scriptsList.updateEventBanner() end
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
    lbl.Size = UDim2.new(0, 100, 0, 24)
    lbl.Position = UDim2.new(1, -290, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.TextXAlignment = Enum.TextXAlignment.Right
    lbl.Text = T("online") .. ": --"
    lbl.Parent = content
    -- Ultimo numero de gente en linea (para refrescar el texto al
    -- instante al cambiar de idioma, sin esperar al heartbeat de 30s).
    local lastOnline

    -- (La URL REST de presence ya no se usa: todo va por hubApi.)
    local SB_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhrY2N1cXN6aHB5YWpybWNia213Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTYwMDEwMTQsImV4cCI6MjExMTU3NzAxNH0.q2wstWerngHYT5Esas0yZS1SAXUG_zaviB9y6uUOV2o"
    local reqFunc = request or (http and http.request) or (syn and syn.request)

    -- API del servidor (Edge Function hub-api). Todas las llamadas al
    -- servidor pasan por aqui. Devuelve la tabla decodificada o nil si
    -- fallo o si tarda mas de 10 segundos (ver abajo). La anon key va en
    -- los headers porque la funcion exige JWT.
    local HUB_API_URL = "https://xkccuqszhpyajrmcbkmw.supabase.co/functions/v1/hub-api"
    local function hubApi(action, payload)
        if not reqFunc then return nil end
        payload = payload or {}
        payload.action = action
        -- Tiempo limite (S28, v16): la peticion corre en un hilo aparte
        -- y aqui se espera 10s como maximo; si no responde, se devuelve
        -- nil (sin conexion) en vez de colgar la carga del hub. Esto
        -- acota la espera, pero no puede interrumpir una llamada nativa
        -- que se quede atorada sin ceder: en Delta request cede, asi que
        -- el limite si se cumple en la practica.
        local box = {}
        task.spawn(function()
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
            box.ok = ok
            box.res = res
            box.done = true
        end)
        local waited = 0
        while not box.done and waited < 100 do
            task.wait(0.1)
            waited = waited + 1
        end
        if not box.done then
            scriptsList.hubApiLastStatus = nil
            return nil
        end
        local ok, res = box.ok, box.res
        if not ok or not res then
            scriptsList.hubApiLastStatus = nil
            return nil
        end
        -- Codigo HTTP de la ultima llamada (v16: para distinguir un 429
        -- de otros fallos en el chat). Nil si el executor no lo da.
        scriptsList.hubApiLastStatus = res.StatusCode or res.Status or res.status
        local body = res.Body or res.body
        if not body then return nil end
        local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
        if ok2 and type(data) == "table" then return data end
        return nil
    end
    scriptsList.hubApi = hubApi

    -- Estado REAL del servidor (P2-1): sale de cada heartbeat. true =
    -- el servidor respondio; false = no respondio (OFFLINE); nil = aun
    -- no hubo ningun heartbeat. Lo lee Info (Estado) y la barra de
    -- estado; se actualiza en cada heartbeat, no solo al cargar.
    scriptsList.serverOnline = nil
    scriptsList.refreshServerStatus = function()
        local state
        if scriptsList.serverOnline == true then
            state = "Online"
        elseif scriptsList.serverOnline == false then
            state = "OFFLINE"
        else
            state = "--"
        end
        if scriptsList.infoStateValue then
            scriptsList.infoStateValue.Text = state
        end
        if scriptsList.statusTextEl then
            scriptsList.statusTextEl.Text = T("info_state") .. ": " .. state
        end
        if scriptsList.homeStatusValue then
            scriptsList.homeStatusValue.Text = T("info_state") .. ": " .. state
        end
    end

    -- Avisa "estoy aqui" y lee cuantos hay en linea, en una sola llamada
    -- al servidor (hub-api heartbeat): el servidor actualiza mi fila y
    -- devuelve cuantos avisaron en los ultimos 90s.
    local function refreshOnline()
        local data = hubApi("heartbeat", {userId = player.UserId})
        if data and data.ok == true and type(data.online) == "number" then
            lastOnline = data.online
            lbl.Text = T("online") .. ": " .. tostring(data.online)
            scriptsList.serverOnline = true
        else
            scriptsList.serverOnline = false
        end
        if scriptsList.refreshServerStatus then
            scriptsList.refreshServerStatus()
        end
    end
    scriptsList.heartbeatNow = refreshOnline

    -- Refresco inmediato al cambiar de idioma (applyLang lo llama; el
    -- loop de 30s solo lo actualiza en cada heartbeat).
    scriptsList.refreshOnline = function()
        if lastOnline then
            lbl.Text = T("online") .. ": " .. tostring(lastOnline)
        else
            lbl.Text = T("online") .. ": --"
        end
    end

    -- Contador global de ejecuciones por script (tabla script_stats en
    -- el mismo proyecto Supabase). Cada ejecucion suma 1 al contador
    -- de ese script y el hub lee el lider para la etiqueta
    -- "RECOMENDADO". Va en este mismo bloque para reutilizar SB_KEY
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

    -- Lee el script con mas ejecuciones entre todos los usuarios.
    -- REGLA (Brandon 2026-12-03): RECOMENDADO es solo para Scripts
    -- (Steal an Egg): el lider se busca SOLO entre scriptsList, nunca
    -- entre scriptsList.games, por muchas ejecuciones que tenga un
    -- juego. Por eso se piden los primeros N (scripts + juegos) y se
    -- toma el primer renglon cuyo nombre este en scriptsList con
    -- executions > 0. Solo hay recomendado si ese lider tiene
    -- executions > 0: si la tabla esta vacia o la lectura falla, no
    -- hay etiqueta (nunca se inventa una). Actualiza la etiqueta
    -- visible si ya existe la funcion que la dibuja (se define junto
    -- al segundo recorrido).
    local function refreshRecommended()
        local data = hubApi("stats")
        if not data or not data.ok or type(data.counts) ~= "table" then
            return
        end
        -- El lider es el script de Steal an Egg con mas ejecuciones (> 0).
        -- Los juegos se saltan aunque tengan mas: RECOMENDADO es solo
        -- para Scripts (regla de Brandon 2026-12-03).
        local leader = nil
        local best = 0
        for name, n in pairs(data.counts) do
            if type(n) == "number" and n > best then
                for _, info in ipairs(scriptsList) do
                    if info.name == name then
                        leader = name
                        best = n
                        break
                    end
                end
            end
        end
        scriptsList.recommendedName = leader
        if scriptsList.applyRecommended then
            pcall(scriptsList.applyRecommended)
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
            refreshRecommended()
            -- Re-validar la key vencida (C1, v16): si el tiempo local ya
            -- dice vencida, se pregunta al servidor; solo un "vencida /
            -- invalida / usada por otro" del servidor bloquea el hub
            -- (vuelve la pantalla de la key). Sin conexion, con limite
            -- de intentos o con error del servidor NO se bloquea: el hub
            -- sigue abierto (fail-safe sin internet). Para no quemar el
            -- limite de 20 validaciones/hora, un intento sin respuesta
            -- definitiva espera 5 minutos antes de reintentar.
            if not isKeyValid() and userData.key and userData.key ~= "" and not scriptsList.keyLocked then
                if os.time() >= (scriptsList.keyRecheckAt or 0) then
                    local ok2, err2 = validateKeyWithServer(userData.key)
                    if not ok2 and (err2 == "expired" or err2 == "invalid" or err2 == "claimed") then
                        scriptsList.keyLocked = true
                        if scriptsList.showKeyScreen then
                            scriptsList.showKeyScreen()
                        end
                    elseif not ok2 then
                        scriptsList.keyRecheckAt = os.time() + 300
                    end
                end
            end
            task.wait(30)
        end
    end)
end

-- Buscador (se ve en Scripts, Juegos y Favoritos)
-- Marco visible + caja de texto adentro con relleno a la izquierda,
-- para que el texto no toque el borde ni tenga contorno raro.
local searchFrame = Instance.new("Frame")
searchFrame.Size = UDim2.new(0, 140, 0, 26)
searchFrame.Position = UDim2.new(1, -154, 0, 52)
searchFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
searchFrame.BorderSizePixel = 0
searchFrame.Visible = false -- oculto por defecto (solo se ve en Scripts y Juegos)
searchFrame.Parent = content

local searchCorner = Instance.new("UICorner")
searchCorner.CornerRadius = UDim.new(0, 8)
searchCorner.Parent = searchFrame

local searchStroke = Instance.new("UIStroke")
searchStroke.Color = Color3.fromRGB(255, 255, 255)
searchStroke.Thickness = 1
searchStroke.Transparency = 0.4
searchStroke.Parent = searchFrame

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -16, 1, 0)
searchBox.Position = UDim2.new(0, 8, 0, 0)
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

-- Lista de scripts (scroll)
local listScroll = Instance.new("ScrollingFrame")
listScroll.Size = UDim2.new(1, -28, 0, 202)
listScroll.Position = UDim2.new(0, 14, 0, 130)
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
emptyLabel.Size = UDim2.new(1, 0, 0, 122)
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
-- Panel de INICIO: REDISENO v16 (estilo foto: negro/azul oscuro, neon azul).
-- ScrollingFrame con las tarjetas en posiciones absolutas (el alto
-- total es 277px y la ventana muestra 280px: NO se desplaza, todo cabe en una vista).
-- Las cajas de estadisticas son hijas directas de homePanel con
-- posicion absoluta (el boton invisible de logros copia su Size y
-- Position, asi que no van dentro de un layout). Datos 100% reales:
-- avatar, nombre, ID, Desde, conteos locales, key del servidor,
-- Estado del servidor, Scripts = #scriptsList (8) y la cuenta
-- regresiva real al Admin Abuse del 12 dic. Nada inventado.
local homePanel = Instance.new("ScrollingFrame")
homePanel.Size = UDim2.new(1, -28, 0, 280)
homePanel.Position = UDim2.new(0, 14, 0, 52)
homePanel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
homePanel.BorderSizePixel = 0
homePanel.ScrollBarThickness = 4
homePanel.ScrollBarImageColor3 = Color3.fromRGB(60, 140, 255)
homePanel.ScrollingDirection = Enum.ScrollingDirection.Y
homePanel.CanvasSize = UDim2.new(0, 0, 0, 277)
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

-- Retroalimentacion visual al tocar un boton de Inicio: destello
-- breve azul y vuelta a su color. Vive en scriptsList (0 locales).
scriptsList.flashBtn = function(btn)
    if not btn or not btn.Parent then
        return
    end
    local base = btn.BackgroundColor3
    btn.BackgroundColor3 = Color3.fromRGB(90, 170, 255)
    task.delay(0.12, function()
        if btn.Parent then
            btn.BackgroundColor3 = base
        end
    end)
end

-- Titulo pequeno del panel (misma clave de siempre).
local homeTitle = Instance.new("TextLabel")
homeTitle.TextStrokeTransparency = 1
homeTitle.Size = UDim2.new(0, 382, 0, 12)
homeTitle.Position = UDim2.new(0, 10, 0, 4)
homeTitle.BackgroundTransparency = 1
homeTitle.Font = Enum.Font.GothamBold
homeTitle.TextSize = 11
homeTitle.TextColor3 = Color3.fromRGB(150, 200, 255)
homeTitle.TextXAlignment = Enum.TextXAlignment.Left
homeTitle.Text = T("home_title")
homeTitle.Parent = homePanel

-- Referencias que usan updateHome/applyLang (locales del chunk, como
-- antes; se asignan dentro de los bloques do de abajo).
local homeAvatar
local homeUserName
local homeUserId
local homeSince

-- ---------- Fila 1: perfil + key ----------
do
    -- Tarjeta de perfil (232x92).
    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 232, 0, 58)
    card.Position = UDim2.new(0, 10, 0, 19)
    card.BackgroundColor3 = Color3.fromRGB(16, 28, 52)
    card.BorderSizePixel = 0
    card.Parent = homePanel
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 10)
    cc.Parent = card
    local cs = Instance.new("UIStroke")
    cs.Color = Color3.fromRGB(60, 140, 255)
    cs.Thickness = 1
    cs.Transparency = 0.45
    cs.Parent = card

    -- Avatar de Roblox (se carga solo, no bloquea la UI).
    local av = Instance.new("ImageLabel")
    av.Size = UDim2.new(0, 38, 0, 38)
    av.Position = UDim2.new(0, 10, 0, 6)
    av.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    av.BorderSizePixel = 0
    av.Image = ""
    av.Parent = card
    local ac = Instance.new("UICorner")
    ac.CornerRadius = UDim.new(0, 12)
    ac.Parent = av
    local as = Instance.new("UIStroke")
    as.Color = Color3.fromRGB(60, 140, 255)
    as.Thickness = 1
    as.Transparency = 0.4
    as.Parent = av

    -- El avatar se guarda en el local homeAvatar (declarado arriba
    -- del bloque) para que la carga asincrona lo encuentre.
    homeAvatar = av

    local nm = Instance.new("TextLabel")
    nm.TextStrokeTransparency = 1
    nm.Size = UDim2.new(0, 164, 0, 14)
    nm.Position = UDim2.new(0, 56, 0, 5)
    nm.BackgroundTransparency = 1
    nm.Font = Enum.Font.GothamBold
    nm.TextSize = 13
    nm.TextColor3 = Color3.fromRGB(255, 255, 255)
    nm.TextXAlignment = Enum.TextXAlignment.Left
    nm.TextTruncate = Enum.TextTruncate.AtEnd
    nm.Text = "@" .. player.Name
    nm.Parent = card
    homeUserName = nm

    local id = Instance.new("TextLabel")
    id.TextStrokeTransparency = 1
    id.Size = UDim2.new(0, 120, 0, 11)
    id.Position = UDim2.new(0, 56, 0, 21)
    id.BackgroundTransparency = 1
    id.Font = Enum.Font.Gotham
    id.TextSize = 9
    id.TextColor3 = Color3.fromRGB(170, 170, 170)
    id.TextXAlignment = Enum.TextXAlignment.Left
    id.Text = "ID: " .. tostring(player.UserId)
    id.Parent = card
    homeUserId = id

    -- Boton para copiar el ID (mismo patron que Info: setclipboard
    -- + "¡Copiado!"). A la derecha del texto del ID.
    local b = Instance.new("TextButton")
    b.TextStrokeTransparency = 1
    b.Size = UDim2.new(0, 40, 0, 13)
    b.Position = UDim2.new(0, 182, 0, 20)
    b.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = T("copy_id")
    b.Parent = card
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 6)
    bc.Parent = b
    scriptsList.homeIdCopyBtn = b
    b.MouseButton1Click:Connect(function()
        scriptsList.flashBtn(b)
        local ok = false
        pcall(function()
            if setclipboard then
                setclipboard(tostring(player.UserId))
                ok = true
            end
        end)
        if ok then
            b.Text = T("info_copied")
        else
            b.Text = T("info_nocopy")
        end
        task.delay(1.5, function()
            b.Text = T("copy_id")
        end)
    end)

    local sn = Instance.new("TextLabel")
    sn.TextStrokeTransparency = 1
    sn.Size = UDim2.new(0, 164, 0, 11)
    sn.Position = UDim2.new(0, 56, 0, 34)
    sn.BackgroundTransparency = 1
    sn.Font = Enum.Font.Gotham
    sn.TextSize = 9
    sn.TextColor3 = Color3.fromRGB(170, 170, 170)
    sn.TextXAlignment = Enum.TextXAlignment.Left
    sn.Text = T("home_since") .. "—"
    sn.Parent = card
    homeSince = sn

    -- Bienvenida personalizada (ancho completo de la tarjeta).
    local wl = Instance.new("TextLabel")
    wl.TextStrokeTransparency = 1
    wl.Size = UDim2.new(0, 212, 0, 11)
    wl.Position = UDim2.new(0, 10, 0, 45)
    wl.BackgroundTransparency = 1
    wl.Font = Enum.Font.Gotham
    wl.TextSize = 10
    wl.TextColor3 = Color3.fromRGB(150, 200, 255)
    wl.TextXAlignment = Enum.TextXAlignment.Left
    wl.Text = T("home_welcome")
    wl.Parent = card
    scriptsList.homeWelcome = wl
end

do
    -- Tarjeta de la KEY (142x92): tiempo real del servidor.
    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 142, 0, 58)
    card.Position = UDim2.new(0, 250, 0, 19)
    card.BackgroundColor3 = Color3.fromRGB(16, 28, 52)
    card.BorderSizePixel = 0
    card.Parent = homePanel
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 10)
    cc.Parent = card
    local cs = Instance.new("UIStroke")
    cs.Color = Color3.fromRGB(60, 140, 255)
    cs.Thickness = 1
    cs.Transparency = 0.45
    cs.Parent = card

    local cap = Instance.new("TextLabel")
    cap.TextStrokeTransparency = 1
    cap.Size = UDim2.new(0, 122, 0, 10)
    cap.Position = UDim2.new(0, 10, 0, 5)
    cap.BackgroundTransparency = 1
    cap.Font = Enum.Font.Gotham
    cap.TextSize = 9
    cap.TextColor3 = Color3.fromRGB(170, 170, 170)
    cap.TextXAlignment = Enum.TextXAlignment.Left
    cap.Text = T("home_key_cap")
    cap.Parent = card
    scriptsList.homeKeyCap = cap

    -- Tiempo restante real (lo actualiza refreshKey, igual que el
    -- encabezado; aqui empieza en "--" y se corrige al abrir Inicio).
    local kv = Instance.new("TextLabel")
    kv.TextStrokeTransparency = 1
    kv.Size = UDim2.new(0, 122, 0, 14)
    kv.Position = UDim2.new(0, 10, 0, 17)
    kv.BackgroundTransparency = 1
    kv.Font = Enum.Font.GothamBold
    kv.TextSize = 12
    kv.TextColor3 = Color3.fromRGB(255, 255, 255)
    kv.TextXAlignment = Enum.TextXAlignment.Left
    kv.Text = "KEY: --"
    kv.Parent = card
    scriptsList.homeKeyValue = kv

    -- Renovar: copia el Discord para sacar una key nueva con /key.
    local rb = Instance.new("TextButton")
    rb.TextStrokeTransparency = 1
    rb.Size = UDim2.new(0, 122, 0, 20)
    rb.Position = UDim2.new(0, 10, 0, 35)
    rb.BackgroundColor3 = Color3.fromRGB(60, 140, 255)
    rb.BorderSizePixel = 0
    rb.Font = Enum.Font.GothamBold
    rb.TextSize = 12
    rb.TextColor3 = Color3.fromRGB(255, 255, 255)
    rb.Text = T("home_renew")
    rb.Parent = card
    local rc = Instance.new("UICorner")
    rc.CornerRadius = UDim.new(0, 8)
    rc.Parent = rb
    local rs = Instance.new("UIStroke")
    rs.Color = Color3.fromRGB(150, 200, 255)
    rs.Thickness = 1
    rs.Transparency = 0.5
    rs.Parent = rb
    scriptsList.homeRenewBtn = rb
    rb.MouseButton1Click:Connect(function()
        scriptsList.flashBtn(rb)
        local ok = false
        pcall(function()
            if setclipboard then
                setclipboard("discord.gg/UHyqnW2cE7")
                ok = true
            end
        end)
        if ok then
            rb.Text = T("info_copied")
        else
            rb.Text = T("info_nocopy")
        end
        task.delay(1.5, function()
            rb.Text = T("home_renew")
        end)
    end)
end

-- (Codigo muerto del evento del 5 dic borrado en v16, P1-11.)

-- Proximo Admin Abuse: sabado 12 dic 2026, 15:00 UTC (8 AM Phoenix).
-- ADMIN_TS verificado: 1797087600 = sab 12 dic 15:00 UTC. La cuenta
-- regresiva usa el mismo formato que la del evento ("Faltan Xd Xh").
-- NO se muestra la hora en el banner (Brandon 2026-12-05): solo la
-- fecha y la cuenta regresiva en vivo.
scriptsList.ADMIN_TS = 1797087600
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

-- ---------- Fila 2: estadisticas + banner ----------
-- Cajas de 89x56 con borde neon. El titulo (Caption) se llama
-- "Caption" para que applyLang lo encuentre como antes.
local function makeStatBox(x, captionText)
    local box = Instance.new("Frame")
    box.Size = UDim2.new(0, 89, 0, 40)
    box.Position = UDim2.new(0, x, 0, 81)
    box.BackgroundColor3 = Color3.fromRGB(16, 28, 52)
    box.BorderSizePixel = 0
    box.Parent = homePanel
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 10)
    bc.Parent = box
    local bs = Instance.new("UIStroke")
    bs.Color = Color3.fromRGB(60, 140, 255)
    bs.Thickness = 1
    bs.Transparency = 0.5
    bs.Parent = box
    local v = Instance.new("TextLabel")
    v.TextStrokeTransparency = 1
    v.Size = UDim2.new(1, 0, 0, 17)
    v.Position = UDim2.new(0, 0, 0, 3)
    v.BackgroundTransparency = 1
    v.Font = Enum.Font.GothamBold
    v.TextSize = 16
    v.TextColor3 = Color3.fromRGB(255, 255, 255)
    v.TextXAlignment = Enum.TextXAlignment.Center
    v.Text = "0"
    v.Parent = box
    local c = Instance.new("TextLabel")
    c.TextStrokeTransparency = 1
    c.Size = UDim2.new(1, 0, 0, 10)
    c.Position = UDim2.new(0, 0, 0, 22)
    c.BackgroundTransparency = 1
    c.Font = Enum.Font.Gotham
    c.TextSize = 8
    c.TextColor3 = Color3.fromRGB(150, 200, 255)
    c.TextXAlignment = Enum.TextXAlignment.Center
    c.Text = captionText
    c.Name = "Caption"
    c.Parent = box
    return v
end

local homeExecuted = makeStatBox(10, T("home_exec"))
local homeFavs = makeStatBox(107, T("home_fav"))
-- v16 (P3-9): tercera caja = logros (valor "n/6"); se guarda en
-- scriptsList (no un local nuevo) y al tocarla se abre el popup.
scriptsList.homeAchValue = makeStatBox(204, T("home_ach"))

do
    -- Banner STAR BABY (solo texto, sin arte): estrella + nombre.
    local ban = Instance.new("Frame")
    ban.Size = UDim2.new(0, 89, 0, 40)
    ban.Position = UDim2.new(0, 301, 0, 81)
    ban.BackgroundColor3 = Color3.fromRGB(10, 16, 32)
    ban.BorderSizePixel = 0
    ban.Parent = homePanel
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 10)
    bc.Parent = ban
    local bs = Instance.new("UIStroke")
    bs.Color = Color3.fromRGB(60, 140, 255)
    bs.Thickness = 1
    bs.Transparency = 0.4
    bs.Parent = ban
    local st = Instance.new("TextLabel")
    st.TextStrokeTransparency = 1
    st.Size = UDim2.new(1, 0, 0, 10)
    st.Position = UDim2.new(0, 0, 0, 2)
    st.BackgroundTransparency = 1
    st.Font = Enum.Font.GothamBold
    st.TextSize = 11
    st.TextColor3 = Color3.fromRGB(150, 200, 255)
    st.TextXAlignment = Enum.TextXAlignment.Center
    st.Text = "★"
    st.Parent = ban
    local nm = Instance.new("TextLabel")
    nm.TextStrokeTransparency = 1
    nm.Size = UDim2.new(1, 0, 0, 12)
    nm.Position = UDim2.new(0, 0, 0, 11)
    nm.BackgroundTransparency = 1
    nm.Font = Enum.Font.GothamBold
    nm.TextSize = 12
    nm.TextColor3 = Color3.fromRGB(255, 255, 255)
    nm.TextXAlignment = Enum.TextXAlignment.Center
    nm.Text = "STAR BABY"
    nm.Parent = ban
    local sb = Instance.new("TextLabel")
    sb.TextStrokeTransparency = 1
    sb.Size = UDim2.new(1, 0, 0, 10)
    sb.Position = UDim2.new(0, 0, 0, 24)
    sb.BackgroundTransparency = 1
    sb.Font = Enum.Font.GothamBold
    sb.TextSize = 10
    sb.TextColor3 = Color3.fromRGB(60, 140, 255)
    sb.TextXAlignment = Enum.TextXAlignment.Center
    sb.Text = "SCRIPTS"
    sb.Parent = ban
end

-- ---------- Fila 3: Novedades ----------
do
    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 224, 0, 120)
    card.Position = UDim2.new(0, 10, 0, 125)
    card.BackgroundColor3 = Color3.fromRGB(16, 28, 52)
    card.BorderSizePixel = 0
    card.Parent = homePanel
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 10)
    cc.Parent = card
    local cs = Instance.new("UIStroke")
    cs.Color = Color3.fromRGB(60, 140, 255)
    cs.Thickness = 1
    cs.Transparency = 0.45
    cs.Parent = card

    local hd = Instance.new("TextLabel")
    hd.TextStrokeTransparency = 1
    hd.Size = UDim2.new(0, 84, 0, 13)
    hd.Position = UDim2.new(0, 10, 0, 5)
    hd.BackgroundTransparency = 1
    hd.Font = Enum.Font.GothamBold
    hd.TextSize = 12
    hd.TextColor3 = Color3.fromRGB(255, 255, 255)
    hd.TextXAlignment = Enum.TextXAlignment.Left
    hd.Text = T("home_news")
    hd.Parent = card
    scriptsList.homeNewsTitle = hd

    -- Ver todas: va a Info (ahi vive el changelog completo). Se
    -- conecta despues (junto a los botones de navegacion) porque
    -- setView se declara mas abajo en el archivo.
    local va = Instance.new("TextButton")
    va.TextStrokeTransparency = 1
    va.Size = UDim2.new(0, 70, 0, 18)
    va.Position = UDim2.new(0, 136, 0, 4)
    va.BackgroundColor3 = Color3.fromRGB(20, 35, 70)
    va.BorderSizePixel = 0
    va.Font = Enum.Font.GothamBold
    va.TextSize = 10
    va.TextColor3 = Color3.fromRGB(255, 255, 255)
    va.Text = T("home_view_all")
    va.Parent = card
    local vc = Instance.new("UICorner")
    vc.CornerRadius = UDim.new(0, 8)
    vc.Parent = va
    local vs = Instance.new("UIStroke")
    vs.Color = Color3.fromRGB(60, 140, 255)
    vs.Thickness = 1
    vs.Transparency = 0.5
    vs.Parent = va
    scriptsList.homeViewAllBtn = va

    -- Miniatura del logo (solo estrella, sin arte externo).
    local th = Instance.new("Frame")
    th.Size = UDim2.new(0, 32, 0, 32)
    th.Position = UDim2.new(0, 10, 0, 22)
    th.BackgroundColor3 = Color3.fromRGB(10, 16, 32)
    th.BorderSizePixel = 0
    th.Parent = card
    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(0, 8)
    tc.Parent = th
    local ts = Instance.new("UIStroke")
    ts.Color = Color3.fromRGB(60, 140, 255)
    ts.Thickness = 1
    ts.Transparency = 0.5
    ts.Parent = th
    local ti = Instance.new("TextLabel")
    ti.TextStrokeTransparency = 1
    ti.Size = UDim2.new(1, 0, 1, 0)
    ti.BackgroundTransparency = 1
    ti.Font = Enum.Font.GothamBold
    ti.TextSize = 16
    ti.TextColor3 = Color3.fromRGB(150, 200, 255)
    ti.TextXAlignment = Enum.TextXAlignment.Center
    ti.TextYAlignment = Enum.TextYAlignment.Center
    ti.Text = "★"
    ti.Parent = th

    local ti2 = Instance.new("TextLabel")
    ti2.TextStrokeTransparency = 1
    ti2.Size = UDim2.new(0, 166, 0, 13)
    ti2.Position = UDim2.new(0, 48, 0, 22)
    ti2.BackgroundTransparency = 1
    ti2.Font = Enum.Font.GothamBold
    ti2.TextSize = 11
    ti2.TextColor3 = Color3.fromRGB(255, 255, 255)
    ti2.TextXAlignment = Enum.TextXAlignment.Left
    ti2.Text = T("home_news_t")
    ti2.Parent = card
    scriptsList.homeNewsItem = ti2

    local nb = Instance.new("TextLabel")
    nb.TextStrokeTransparency = 1
    nb.Size = UDim2.new(0, 34, 0, 13)
    nb.Position = UDim2.new(0, 98, 0, 6)
    nb.BackgroundColor3 = Color3.fromRGB(60, 140, 255)
    nb.BorderSizePixel = 0
    nb.Font = Enum.Font.GothamBold
    nb.TextSize = 10
    nb.TextColor3 = Color3.fromRGB(255, 255, 255)
    nb.TextXAlignment = Enum.TextXAlignment.Center
    nb.Text = T("badge_new")
    nb.Parent = card
    local nc = Instance.new("UICorner")
    nc.CornerRadius = UDim.new(0, 6)
    nc.Parent = nb
    scriptsList.homeNewsBadge = nb

    local dt = Instance.new("TextLabel")
    dt.TextStrokeTransparency = 1
    dt.Size = UDim2.new(0, 166, 0, 11)
    dt.Position = UDim2.new(0, 48, 0, 37)
    dt.BackgroundTransparency = 1
    dt.Font = Enum.Font.Gotham
    dt.TextSize = 10
    dt.TextColor3 = Color3.fromRGB(170, 170, 170)
    dt.TextXAlignment = Enum.TextXAlignment.Left
    dt.Text = T("info_updated_date")
    dt.Parent = card
    scriptsList.homeNewsDate = dt

    -- Changelog real de v16 (misma clave que Info, sin inventar nada).
    -- 10px para que quepa en 4 lineas en los 3 idiomas sin cortarse.
    local tx = Instance.new("TextLabel")
    tx.TextStrokeTransparency = 1
    tx.Size = UDim2.new(0, 204, 0, 60)
    tx.Position = UDim2.new(0, 10, 0, 56)
    tx.BackgroundTransparency = 1
    tx.Font = Enum.Font.Gotham
    tx.TextSize = 9
    tx.TextColor3 = Color3.fromRGB(200, 200, 200)
    tx.TextXAlignment = Enum.TextXAlignment.Left
    tx.TextYAlignment = Enum.TextYAlignment.Top
    tx.TextWrapped = true
    tx.Text = T("info_changelog")
    tx.Parent = card
    scriptsList.homeNewsText = tx
end

-- ---------- Fila 4: Eventos (evento REAL del 12 dic) ----------
-- Cuenta al proximo Admin Abuse: va en la tarjeta de eventos.
-- TEMPORAL: actualizar o quitar despues del 12 dic. Sin "❄": ese
-- glifo puede salir como cuadro en Roblox; solo "★" y "●" son seguros.
-- Diseno de invierno: azul noche con acento azul hielo (el look
-- de nieve que Brandon aprobo para el evento). Sin rojo/verde.
do
    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 150, 0, 120)
    card.Position = UDim2.new(0, 242, 0, 125)
    card.BackgroundColor3 = Color3.fromRGB(16, 28, 52)
    card.BorderSizePixel = 0
    card.Parent = homePanel
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 10)
    cc.Parent = card
    local cs = Instance.new("UIStroke")
    cs.Color = Color3.fromRGB(60, 140, 255)
    cs.Thickness = 1
    cs.Transparency = 0.45
    cs.Parent = card
    scriptsList.eventBox = card

    local dot = Instance.new("TextLabel")
    dot.TextStrokeTransparency = 1
    dot.Size = UDim2.new(0, 14, 0, 14)
    dot.Position = UDim2.new(0, 12, 0, 9)
    dot.BackgroundTransparency = 1
    dot.Font = Enum.Font.GothamBold
    dot.TextSize = 12
    dot.TextColor3 = Color3.fromRGB(150, 200, 255)
    dot.TextXAlignment = Enum.TextXAlignment.Left
    dot.Text = "●"
    dot.Parent = card

    local hd = Instance.new("TextLabel")
    hd.TextStrokeTransparency = 1
    hd.Size = UDim2.new(0, 100, 0, 13)
    hd.Position = UDim2.new(0, 28, 0, 6)
    hd.BackgroundTransparency = 1
    hd.Font = Enum.Font.GothamBold
    hd.TextSize = 12
    hd.TextColor3 = Color3.fromRGB(255, 255, 255)
    hd.TextXAlignment = Enum.TextXAlignment.Left
    hd.Text = T("home_events")
    hd.Parent = card
    scriptsList.homeEventsTitle = hd

    local eventTag = Instance.new("TextLabel")
    eventTag.TextStrokeTransparency = 1
    eventTag.Size = UDim2.new(0, 130, 0, 11)
    eventTag.Position = UDim2.new(0, 10, 0, 24)
    eventTag.BackgroundTransparency = 1
    eventTag.Font = Enum.Font.GothamBold
    eventTag.TextSize = 9
    eventTag.TextColor3 = Color3.fromRGB(150, 200, 255)
    eventTag.TextXAlignment = Enum.TextXAlignment.Left
    eventTag.Text = T("admin_tag")
    eventTag.Parent = card
    scriptsList.eventTag = eventTag

    local eventTitle = Instance.new("TextLabel")
    eventTitle.TextStrokeTransparency = 1
    eventTitle.Size = UDim2.new(0, 130, 0, 14)
    eventTitle.Position = UDim2.new(0, 10, 0, 39)
    eventTitle.BackgroundTransparency = 1
    eventTitle.Font = Enum.Font.GothamBold
    eventTitle.TextSize = 11
    eventTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    eventTitle.TextXAlignment = Enum.TextXAlignment.Left
    eventTitle.Text = "Wrath of Krampus"
    eventTitle.Parent = card

    local eventDate = Instance.new("TextLabel")
    eventDate.TextStrokeTransparency = 1
    eventDate.Size = UDim2.new(0, 130, 0, 11)
    eventDate.Position = UDim2.new(0, 10, 0, 56)
    eventDate.BackgroundTransparency = 1
    eventDate.Font = Enum.Font.Gotham
    eventDate.TextSize = 10
    eventDate.TextColor3 = Color3.fromRGB(255, 255, 255)
    eventDate.TextXAlignment = Enum.TextXAlignment.Left
    eventDate.Text = T("admin_date")
    eventDate.Parent = card
    scriptsList.eventDate = eventDate

    -- Cuenta regresiva en vivo (misma funcion de siempre).
    local cbox = Instance.new("Frame")
    cbox.Size = UDim2.new(0, 110, 0, 36)
    cbox.Position = UDim2.new(0, 20, 0, 72)
    cbox.BackgroundColor3 = Color3.fromRGB(10, 16, 32)
    cbox.BorderSizePixel = 0
    cbox.Parent = card
    local cc2 = Instance.new("UICorner")
    cc2.CornerRadius = UDim.new(0, 8)
    cc2.Parent = cbox
    local cs2 = Instance.new("UIStroke")
    cs2.Color = Color3.fromRGB(60, 140, 255)
    cs2.Thickness = 1
    cs2.Transparency = 0.4
    cs2.Parent = cbox
    local eventCount = Instance.new("TextLabel")
    eventCount.TextStrokeTransparency = 1
    eventCount.Size = UDim2.new(1, 0, 1, 0)
    eventCount.BackgroundTransparency = 1
    eventCount.Font = Enum.Font.GothamBold
    eventCount.TextSize = 12
    eventCount.TextColor3 = Color3.fromRGB(255, 255, 255)
    eventCount.TextXAlignment = Enum.TextXAlignment.Center
    eventCount.TextYAlignment = Enum.TextYAlignment.Center
    eventCount.Text = scriptsList.adminCountdownText()
    eventCount.Parent = cbox
    scriptsList.eventCount = eventCount
end

-- Actualiza la cuenta regresiva del evento y ESCONDE la tarjeta
-- cuando el evento ya paso (P1-11): despues del 12 dic no se muestra
-- "¡Ya empezó!".
scriptsList.updateEventBanner = function()
    if scriptsList.eventCount then
        scriptsList.eventCount.Text = scriptsList.adminCountdownText()
    end
    if scriptsList.eventBox and os.time() >= scriptsList.ADMIN_TS then
        scriptsList.eventBox.Visible = false
    end
end
scriptsList.updateEventBanner()

-- ---------- Fila 5: Estado ----------
do
    local box = Instance.new("Frame")
    box.Size = UDim2.new(0, 382, 0, 24)
    box.Position = UDim2.new(0, 10, 0, 249)
    box.BackgroundColor3 = Color3.fromRGB(16, 28, 52)
    box.BorderSizePixel = 0
    box.Parent = homePanel
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 8)
    bc.Parent = box
    local bs = Instance.new("UIStroke")
    bs.Color = Color3.fromRGB(60, 140, 255)
    bs.Thickness = 1
    bs.Transparency = 0.6
    bs.Parent = box

    local dot = Instance.new("TextLabel")
    dot.TextStrokeTransparency = 1
    dot.Size = UDim2.new(0, 12, 0, 12)
    dot.Position = UDim2.new(0, 12, 0, 6)
    dot.BackgroundTransparency = 1
    dot.Font = Enum.Font.GothamBold
    dot.TextSize = 12
    dot.TextColor3 = Color3.fromRGB(150, 200, 255)
    dot.TextXAlignment = Enum.TextXAlignment.Left
    dot.Text = "●"
    dot.Parent = box

    -- Estado REAL del servidor (lo actualiza refreshServerStatus).
    local st = Instance.new("TextLabel")
    st.TextStrokeTransparency = 1
    st.Size = UDim2.new(0, 180, 0, 15)
    st.Position = UDim2.new(0, 28, 0, 4)
    st.BackgroundTransparency = 1
    st.Font = Enum.Font.GothamBold
    st.TextSize = 11
    st.TextColor3 = Color3.fromRGB(255, 255, 255)
    st.TextXAlignment = Enum.TextXAlignment.Left
    st.Text = T("info_state") .. ": --"
    st.Parent = box
    scriptsList.homeStatusValue = st

    -- Scripts reales: scriptsList trae solo los 8 de Steal an Egg
    -- (los juegos viven en scriptsList.games).
    local sc = Instance.new("TextLabel")
    sc.TextStrokeTransparency = 1
    sc.Size = UDim2.new(0, 170, 0, 15)
    sc.Position = UDim2.new(0, 200, 0, 4)
    sc.BackgroundTransparency = 1
    sc.Font = Enum.Font.GothamBold
    sc.TextSize = 11
    sc.TextColor3 = Color3.fromRGB(255, 255, 255)
    sc.TextXAlignment = Enum.TextXAlignment.Right
    sc.Text = "★ " .. T("info_scripts") .. tostring(#scriptsList)
    sc.Parent = box
    scriptsList.homeScriptsValue = sc
end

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
    if scriptsList.refreshAchievements then
        pcall(scriptsList.refreshAchievements)
    end
    if scriptsList.refreshKey then
        pcall(scriptsList.refreshKey)
    end
end

-- Se llama cada vez que se ejecuta un script
local function onScriptExecuted(scriptName)
    userData.executed = userData.executed + 1
    -- v16: conteo por script (para el filtro Populares). counted (bool)
    -- es otra cosa: el contador unico de usuario, no se toca.
    if scriptName then
        if type(userData.counts) ~= "table" then
            userData.counts = {}
        end
        userData.counts[scriptName] = (userData.counts[scriptName] or 0) + 1
    end
    saveUserData()
    updateHome()
    -- Suma 1 al contador global de ese script (para RECOMENDADO).
    -- Con pcall: si algo falla, el contador local ya quedo bien.
    if scriptName and scriptsList.recordExecution then
        pcall(scriptsList.recordExecution, scriptName)
    end
end

-- Panel de SUGERENCIAS: formulario + mis sugerencias + ayuda corta.
local suggPanel = Instance.new("ScrollingFrame")
suggPanel.Size = UDim2.new(1, -28, 0, 280)
suggPanel.Position = UDim2.new(0, 14, 0, 52)
suggPanel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
suggPanel.BorderSizePixel = 0
suggPanel.ScrollBarThickness = 8
suggPanel.ScrollBarImageColor3 = Color3.fromRGB(200, 200, 200)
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
suggLayout.Padding = UDim.new(0, 3)
suggLayout.Parent = suggPanel

local suggPad = Instance.new("UIPadding")
suggPad.PaddingTop = UDim.new(0, 2)
suggPad.PaddingBottom = UDim.new(0, 8)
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
-- apunta a otro host, no se ejecuta nada. Lista sacada de los 32
-- enlaces reales del hub (8 scripts + 28 juegos).
scriptsList.ALLOWED_SCRIPT_HOSTS = {
    ["raw.githubusercontent.com"] = true, ["moondiety.com"] = true,
    ["senahub.xyz"] = true, ["zeroinhub.com"] = true, ["zaphub.xyz"] = true,
    ["scriptblox.com"] = true, ["rifton.top"] = true, ["pastebin.com"] = true,
    ["naikoscripts.pages.dev"] = true, ["mythios.online"] = true,
    ["iridiumon.top"] = true, ["files.vapevoidware.xyz"] = true,
}
scriptsList.isAllowedScriptUrl = function(u)
    local host = tostring(u or ""):match("^https://([^/]+)")
    return host ~= nil and scriptsList.ALLOWED_SCRIPT_HOSTS[host] == true
end
local selectedCategory = "Nueva idea"

-- Etiqueta de categoria
local suggCatLabel = Instance.new("TextLabel")
suggCatLabel.TextStrokeTransparency = 1
suggCatLabel.Size = UDim2.new(1, 0, 0, 14)
suggCatLabel.BackgroundTransparency = 1
suggCatLabel.Font = Enum.Font.GothamBold
suggCatLabel.TextSize = 12
suggCatLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
suggCatLabel.TextXAlignment = Enum.TextXAlignment.Left
suggCatLabel.Text = T("sugg_cat")
suggCatLabel.Parent = suggPanel
suggCatLabel.LayoutOrder = 1

-- Cuadro de categorias (2x2, compacto para que ENVIAR quepa al abrir)
local suggCatFrame = Instance.new("Frame")
suggCatFrame.Size = UDim2.new(1, 0, 0, 56)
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
    b.Size = UDim2.new(0.5, -4, 0, 26)
    b.Position = UDim2.new(0.5 * col, col == 1 and 4 or 0, 0, row * 30)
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
suggTextLabel.Size = UDim2.new(1, 0, 0, 14)
suggTextLabel.BackgroundTransparency = 1
suggTextLabel.Font = Enum.Font.GothamBold
suggTextLabel.TextSize = 12
suggTextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
suggTextLabel.TextXAlignment = Enum.TextXAlignment.Left
suggTextLabel.Text = T("sugg_yours")
suggTextLabel.Parent = suggPanel
suggTextLabel.LayoutOrder = 3

-- Caja de texto (varias lineas, max 500 caracteres). Compacta (28px,
-- ~2 lineas visibles; el texto se desplaza adentro al escribir) para
-- que el boton ENVIAR se alcance sin desplazar al abrir el panel.
local suggTextBox = Instance.new("TextBox")
suggTextBox.Size = UDim2.new(1, 0, 0, 28)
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
suggCounter.Size = UDim2.new(1, 0, 0, 12)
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
    lbl.Size = UDim2.new(1, 0, 0, 24)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 10
    lbl.TextColor3 = Color3.fromRGB(170, 170, 170)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextYAlignment = Enum.TextYAlignment.Top
    lbl.TextWrapped = true
    lbl.Text = T("sugg_privacy")
    lbl.Parent = suggPanel
    lbl.LayoutOrder = 6
    scriptsList.suggPrivacyLabel = lbl
end

-- Boton enviar (alcanza sin desplazar al abrir: termina en y196 de 200)
local suggSendBtn = Instance.new("TextButton")
suggSendBtn.TextStrokeTransparency = 1
suggSendBtn.Size = UDim2.new(1, 0, 0, 28)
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
            row.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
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
    -- v16 (P1-3 / C4): "¡Sugerencia enviada!" SOLO con entrega
    -- confirmada (delivered=true). Sin delivered queda PENDIENTE y se
    -- muestra "Guardada, se enviara luego". ok=false muestra el error.
    local res = sendSuggestionToDiscord(sug)
    if res.delivered then
        sug.status = "ENVIADA"
        suggStatus.Text = T("sugg_sent")
    elseif res.ok then
        sug.status = "PENDIENTE"
        suggStatus.Text = T("sugg_saved")
    else
        sug.status = "PENDIENTE"
        if type(res.error) == "string" and res.error ~= "" then
            suggStatus.Text = T("sugg_failed") .. " (" .. res.error .. ")"
        else
            suggStatus.Text = T("sugg_failed")
        end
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
-- Panel de Info: con desplazamiento (v16, P2-2/P3-5) porque ahora lleva
-- fecha de actualizacion, registro de cambios, preguntas frecuentes y
-- la entrada del propietario: el contenido (~640px) no cabe en 280px.
local infoPanel = Instance.new("ScrollingFrame")
infoPanel.Size = UDim2.new(1, -28, 0, 280)
infoPanel.Position = UDim2.new(0, 14, 0, 52)
infoPanel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
infoPanel.BorderSizePixel = 0
infoPanel.ScrollBarThickness = 5
infoPanel.CanvasSize = UDim2.new(0, 0, 0, 0)
infoPanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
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

makeInfoRow(32, T("info_version"), "v" .. tostring(HUB_VERSION), "infoVersionLabel")
scriptsList.infoStateValue = makeInfoRow(50, T("info_state"), "--", "infoStateLabel")
local infoScriptsValue = makeInfoRow(68, T("info_scripts_row"), tostring(#scriptsList), "infoScriptsLabel")
scriptsList.infoUpdatedValue = makeInfoRow(86, T("info_updated"), T("info_updated_date"), "infoUpdatedLabel")

-- Fila Discord (2026-11-30): link del servidor nuevo STAR BABY SCRIPTS.
-- El valor es un boton: al tocarlo copia la invitacion. Todo en do-block
-- para no sumar locales al chunk principal (limite 200 de Lua).
do
    local DISCORD_URL = "https://discord.gg/UHyqnW2cE7"
    local dl = Instance.new("TextLabel")
    dl.TextStrokeTransparency = 1
    dl.Size = UDim2.new(0, 90, 0, 18)
    dl.Position = UDim2.new(0, 12, 0, 104)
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
    dv.Position = UDim2.new(0, 102, 0, 104)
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
infoDivider.Position = UDim2.new(0, 12, 0, 122)
infoDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
infoDivider.BackgroundTransparency = 0.75
infoDivider.BorderSizePixel = 0
infoDivider.Parent = infoPanel

local infoPageLabel = Instance.new("TextLabel")
infoPageLabel.TextStrokeTransparency = 1
infoPageLabel.Size = UDim2.new(1, -24, 0, 12)
infoPageLabel.Position = UDim2.new(0, 12, 0, 130)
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
infoPageUrl.Position = UDim2.new(0, 12, 0, 142)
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
copyPageBtn.Size = UDim2.new(0.5, -12, 0, 30)
copyPageBtn.Position = UDim2.new(0, 8, 0, 158)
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
    copyDiscordBtn.Size = UDim2.new(0.5, -12, 0, 30)
    copyDiscordBtn.Position = UDim2.new(0.5, 4, 0, 158)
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

-- Linea divisoria 2 (antes del registro de cambios)
do
    local d = Instance.new("Frame")
    d.Size = UDim2.new(1, -24, 0, 1)
    d.Position = UDim2.new(0, 12, 0, 196)
    d.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    d.BackgroundTransparency = 0.75
    d.BorderSizePixel = 0
    d.Parent = infoPanel
end

-- Registro de cambios de v16 (P2-2): 2-3 lineas, solo cambios reales
-- de la v16 (lista de la auditoria, fases 1 y 2).
do
    local t = Instance.new("TextLabel")
    t.TextStrokeTransparency = 1
    t.Size = UDim2.new(1, -24, 0, 14)
    t.Position = UDim2.new(0, 12, 0, 204)
    t.BackgroundTransparency = 1
    t.Font = Enum.Font.GothamBold
    t.TextSize = 12
    t.TextColor3 = Color3.fromRGB(255, 255, 255)
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Text = T("info_changelog_t")
    t.Parent = infoPanel
    scriptsList.infoChangelogTitle = t
    local c = Instance.new("TextLabel")
    c.TextStrokeTransparency = 1
    c.Size = UDim2.new(1, -24, 0, 42)
    c.Position = UDim2.new(0, 12, 0, 218)
    c.BackgroundTransparency = 1
    c.Font = Enum.Font.Gotham
    c.TextSize = 11
    c.TextColor3 = Color3.fromRGB(200, 200, 200)
    c.TextXAlignment = Enum.TextXAlignment.Left
    c.TextYAlignment = Enum.TextYAlignment.Top
    c.TextWrapped = true
    c.Text = T("info_changelog")
    c.Parent = infoPanel
    scriptsList.infoChangelogText = c
end

-- Preguntas frecuentes (P3-5): texto fijo, solo hechos conocidos.
-- La version (%d) sale de HUB_VERSION para que nunca mienta.
do
    local t = Instance.new("TextLabel")
    t.TextStrokeTransparency = 1
    t.Size = UDim2.new(1, -24, 0, 14)
    t.Position = UDim2.new(0, 12, 0, 268)
    t.BackgroundTransparency = 1
    t.Font = Enum.Font.GothamBold
    t.TextSize = 12
    t.TextColor3 = Color3.fromRGB(255, 255, 255)
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Text = T("info_faq_t")
    t.Parent = infoPanel
    scriptsList.infoFaqTitle = t
    local f = Instance.new("TextLabel")
    f.TextStrokeTransparency = 1
    f.Size = UDim2.new(1, -24, 0, 320)
    f.Position = UDim2.new(0, 12, 0, 282)
    f.BackgroundTransparency = 1
    f.Font = Enum.Font.Gotham
    f.TextSize = 11
    f.TextColor3 = Color3.fromRGB(200, 200, 200)
    f.TextXAlignment = Enum.TextXAlignment.Left
    f.TextYAlignment = Enum.TextYAlignment.Top
    f.TextWrapped = true
    f.Text = string.format(T("info_faq"), HUB_VERSION)
    f.Parent = infoPanel
    scriptsList.infoFaqText = f
end

-- Entrada discreta al panel del propietario (v16, P2-16): un boton
-- chico al final de Info. NO usa la contrasena local (hashPassword):
-- manda la key actual a hub-api "owner-check" y solo abre el panel
-- si el servidor responde {ok:true, isOwner:true}; si no, muestra
-- "No autorizado" 2 segundos y no hace nada. Si la accion no existe
-- todavia en el servidor, el acceso se NIEGA (fail closed).
do
    local b = Instance.new("TextButton")
    b.TextStrokeTransparency = 1
    b.Size = UDim2.new(0, 120, 0, 24)
    b.Position = UDim2.new(0, 12, 0, 612)
    b.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = T("info_owner")
    b.Parent = infoPanel
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = b
    scriptsList.ownerBtn = b
    local s = Instance.new("TextLabel")
    s.TextStrokeTransparency = 1
    s.Size = UDim2.new(1, -144, 0, 24)
    s.Position = UDim2.new(0, 140, 0, 612)
    s.BackgroundTransparency = 1
    s.Font = Enum.Font.Gotham
    s.TextSize = 11
    s.TextColor3 = Color3.fromRGB(170, 170, 170)
    s.TextXAlignment = Enum.TextXAlignment.Left
    s.Text = ""
    s.Parent = infoPanel
    scriptsList.ownerStatus = s
    b.MouseButton1Click:Connect(function()
        local ok = false
        if scriptsList.requestOwnerAccess then
            ok = scriptsList.requestOwnerAccess()
        end
        if not ok then
            s.Text = T("info_not_owner")
            task.delay(2, function()
                s.Text = ""
            end)
        end
    end)
end

-- Barra de estado (abajo): 3 elementos distribuidos uniformemente
local statusBar = Instance.new("Frame")
statusBar.Size = UDim2.new(1, -28, 0, 26)
statusBar.Position = UDim2.new(0, 14, 1, -40)
statusBar.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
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
statusText.Text = T("info_state") .. ": --"
statusText.Parent = statusBar
scriptsList.statusTextEl = statusText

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
ownerPanel.Size = UDim2.new(1, -28, 0, 280)
ownerPanel.Position = UDim2.new(0, 14, 0, 52)
ownerPanel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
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
ownerLockFrame.Size = UDim2.new(1, -28, 0, 280)
ownerLockFrame.Position = UDim2.new(0, 14, 0, 52)
ownerLockFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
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

-- Acceso del propietario por el SERVIDOR (v16, P2-16): el cliente manda
-- su key actual a hub-api "owner-check" y el servidor responde
-- {ok:true, isOwner:true} solo para el dueno. Si la accion no existe
-- todavia en el servidor, si la llamada falla o si no es el dueno, se
-- NIEGA el acceso (fail closed: devuelve false y no abre nada).
-- NUNCA se usa el hash local DJB2 (hashPassword) como proteccion de
-- entrada: la cerradura local (showOwnerLock) ya no es la entrada.
-- Contrato: POST hub-api {action:"owner-check", key:<key actual>}
--   -> {ok:true, isOwner:true} abre el panel
--   -> cualquier otra cosa (ok:false, isOwner:false, nil, error) lo niega
scriptsList.requestOwnerAccess = function()
    local key = userData.key
    if not key or key == "" then return false end
    if not scriptsList.hubApi then return false end
    local data = scriptsList.hubApi("owner-check", {key = key})
    if data and data.ok == true and data.isOwner == true then
        openOwnerPanel()
        return true
    end
    return false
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
    local catF = scriptsList.catFilter or "Todos"
    local indF = scriptsList.indFilter or "Todos"
    local function updatedNum(info)
        return tonumber(string.match(info.updated or "", "v(%d+)")) or 0
    end
    local function isRecent(info)
        return info.isNew == true or updatedNum(info) >= 12
    end
    -- Se recorren las dos listas (1 = scripts de Steal an Egg, 2 = juegos).
    -- Scripts solo se ve en Scripts/Favoritos, Juegos solo en Juegos/
    -- Favoritos; en Favoritos salen los favoritos de las dos listas. La
    -- busqueda filtra por nombre (ingles o traducido) y por descripcion
    -- (v16, P2-5); la categoria y el filtro independiente se aplican a la
    -- vez que la busqueda (las tres condiciones se combinan).
    local visible = {}
    local seq = 0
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
                if show and catF ~= "Todos" and info.category ~= catF then
                    show = false
                end
                if show and indF == "Nuevos" and not isRecent(info) then
                    show = false
                elseif show and indF == "Actualizados" and updatedNum(info) < 12 then
                    show = false
                elseif show and indF == "Recomendados" and info.name ~= scriptsList.recommendedName then
                    show = false
                end
                if show and q and not string.find(string.lower(info.name), q, 1, true) and not string.find(string.lower(scriptsList.translateName(info.name)), q, 1, true) and not string.find(string.lower(scriptsList.translateDesc(info.desc)), q, 1, true) then
                    show = false
                end
                row.Visible = show
                if show then
                    count = count + 1
                    seq = seq + 1
                    table.insert(visible, {row = row, info = info, order = seq})
                end
            end
        end
    end
    -- Orden: Populares = por ejecuciones locales (conteo por script);
    -- Actualizados = por version de updated, de mayor a menor. Los demas
    -- filtros mantienen el orden original de las listas.
    if indF == "Populares" then
        table.sort(visible, function(a, b)
            local ca = (type(userData.counts) == "table" and userData.counts[a.info.name]) or 0
            local cb = (type(userData.counts) == "table" and userData.counts[b.info.name]) or 0
            if ca ~= cb then
                return ca > cb
            end
            return a.order < b.order
        end)
    elseif indF == "Actualizados" then
        table.sort(visible, function(a, b)
            local va = updatedNum(a.info)
            local vb = updatedNum(b.info)
            if va ~= vb then
                return va > vb
            end
            return a.order < b.order
        end)
    end
    for i, v in ipairs(visible) do
        v.row.LayoutOrder = i
    end
    -- Mensaje elegante segun la vista, solo cuando no hay nada que mostrar.
    -- v16 (P1-6): si hay busqueda o filtro activo con 0 resultados, el
    -- mensaje es "No se encontró ningún script." ANTES que los textos
    -- vacios de cada vista (antes Juegos decia "Sin juegos todavia.").
    if count == 0 then
        emptyLabel.Visible = true
        if q or catF ~= "Todos" or indF ~= "Todos" then
            emptyLabel.Text = T("empty_noresults")
        elseif currentView == "Favoritos" then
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
    -- v16 (P2-9): ids ya vistos (para no duplicar el eco local cuando el
    -- sondeo trae el mensaje que acabamos de enviar).
    scriptsList.chatSeenIds = {}
    -- v16 (P2-9): eco sin id del servidor (el servidor viejo no devuelve
    -- id): {username, message} para saltarlo en el proximo sondeo.
    scriptsList.chatEchoPending = nil
    -- v16 (P3-10): ids fijados confirmados (para no re-fijar en local).
    scriptsList.chatPinnedIds = {}

    -- Panel del chat (misma posicion y tamano que los demas paneles).
    local panel = Instance.new("Frame")
    panel.Size = UDim2.new(1, -28, 0, 280)
    panel.Position = UDim2.new(0, 14, 0, 52)
    panel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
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
    list.Size = UDim2.new(1, -16, 0, 216)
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
    box.Position = UDim2.new(0, 8, 0, 232)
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
    sendBtn.Position = UDim2.new(1, -84, 0, 232)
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
    status.Position = UDim2.new(0, 8, 0, 264)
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

    -- v16 (P2-8): hora del mensaje desde createdAt (la hora en que se
    -- ENVIO, no la hora en que se ve). Acepta epoch (s o ms), epoch como
    -- texto, o ISO "2026-12-01T03:00:00Z". La ISO en UTC se pasa a la
    -- hora local del que ve el chat (12h AM/PM, como ya se decidio).
    -- Si createdAt falta o no se entiende, usa la hora actual (render)
    -- como antes; eso solo pasa con mensajes viejos sin ese campo.
    scriptsList.chatFormatTime = function(createdAt)
        local ts = nil
        if type(createdAt) == "number" then
            ts = createdAt
            if ts > 1000000000000 then ts = ts / 1000 end
        elseif type(createdAt) == "string" then
            local n = tonumber(createdAt)
            if n then
                ts = n
                if ts > 1000000000000 then ts = ts / 1000 end
            else
                local y, mo, d, h, mi, s = createdAt:match("^(%d+)-(%d+)-(%d+)T(%d+):(%d+):(%d+)")
                if y then
                    local asLocal = os.time({year = tonumber(y), month = tonumber(mo), day = tonumber(d), hour = tonumber(h), min = tonumber(mi), sec = tonumber(s)})
                    local okOff, off = pcall(function()
                        return os.time(os.date("*t")) - os.time(os.date("!*t"))
                    end)
                    if okOff and type(off) == "number" then
                        ts = asLocal - off
                    else
                        ts = asLocal
                    end
                end
            end
        end
        if ts then
            local ok, str = pcall(function() return os.date("%I:%M %p", ts) end)
            if ok and type(str) == "string" then
                return (str:gsub("^0", ""))
            end
        end
        return (os.date("%I:%M %p")):gsub("^0", "")
    end

    -- Agrega UN mensaje a la lista (max 50 filas: se borra la mas vieja).
    -- v16 (P2-9): los mensajes propios llevan fondo gris oscuro y texto
    -- blanco (los ajenos: sin fondo, texto gris). v16 (P3-10): los
    -- fijados (m.pinned) llevan "★" delante y suben arriba (LayoutOrder
    -- -1); cada fila lleva un boton ★ (fijar) y un boton ! (reportar).
    -- Los botones van a la derecha; el texto reserva 40px para ellos.
    scriptsList.chatAddMsg = function(m)
        local listEl = scriptsList.chatList
        if not listEl then return end
        if scriptsList.chatEmptyLabel then
            scriptsList.chatEmptyLabel.Visible = false
        end
        local isOwn = m.username == player.Name
        local isPinned = m.pinned == true
        local timeStr = scriptsList.chatFormatTime(m.createdAt or m.created_at)
        local row = Instance.new("TextLabel")
        row.Size = UDim2.new(1, -40, 0, 14)
        row.AutomaticSize = Enum.AutomaticSize.Y
        row.Font = Enum.Font.Gotham
        row.TextSize = 12
        row.TextStrokeTransparency = 1
        row.TextXAlignment = Enum.TextXAlignment.Left
        row.TextYAlignment = Enum.TextYAlignment.Top
        row.TextWrapped = true
        row.RichText = true
        if isOwn then
            row.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
            row.BackgroundTransparency = 0
            row.TextColor3 = Color3.fromRGB(255, 255, 255)
        elseif isPinned then
            row.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
            row.BackgroundTransparency = 0
            row.TextColor3 = Color3.fromRGB(190, 190, 190)
        else
            row.BackgroundTransparency = 1
            row.TextColor3 = Color3.fromRGB(190, 190, 190)
        end
        local pinMark = ""
        if isPinned then pinMark = "★ " end
        row.Text = pinMark .. "<b><font color=\"#FFFFFF\">@" .. esc(m.username) .. " (" .. esc(m.displayName) .. ")</font></b> <font color=\"#999999\">" .. timeStr .. "</font>: " .. esc(m.message)
        if isPinned then
            row.LayoutOrder = -1
        else
            row.LayoutOrder = 0
        end
        row.Parent = listEl
        -- Boton fijar (★): llama a la accion "chat-pin" del servidor,
        -- que solo deja fijar al dueno. Si el servidor no la tiene o el
        -- que toca no es el dueno, falla cerrado (aviso, nada se fija).
        local pinBtn = Instance.new("TextButton")
        pinBtn.TextStrokeTransparency = 1
        pinBtn.Size = UDim2.new(0, 16, 0, 14)
        pinBtn.Position = UDim2.new(1, -36, 0, 0)
        pinBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        pinBtn.BorderSizePixel = 0
        pinBtn.Font = Enum.Font.GothamBold
        pinBtn.TextSize = 11
        pinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        pinBtn.Text = "★"
        pinBtn.Parent = row
        local pinCorner = Instance.new("UICorner")
        pinCorner.CornerRadius = UDim.new(0, 4)
        pinCorner.Parent = pinBtn
        pinBtn.MouseButton1Click:Connect(function()
            local statusEl = scriptsList.chatStatus
            if type(m.id) ~= "number" or not scriptsList.hubApi then
                if statusEl then statusEl.Text = T("chat_pin_error") end
                return
            end
            local data = scriptsList.hubApi("chat-pin", {messageId = m.id})
            if data and data.ok == true then
                m.pinned = true
                scriptsList.chatPinnedIds[m.id] = true
                row.LayoutOrder = -1
                row.Text = "★ " .. "<b><font color=\"#FFFFFF\">@" .. esc(m.username) .. " (" .. esc(m.displayName) .. ")</font></b> <font color=\"#999999\">" .. timeStr .. "</font>: " .. esc(m.message)
                if statusEl then statusEl.Text = T("chat_pinned") end
            else
                if statusEl then
                    local err = ""
                    if data and type(data.error) == "string" then err = data.error:lower() end
                    if scriptsList.hubApiLastStatus == 403 or err:find("owner") or err:find("not_owner") or err:find("forbidden") or err:find("denied") or err:find("permiso") or err:find("dueño") or err:find("dueno") then
                        statusEl.Text = T("chat_pin_denied")
                    else
                        statusEl.Text = T("chat_pin_error")
                    end
                end
            end
        end)
        -- Boton reportar (!): manda el reporte por la accion "suggest"
        -- con categoria "Reportar error", citando id + autor + trozo del
        -- mensaje. Sin entrega confirmada queda guardado (PENDIENTE) y
        -- se reintenta con el mismo id; no se marca como reportado.
        local repBtn = Instance.new("TextButton")
        repBtn.TextStrokeTransparency = 1
        repBtn.Size = UDim2.new(0, 16, 0, 14)
        repBtn.Position = UDim2.new(1, -18, 0, 0)
        repBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        repBtn.BorderSizePixel = 0
        repBtn.Font = Enum.Font.GothamBold
        repBtn.TextSize = 11
        repBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        repBtn.Text = "!"
        repBtn.Parent = row
        local repCorner = Instance.new("UICorner")
        repCorner.CornerRadius = UDim.new(0, 4)
        repCorner.Parent = repBtn
        repBtn.MouseButton1Click:Connect(function()
            local statusEl = scriptsList.chatStatus
            local excerpt = tostring(m.message or "")
            if #excerpt > 60 then excerpt = excerpt:sub(1, 60) .. "..." end
            local idPart = ""
            if type(m.id) == "number" then idPart = " (#" .. tostring(m.id) .. ")" end
            local sug = {
                id = "SB-" .. tostring(os.time()) .. "-" .. tostring(math.random(100, 999)),
                category = "Reportar error",
                text = "Chat: @" .. tostring(m.username or "?") .. idPart .. ": " .. excerpt,
                date = os.date("%d/%m/%Y %H:%M"),
                status = "PENDIENTE",
            }
            local res = sendSuggestionToDiscord(sug)
            if res.delivered then
                sug.status = "ENVIADA"
                if statusEl then statusEl.Text = T("chat_reported") end
            else
                sug.status = "PENDIENTE"
                if statusEl then statusEl.Text = T("chat_report_saved") end
            end
            table.insert(mySuggestions, 1, sug)
            saveSuggestions()
            refreshMySuggestions()
        end)
        table.insert(scriptsList.chatRows, {gui = row, id = m.id})
        if #scriptsList.chatRows > scriptsList.chatMaxRows then
            local old = table.remove(scriptsList.chatRows, 1)
            if old and old.gui then old.gui:Destroy() end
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
        -- v16 (P2-10 / S15): un fallo al cargar ya no es silencio: se
        -- muestra un estado breve. Al cargar bien se borra ese aviso.
        if not data or not data.ok or type(data.messages) ~= "table" then
            if scriptsList.chatStatus then
                scriptsList.chatStatus.Text = T("chat_load_error")
            end
            return
        end
        if scriptsList.chatStatus and scriptsList.chatStatus.Text == T("chat_load_error") then
            scriptsList.chatStatus.Text = ""
        end
        -- P2-9 / P3-10: los fijados se agregan primero (suben arriba por
        -- LayoutOrder -1). Dedupe del eco local: por id devuelto en el
        -- envio (chatSeenIds) o, sin id, por texto+autor (chatEchoPending).
        -- En ambos casos se avanza chatLastId para no re-agregarlo.
        -- (startLast se congela al entrar: al agregar un fijado con id
        -- alto, un mensaje normal con id menor del MISMO lote no se
        -- debe saltar por haber avanzado chatLastId a mitad del lote.)
        local startLast = scriptsList.chatLastId
        for pass = 1, 2 do
            for _, m in ipairs(data.messages) do
                if type(m) == "table" and type(m.id) == "number" then
                    local wantPinned = (pass == 1)
                    local isPinned = m.pinned == true
                    if isPinned == wantPinned then
                        if scriptsList.chatSeenIds[m.id] then
                            if m.id > scriptsList.chatLastId then
                                scriptsList.chatLastId = m.id
                            end
                        elseif scriptsList.chatEchoPending and m.username == scriptsList.chatEchoPending.username and m.message == scriptsList.chatEchoPending.message then
                            scriptsList.chatEchoPending = nil
                            if m.id > scriptsList.chatLastId then
                                scriptsList.chatLastId = m.id
                            end
                        elseif m.id > startLast then
                            if m.id > scriptsList.chatLastId then
                                scriptsList.chatLastId = m.id
                            end
                            scriptsList.chatAddMsg(m)
                        end
                    end
                end
            end
        end
    end

    -- Envia el texto de la caja al servidor (max 200 caracteres).
    -- v16 (P2-10 / S13, S15): vacio -> "escribe algo primero"; recorte
    -- a 200 -> se avisa "máx. 200 caracteres" (el aviso se queda aunque
    -- el envio salga bien, para que el usuario lo vea); 429 / limite ->
    -- "espera unos segundos". v16 (P2-9 / S14): al enviar bien, el
    -- mensaje aparece DE INMEDIATO (eco local) sin esperar al sondeo
    -- de 5s; el sondeo no lo duplica (dedupe por id o texto+autor).
    scriptsList.chatSend = function()
        local boxEl = scriptsList.chatBox
        local statusEl = scriptsList.chatStatus
        if not boxEl or not scriptsList.hubApi then return end
        local text = tostring(boxEl.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if text == "" then
            if statusEl then statusEl.Text = T("chat_write_first") end
            return
        end
        local truncated = false
        if #text > scriptsList.chatMaxChars then
            text = string.sub(text, 1, scriptsList.chatMaxChars)
            truncated = true
        end
        if statusEl then statusEl.Text = "" end
        local data = scriptsList.hubApi("chat-send", {
            username = player.Name,
            displayName = player.DisplayName,
            message = text,
        })
        if data and data.ok then
            boxEl.Text = ""
            local echoId = nil
            if data.id ~= nil then
                echoId = tonumber(data.id)
            end
            if echoId then
                scriptsList.chatSeenIds[echoId] = true
                if echoId > scriptsList.chatLastId then
                    scriptsList.chatLastId = echoId
                end
            else
                scriptsList.chatEchoPending = {username = player.Name, message = text}
            end
            scriptsList.chatAddMsg({id = echoId, username = player.Name, displayName = player.DisplayName, message = text})
            if statusEl then
                if truncated then
                    statusEl.Text = T("chat_too_long")
                else
                    statusEl.Text = T("chat_sent")
                end
            end
        else
            if statusEl then
                local err = ""
                if data and type(data.error) == "string" then err = data.error:lower() end
                if scriptsList.hubApiLastStatus == 429 or err:find("429") or err:find("rate") or err:find("limit") or err:find("límite") or err:find("limite") then
                    statusEl.Text = T("chat_wait")
                else
                    statusEl.Text = T("chat_error")
                end
            end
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
    currentView = view
    -- v16 (P3-9): registra las secciones usadas (para el logro
    -- "Explorador total"); solo se guarda la primera vez por seccion.
    if type(userData.views) ~= "table" then
        userData.views = {}
    end
    if not userData.views[view] then
        userData.views[view] = true
        saveUserData()
    end
    for n, b in pairs(navBtns) do
        if n == view then
            b.BackgroundColor3 = Color3.fromRGB(60, 140, 255)
            b.TextColor3 = Color3.fromRGB(255, 255, 255)
            b.Text = "★ " .. T("nav_" .. string.lower(n))
        else
            b.BackgroundColor3 = Color3.fromRGB(18, 32, 64)
            b.TextColor3 = Color3.fromRGB(200, 220, 255)
            b.Text = T("nav_" .. string.lower(n))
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
    if scriptsList.achPopup then
        scriptsList.achPopup.Visible = false
    end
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
        searchFrame.Visible = true -- v16 (P2-3): buscador tambien en Favoritos, sin borrar el texto al entrar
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
        -- v16 (P2-11 / S16): al abrir Sugerencias se reintentan las
        -- PENDIENTES sin esperar a cerrar y volver a abrir el hub.
        task.spawn(function()
            task.wait(2)
            if scriptsList.retryPendingSuggestions then
                pcall(scriptsList.retryPendingSuggestions)
            end
        end)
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
    -- Animacion suave al cambiar de vista (P2-14): el panel que entra
    -- se desliza 6px hacia arriba en 0.15s. El cambio de color de los
    -- botones de navegacion se queda igual. El tween anterior se
    -- cancela para que dos cambios rapidos no peleen.
    do
        local incoming = nil
        if view == "Inicio" then
            incoming = homePanel
        elseif view == "Scripts" or view == "Favoritos" or view == "Juegos" then
            incoming = listScroll
        elseif view == "Sugerencias" then
            incoming = suggPanel
        elseif view == "Info" then
            incoming = infoPanel
        elseif view == "Chat" then
            incoming = scriptsList.chatPanel
        end
        if incoming then
            if scriptsList.viewTween then
                pcall(function() scriptsList.viewTween:Cancel() end)
            end
            -- Desliza 6px hacia arriba en 0.15s. El guarda type() es
            -- para el mock de pruebas (ahi Position no es numerica);
            -- en Roblox los offsets siempre son numeros.
            local target = incoming.Position
            local yOff = target and target.Y and target.Y.Offset
            if type(yOff) == "number" then
                incoming.Position = UDim2.new(target.X.Scale, target.X.Offset, target.Y.Scale, yOff + 6)
                local tw = TweenService:Create(incoming, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = target})
                scriptsList.viewTween = tw
                tw:Play()
            end
        end
    end
    -- v16: las dos filas de filtros solo se ven en las vistas de lista.
    local showFilters = (view == "Scripts" or view == "Juegos" or view == "Favoritos")
    if scriptsList.catStrip then
        scriptsList.catStrip.Visible = showFilters
    end
    if scriptsList.indStrip then
        scriptsList.indStrip.Visible = showFilters
    end
    refreshList()
end

-- Crea la fila de UN script o juego (misma fila para las dos listas:
-- icono (letra o logo), nombre, descripcion, etiqueta SIN KEY, boton Ejecutar y
-- estrella de favorito). Se guarda como campo de scriptsList para no
-- gastar un local del chunk principal (limite 200 de Lua). El boton
-- Ejecutar corre el loadstring de info.url igual en los dos casos y
-- suma la ejecucion al contador (local y global, para RECOMENDADO).
-- Fila de 100px en 3 ZONAS separadas (nada comparte zona, nada se tapa):
--   zona 1 (y 8..26): nombre (x 52..349) + nada mas ahi;
--   zona 2 (y 30..76): descripcion (x 52..310, 3 lineas, TextSize 13)
--     + Ejecutar y favorito centrados (y 37..63), con 8px de hueco
--     entre descripcion y Ejecutar;
--   zona 3 (y 80..96): etiquetas SIN KEY (x 52..114), NUEVO (x 118..152)
--     y RECOMENDADO (x 118 o 156, segun lleve NUEVO o no), y Reportar
--     a la derecha. La lista tiene 122px de alto y hace scroll (v16: las dos filas de filtros ocupan 48px arriba).
-- La descripcion ocupa 3 lineas: las descripciones largas (85 caracteres,
-- ej. Robar con brazos de arana) se cortaban con la fila de 84px, por
-- eso la fila subio a 100px y las etiquetas bajaron a y=80.
scriptsList.makeRow = function(info)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 100)
    row.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    row.BorderSizePixel = 0
    row.Parent = listScroll

    local rowCorner = Instance.new("UICorner")
    rowCorner.CornerRadius = UDim.new(0, 10)
    rowCorner.Parent = row

    local rowStroke = Instance.new("UIStroke")
    rowStroke.Color = Color3.fromRGB(255, 255, 255)
    rowStroke.Thickness = 1
    rowStroke.Transparency = 0.5
    rowStroke.Parent = row

    local icon = Instance.new("TextLabel")
    icon.TextStrokeTransparency = 1
    icon.Size = UDim2.new(0, 36, 0, 36)
    icon.Position = UDim2.new(0, 8, 0, 8)
    icon.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    icon.BorderSizePixel = 0
    icon.Font = Enum.Font.GothamBold
    icon.TextSize = 18
    icon.TextColor3 = Color3.fromRGB(255, 255, 255)
    -- v16 (P3-1): letra elegante (primera letra del nombre) sobre la
    -- casilla oscura 36x36; si ROW_ICONS trae un assetId para esta fila,
    -- la imagen lo cubre (ScaleType Fit, mismo marco 36x36).
    icon.Text = string.upper(string.sub(info.name, 1, 1))
    icon.Parent = row

    local iconCorner = Instance.new("UICorner")
    iconCorner.CornerRadius = UDim.new(0, 8)
    iconCorner.Parent = icon

    local iconImg = Instance.new("ImageLabel")
    iconImg.Size = UDim2.new(0, 36, 0, 36)
    iconImg.Position = UDim2.new(0, 8, 0, 8)
    iconImg.BackgroundTransparency = 1
    iconImg.BorderSizePixel = 0
    iconImg.ScaleType = Enum.ScaleType.Fit
    iconImg.Image = ""
    iconImg.Visible = false
    iconImg.Parent = row

    local iconImgCorner = Instance.new("UICorner")
    iconImgCorner.CornerRadius = UDim.new(0, 8)
    iconImgCorner.Parent = iconImg

    local iconAsset = scriptsList.ROW_ICONS and scriptsList.ROW_ICONS[info.name] or nil
    if iconAsset then
        icon.Text = ""
        iconImg.Image = iconAsset
        iconImg.Visible = true
    end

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
        keyBadge.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        keyBadge.TextColor3 = Color3.fromRGB(0, 0, 0)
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
    runBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    runBtn.BorderSizePixel = 0
    runBtn.Font = Enum.Font.GothamBold
    runBtn.TextSize = 11
    runBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
    runBtn.Text = T("btn_run")
    runBtn.Parent = row

    local runCorner = Instance.new("UICorner")
    runCorner.CornerRadius = UDim.new(0, 8)
    runCorner.Parent = runBtn

    local favBtn = Instance.new("TextButton")
    favBtn.TextStrokeTransparency = 1
    favBtn.Size = UDim2.new(0, 26, 0, 26)
    favBtn.Position = UDim2.new(1, -34, 0, 37)
    favBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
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
    reportBtn.BackgroundColor3 = Color3.fromRGB(75, 75, 75)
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
        local sug = {
            id = "SB-" .. tostring(os.time()) .. "-" .. tostring(math.random(100, 999)),
            category = "Reportar error",
            text = T("report_text") .. info.name,
            date = os.date("%d/%m/%Y %H:%M"),
            status = "PENDIENTE",
        }
        -- v16 (P2-11 / S17): "Reportado" SOLO con entrega confirmada
        -- (delivered=true). Sin entrega queda PENDIENTE, el boton dice
        -- "Guardado…" y sigue activo para reintentarlo (mismo id: el
        -- servidor no duplica la entrega). El reintento automatico
        -- (cada 60s / al abrir Sugerencias) tambien lo cubre.
        local res = sendSuggestionToDiscord(sug)
        if res.delivered then
            sug.status = "ENVIADA"
        else
            sug.status = "PENDIENTE"
        end
        table.insert(mySuggestions, 1, sug)
        saveSuggestions()
        refreshMySuggestions()
        if res.delivered then
            scriptsList.reported[info.name] = true
            reportBtn.Text = T("report_done")
            reportBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
            reportBtn.Active = false
        else
            reportBtn.Text = T("report_saved")
        end
    end)

    runBtn.MouseButton1Click:Connect(function()
        if info.url then
            -- Script externo (Chilli Hub, Zeroin Hub, etc.): corre su
            -- loadstring y abre su propio menu. No se apaga con Detener
            -- porque ya abrio su hub. El boton muestra "Abierto" para
            -- que se vea que ya se ejecuto.
            -- Seguridad (auditoria 2026-12-04): solo se ejecuta si la URL
            -- es de un host autorizado Y el codigo descargado compila
            -- como Lua. Si no, no se ejecuta nada y el boton no cambia.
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
                scriptsList.opened[info.name] = true
                onScriptExecuted(info.name)
                runBtn.Text = T("btn_open")
                runBtn.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
            else
                -- v16 (P1-7): error visible en el boton (antes fallaba en
                -- silencio). El contador NO sube: onScriptExecuted solo
                -- se llama con exito. Vuelve a "Ejecutar" a los 2s, salvo
                -- que ya se haya abierto en ese tiempo.
                runBtn.Text = T("btn_error")
                runBtn.BackgroundColor3 = Color3.fromRGB(120, 120, 120)
                runBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                task.delay(2, function()
                    if not scriptsList.opened[info.name] then
                        runBtn.Text = T("btn_run")
                        runBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                        runBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
                    end
                end)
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

    scriptsList.rowLabels[info.name] = {name = nameLabel, desc = descLabel, run = runBtn, key = keyBadge, report = reportBtn, info = info, icon = icon, iconImg = iconImg}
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

-- Etiqueta RECOMENDADO: la lleva el script con mas ejecuciones entre
-- TODOS los usuarios (tabla script_stats en Supabase, se lee cada
-- 30s junto a EN LINEA). REGLA (Brandon 2026-12-03): SOLO para
-- Scripts (Steal an Egg): el lider se busca solo entre scriptsList y
-- la etiqueta nunca se dibuja en un juego de scriptsList.games, por
-- muchas ejecuciones que tenga. Solo se muestra si el lider tiene
-- executions > 0; si la tabla esta vacia o la lectura falla, no hay
-- etiqueta (nunca se inventa una). Puede ir junto con NUEVO en el
-- mismo script. Va en la zona 3 (fila de etiquetas, abajo), a la derecha
-- de SIN KEY (y de NUEVO si el script tambien la lleva): pastilla negra,
-- texto blanco en negrita, con borde blanco (distinta a la pastilla
-- blanca de NUEVO). Se dibuja con una funcion guardada en
-- scriptsList para que el bloque de presencia la pueda actualizar
-- cuando llegue el lider (las filas se crean una sola vez al cargar).
scriptsList.applyRecommended = function()
    local name = scriptsList.recommendedName
    if scriptsList._recBadge and scriptsList._recName == name then
        return
    end
    if scriptsList._recBadge then
        pcall(function() scriptsList._recBadge:Destroy() end)
        scriptsList._recBadge = nil
        scriptsList._recName = nil
    end
    if not name then
        return
    end
    -- Segunda barrera: aunque recommendedName trajera un juego (dato
    -- viejo o un cambio futuro), la etiqueta NUNCA se dibuja en una
    -- fila que no sea de scriptsList (Steal an Egg). RECOMENDADO es
    -- solo para Scripts (Brandon 2026-12-03).
    local isScript = false
    for _, info in ipairs(scriptsList) do
        if info.name == name then
            isScript = true
            break
        end
    end
    if not isScript then
        return
    end
    local row = rowFrames[name]
    if not row then
        return
    end
    local recBadge = Instance.new("TextLabel")
    recBadge.TextStrokeTransparency = 1
    recBadge.Size = UDim2.new(0, 78, 0, 16)
    -- A la derecha de SIN KEY (x=118); si el script tambien lleva NUEVO
    -- (x=118..152), se corre a x=156 para no taparla. Antes estaba en
    -- (1,-228, 0, 28), encima del texto de la descripcion.
    local recIsNew = false
    for _, list in ipairs({scriptsList, scriptsList.games}) do
        for _, info in ipairs(list) do
            if info.name == name then
                recIsNew = info.isNew == true
            end
        end
    end
    recBadge.Position = UDim2.new(0, recIsNew and 156 or 118, 0, 80)
    recBadge.BorderSizePixel = 0
    recBadge.Font = Enum.Font.GothamBold
    recBadge.TextSize = 9
    recBadge.Text = T("badge_rec")
    recBadge.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    recBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
    recBadge.Parent = row

    local recCorner = Instance.new("UICorner")
    recCorner.CornerRadius = UDim.new(0, 8)
    recCorner.Parent = recBadge

    local recStroke = Instance.new("UIStroke")
    recStroke.Color = Color3.fromRGB(255, 255, 255)
    recStroke.Thickness = 1
    recStroke.Transparency = 0.3
    recStroke.Parent = recBadge

    scriptsList._recBadge = recBadge
    scriptsList._recName = name
end
scriptsList.applyRecommended()

-- Restablecer mis datos (panel del propietario): borra el archivo y reinicia todo
-- (incluye la contrasena del propietario: habria que crearla de nuevo)
resetBtn.MouseButton1Click:Connect(function()
    -- v16 (P2-7/P2-17): borra el archivo por UserId; el viejo
    -- userdata.json solo se borra si es de este usuario (nunca el de
    -- otra cuenta). Tambien se borra el archivo local de sugerencias.
    pcall(function() delfile(scriptsList.userDataPath or DATA_FILE) end)
    pcall(function()
        local ok, content = pcall(function() return readfile(DATA_FILE) end)
        if ok and content and content ~= "" then
            local ok2, data = pcall(function() return HttpService:JSONDecode(content) end)
            if ok2 and type(data) == "table" and data.userId == player.UserId then
                delfile(DATA_FILE)
            end
        end
    end)
    pcall(function() delfile(SUGGESTION_FILE) end)
    mySuggestions = {}
    userData.firstUse = os.time()
    userData.executed = 0
    userData.ownerPassHash = nil
    userData.key = nil
    userData.keyFirstUse = nil
    userData.keyRemaining = nil
    userData.keyValidatedAt = nil
    userData.keyPermanent = false
    userData.counted = false
    userData.counts = {}
    userData.views = {}
    userData.theme = "clasico"
    userData.lang = "es"
    for name, _ in pairs(favorites) do
        favorites[name] = nil
    end
    for _, fb in pairs(favBtns) do
        fb.Text = "☆"
    end
    saveUserData()
    refreshMySuggestions()
    updateHome()
    if scriptsList.applyTheme then
        pcall(scriptsList.applyTheme)
    end
    if scriptsList.applyLang then
        pcall(scriptsList.applyLang)
    end
    ownerPanel.Visible = true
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

-- Ver todas (Inicio): va a Info (ahi vive el changelog completo).
if scriptsList.homeViewAllBtn then
    scriptsList.homeViewAllBtn.MouseButton1Click:Connect(function()
        scriptsList.flashBtn(scriptsList.homeViewAllBtn)
        setView("Info")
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
-- Pantalla de la key como funcion (v16): se abre al cargar si la key no
-- es valida, se vuelve a abrir con el boton flotante si se cerro con la
-- X, y se vuelve a abrir sola si la key vence a mitad de la sesion (C1).
-- Al entrar, destruye cualquier pantalla de key vieja para no duplicarla.
scriptsList.showKeyScreen = function()
    main.Visible = false
    floatBtn.Visible = false
    do
        local oldKeyGui = parent:FindFirstChild("StarBabyKey")
        if oldKeyGui then oldKeyGui:Destroy() end
    end

    local keyGui = Instance.new("ScreenGui")
    keyGui.Name = "StarBabyKey"
    keyGui.ResetOnSpawn = false
    keyGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    keyGui.Parent = parent

    local keyBox = Instance.new("Frame")
    keyBox.Size = UDim2.new(0, 480, 0, 340)
    keyBox.Position = UDim2.new(0.5, -240, 0.5, -170)
    keyBox.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    keyBox.BorderSizePixel = 0
    keyBox.Parent = keyGui
    -- Pixeles enteros (ver ventana main): con escala 0.5 y viewport impar
    -- el centro cae en medio pixel y el texto se ve borroso.
    local vp = workspace and workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
    if vp then
        keyBox.Position = UDim2.new(0, math.floor((vp.X - 480) / 2 + 0.5), 0, math.floor((vp.Y - 340) / 2 + 0.5))
    end

    local keyBoxCorner = Instance.new("UICorner")
    keyBoxCorner.CornerRadius = UDim.new(0, 12)
    keyBoxCorner.Parent = keyBox

    local keyBoxStroke = Instance.new("UIStroke")
    keyBoxStroke.Color = Color3.fromRGB(255, 255, 255)
    keyBoxStroke.Thickness = 2
    keyBoxStroke.Parent = keyBox

    -- Estrellas titilando dentro de la ventana (como en la foto)
    makeStars(keyBox, 8)

    -- Corona y boton X (2026-11-30): como en la foto de referencia.
    -- La X solo cierra esta ventana y deja el boton flotante para
    -- volver a abrirla; el hub sigue bloqueado sin key (S1, v16).
    do
        local crown = Instance.new("TextLabel")
        crown.TextStrokeTransparency = 1
        crown.Size = UDim2.new(0, 44, 0, 44)
        crown.Position = UDim2.new(0, 14, 0, 8)
        crown.BackgroundTransparency = 1
        crown.Font = Enum.Font.GothamBold
        crown.TextSize = 32
        crown.TextColor3 = Color3.fromRGB(255, 255, 255)
        crown.Text = "👑"
        crown.Parent = keyBox

        local xbtn = Instance.new("TextButton")
        xbtn.TextStrokeTransparency = 1
        xbtn.Size = UDim2.new(0, 28, 0, 28)
        xbtn.Position = UDim2.new(1, -38, 0, 10)
        xbtn.BackgroundTransparency = 1
        xbtn.Font = Enum.Font.GothamBold
        xbtn.TextSize = 20
        xbtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        xbtn.Text = "X"
        xbtn.Parent = keyBox
        xbtn.MouseButton1Click:Connect(function()
            keyGui:Destroy()
            floatBtn.Visible = true
        end)
    end

    local keyTitle = Instance.new("TextLabel")
    keyTitle.TextStrokeTransparency = 1
    keyTitle.Size = UDim2.new(1, -20, 0, 32)
    keyTitle.Position = UDim2.new(0, 10, 0, 14)
    keyTitle.BackgroundTransparency = 1
    keyTitle.Font = Enum.Font.GothamBold
    keyTitle.TextSize = 24
    keyTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    keyTitle.Text = "★ STAR BABY SCRIPTS ★"
    keyTitle.Parent = keyBox

    local keySub = Instance.new("TextLabel")
    keySub.TextStrokeTransparency = 1
    keySub.Size = UDim2.new(1, -20, 0, 20)
    keySub.Position = UDim2.new(0, 10, 0, 50)
    keySub.BackgroundTransparency = 1
    keySub.Font = Enum.Font.Gotham
    keySub.TextSize = 13
    keySub.TextColor3 = Color3.fromRGB(200, 200, 200)
    keySub.Text = T("key_sub")
    keySub.Parent = keyBox

    local keyInput = Instance.new("TextBox")
    keyInput.TextStrokeTransparency = 1
    keyInput.Size = UDim2.new(1, -40, 0, 42)
    keyInput.Position = UDim2.new(0, 20, 0, 80)
    keyInput.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    keyInput.Font = Enum.Font.GothamBold
    keyInput.TextSize = 15
    keyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
    keyInput.PlaceholderText = T("key_ph")
    keyInput.PlaceholderColor3 = Color3.fromRGB(180, 180, 180)
    keyInput.Text = ""
    keyInput.ClearTextOnFocus = false
    keyInput.Parent = keyBox

    local keyInputCorner = Instance.new("UICorner")
    keyInputCorner.CornerRadius = UDim.new(0, 6)
    keyInputCorner.Parent = keyInput

    local keyInputStroke = Instance.new("UIStroke")
    keyInputStroke.Color = Color3.fromRGB(255, 255, 255)
    keyInputStroke.Thickness = 1
    keyInputStroke.Parent = keyInput

    local keyEnterBtn = Instance.new("TextButton")
    keyEnterBtn.TextStrokeTransparency = 1
    keyEnterBtn.Size = UDim2.new(1, -40, 0, 48)
    keyEnterBtn.Position = UDim2.new(0, 20, 0, 220)
    keyEnterBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    keyEnterBtn.Font = Enum.Font.GothamBold
    keyEnterBtn.TextSize = 20
    keyEnterBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    keyEnterBtn.Text = T("key_enter")
    keyEnterBtn.Parent = keyBox

    local keyEnterCorner = Instance.new("UICorner")
    keyEnterCorner.CornerRadius = UDim.new(0, 6)
    keyEnterCorner.Parent = keyEnterBtn

    -- Borde blanco brillante del boton ENTRAR (como en la foto)
    do
        local es = Instance.new("UIStroke")
        es.Color = Color3.fromRGB(255, 255, 255)
        es.Thickness = 2
        es.Parent = keyEnterBtn
    end

    local keyStatus = Instance.new("TextLabel")
    keyStatus.TextStrokeTransparency = 1
    keyStatus.Size = UDim2.new(1, -20, 0, 18)
    keyStatus.Position = UDim2.new(0, 10, 0, 128)
    keyStatus.BackgroundTransparency = 1
    keyStatus.Font = Enum.Font.Gotham
    keyStatus.TextSize = 12
    keyStatus.TextColor3 = Color3.fromRGB(255, 255, 255)
    keyStatus.Text = ""
    keyStatus.Parent = keyBox

    -- Boton Discord (2026-11-30): copia la invitacion del servidor nuevo.
    -- Todo en do-block para no sumar locales al chunk principal.
    do
        local DISCORD_URL = "https://discord.gg/UHyqnW2cE7"
        local dbtn = Instance.new("TextButton")
        dbtn.TextStrokeTransparency = 1
        dbtn.Size = UDim2.new(1, -40, 0, 54)
        dbtn.Position = UDim2.new(0, 20, 0, 154)
        dbtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        dbtn.BorderSizePixel = 0
        dbtn.Font = Enum.Font.GothamBold
        dbtn.TextSize = 14
        dbtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        dbtn.Text = ""
        dbtn.Parent = keyBox

        local dbtnCorner = Instance.new("UICorner")
        dbtnCorner.CornerRadius = UDim.new(0, 8)
        dbtnCorner.Parent = dbtn

        local dbtnStroke = Instance.new("UIStroke")
        dbtnStroke.Color = Color3.fromRGB(255, 255, 255)
        dbtnStroke.Thickness = 1
        dbtnStroke.Transparency = 0.5
        dbtnStroke.Parent = dbtn

        local dbtnTitle = Instance.new("TextLabel")
        dbtnTitle.TextStrokeTransparency = 1
        dbtnTitle.Size = UDim2.new(1, -50, 0, 20)
        dbtnTitle.Position = UDim2.new(0, 12, 0, 7)
        dbtnTitle.BackgroundTransparency = 1
        dbtnTitle.Font = Enum.Font.GothamBold
        dbtnTitle.TextSize = 15
        dbtnTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
        dbtnTitle.TextXAlignment = Enum.TextXAlignment.Left
        dbtnTitle.Text = T("key_discord")
        dbtnTitle.Parent = dbtn

        local dbtnSub = Instance.new("TextLabel")
        dbtnSub.TextStrokeTransparency = 1
        dbtnSub.Size = UDim2.new(1, -50, 0, 16)
        dbtnSub.Position = UDim2.new(0, 12, 0, 29)
        dbtnSub.BackgroundTransparency = 1
        dbtnSub.Font = Enum.Font.Gotham
        dbtnSub.TextSize = 11
        dbtnSub.TextColor3 = Color3.fromRGB(180, 180, 180)
        dbtnSub.TextXAlignment = Enum.TextXAlignment.Left
        dbtnSub.Text = T("key_discord_sub")
        dbtnSub.Parent = dbtn

        local dbtnArrow = Instance.new("TextLabel")
        dbtnArrow.TextStrokeTransparency = 1
        dbtnArrow.Size = UDim2.new(0, 24, 0, 24)
        dbtnArrow.Position = UDim2.new(1, -32, 0, 15)
        dbtnArrow.BackgroundTransparency = 1
        dbtnArrow.Font = Enum.Font.GothamBold
        dbtnArrow.TextSize = 20
        dbtnArrow.TextColor3 = Color3.fromRGB(255, 255, 255)
        dbtnArrow.Text = ">"
        dbtnArrow.Parent = dbtn

        dbtn.MouseButton1Click:Connect(function()
            local ok = false
            pcall(function()
                if setclipboard then
                    setclipboard(DISCORD_URL)
                    ok = true
                end
            end)
            if ok then
                dbtnTitle.Text = T("info_copied")
            else
                dbtnTitle.Text = T("info_nocopy")
            end
            task.delay(1.5, function()
                dbtnTitle.Text = T("key_discord")
            end)
        end)
    end

    -- Fila de confianza en pastilla con borde (como en la foto)
    do
        local pill = Instance.new("Frame")
        pill.Size = UDim2.new(1, -40, 0, 30)
        pill.Position = UDim2.new(0, 20, 0, 272)
        pill.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
        pill.BorderSizePixel = 0
        pill.Parent = keyBox

        local pillCorner = Instance.new("UICorner")
        pillCorner.CornerRadius = UDim.new(0, 15)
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
        trust.TextSize = 11
        trust.TextColor3 = Color3.fromRGB(200, 200, 200)
        trust.Text = T("key_trust")
        trust.Parent = pill
    end

    -- Link del Discord con la invitacion en morado (como en la foto)
    do
        local dpre = Instance.new("TextLabel")
        dpre.TextStrokeTransparency = 1
        dpre.Size = UDim2.new(0, 170, 0, 18)
        dpre.Position = UDim2.new(0.5, -170, 0, 308)
        dpre.BackgroundTransparency = 1
        dpre.Font = Enum.Font.Gotham
        dpre.TextSize = 12
        dpre.TextColor3 = Color3.fromRGB(255, 255, 255)
        dpre.TextXAlignment = Enum.TextXAlignment.Right
        dpre.Text = T("key_join")
        dpre.Parent = keyBox

        local dinv = Instance.new("TextLabel")
        dinv.TextStrokeTransparency = 1
        dinv.Size = UDim2.new(0, 170, 0, 18)
        dinv.Position = UDim2.new(0.5, 0, 0, 308)
        dinv.BackgroundTransparency = 1
        dinv.Font = Enum.Font.GothamBold
        dinv.TextSize = 12
        dinv.TextColor3 = Color3.fromRGB(168, 85, 247)
        dinv.TextXAlignment = Enum.TextXAlignment.Left
        dinv.Text = "discord.gg/UHyqnW2cE7"
        dinv.Parent = keyBox
    end

    keyEnterBtn.MouseButton1Click:Connect(function()
        local entered = normalizeKey(keyInput.Text)
        if entered == "" then
            keyStatus.Text = T("key_wrong")
            return
        end
        local ok, remaining, permanent = validateKeyWithServer(entered)
        if ok then
            scriptsList.keyLocked = false
            scriptsList.keyRecheckAt = nil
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
            -- Errores distintos segun lo que diga el servidor (S4, v16):
            -- validateKeyWithServer devuelve false + el motivo. Sin
            -- conexion nunca dice "Key incorrecta".
            local reason = remaining
            if reason == "expired" then
                keyStatus.Text = T("key_err_expired")
            elseif reason == "claimed" then
                keyStatus.Text = T("key_err_claimed")
            elseif reason == "rate_limited" then
                keyStatus.Text = T("key_err_rate")
            elseif reason == "network" or reason == "no_api" then
                keyStatus.Text = T("key_err_offline")
            elseif reason == "db_error" or reason == "bad_input" then
                keyStatus.Text = T("key_err_server")
            else
                keyStatus.Text = T("key_wrong")
            end
        end
    end)
end

if not isKeyValid() then
    scriptsList.showKeyScreen()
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
-- RECOMENDADO). Las filas se crean una sola vez al cargar y refreshList()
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
            -- v16 (P2-6): los scripts con url ya abiertos se quedan en
            -- "Abierto" (scriptsList.opened); el color del texto se
            -- resetea por si el boton estaba mostrando "Error".
            labels.run.TextColor3 = Color3.fromRGB(0, 0, 0)
            if scriptsList.opened and scriptsList.opened[info.name] then
                labels.run.Text = T("btn_open")
                labels.run.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
            elseif running[info.name] then
                labels.run.Text = T("btn_stop")
                labels.run.BackgroundColor3 = Color3.fromRGB(180, 180, 180)
            else
                labels.run.Text = T("btn_run")
                labels.run.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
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
    if scriptsList._recBadge then
        scriptsList._recBadge.Text = T("badge_rec")
    end
end

scriptsList.applyLang = function()
    for n, b in pairs(navBtns) do
        b.Text = T("nav_" .. string.lower(n))
    end
    commSub.Text = T("comm_sub")
    scriptsList.langBtn.Text = string.upper(userData.lang or "es")
    searchBox.PlaceholderText = T("search_ph")
    homeTitle.Text = T("home_title")
    homeSince.Text = T("home_since") .. os.date("%d/%m/%Y", userData.firstUse)
    if scriptsList.eventTag then scriptsList.eventTag.Text = T("admin_tag") end
    if scriptsList.eventDate then scriptsList.eventDate.Text = T("admin_date") end
    if scriptsList.updateEventBanner then scriptsList.updateEventBanner() end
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
    if scriptsList.refreshServerStatus then scriptsList.refreshServerStatus() end
    statusCount.Text = T("info_scripts") .. tostring(#scriptsList)
    if scriptsList.infoVersionLabel then scriptsList.infoVersionLabel.Text = T("info_version") end
    if scriptsList.infoStateLabel then scriptsList.infoStateLabel.Text = T("info_state") end
    if scriptsList.infoScriptsLabel then scriptsList.infoScriptsLabel.Text = T("info_scripts_row") end
    if scriptsList.infoUpdatedLabel then scriptsList.infoUpdatedLabel.Text = T("info_updated") end
    if scriptsList.infoUpdatedValue then scriptsList.infoUpdatedValue.Text = T("info_updated_date") end
    if scriptsList.infoChangelogTitle then scriptsList.infoChangelogTitle.Text = T("info_changelog_t") end
    if scriptsList.infoChangelogText then scriptsList.infoChangelogText.Text = T("info_changelog") end
    if scriptsList.infoFaqTitle then scriptsList.infoFaqTitle.Text = T("info_faq_t") end
    if scriptsList.infoFaqText then scriptsList.infoFaqText.Text = string.format(T("info_faq"), HUB_VERSION) end
    if scriptsList.ownerBtn then scriptsList.ownerBtn.Text = T("info_owner") end
    if scriptsList.ownerStatus then scriptsList.ownerStatus.Text = "" end
    if scriptsList.homeIdCopyBtn then scriptsList.homeIdCopyBtn.Text = T("copy_id") end
    if scriptsList.homeRenewBtn then scriptsList.homeRenewBtn.Text = T("home_renew") end
    if scriptsList.homeViewAllBtn then scriptsList.homeViewAllBtn.Text = T("home_view_all") end
    if scriptsList.homeWelcome then scriptsList.homeWelcome.Text = T("home_welcome") end
    if scriptsList.homeKeyCap then scriptsList.homeKeyCap.Text = T("home_key_cap") end
    if scriptsList.homeNewsTitle then scriptsList.homeNewsTitle.Text = T("home_news") end
    if scriptsList.homeNewsItem then scriptsList.homeNewsItem.Text = T("home_news_t") end
    if scriptsList.homeNewsBadge then scriptsList.homeNewsBadge.Text = T("badge_new") end
    if scriptsList.homeNewsDate then scriptsList.homeNewsDate.Text = T("info_updated_date") end
    if scriptsList.homeNewsText then scriptsList.homeNewsText.Text = T("info_changelog") end
    if scriptsList.homeEventsTitle then scriptsList.homeEventsTitle.Text = T("home_events") end
    resetBtn.Text = T("reset_data")
    if scriptsList.refreshOnline then scriptsList.refreshOnline() end
    if scriptsList.refreshKey then scriptsList.refreshKey() end
    if scriptsList.retextRows then scriptsList.retextRows() end
    if scriptsList.retextFilters then scriptsList.retextFilters() end
    if scriptsList.retextTheme then scriptsList.retextTheme() end
    if scriptsList.refreshAchievements then pcall(scriptsList.refreshAchievements) end
    setView(currentView)
    refreshList()
end

-- ============ v16 (Worker C): FILTROS, TEMA, LOGROS ============
-- Todas las funciones nuevas viven en scriptsList (0 locales nuevos
-- del chunk). Se construyen una sola vez antes del primer setView.

-- Aplica el tema gris/blanco elegido a las superficies principales.
-- Cubre: marco, barra lateral, paneles (Inicio/Sugerencias/Info/Chat),
-- barra de estado, buscador, filas y popup de logros. NO cubre: botones
-- de navegacion, botones Ejecutar/Favorito/Reportar, insignias, textos
-- ni bordes (siguen con sus colores fijos en el codigo).
scriptsList.applyTheme = function()
    local name = userData.theme or "clasico"
    local presets = scriptsList.THEME.presets
    local p = presets[name] or presets.clasico
    local function rgb(v)
        return Color3.fromRGB(v[1], v[2], v[3])
    end
    main.BackgroundColor3 = rgb(p.main)
    sidebar.BackgroundColor3 = rgb(p.sidebar)
    homePanel.BackgroundColor3 = rgb(p.panel)
    suggPanel.BackgroundColor3 = rgb(p.panel)
    infoPanel.BackgroundColor3 = rgb(p.panel)
    if scriptsList.chatPanel then
        scriptsList.chatPanel.BackgroundColor3 = rgb(p.panel)
    end
    statusBar.BackgroundColor3 = rgb(p.panel)
    searchFrame.BackgroundColor3 = rgb(p.surface)
    for _, row in pairs(rowFrames) do
        row.BackgroundColor3 = rgb(p.row)
    end
    if scriptsList.achPopup then
        scriptsList.achPopup.BackgroundColor3 = rgb(p.panel)
    end
end

-- Crea las dos filas de filtros (chips) sobre la lista. Fila 1:
-- categorias; fila 2: filtros independientes. Las dos se combinan con
-- la busqueda de texto (las tres se aplican a la vez en refreshList).
scriptsList.buildFilters = function()
    if scriptsList.catStrip then
        return
    end
    local function makeStrip(y)
        local s = Instance.new("ScrollingFrame")
        s.Size = UDim2.new(1, -28, 0, 22)
        s.Position = UDim2.new(0, 14, 0, y)
        s.BackgroundTransparency = 1
        s.BorderSizePixel = 0
        s.ScrollBarThickness = 3
        s.ScrollingDirection = Enum.ScrollingDirection.X
        s.CanvasSize = UDim2.new(0, 0, 0, 0)
        s.AutomaticCanvasSize = Enum.AutomaticSize.X
        s.Visible = false
        s.Parent = content
        local layout = Instance.new("UIListLayout")
        layout.FillDirection = Enum.FillDirection.Horizontal
        layout.Padding = UDim.new(0, 4)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = s
        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 0)
        pad.PaddingBottom = UDim.new(0, 0)
        pad.PaddingLeft = UDim.new(0, 2)
        pad.PaddingRight = UDim.new(0, 2)
        pad.Parent = s
        return s
    end
    local function makeChip(parent, labelKey, value, isCat, order)
        local b = Instance.new("TextButton")
        b.TextStrokeTransparency = 1
        b.Size = UDim2.new(0, 18 + 7 * #T(labelKey), 0, 22)
        b.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        b.BorderSizePixel = 0
        b.Font = Enum.Font.GothamBold
        b.TextSize = 10
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.Text = T(labelKey)
        b.LayoutOrder = order
        b.Parent = parent
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 8)
        c.Parent = b
        b.MouseButton1Click:Connect(function()
            if isCat then
                scriptsList.catFilter = value
            else
                scriptsList.indFilter = value
            end
            scriptsList.paintFilters()
            refreshList()
        end)
        return b
    end
    scriptsList.catStrip = makeStrip(80)
    scriptsList.indStrip = makeStrip(104)
    scriptsList.catChips = {}
    for i, cat in ipairs(scriptsList.CATEGORIES) do
        local key = "cat_" .. string.lower(cat)
        table.insert(scriptsList.catChips, {btn = makeChip(scriptsList.catStrip, key, cat, true, i), key = key, value = cat})
    end
    scriptsList.indChips = {}
    for i, ind in ipairs(scriptsList.IND_FILTERS) do
        local key = "ind_" .. string.lower(ind)
        table.insert(scriptsList.indChips, {btn = makeChip(scriptsList.indStrip, key, ind, false, i), key = key, value = ind})
    end
    scriptsList.paintFilters()
end

-- Pinta el chip activo de blanco (los demas gris oscuro).
scriptsList.paintFilters = function()
    local function paint(list, current)
        for _, chip in ipairs(list) do
            if chip.value == current then
                chip.btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                chip.btn.TextColor3 = Color3.fromRGB(0, 0, 0)
            else
                chip.btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
                chip.btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
        end
    end
    if scriptsList.catChips then
        paint(scriptsList.catChips, scriptsList.catFilter or "Todos")
    end
    if scriptsList.indChips then
        paint(scriptsList.indChips, scriptsList.indFilter or "Todos")
    end
end

-- Re-escribe los textos de los chips al cambiar de idioma.
scriptsList.retextFilters = function()
    local function retext(list)
        for _, chip in ipairs(list) do
            local label = T(chip.key)
            chip.btn.Text = label
            chip.btn.Size = UDim2.new(0, 18 + 7 * #label, 0, 22)
        end
    end
    if scriptsList.catChips then
        retext(scriptsList.catChips)
    end
    if scriptsList.indChips then
        retext(scriptsList.indChips)
    end
end

-- Logros locales (P3-9): progreso solo con conteos reales de userdata
-- (ejecuciones, favoritos, secciones visitadas). Nada inventado.
scriptsList.ACH_DEFS = {
    {key = "ach_1", goal = 1},
    {key = "ach_2", goal = 10},
    {key = "ach_3", goal = 50},
    {key = "ach_4", goal = 1},
    {key = "ach_5", goal = 5},
    {key = "ach_6", goal = 7},
}

scriptsList.refreshAchievements = function()
    local execs = userData.executed or 0
    local favs = favoritesCount()
    local seen = 0
    if type(userData.views) == "table" then
        for _, v in pairs(userData.views) do
            if v then
                seen = seen + 1
            end
        end
    end
    local cur = {execs, execs, execs, favs, favs, seen}
    local done = 0
    for i, def in ipairs(scriptsList.ACH_DEFS) do
        local n = math.min(cur[i] or 0, def.goal)
        if (cur[i] or 0) >= def.goal then
            done = done + 1
        end
        if scriptsList.achRows and scriptsList.achRows[i] then
            local r = scriptsList.achRows[i]
            r.name.Text = T(def.key)
            r.prog.Text = tostring(n) .. "/" .. tostring(def.goal) .. (((cur[i] or 0) >= def.goal) and " ★" or "")
        end
    end
    if scriptsList.homeAchValue then
        scriptsList.homeAchValue.Text = tostring(done) .. "/6"
        local cap = scriptsList.homeAchValue.Parent:FindFirstChild("Caption")
        if cap then
            cap.Text = T("home_ach")
        end
    end
    if scriptsList.achTitle then
        scriptsList.achTitle.Text = T("ach_title")
    end
end

scriptsList.buildAchievements = function()
    if scriptsList.achPopup then
        return
    end
    local popup = Instance.new("Frame")
    popup.Size = UDim2.new(1, -28, 0, 200)
    popup.Position = UDim2.new(0, 14, 0, 52)
    popup.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    popup.BorderSizePixel = 0
    popup.Visible = false
    popup.Parent = content
    local pc = Instance.new("UICorner")
    pc.CornerRadius = UDim.new(0, 10)
    pc.Parent = popup
    local ps = Instance.new("UIStroke")
    ps.Color = Color3.fromRGB(255, 255, 255)
    ps.Thickness = 1
    ps.Transparency = 0.7
    ps.Parent = popup
    local title = Instance.new("TextLabel")
    title.TextStrokeTransparency = 1
    title.Size = UDim2.new(1, -50, 0, 16)
    title.Position = UDim2.new(0, 12, 0, 12)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = T("ach_title")
    title.Parent = popup
    scriptsList.achTitle = title
    local closeBtn = Instance.new("TextButton")
    closeBtn.TextStrokeTransparency = 1
    closeBtn.Size = UDim2.new(0, 20, 0, 20)
    closeBtn.Position = UDim2.new(1, -32, 0, 8)
    closeBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    closeBtn.BorderSizePixel = 0
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 12
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Text = "X"
    closeBtn.Parent = popup
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 8)
    cc.Parent = closeBtn
    closeBtn.MouseButton1Click:Connect(function()
        popup.Visible = false
    end)
    scriptsList.achRows = {}
    for i = 1, 6 do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -24, 0, 22)
        row.Position = UDim2.new(0, 12, 0, 36 + (i - 1) * 25)
        row.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        row.BorderSizePixel = 0
        row.Parent = popup
        local rc = Instance.new("UICorner")
        rc.CornerRadius = UDim.new(0, 8)
        rc.Parent = row
        local name = Instance.new("TextLabel")
        name.TextStrokeTransparency = 1
        name.Size = UDim2.new(1, -90, 0, 22)
        name.Position = UDim2.new(0, 10, 0, 0)
        name.BackgroundTransparency = 1
        name.Font = Enum.Font.Gotham
        name.TextSize = 12
        name.TextColor3 = Color3.fromRGB(255, 255, 255)
        name.TextXAlignment = Enum.TextXAlignment.Left
        name.Text = T("ach_" .. tostring(i))
        name.Parent = row
        local prog = Instance.new("TextLabel")
        prog.TextStrokeTransparency = 1
        prog.Size = UDim2.new(0, 70, 0, 22)
        prog.Position = UDim2.new(1, -80, 0, 0)
        prog.BackgroundTransparency = 1
        prog.Font = Enum.Font.GothamBold
        prog.TextSize = 12
        prog.TextColor3 = Color3.fromRGB(255, 255, 255)
        prog.TextXAlignment = Enum.TextXAlignment.Right
        prog.Text = "0"
        prog.Parent = row
        table.insert(scriptsList.achRows, {name = name, prog = prog})
    end
    scriptsList.achPopup = popup
    -- Boton invisible sobre la caja LOGROS de Inicio para abrir el popup.
    local achBox = scriptsList.homeAchValue and scriptsList.homeAchValue.Parent or nil
    if achBox then
        local openBtn = Instance.new("TextButton")
        openBtn.Size = achBox.Size
        openBtn.Position = achBox.Position
        openBtn.BackgroundTransparency = 1
        openBtn.Text = ""
        openBtn.Parent = homePanel
        openBtn.MouseButton1Click:Connect(function()
            scriptsList.refreshAchievements()
            popup.Visible = true
        end)
    end
    scriptsList.refreshAchievements()
end

-- Selector de tema en Info (arriba a la derecha, junto al titulo).
-- Cambia entre Clásico / Gris / Suave y guarda la eleccion en userdata.
scriptsList.buildThemeSwitcher = function()
    if scriptsList.themeBtn then
        return
    end
    local b = Instance.new("TextButton")
    b.TextStrokeTransparency = 1
    b.Size = UDim2.new(0, 110, 0, 18)
    b.Position = UDim2.new(1, -122, 0, 12)
    b.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = T("theme_label") .. ": " .. T("theme_" .. (userData.theme or "clasico"))
    b.Parent = infoPanel
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = b
    b.MouseButton1Click:Connect(function()
        local order = scriptsList.THEME.order
        local cur = userData.theme or "clasico"
        local nextName = order[1]
        for i, name in ipairs(order) do
            if name == cur then
                nextName = order[(i % #order) + 1]
                break
            end
        end
        userData.theme = nextName
        saveUserData()
        scriptsList.applyTheme()
        scriptsList.retextTheme()
    end)
    scriptsList.themeBtn = b
end

scriptsList.retextTheme = function()
    if scriptsList.themeBtn then
        scriptsList.themeBtn.Text = T("theme_label") .. ": " .. T("theme_" .. (userData.theme or "clasico"))
    end
end

-- v16 (Worker C): se construyen una sola vez (con guardas: si ya
-- existen, no se duplican) y se aplica el tema guardado.
scriptsList.buildFilters()
scriptsList.buildAchievements()
scriptsList.buildThemeSwitcher()
if scriptsList.applyTheme then
    pcall(scriptsList.applyTheme)
end

setView("Inicio")

-- Reintenta las sugerencias PENDIENTES (v16, P2-11 / S16): solo se
-- marca ENVIADA con entrega confirmada (delivered=true, P1-3). El
-- mismo id se reintenta sin duplicar la entrega en Discord. Devuelve
-- cuantas se entregaron en esta pasada. Campo de scriptsList para que
-- setView (al abrir Sugerencias) tambien pueda llamarlo.
scriptsList.retryPendingSuggestions = function()
    local deliveredCount = 0
    local changed = false
    for _, sug in ipairs(mySuggestions) do
        if sug.status == "PENDIENTE" then
            local res = sendSuggestionToDiscord(sug)
            if res.delivered then
                sug.status = "ENVIADA"
                changed = true
                deliveredCount = deliveredCount + 1
            end
        end
    end
    if changed then
        saveSuggestions()
        refreshMySuggestions()
    end
    return deliveredCount
end

-- Al abrir el hub: muestra mis sugerencias guardadas y reintenta enviar
-- las que quedaron PENDIENTES.
refreshMySuggestions()
task.spawn(function()
    task.wait(2)
    pcall(scriptsList.retryPendingSuggestions)
end)

-- v16 (P2-11 / S16): reintento mientras el hub sigue abierto, cada 60s,
-- sin esperar a cerrar y volver a abrir. Se detiene al cerrar el hub
-- (suggPanel ya no tiene Parent).
task.spawn(function()
    while suggPanel.Parent do
        task.wait(60)
        if scriptsList.retryPendingSuggestions then
            pcall(scriptsList.retryPendingSuggestions)
        end
    end
end)

print("STAR BABY SCRIPTS Hub v16 cargado.")
