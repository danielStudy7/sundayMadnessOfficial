-- =====================================================================
-- 0004_seed.sql  —  Grund-Achievements
-- =====================================================================
insert into achievements (code, name, description, category, is_auto) values
('champion',        'Champion',      'Playoff-Sieg in einer Saison',        'season', true),
('perfect_regular', 'Perfect Season','Reguläre Saison ohne Niederlage',     'season', true),
('sacko',           'Sacko',         'Letzter Platz der Saison',            'season', true),
('highest_week',    'Weekly High',   'Höchster Wochen-Score einer Saison',  'season', true),
('comeback_king',   'Comeback King', 'Playoffs trotz Fehlstart erreicht',   'season', true),
('goat',            'The GOAT',      'Platz 1 im All-Time GOAT-Ranking',    'career', true),
('lucky_devil',     'Glückspilz',    'Höchster Luck-Index einer Saison',    'fun',    true),
('bridesmaid',      'Dauerzweiter',  'Mehrfach Runner-up ohne Titel',       'career', true)
on conflict (code) do nothing;
