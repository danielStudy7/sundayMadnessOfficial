# Prompt-Playbook für Cursor

Prompts **in dieser Reihenfolge** ausführen (Agent-Modus). Die Regeln aus
`.cursor/rules/project.mdc` gelten automatisch. Bei jedem Prompt zusätzlich die
genannten Dateien per `@` anhängen. Erst zum nächsten Meilenstein, wenn die
**Definition of Done (DoD)** erfüllt ist – kurz per `flutter run` prüfen.

Tipp bei Fehlern: Fehlermeldung + betroffene Datei zurück in den Chat geben und
"Behebe nur diesen Fehler, keine weiteren Änderungen" anhängen.

---

## M1 – Projekt-Setup & Grundgerüst
**Kontext:** `@CURSOR_BRIEF.md`

> Richte das Flutter-Projekt gemäß Brief ein: Dependencies in `pubspec.yaml`
> (supabase_flutter, flutter_riverpod, go_router, fl_chart, freezed,
> json_serializable, build_runner, freezed_annotation, json_annotation).
> Erstelle `lib/core/env.dart` (liest SUPABASE_URL/SUPABASE_ANON_KEY aus
> --dart-define), `lib/core/supabase_client.dart` (Init + Getter),
> `lib/core/theme.dart` (dunkles Football-Theme, Material 3) und
> `lib/core/router.dart` (go_router mit Platzhalter-Routen: /login, /leagues,
> /league/:id/dashboard, /league/:id/stats, /league/:id/h2h,
> /manager/:id, /league/:id/trades). `main.dart` initialisiert Supabase vor runApp.
> Lege die leere feature-first-Ordnerstruktur aus dem Brief an.
Das Projekt existiert bereits (Name: sundayMadnessOfficial). Lege es nicht neu an, sondern ergänze nur die fehlenden Teile. Zeige mir vor Änderungen an bestehenden Dateien, was du ersetzen willst.

**DoD:** App startet, zeigt Platzhalter-Screens, Navigation funktioniert.

---

## M2 – Auth
**Kontext:** `@supabase/migrations/0001_schema.sql`

> Baue das Auth-Feature (`lib/features/auth/`): Login- und Registrierungs-Screen
> (E-Mail + Passwort) mit supabase_flutter. Nach Registrierung: Zeile in
> `profiles` anlegen (id = auth.uid, display_name abfragen). Session-Handling
> über einen Riverpod `authStateProvider` (Stream von onAuthStateChange);
> Router-Redirect: nicht eingeloggt → /login, eingeloggt → /leagues.
> Logout-Button im App-Drawer/AppBar.

**DoD:** Registrieren, Login, Logout funktionieren; profiles-Zeile entsteht; Redirects korrekt.

---

## M3 – Ligen, Rollen & Einladungen
**Kontext:** `@supabase/migrations/0001_schema.sql` `@supabase/migrations/0002_rls.sql`

> Baue `lib/features/leagues/`: (1) Ligen-Liste des eingeloggten Users (über
> league_members + managers.user_id). (2) "Liga erstellen"-Flow: legt league an,
> erstellt/verknüpft den eigenen manager (user_id = auth.uid) und trägt ihn als
> owner in league_members ein. (3) Mitglieder-Screen mit Rollenanzeige; owner/admin
> können Rollen ändern und Einladungen erstellen (invitations-Zeile, Token anzeigen/
> teilen via share_plus). (4) "Einladung einlösen"-Screen: Token eingeben →
> Status prüfen → league_members-Eintrag anlegen, invitation auf accepted setzen.
> Beachte die RLS-Policies aus 0002 – keine Queries, die daran scheitern.

**DoD:** Liga anlegen, zweiten (Test-)User einladen und beitreten lassen funktioniert.

---

## M4 – Datenmodelle & Repositories
**Kontext:** `@supabase/migrations/0001_schema.sql` `@supabase/migrations/0003_views.sql`

> Erstelle freezed-Modelle in `lib/data/models/` für: League, Manager,
> LeagueMember, Invitation, Season, SeasonEntry, Matchup, Trade, TradeItem,
> Achievement, ManagerAchievement sowie für ALLE Views (AllTimeStats, GoatRanking,
> TrophyRoom, HeadToHead, Rivalry, LuckIndex, ToiletBowl, TradeEvaluation).
> Feldnamen exakt wie die DB-Spalten (snake_case JSON). Dazu Repositories in
> `lib/data/repositories/`: StatsRepository (liest nur v_*-Views),
> LeagueRepository, SeasonRepository, TradeRepository, AchievementRepository.
> Danach build_runner ausführen.

**DoD:** `flutter analyze` sauber, build_runner generiert ohne Fehler.

---

## M4b – Excel-Import (optional, empfohlen)
**Kontext:** `@supabase/migrations/0001_schema.sql` + `Privat2.xlsx` ins Repo legen

> Schreibe ein eigenständiges Dart-CLI-Skript `tool/import_excel.dart`
> (Paket: excel), das aus Privat2.xlsx die Saison-Summen liest und via Supabase
> REST (service_role-Key aus Umgebungsvariable) einträgt: je Jahr eine seasons-
> Zeile (year, regular_season_games, num_teams, champion_id), je Manager/Jahr eine
> season_entries-Zeile (points_for, points_against, wins, losses, ties,
> regular_season_rank, final_rank, made_playoffs). Manager per display_name
> upserten. Idempotent (on conflict do update). Zeige mir zuerst, wie du die
> Excel-Struktur interpretierst, bevor du schreibst.

**DoD:** Dry-Run zeigt korrekte Zuordnung; danach stehen alle Saisons seit 2019 in der DB.

---

## M5 – Liga-Dashboard
**Kontext:** `@supabase/migrations/0003_views.sql`

> Baue `lib/features/dashboard/`: Für die gewählte Liga die aktuelle Saison-
> Tabelle (season_entries der neuesten Saison, sortiert nach regular_season_rank
> bzw. Record) plus Highlight-Karten: amtierender Champion, Top-Scorer (PPG aus
> v_all_time_stats), aktueller GOAT (Platz 1 aus v_goat_ranking). Pull-to-refresh.

**DoD:** Dashboard zeigt echte Daten der importierten Saisons.

---

## M6 – Stats-Screens
**Kontext:** `@supabase/migrations/0003_views.sql`

> Baue `lib/features/stats/` mit Tabs: (1) GOAT-Ranking aus v_goat_ranking als
> Leaderboard mit Score-Aufschlüsselung, (2) Luck Index aus v_luck_index
> (Balken: luck positiv grün / negativ rot, fl_chart), (3) Toilet Bowl aus
> v_toilet_bowl, (4) Rivalitäten aus v_rivalries (Manager-Namen auflösen).
> Leere-Daten-Zustände sauber behandeln (z. B. "braucht Matchup-Daten").

**DoD:** Alle vier Tabs rendern; Views ohne Daten zeigen verständliche Empty-States.

---

## M7 – Head-to-Head
**Kontext:** `@supabase/migrations/0003_views.sql`

> Baue `lib/features/head_to_head/`: zwei Manager-Dropdowns → Bilanz aus
> v_head_to_head (Siege/Niederlagen, avg_pf/avg_pa, biggest_win_margin) als
> Vergleichs-Card mit einfacher Visualisierung. Empty-State, solange keine
> matchups erfasst sind.

**DoD:** Auswahl zweier Manager zeigt deren Bilanz (oder sauberen Empty-State).

---

## M8 – Manager-Profil & Trophy Room
**Kontext:** `@supabase/migrations/0003_views.sql`

> Baue `lib/features/manager/`: Profil-Screen mit Avatar/Name, Trophy Room aus
> v_trophy_room (Icons für Championships, Runner-ups, Toilet Bowls,
> Regular-Season-Titel), Karriere-Chart mit fl_chart (final_rank je Jahr,
> y-Achse invertiert: Platz 1 oben) und All-Time-Kennzahlen aus v_all_time_stats.

**DoD:** Profil zeigt Trophäen + Rangverlauf über alle Saisons.

---

## M9 – Trades & Achievements
**Kontext:** `@supabase/migrations/0001_schema.sql` `@supabase/migrations/0003_views.sql` `@supabase/migrations/0004_seed.sql`

> (1) `lib/features/trades/`: Trade-Historie je Saison; pro Trade beide Seiten
> aus v_trade_evaluation vergleichen und "Trade-Sieger" markieren. Admin-Formular
> zum Erfassen eines Trades (trades + trade_items, nfl_players per Name suchen/
> anlegen). (2) `lib/features/achievements/`: Badge-Grid je Manager aus
> manager_achievements + achievements; Admin kann Badges manuell verleihen.

**DoD:** Trade erfassen + Sieger-Anzeige funktioniert; Badges werden angezeigt.

---

## M10 – Sleeper-Import & Web-Polish
**Kontext:** `@CURSOR_BRIEF.md` `@supabase/migrations/0001_schema.sql`

> (1) Supabase Edge Function `import_sleeper` (TypeScript): nimmt league_id,
> liest leagues.external_id, holt von der Sleeper-API Rosters/Matchups/Users der
> Saison und upsertet seasons, season_entries, matchups (Manager-Mapping über
> eine Zuordnungstabelle oder display_name). (2) In der App: Admin-Button
> "Sleeper-Sync" der die Function aufruft. (3) Web-Feinschliff: responsive
> Breakpoints (breite Screens: zweispaltig), Ladeindikatoren vereinheitlichen.

**DoD:** Sleeper-Liga per external_id importierbar; Web-Build sieht ordentlich aus.

---

## Danach (Backlog)
- Wöchentliche `matchups` der NFL-Fantasy-Historie nacherfassen (aktiviert H2H/Luck/Rivalitäten voll)
- Achievements automatisch vergeben (SQL-Funktion oder Edge Function nach Saisonende)
- Elo-Rating als `elo_history` + Power-Kurve im Profil

## was noch fehlt
- für den admin fehlt ein berech zum erstellen von daten
  - zusätzliche rolle die kein admin ist aber erstellen darf
- interaktion der liga mitglieder mit einem Feed wie bei insta
  - ergebnisse liken
  - Trade gewinner wetten
  - matchups wetten wer gewinnt -> mit punkte vergabe anschließend und auswertung
- Neue Season erstellen - Nur admin
- Profile müssen zu den vorhandenen Spielern gemappt werden können. inaktive spieler (wie Felix) dürfen nicht ausgewählt werden
- Settings für Managers...Gründungsmitglied usw.
- Rollen: Owner und admin haben dieselben berechtigungen
-Es soll anonym angezeigt werden, wie viel prozent auf wen getippt haben und daran quoten ermittelt werden.

Neben den Wochentipps soll es auch season tipps geben: Welcher Manager wird Champion, wer wir letzter, wer kommt in die Playoffs (6 mögliche), welcher NFL Spieler wird Running Back 1, Wide Receiver 1, Quarterback 1, Tight End 1, Kicker 1, Defense 1, welcher Manager erzielt die meisten punkte, welcher Manager erzielt die wenigsten Punkte. 
