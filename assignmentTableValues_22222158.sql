-- Hasan Zaki Rizvi
-- 22222158

/* 1) Festival */
INSERT INTO Festival (festival_id, name, founded_year, description, location) VALUES
  (1, 'Academy Awards (Oscars)', 1927,
   'Annual awards presented by the Academy of Motion Picture Arts and Sciences.',
   'Los Angeles, USA');

/* 2) Editions */
INSERT INTO Edition (festival_id, year, start_date) VALUES
  (1, 1928, '1928-05-16'),
  (1, 1929, '1929-04-03'),
  (1, 1930, '1930-11-05'),
  (1, 1940, '1940-02-29'),
  (1, 1978, '1978-04-03'),
  (1, 1995, '1995-03-27'),
  (1, 2020, '2020-02-09'),
  (1, 2025, '2025-03-10');

/* 3) Award categories */
INSERT INTO AwardCategory (category_id, name) VALUES
  (1, 'OUTSTANDING PICTURE'),
  (2, 'ART DIRECTION'),
  (3, 'CINEMATOGRAPHY'),
  (4, 'ENGINEERING EFFECTS'),
  (5, 'FILM EDITING'),
  (6, 'SOUND'),
  (7, 'ORIGINAL SCORE');

/* 4) Films */
INSERT INTO Film (film_id, title, release_year, runtime_min) VALUES
  (1,  'The Noose',                     1928, 94),
  (2,  'The Patent Leather Kid',        1927, 137),
  (3,  'The Last Command',              1928, 88),
  (4,  'The Way of All Flesh',          1927, 111),
  (5,  'A Ship Comes In',               1928, 70),
  (6,  '7th Heaven',                    1927, 110),
  (7,  'Street Angel',                  1928, 102),
  (8,  'Sunrise',                       1927, 94),
  (9,  'Sadie Thompson',                1928, 91),
  (10, 'The Dove',                      1927, 83),
  (11, 'Tempest',                       1928, 111),
  (12, 'The Devil Dancer',              1927, 75),
  (13, 'The Magic Flame',               1927, 100),
  (14, 'Wings',                         1927, 144),
  (15, 'Two Arabian Knights',           1927, 93),
  (16, 'Speedy',                        1928, 86),
  (17, 'Sorrell and Son',               1927, 122),
  (18, 'The Crowd',                     1928, 98),
  (19, 'The Racket',                    1928, 84),
  (20, 'The Broadway Melody',           1929, 100),
  (21, 'Alibi',                         1929, 90),
  (22, 'The Hollywood Revue of 1929',   1929, 118),
  (23, 'The Patriot',                   1928, 113),
  (24, 'All Quiet on the Western Front',1930, 152),
  (25, 'The Big House',                 1930, 87),
  (26, 'Disraeli',                      1929, 90),
  (27, 'Gone with the Wind',            1939, 221),
  (28, 'The Wizard of Oz',              1939, 102),
  (29, 'Mr. Smith Goes to Washington',  1939, 129),
  (30, 'Casablanca',                    1942, 102),
  (31, 'The Godfather',                 1972, 175),
  (32, 'The Godfather Part II',         1974, 202),
  (33, 'Star Wars',                     1977, 121),
  (34, 'Annie Hall',                    1977, 93),
  (35, 'Titanic',                       1997, 195),
  (36, 'Saving Private Ryan',           1998, 169),
  (37, 'The Matrix',                    1999, 136),
  (38, 'Gladiator',                     2000, 155),
  (39, 'The Lord of the Rings: The Return of the King', 2003, 201),
  (40, 'No Country for Old Men',        2007, 122),
  (41, 'The Hurt Locker',               2009, 131),
  (42, 'Inception',                     2010, 148),
  (43, 'The Artist',                    2011, 100),
  (44, 'Moonlight',                     2016, 111),
  (45, 'La La Land',                    2016, 128),
  (46, 'Forrest Gump',                  1994, 142),
  (47, 'Pulp Fiction',                  1994, 154),
  (48, 'The Shawshank Redemption',      1994, 142),
  (49, 'Parasite',                      2019, 132),
  (50, '1917',                          2019, 119),
  (51, 'Joker',                         2019, 122),
  (52, 'Once Upon a Time in Hollywood', 2019, 161),
  (53, 'Ford v Ferrari',                2019, 152),
  (54, 'Desert Skies',                  2025, 118),
  (55, 'Neon River',                    2025, 126);


/* 5) (Optional) People for later parts */
INSERT INTO Person (person_id, first_name, last_name, birth_date, gender) VALUES
  (1, 'Richard', 'Barthelmess', '1895-05-09', 'M'),
  (2, 'Emil',    'Jannings',    '1884-07-23', 'M'),
  (3, 'Janet',   'Gaynor',      '1906-10-06', 'F'),
  (4, 'Gloria',  'Swanson',     '1899-03-27', 'F'),
  (5, 'Rochus',  'Gliese',      '1891-01-06', 'M'),
  (6, 'Harry',   'Oliver',      '1888-08-04', 'M'),
  (7, 'William', 'Menzies',     '1896-07-29', 'M'),
  (8, 'Charles', 'Rosher',      '1885-11-17', 'M'),
  (9, 'Roy',     'Pomeroy',     '1892-04-20', 'M');

/* 6) EditionCategory mappings */
-- 1928
INSERT INTO EditionCategory (festival_id, year, category_id) VALUES
  (1, 1928, 1), (1, 1928, 2), (1, 1928, 3), (1, 1928, 4);
-- 1929
INSERT INTO EditionCategory (festival_id, year, category_id) VALUES
  (1, 1929, 1), (1, 1929, 2), (1, 1929, 3);
-- 1930
INSERT INTO EditionCategory (festival_id, year, category_id) VALUES
  (1, 1930, 1), (1, 1930, 3), (1, 1930, 4);
-- 1940
INSERT INTO EditionCategory (festival_id, year, category_id) VALUES
  (1, 1940, 1), (1, 1940, 2), (1, 1940, 3), (1, 1940, 4);
-- 1978
INSERT INTO EditionCategory (festival_id, year, category_id) VALUES
  (1, 1978, 1), (1, 1978, 3), (1, 1978, 4), (1, 1978, 5);
-- 1995
INSERT INTO EditionCategory (festival_id, year, category_id) VALUES
  (1, 1995, 1), (1, 1995, 5), (1, 1995, 6), (1, 1995, 7);
-- 2020
INSERT INTO EditionCategory (festival_id, year, category_id) VALUES
  (1, 2020, 1), (1, 2020, 2), (1, 2020, 3), (1, 2020, 4), (1, 2020, 5), (1, 2020, 6), (1, 2020, 7);
-- 2025
INSERT INTO EditionCategory (festival_id, year, category_id) VALUES
  (1, 2025, 1), (1, 2025, 2), (1, 2025, 3), (1, 2025, 4), (1, 2025, 5), (1, 2025, 6), (1, 2025, 7);


/* 7) Film nominations (winners have is_winner=TRUE) */
/* 1928 */
-- Best Picture
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 1928, 1, 19, FALSE),  -- The Racket
  (1, 1928, 1,  6, FALSE),  -- 7th Heaven
  (1, 1928, 1, 14, TRUE );  -- Wings (winner)
-- Art Direction (single winner enforced)
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 1928, 2,  8, FALSE),  -- Sunrise
  (1, 1928, 2, 10, TRUE ),  -- The Dove (winner)
  (1, 1928, 2, 11, FALSE),  -- Tempest
  (1, 1928, 2,  6, FALSE);  -- 7th Heaven
-- Cinematography
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 1928, 3, 12, FALSE),  -- The Devil Dancer
  (1, 1928, 3, 13, FALSE),  -- The Magic Flame
  (1, 1928, 3,  9, FALSE),  -- Sadie Thompson
  (1, 1928, 3,  8, TRUE );  -- Sunrise (winner)
-- Engineering/Visual Effects
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 1928, 4, 14, TRUE ),  -- Wings (winner)
  (1, 1928, 4, 11, FALSE);  -- Tempest

/* 1929 */
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 1929, 1, 20, TRUE),   -- The Broadway Melody (Best Picture)
  (1, 1929, 1, 21, FALSE),
  (1, 1929, 1, 22, FALSE),
  (1, 1929, 2, 23, TRUE),   -- Art Direction
  (1, 1929, 2, 20, FALSE),
  (1, 1929, 2, 21, FALSE),
  (1, 1929, 3, 23, TRUE),   -- Cinematography
  (1, 1929, 3, 20, FALSE),
  (1, 1929, 3, 22, FALSE);

/* 1930 */
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 1930, 1, 24, TRUE),   -- All Quiet on the Western Front
  (1, 1930, 1, 25, FALSE),
  (1, 1930, 1, 26, FALSE),
  (1, 1930, 3, 24, TRUE),
  (1, 1930, 3, 25, FALSE),
  (1, 1930, 3, 26, FALSE),
  (1, 1930, 4, 24, TRUE),
  (1, 1930, 4, 25, FALSE);

/* 1940 */
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 1940, 1, 27, TRUE),  -- Gone with the Wind
  (1, 1940, 1, 28, FALSE),
  (1, 1940, 1, 29, FALSE),
  (1, 1940, 2, 27, TRUE),  -- Art Direction
  (1, 1940, 2, 28, FALSE),
  (1, 1940, 3, 27, TRUE),  -- Cinematography
  (1, 1940, 3, 28, FALSE),
  (1, 1940, 3, 29, FALSE),
  (1, 1940, 4, 28, TRUE),  -- Engineering Effects
  (1, 1940, 4, 27, FALSE);

/* 1978 */
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 1978, 1, 34, TRUE),  -- Annie Hall (Best Picture)
  (1, 1978, 1, 33, FALSE),
  (1, 1978, 3, 33, TRUE),  -- Star Wars (Cinematography)
  (1, 1978, 3, 34, FALSE),
  (1, 1978, 4, 33, TRUE),  -- Star Wars (Effects)
  (1, 1978, 4, 34, FALSE),
  (1, 1978, 5, 33, TRUE),  -- Star Wars (Editing)
  (1, 1978, 5, 34, FALSE);

/* 1995 */
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 1995, 1, 46, TRUE),  -- Forrest Gump
  (1, 1995, 1, 47, FALSE),
  (1, 1995, 1, 48, FALSE),
  (1, 1995, 5, 46, TRUE),  -- Editing
  (1, 1995, 5, 47, FALSE),
  (1, 1995, 5, 48, FALSE),
  (1, 1995, 6, 46, TRUE),  -- Sound
  (1, 1995, 6, 47, FALSE),
  (1, 1995, 7, 46, TRUE),  -- Original Score
  (1, 1995, 7, 48, FALSE);

/* 2020 */
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 2020, 1, 49, TRUE),  -- Parasite (Best Picture)
  (1, 2020, 1, 50, FALSE),
  (1, 2020, 1, 51, FALSE),
  (1, 2020, 1, 52, FALSE),
  (1, 2020, 1, 53, FALSE),

  (1, 2020, 2, 52, TRUE),  -- Art Direction
  (1, 2020, 2, 49, FALSE),
  (1, 2020, 2, 50, FALSE),

  (1, 2020, 3, 50, TRUE),  -- Cinematography
  (1, 2020, 3, 49, FALSE),
  (1, 2020, 3, 51, FALSE),

  (1, 2020, 4, 50, TRUE),  -- Engineering Effects
  (1, 2020, 4, 51, FALSE),
  (1, 2020, 4, 53, FALSE),

  (1, 2020, 5, 53, TRUE),  -- Editing
  (1, 2020, 5, 49, FALSE),
  (1, 2020, 5, 50, FALSE),

  (1, 2020, 6, 53, TRUE),  -- Sound
  (1, 2020, 6, 49, FALSE),

  (1, 2020, 7, 51, TRUE),  -- Original Score
  (1, 2020, 7, 50, FALSE);

/* 2025 */
-- Best Picture
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 2025, 1, 54, TRUE),   -- Desert Skies (winner)
  (1, 2025, 1, 55, FALSE);
-- Art Direction
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 2025, 2, 55, TRUE),   -- Neon River
  (1, 2025, 2, 54, FALSE);
-- Cinematography
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 2025, 3, 54, TRUE),
  (1, 2025, 3, 55, FALSE);
-- Engineering Effects
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 2025, 4, 55, TRUE),
  (1, 2025, 4, 54, FALSE);
-- Editing
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 2025, 5, 54, TRUE),
  (1, 2025, 5, 55, FALSE);
-- Sound
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 2025, 6, 55, TRUE),
  (1, 2025, 6, 54, FALSE);
-- Original Score
INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner) VALUES
  (1, 2025, 7, 55, TRUE),
  (1, 2025, 7, 54, FALSE);

