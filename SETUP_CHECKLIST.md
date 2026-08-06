# Setup-Checkliste (einmalig, manuell – vor Cursor)

Diese Schritte kann Cursor nicht für dich erledigen. Danach läuft die Entwicklung
weitgehend autonom über das `PROMPT_PLAYBOOK.md`.

## 1. Supabase-Projekt
- [ ] Projekt auf supabase.com anlegen (Region EU, z. B. Frankfurt)
- [ ] Notieren: **Project URL** und **anon key** (Settings → API)
- [ ] **service_role key** separat sichern (nur für Import-Skripte, nie in die App!)

## 2. Migrationen einspielen
```bash
supabase init
supabase link --project-ref <dein-ref>
supabase db push        # führt 0001–0005 in Reihenfolge aus
```
Alternativ: SQL-Editor im Dashboard, Dateien in Reihenfolge 0001 → 0005 ausführen.
- [x] `0001_schema.sql`–`0004_seed.sql` liegen in `supabase/migrations/`
- [x] Prüfen: Tabellen + `v_*`-Views existieren (0001–0003 bereits angewendet)
- [ ] **`0005_profile_signup_trigger.sql` im SQL-Editor ausführen** — legt beim
      Signup automatisch `profiles` an. Ohne diesen Schritt entsteht bei der
      Registrierung kein Profil-Datensatz.
- [ ] Prüfen, ob `0004_seed.sql` gelaufen ist: `select count(*) from achievements;`
      → erwartet **8**. Falls 0, die Datei nachträglich ausführen.

## 3. Auth konfigurieren
- [ ] Authentication → Providers: **Email** aktiviert
- [ ] Für die Fun-Liga optional: "Confirm email" ausschalten (schnellere Registrierung)
- [ ] Site URL / Redirect URLs setzen (für Web später wichtig)

## 4. Flutter-Projekt
```bash
flutter create fantasy_league_app --platforms=ios,android,web
cd fantasy_league_app
```
Dann diesen Ordner (`.cursor/`, `CURSOR_BRIEF.md`, `PROMPT_PLAYBOOK.md`, `supabase/`)
**in das Projekt-Root kopieren** und den Ordner in Cursor öffnen.

## 5. Secrets bereitlegen
`lib/core/env.dart` liest die Werte via `--dart-define-from-file`. Die Dateien
unter `config/env/` sind **nicht versioniert** (nur `example.json`), damit keine
Keys ins Repo gelangen:
```bash
cp config/env/example.json config/env/dev.json   # dann URL + anon key eintragen
make run-dev                                     # = flutter run --dart-define-from-file=config/env/dev.json
```
- [x] `.gitignore`: `config/env/*.json` ignoriert, `example.json` als Vorlage versioniert

## 6. Erste Daten (damit Screens nicht leer sind)
- [ ] Deine Liga + 1 Saison + ein paar `season_entries` von Hand einfügen
      (SQL-Editor, service_role) **oder** direkt das Excel-Import-Skript bauen lassen
      (siehe Playbook, Meilenstein M4b – braucht `Privat2.xlsx`).

## 7. Los geht's
→ `PROMPT_PLAYBOOK.md` öffnen und Prompts M1–M10 nacheinander in Cursor ausführen.
