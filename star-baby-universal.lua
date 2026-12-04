-- ============================================================================
--  STAR BABY UNIVERSAL  (v1)
--  Un solo script para TODOS los juegos: detecta en que juego estas
--  (cada juego tiene su PlaceId) y ejecuta solo el script de ese juego.
--  SIN KEY: no pide key en ningun juego.
--
--  COMO SE USA (Delta):
--    1. Entra a CUALQUIER juego de Roblox.
--    2. Pega este script en Delta y dale a Execute.
--    3. El script correcto se abre solo.
--
--  QUE CARGA EN CADA JUEGO:
--    * Steal an Egg -> Chilli Hub (directo, sin key).
--      El hub completo con sus 8 scripts sigue existiendo aparte
--      (ese si pide key); este loader carga el Chilli directo para
--      que no pida nada. Si Brandon quiere que en Steal an Egg cargue
--      el hub en vez del Chilli, se cambia una linea.
--    * Throw An Egg Into Space -> script STAR BABY v10 (sin key).
--    * Cualquier otro juego -> loader universal de Sena Hub, que
--      detecta el juego solo. Si Sena no tiene script para ese juego,
--      no se abre nada (nadie puede inventar un script para un juego
--      sin script).
-- ============================================================================

local PLACE_STEAL_AN_EGG = 107778070777162
local PLACE_THROW_AN_EGG = 128516664027669

local URL_CHILLI = "https://raw.githubusercontent.com/tienkhanh1/spicy/main/Chilli.lua"
local URL_THROW_AN_EGG = "https://raw.githubusercontent.com/sepa12/star-baby-scripts/main/throw-an-egg-into-space.lua"
local URL_SENA = "https://senahub.xyz/senaexclusive"

local placeId = game.PlaceId
local url

if placeId == PLACE_STEAL_AN_EGG then
	url = URL_CHILLI
elseif placeId == PLACE_THROW_AN_EGG then
	url = URL_THROW_AN_EGG
else
	url = URL_SENA
end

local ok, err = pcall(function()
	loadstring(game:HttpGet(url))()
end)
if ok then
	print("[STAR BABY UNIVERSAL] Script cargado para el juego " .. tostring(placeId) .. ".")
else
	warn("[STAR BABY UNIVERSAL] No se pudo cargar el script: " .. tostring(err))
end
