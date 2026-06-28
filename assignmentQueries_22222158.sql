-- Hasan Zaki Rizvi                                                      -- Author header comment (ignored by SQL engine)
-- 22222158                                                              -- Student ID header comment

-- Part 3 Level 1:                                                       -- Section label (comment only)

-- Q1. Long early films                                                  -- Query title (comment only)
-- List films released before 1930 with runtime ≥ 100 minutes           -- Description of the query purpose
SELECT                                                                  -- Begin a SELECT query (projection of columns)
  title,                                                                -- Select the 'title' column from Film
  release_year,                                                         -- Select the 'release_year' column from Film
  runtime_min,                                                          -- Select the 'runtime_min' (runtime in minutes)
  CONCAT(                                                               -- CONCAT joins strings into one output value
    FLOOR(runtime_min/60), 'h ',                                        -- FLOOR gets whole hours from minutes; literal 'h ' appended
    LPAD(MOD(runtime_min,60), 2, '0'), 'm'                              -- MOD gets remainder minutes; LPAD pads to 2 digits; literal 'm'
  ) AS runtime_hm                                                       -- Alias the formatted string as 'runtime_hm'
FROM Film                                                               -- Source table for rows is Film
WHERE release_year < 1930                                               -- Filter rows to films released before year 1930
  AND runtime_min >= 100                                                -- Additional filter: runtime at least 100 minutes
ORDER BY release_year, title;                                           -- Sort results by year then by title (ascending default)

-- Q2. Ceremony calendar view                                            -- Query title
-- Show every edition with a friendly ceremony date and weekday.         -- Description
SELECT                                                                  -- Begin SELECT
  year AS edition_year,                                                 -- Project 'year' and rename (alias) it to 'edition_year'
  DATE_FORMAT(start_date, '%M %e, %Y') AS ceremony_date,                -- DATE_FORMAT renders a human-friendly date string; alias 'ceremony_date'
  DAYNAME(start_date) AS weekday                                        -- DAYNAME returns the weekday name (e.g., Monday); alias 'weekday'
FROM Edition                                                            -- Read rows from Edition table
ORDER BY year;                                                          -- Sort by calendar year ascending

-- Q3. Titles containing the word “of” (case-insensitive)                -- Query title
-- Return title in UPPERCASE and its length.                             -- Description
SELECT                                                                  -- Begin SELECT
  UPPER(title) AS title_upper,                                          -- UPPER converts text to uppercase; alias 'title_upper'
  LENGTH(title) AS title_len                                            -- LENGTH returns number of characters; alias 'title_len'
FROM Film                                                               -- Read from Film table
WHERE                                                                   -- Start filter predicates
  LOWER(title) LIKE '% of %'                                            -- Case-insensitive match: " of " anywhere in middle (LOWER normalizes case; % is wildcard)
  OR LOWER(title) LIKE 'of %'                                           -- Or begins with "of " (anchor at start)
  OR LOWER(title) LIKE '% of'                                           -- Or ends with " of" (anchor at end)
ORDER BY title_upper;                                                   -- Sort by the uppercase title for consistent alphabetical ordering

-- Q4. Festival age today                                                -- Query title
-- How old is the festival (in whole years) right now?                   -- Description
SELECT                                                                  -- Begin SELECT
  name AS festival,                                                     -- Project 'name' and alias it as 'festival'
  founded_year,                                                         -- Include the founding year value
  TIMESTAMPDIFF(                                                        -- TIMESTAMPDIFF computes difference between two dates in given unit
    YEAR,                                                               -- Unit is YEAR (whole years difference)
    STR_TO_DATE(CONCAT(founded_year, '-01-01'), '%Y-%m-%d'),            -- Convert founding year to a date (Jan 1 of that year) via STR_TO_D​ATE
    CURDATE()                                                           -- Use today's date (no time) via CURDATE()
  ) AS age_years                                                        -- Alias the computed difference as 'age_years'
FROM Festival;                                                          -- Read from Festival table

-- Part 3 Level 2:                                                       -- Section label

-- Q5. Best Picture winner for each year                                 -- Query title
-- Join nominations to films and categories; show winner only.           -- Description
SELECT                                                                  -- Begin SELECT
  n.year,                                                               -- Output the ceremony year from alias 'n' (FilmNomination)
  f.title AS best_picture                                               -- Output the film title; alias as 'best_picture'
FROM FilmNomination n                                                   -- Base table: FilmNomination with table alias 'n'
JOIN Film f          ON f.film_id = n.film_id                           -- INNER JOIN to Film on matching film_id (required match)
JOIN AwardCategory c ON c.category_id = n.category_id                   -- INNER JOIN to AwardCategory to know which category the nomination is for
WHERE c.name = 'OUTSTANDING PICTURE'                                    -- Filter to the specific category by its exact name
  AND n.is_winner = TRUE                                                -- Only keep rows where the nomination is marked as the winner (boolean TRUE)
ORDER BY n.year;                                                        -- Sort winners by year ascending

-- Q6. Top 5 most-nominated films (and wins)                             -- Query title
-- Aggregate across all years and categories.                            -- Description
SELECT                                                                  -- Begin SELECT
  f.title,                                                              -- Output the film title
  COUNT(*)                AS nominations,                                -- COUNT(*) aggregates total nomination rows per film; alias 'nominations'
  SUM(n.is_winner = TRUE) AS wins                                       -- SUM of boolean expression counts wins (TRUE=1, FALSE=0 in MySQL); alias 'wins'
FROM FilmNomination n                                                   -- Base rows: FilmNomination as 'n'
JOIN Film f ON f.film_id = n.film_id                                    -- Join to Film to get titles; equi-join on film_id
GROUP BY f.film_id, f.title                                             -- Group rows per film (GROUP BY columns must cover non-aggregated outputs)
ORDER BY nominations DESC, wins DESC, f.title                           -- Rank by nominations, then wins, then tie-break by title
LIMIT 5;                                                                -- Return only the top 5 rows

-- Q7. Winners by category for the 2020 ceremony                         -- Query title
-- Which film won each category that ran in 2020?                        -- Description
SELECT                                                                  -- Begin SELECT
  c.name     AS category,                                               -- Output the award category name; alias 'category'
  COALESCE(f.title, '(no winner recorded)') AS winner_film              -- COALESCE picks first non-NULL value; fallback text if no winner row joined
FROM EditionCategory ec                                                 -- Base: which categories were active in a given edition; alias 'ec'
JOIN AwardCategory c ON c.category_id = ec.category_id                  -- INNER JOIN to get the category names for each edition-category
LEFT JOIN FilmNomination n                                              -- LEFT JOIN keeps all edition categories even if no winner found
  ON n.festival_id = ec.festival_id                                     -- Join predicate: same festival
 AND n.year        = ec.year                                            -- Join predicate: same year (edition)
 AND n.category_id = ec.category_id                                     -- Join predicate: same category
 AND n.is_winner   = TRUE                                               -- Only match the winner nomination row (if any)
LEFT JOIN Film f    ON f.film_id = n.film_id                            -- LEFT JOIN to fetch the winning film’s title (NULL if no winner row)
WHERE ec.festival_id = 1                                                -- Filter to a specific festival (id 1)
  AND ec.year = 2020                                                    -- Filter to the 2020 edition
ORDER BY c.name;                                                        -- Sort output alphabetically by category name

-- Q8. Films that won 2+ awards in the same year                         -- Query title
-- Subquery finds multi-award winners per edition; outer query adds names and year. -- Description
SELECT                                                                  -- Outer SELECT to present subquery results
  mw.year,                                                              -- Output the year from subquery alias 'mw'
  f.title,                                                              -- Output the film title joined from Film
  mw.wins_in_year                                                       -- Output the computed number of wins in that year
FROM (                                                                  -- Start a derived table (subquery) named mw
  SELECT festival_id, year, film_id, SUM(is_winner = TRUE) AS wins_in_year -- Grouped calc: sum boolean wins to count awards per film per year
  FROM FilmNomination                                                   -- Source nominations
  GROUP BY festival_id, year, film_id                                   -- Group per festival-year-film to aggregate wins per edition per film
  HAVING SUM(is_winner = TRUE) >= 2                                     -- Keep only films with 2 or more wins in the same edition (per year)
) AS mw                                                                 -- Alias the derived table as 'mw' (multi-winner set)
JOIN Film f   ON f.film_id = mw.film_id                                 -- Join to Film to get the film title for each multi-winner row
ORDER BY mw.year, f.title;                                              -- Sort results chronologically, then by film title
