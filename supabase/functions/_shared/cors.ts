// Gemeinsame CORS-Behandlung für alle Edge Functions.
//
// ALLOWED_ORIGINS ist eine kommagetrennte Liste erlaubter Origins, z. B.
//   supabase secrets set ALLOWED_ORIGINS="https://app.sundaymadness.de"
//
// Ist die Variable nicht gesetzt, fällt die Function auf "*" zurück, damit
// `supabase functions serve` und flutter run lokal ohne Zusatzkonfiguration
// funktionieren. Für die Produktion muss ALLOWED_ORIGINS gesetzt sein.

const allowedOrigins = (Deno.env.get("ALLOWED_ORIGINS") ?? "")
  .split(",")
  .map((origin) => origin.trim())
  .filter((origin) => origin.length > 0);

const baseHeaders = {
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Max-Age": "86400",
};

/// Antwort-Header für eine konkrete Anfrage. Ohne Allowlist wird "*"
/// zurückgegeben, mit Allowlist nur der angefragte Origin, wenn er darin
/// steht — andernfalls gar kein Allow-Origin, der Browser blockt dann.
export function corsHeadersFor(req: Request): Record<string, string> {
  if (allowedOrigins.length === 0) {
    return { ...baseHeaders, "Access-Control-Allow-Origin": "*" };
  }

  const origin = req.headers.get("Origin");
  if (origin !== null && allowedOrigins.includes(origin)) {
    return {
      ...baseHeaders,
      "Access-Control-Allow-Origin": origin,
      Vary: "Origin",
    };
  }

  return { ...baseHeaders, Vary: "Origin" };
}
