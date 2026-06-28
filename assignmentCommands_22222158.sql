-- Hasan Zaki Rizvi
-- 22222158


-- Part 2a:
DROP DATABASE IF EXISTS Rizvi_22222158;
CREATE DATABASE Rizvi_22222158;
USE Rizvi_22222158;

SOURCE assignmentTable_22222158.sql

-- Part 2b:
SOURCE assignmentTableValues_22222158.sql

-- Part 3:
SOURCE assignmentQueries_22222158.sql

-- Part 4:
SOURCE assignmentPart4_22222158.sql

-- DEMO Triggers
-- Add a nominee safely:
CALL sp_add_film_nomination(1, 2025, 1, 55, FALSE);

-- Make Neon River the sole Best Picture winner in 2025:
CALL sp_set_winner(1, 2025, 1, 55);

-- Checks for duplicates and winner conflicts.
CALL sp_add_film_nomination(1, 2025, 1, 54, FALSE);

-- Attempting to add another winner in 2025 Best Picture:
INSERT INTO FilmNomination(festival_id,year,category_id,film_id,is_winner)
VALUES (1, 2025, 1, 54, TRUE);

-- Checks for duplicates and winner conflicts.
UPDATE FilmNomination
SET film_id = 55
WHERE fnomination_id = 80;

-- Part 5:
quit
python3 -m pip install mysql-connector-python
python assignmentPart5_22222158.py

-- Loads commands from the file
-- SOURCE assignmentCommands_22222158.sql
