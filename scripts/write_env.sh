#!/usr/bin/env bash
# Schreibt config/env/<name>.json aus Umgebungsvariablen.
#
# Gedacht für CI: die Env-Dateien sind gitignored, die Werte liegen als
# Repository-Secrets. Lokal braucht man das Skript nicht — dort wird
# config/env/dev.json einmal per Hand angelegt.
#
#   SUPABASE_URL=… SUPABASE_ANON_KEY=… ./scripts/write_env.sh prod
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NAME="${1:-prod}"
TARGET="$ROOT_DIR/config/env/$NAME.json"

require() {
  local var_name="$1"
  if [[ -z "${!var_name:-}" ]]; then
    echo "Fehlt: $var_name (als Secret bzw. Umgebungsvariable setzen)" >&2
    exit 1
  fi
}

require SUPABASE_URL
require SUPABASE_ANON_KEY

mkdir -p "$(dirname "$TARGET")"

# printf statt Heredoc, damit die Werte nicht im Job-Log auftauchen.
printf '{\n' > "$TARGET"
printf '  "ENVIRONMENT": "%s",\n' "$NAME" >> "$TARGET"
printf '  "APP_NAME": "%s",\n' "${APP_NAME:-Sunday Madness}" >> "$TARGET"
printf '  "SUPABASE_URL": "%s",\n' "$SUPABASE_URL" >> "$TARGET"
printf '  "SUPABASE_ANON_KEY": "%s",\n' "$SUPABASE_ANON_KEY" >> "$TARGET"
printf '  "GOOGLE_WEB_CLIENT_ID": "%s",\n' "${GOOGLE_WEB_CLIENT_ID:-}" >> "$TARGET"
printf '  "GOOGLE_IOS_CLIENT_ID": "%s"\n' "${GOOGLE_IOS_CLIENT_ID:-}" >> "$TARGET"
printf '}\n' >> "$TARGET"

echo "Geschrieben: config/env/$NAME.json"
