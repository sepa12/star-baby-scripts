// ============================================================
// STAR BABY — Service worker de notificaciones (OneSignal)
// ------------------------------------------------------------
// Este archivo es el que recibe el aviso push y lo muestra en
// el celular AUNQUE la página esté cerrada.
//
// IMPORTANTE al subir a vivo:
// OneSignal pide que este archivo quede en la RAÍZ del sitio
// (junto a star-baby-delta-ios.html) para que su alcance cubra
// toda la página. Si se queda dentro de esta subcarpeta, el
// alcance queda limitado a /registro-notificaciones/.
// No lleva ningún secreto: el App ID va en config.js.
// ============================================================
importScripts("https://cdn.onesignal.com/sdks/web/v16/OneSignalSDK.sw.js");
