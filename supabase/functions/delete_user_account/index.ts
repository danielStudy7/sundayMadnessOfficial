// Edge Function: Löscht das Konto des authentifizierten Aufrufers.
// Clientseitiges Selbstlöschen ist mit dem Anon-Key nicht möglich; der
// Service-Role-Key bleibt dadurch ausschließlich serverseitig.
//
// Reihenfolge ist wichtig: erst die Manager-Identität anonymisieren und die
// Avatar-Dateien entfernen, dann den auth.users-Eintrag löschen. Läuft die
// Löschung dazwischen auf einen Fehler, bleibt der Account bestehen und der
// Nutzer kann es erneut versuchen.
//
// Was absichtlich erhalten bleibt: der Manager-Datensatz mit display_name.
// Daran hängen Tabellenstände, Matchups, Trades und Rekorde der gesamten
// Liga — die Historie der Mitspieler würde sonst mit gelöscht. Migration
// 0015 setzt managers.user_id per ON DELETE SET NULL auf null, die
// Verknüpfung zur Identität verschwindet also.
//
// Deploy: supabase functions deploy delete_user_account

import { createClient } from "npm:@supabase/supabase-js@2";
import { corsHeadersFor } from "../_shared/cors.ts";

Deno.serve(async (req) => {
  const corsHeaders = corsHeadersFor(req);

  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return jsonResponse({ error: "Missing Authorization header" }, 401, corsHeaders);
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

    const admin = createClient(supabaseUrl, serviceRoleKey);

    const jwt = authHeader.replace("Bearer ", "");
    const {
      data: { user },
      error: userError,
    } = await admin.auth.getUser(jwt);

    if (userError || !user) {
      return jsonResponse({ error: "Invalid or expired session" }, 401, corsHeaders);
    }

    await removeAvatarFiles(admin, user.id);

    // Direkte Identifikationsmerkmale entfernen. display_name bleibt als
    // Liga-Pseudonym stehen, damit die Historie lesbar bleibt.
    const { error: anonymizeError } = await admin
      .from("managers")
      .update({ full_name: null, avatar_url: null, is_active: false })
      .eq("user_id", user.id);

    if (anonymizeError) {
      return jsonResponse({ error: anonymizeError.message }, 500, corsHeaders);
    }

    const { error: deleteError } = await admin.auth.admin.deleteUser(user.id);
    if (deleteError) {
      return jsonResponse({ error: deleteError.message }, 500, corsHeaders);
    }

    return jsonResponse({ success: true }, 200, corsHeaders);
  } catch (error) {
    const message = error instanceof Error ? error.message : String(error);
    return jsonResponse({ error: message }, 500, corsHeaders);
  }
});

/// Löscht alle Dateien im Avatar-Ordner des Nutzers. Der Bucket ist public,
/// die URLs wären nach dem Kontolöschen sonst weiter abrufbar — ein Fehler
/// hier muss deshalb die Löschung abbrechen, statt Erfolg zu melden.
async function removeAvatarFiles(
  admin: ReturnType<typeof createClient>,
  userId: string,
): Promise<void> {
  const { data: files, error: listError } = await admin.storage
    .from("avatars")
    .list(userId);

  if (listError) {
    throw new Error(`Avatar-Ordner nicht lesbar: ${listError.message}`);
  }
  if (files === null || files.length === 0) {
    return;
  }

  const { error: removeError } = await admin.storage
    .from("avatars")
    .remove(files.map((file) => `${userId}/${file.name}`));

  if (removeError) {
    throw new Error(`Avatare nicht gelöscht: ${removeError.message}`);
  }
}

function jsonResponse(
  body: Record<string, unknown>,
  status: number,
  corsHeaders: Record<string, string>,
) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
