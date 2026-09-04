# Cursor-Brief — Fantasy Football League App

Gib diese Datei **zusammen mit dem `supabase/`-Ordner** als Kontext in Cursor.
Sie beschreibt Ziel, Stack, Konventionen und Reihenfolge der Umsetzung.

## 1. Was wir bauen
Eine App für eine private Fantasy-Football-Liga (Spaßprojekt), mit Login/Rollen,
mehreren Ligen (NFL Fantasy manuell + Sleeper-Import) und saisonübergreifenden
Statistiken: **GOAT-Ranking, Trophy Room, Head-to-Head, Rivalitäten, Luck Index,
Toilet Bowl, Trade-Bewertung, Achievements.**

## 2. Tech-Stack
- **Flutter** (iOS + Android + Web), Dart 3
- **Supabase** (`supabase_flutter`): Auth, Postgres, RLS, ggf. Realtime
- **Riverpod** (State-Management), **go_router** (Routing)
- Charts: `fl_chart`

## 3. Datenbank
Das Schema liegt fertig in `supabase/migrations/` (in dieser Reihenfolge ausführen):
1. `0001_schema.sql` – Tabellen, Constraints, Indizes, Trigger
2. `0002_rls.sql` – Rollen & Row Level Security
3. `0003_views.sql` – alle Auswertungs-Views
4. `0004_seed.sql` – Grund-Achievements

Anwenden:
```bash
supabase init
supabase link --project-ref <ref>
supabase db push            # oder: psql < jede Datei in Reihenfolge
```
Voraussetzung: Extension `pgcrypto` aktiv (Supabase-Default).

**Rohdaten in Tabellen, Auswertungen in Views** – die App liest die `v_*`-Views
read-only und schreibt nur in die Basistabellen. Datenpflege historischer Saisons
läuft am besten über ein Skript mit `service_role`-Key (umgeht RLS).

### View → Screen-Mapping
Die `v_*`-Views aus `0003` aggregieren pro Manager über **alle** Ligen. Alles,
was in einem Liga-Kontext angezeigt wird, liest deshalb die liga-genauen
`v_league_*`-Views aus `0017` und filtert mit `where league_id = ?`.

| View | Screen / Feature |
|---|---|
| `v_league_all_time_stats` | All-Time-Tab, Top-Scorer im Liga-Dashboard |
| `v_league_goat_ranking` | GOAT-Tab, GOAT-Highlight im Liga-Dashboard |
| `v_league_head_to_head` | H2H-Vergleich (Manager A vs B), Rivalen-Banner |
| `v_league_rivalries` | „Beste Rivalitäten"-Sektion |
| `v_league_luck_index` | Luck-Tabelle |
| `v_all_time_stats` | Manager-Profil (Karriere über alle Ligen) |
| `v_trophy_room` | Trophy Room im Manager-Profil |
| `v_toilet_bowl` | Toilet Bowl / Sacko-Historie |
| `v_trade_evaluation` | Trade-Historie mit „Sieger" |

## 4. Flutter-Projektstruktur (feature-first)
```
lib/
  main.dart
  core/            # supabase client, theme, router, result/error types
  data/
    models/        # 1:1 zu Tabellen/Views (freezed + json_serializable)
    repositories/  # SupabaseXxxRepository, kapselt Queries
  features/
    auth/          # Login, Registrierung, Session
    leagues/       # Ligen-Liste, erstellen, Einladungen, Rollen
    dashboard/     # Liga-Übersicht (aktuelle Saison + Highlights)
    stats/         # GOAT, Luck, Toilet Bowl, Rivalitäten
    head_to_head/  # A-vs-B-Vergleich
    manager/       # Profil + Trophy Room + Karriere-Chart
    trades/        # Trade-Historie + Bewertung
    achievements/  # Badges
  shared/          # wiederverwendbare Widgets
```
Muster: **UI → Riverpod-Provider → Repository → Supabase**. Keine SQL-Strings in Widgets.

## 5. Umsetzungs-Reihenfolge (Meilensteine)
1. **Setup:** Flutter-Projekt, Supabase-Client, Theme, go_router-Grundgerüst.
2. **Auth:** Login/Registrierung, `profiles`-Anlage, Session-Handling.
3. **Ligen & Rollen:** Liga erstellen, Mitglieder/Rollen, Einladung per `invitations`-Token.
4. **Daten-Modelle & Repos:** freezed-Modelle für alle Tabellen + Views, Repository-Layer.
5. **Dashboard:** aktuelle Saison-Tabelle + ein paar Highlights.
6. **Stats-Screens:** GOAT, Luck, Toilet Bowl, Rivalitäten (aus Views).
7. **Head-to-Head:** Manager-Auswahl → `v_head_to_head`.
8. **Manager-Profil:** Trophy Room + Punkte-/Rang-Verlauf (fl_chart).
9. **Trades & Achievements.**
10. **Sleeper-Import** (Edge Function, `leagues.external_id`), Web-Polish, Deployment.

## 6. Prompting-Tipps für Cursor
- Immer diesen Brief + die relevante Migrationsdatei referenzieren, damit Cursor
  Spalten/Typen exakt trifft.
- Feature für Feature bauen, nicht alles auf einmal („Baue jetzt nur den GOAT-Screen
  auf Basis von `v_goat_ranking`").
- Modelle mit `freezed`/`json_serializable` generieren lassen, Namen 1:1 zu den DB-Spalten.
- Views sind read-only – Cursor soll dafür **kein** Insert/Update generieren.

## 7. Noch zu erfassende Daten (für volle Features)
- **`matchups`** (wöchentliche Duelle) → H2H, Rivalitäten, echter Luck Index.
- **`final_rank`** je Saison → Toilet Bowl & Trophy Room vollständig.
- Excel-Altbestand (Saison-Summen) via Import-Skript nach `season_entries`.
