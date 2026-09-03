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
supabase db push        # führt 0001–0006 in Reihenfolge aus
```
Alternativ: SQL-Editor im Dashboard, Dateien in Reihenfolge 0001 → 0006 ausführen.
- [x] `0001_schema.sql`–`0004_seed.sql` liegen in `supabase/migrations/`
- [x] Prüfen: Tabellen + `v_*`-Views existieren (0001–0003 bereits angewendet)
- [ ] **`0005_profile_signup_trigger.sql` im SQL-Editor ausführen** — legt beim
      Signup automatisch `profiles` an. Das ist der zuverlässige Weg, weil er
      auch bei aktivierter E-Mail-Bestätigung greift (dort hat die App direkt
      nach der Registrierung noch keine Session). Als Absicherung legt die App
      die Zeile zusätzlich bei jeder Anmeldung an, falls sie fehlt
      (`SupabaseProfileRepository.ensureProfile`).
- [ ] Prüfen, ob `0004_seed.sql` gelaufen ist: `select count(*) from achievements;`
      → erwartet **8**. Falls 0, die Datei nachträglich ausführen.
- [ ] **`0006_league_membership.sql` ausführen** — Pflicht für M3. Die Policies aus
      0002 lassen zwei Abläufe nicht zu: Der Ersteller einer Liga kann sich nicht
      selbst als owner in `league_members` eintragen (`members_admin_write` setzt
      die Mitgliedschaft schon voraus), und Eingeladene dürfen `invitations`
      weder lesen noch auf `accepted` setzen (`invitations_admin`). Beides läuft
      deshalb über SECURITY-DEFINER-Funktionen. Prüfen:
      `select proname from pg_proc where proname in
      ('create_league','redeem_invitation','invitation_preview','ensure_current_manager');`
      → erwartet **4** Zeilen.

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

## 7. Feed / Interaktionen (M12+)
Ohne diese Migrationen schlägt der Feed mit `PGRST205` fehl (`v_feed` /
`feed_items` fehlen):

Im Supabase Dashboard → **SQL Editor** die Datei
`supabase/scripts/apply_feed_feature.sql` komplett ausführen
(enthält 0005_interactions → 0006_interactions_rls → 0007_interactions_views
→ 0008_feed_automation → 0011_feed_realtime).

Prüfen:
```sql
select to_regclass('public.feed_items'), to_regclass('public.v_feed');
-- erwartet zwei Nicht-null-Werte
```

## 8. Los geht's
→ `PROMPT_PLAYBOOK.md` öffnen und Prompts M1–M10 nacheinander in Cursor ausführen.

## 9. Vor der Web-Veröffentlichung (Pflicht)

### 9.1 Anbieterangaben
- [ ] `lib/core/constants/legal_info.dart` ausfüllen: Name, **ladungsfähige**
      Anschrift (kein Postfach), Kontakt-E-Mail. Solange dort `TODO:` steht,
      zeigen Impressum und Datenschutzerklärung einen sichtbaren Warnhinweis.
- [ ] `hostingRegion` an die tatsächliche Supabase-Region anpassen. Liegt das
      Projekt außerhalb der EU, muss die Datenschutzerklärung den
      Drittlandtransfer benennen.
- [ ] Rechtstexte in `lib/features/legal/presentation/pages/` gegenlesen. Sie
      beschreiben den Ist-Stand der App, sind aber keine Rechtsberatung.

### 9.2 Migrationen nachziehen
```sql
-- im SQL-Editor, in dieser Reihenfolge
\i supabase/migrations/0015_rls_hardening.sql
\i supabase/migrations/0016_data_export.sql
```
- [ ] `0015` schränkt die Schreibrechte auf `nfl_players` und
      `manager_achievements` ein und setzt `on delete set null` für die
      Fremdschlüssel auf `auth.users` — ohne das scheitert die Kontolöschung.
- [ ] `0016` legt `export_my_data()` an, die Grundlage der Selbstauskunft.
- [ ] Prüfen: `select proname from pg_proc where proname in
      ('export_my_data','is_any_league_admin','can_award_achievement');`
      → erwartet **3** Zeilen.

### 9.3 Edge Functions
```bash
supabase functions deploy delete_user_account
supabase functions deploy import_sleeper
supabase secrets set ALLOWED_ORIGINS="https://deine-domain.de"
```
- [ ] `ALLOWED_ORIGINS` setzen (Komma-Liste). Ohne die Variable antworten die
      Funktionen mit `*` und jede fremde Seite kann sie im Namen eines
      angemeldeten Users aufrufen.

### 9.4 Auth-URLs
- [ ] Authentication → URL Configuration → **Site URL** auf die Live-Domain
      setzen.
- [ ] Redirect URLs ergänzen: `https://deine-domain.de/reset-password` und
      `https://deine-domain.de/leagues/join`. Fehlt der erste Eintrag, landet
      der Link aus der Passwort-Mail im Nirgendwo.
- [ ] Google Cloud Console → OAuth-Client (Web): Live-Domain als "Authorized
      JavaScript origin" hinterlegen, Client-ID als `GOOGLE_WEB_CLIENT_ID` in
      `config/env/prod.json` bzw. als GitHub-Secret setzen. Ohne die ID
      versteckt die App den Google-Button nicht, sie meldet einen
      Konfigurationsfehler.
- [ ] Apple Sign-In ist im Web bewusst ausgeblendet. Soll er dort erscheinen,
      braucht es einen Service-ID- und Return-URL-Eintrag bei Apple sowie
      `WebAuthenticationOptions` im Repository.

### 9.5 Codewall (Einladungscode)
Die App ist hinter einer Codewall: ohne Einladungscode kommt niemand über
`/zugang` hinaus — auch nicht zum Login.

```bash
dart run scripts/generate_access_code.dart
```
- [ ] Ausgabe des Skripts nach `lib/core/constants/access_code.dart` übertragen
      (nur `salt`, `hash`, `iterations` — **niemals den Code selbst**).
- [ ] Den Code an die Eingeladenen geben, z. B. per Nachricht.
- [ ] Bei jedem Release wiederholen. Sobald der Abdruck wechselt, passt der auf
      den Geräten gespeicherte Wert nicht mehr und alle müssen den neuen Code
      eingeben.

Was die Codewall leistet und was nicht: im Bundle steht nur der
PBKDF2-Abdruck, der Code lässt sich daraus nicht zurückrechnen. Sie hält also
Fremde von der App fern. Die Ligadaten selbst schützt sie **nicht** — das
leisten Supabase-Auth und die RLS-Policies.

### 9.6 Hosting
- [ ] SPA-Rewrite aktiv? `web/_redirects` deckt Netlify und Cloudflare Pages
      ab. Bei anderen Hostern eine eigene Regel anlegen, sonst liefert ein
      Reload von `/league/<id>/dashboard` einen 404.
- [ ] Build: `flutter build web --release --dart-define-from-file=config/env/prod.json`
- [ ] HTTPS erzwingen.
