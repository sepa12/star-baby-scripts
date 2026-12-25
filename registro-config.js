// ============================================================
// STAR BABY — Configuración pública (BASE, todavía NO en vivo)
// ------------------------------------------------------------
// Rellena estos 3 valores cuando Brandon autorice las cuentas.
// Son valores PÚBLICOS de navegador:
//   - supabaseAnonKey: la llave "anon / publishable" de Supabase.
//   - oneSignalAppId: el App ID público de OneSignal.
// NUNCA pongas aquí: service_role de Supabase, Client Secret de
// Google/Discord, ni la REST API Key de OneSignal. Esos secretos
// no van en la página ni se mandan por chat.
// Mientras sigan los placeholders, la página corre en modo
// VISTA PREVIA y ningún botón registra de verdad.
// ============================================================
window.STAR_BABY_CONFIG = {
  // Ejemplo: "https://TU-PROYECTO.supabase.co"
  supabaseUrl: "https://xkccuqszhpyajrmcbkmw.supabase.co",

  // Ejemplo: "eyJhbGciOi..." (anon / publishable, NO service_role)
  supabaseAnonKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhrY2N1cXN6aHB5YWpybWNia213Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTYwMDEwMTQsImV4cCI6MjExMTU3NzAxNH0.q2wstWerngHYT5Esas0yZS1SAXUG_zaviB9y6uUOV2o",

  // Ejemplo: "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
  oneSignalAppId: "182b7c11-ca84-4794-b88f-a90dbd67cc75",

  // A dónde entra el usuario ya registrado y con avisos aceptados.
  // Al integrarlo en vivo, esto apuntará a la página de Delta.
  deltaUrl: "star-baby-delta-ios.html"
};
