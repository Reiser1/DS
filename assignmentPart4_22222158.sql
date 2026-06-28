-- Identifies the author (you) for the script header.
-- Hasan Zaki Rizvi
-- Identifies your student number in the script header.
-- 22222158

-- Marker heading for Part 4 of the assignment; no operational effect.
-- Part 4

-- Marker heading for the TRIGGERS section; no operational effect.
-- TRIGGERS 
-- Change the MySQL statement terminator from ';' to '$$' so multi-statement trigger definitions don’t end prematurely.
DELIMITER $$

-- Block comment describing Trigger T1 purpose: BEFORE INSERT timing, prevents duplicate nominations, enforces single winner.
 /* T1: BEFORE INSERT on FilmNomination
    - Prevent duplicate film nomination in same edition+category
    - Ensure only one winner per edition+category */

-- CREATE TRIGGER starts a trigger definition named 'trg_filmnomination_bi_rules'.
CREATE TRIGGER trg_filmnomination_bi_rules
-- BEFORE INSERT timing means code runs before a new row is inserted into the target table.
BEFORE INSERT ON FilmNomination
-- FOR EACH ROW means this code executes once per row that would be inserted (row-level trigger).
FOR EACH ROW
-- BEGIN starts the trigger’s compound (multi-statement) body.
BEGIN
  -- DECLARE defines a local integer variable v_dup, defaulting to 0, to hold duplicate-count results.
  DECLARE v_dup INT DEFAULT 0;
  -- DECLARE defines a local integer variable v_winners, defaulting to 0, to hold existing-winner counts.
  DECLARE v_winners INT DEFAULT 0;

  -- Comment describing next query: check if the exact same nomination already exists (duplicate prevention).
  -- Duplicate nomination check
  -- SELECT COUNT(*) INTO assigns the count of matching rows to v_dup; NEW.* refers to the incoming row’s column values.
  SELECT COUNT(*) INTO v_dup
  -- FROM clause: search within the FilmNomination table (the same table the trigger is on).
  FROM FilmNomination
  -- WHERE compares edition+category+film of existing rows with the incoming row (NEW) to detect duplicates.
  WHERE festival_id = NEW.festival_id
    -- AND chains conditions; compares the NEW.year value to existing rows’ year.
    AND year        = NEW.year
    -- AND compares the NEW.category_id value to existing rows’ category_id.
    AND category_id = NEW.category_id
    -- AND compares the NEW.film_id value to existing rows’ film_id.
    AND film_id     = NEW.film_id;

  -- IF checks whether any duplicates were found (v_dup > 0).
  IF v_dup > 0 THEN
    -- SIGNAL raises a user-defined error with SQLSTATE '45000' (generic error), aborting the insert.
    SIGNAL SQLSTATE '45000'
      -- SET MESSAGE_TEXT provides a human-readable error message visible to clients.
      SET MESSAGE_TEXT = 'Duplicate film nomination for this edition/category';
  -- END IF closes the duplicate-check IF block.
  END IF;

  -- Comment describes the next block: enforce single winner if the incoming row is marked as a winner.
  -- Single winner check
  -- IF tests whether the incoming row’s is_winner boolean is TRUE (MySQL treats BOOLEAN as TINYINT(1)).
  IF NEW.is_winner THEN
    -- COUNT how many winners already exist for the same (festival_id, year, category_id); store in v_winners.
    SELECT COUNT(*) INTO v_winners
    -- Search in FilmNomination table.
    FROM FilmNomination
    -- Match the same festival slot as the incoming row.
    WHERE festival_id = NEW.festival_id
      -- Match the same edition year as the incoming row.
      AND year        = NEW.year
      -- Match the same award category as the incoming row.
      AND category_id = NEW.category_id
      -- Only rows that are already marked winner (TRUE).
      AND is_winner   = TRUE;

    -- If there’s already a winner (count > 0), raise an error to enforce single-winner rule.
    IF v_winners > 0 THEN
      -- SIGNAL throws an exception with SQLSTATE '45000', aborting the insert.
      SIGNAL SQLSTATE '45000'
        -- Provide a descriptive error message to the caller.
        SET MESSAGE_TEXT = 'A winner already exists for this edition/category';
    -- END IF closes the inner single-winner check.
    END IF;
  -- END IF closes the “if NEW.is_winner” check.
  END IF;
-- END closes the trigger body; the next delimiter ($$) will terminate the CREATE TRIGGER statement.
END$$


-- Block comment describing Trigger T2 purpose: BEFORE UPDATE timing, prevents duplicates after edits, enforces single winner on toggle to TRUE.
 /* T2: BEFORE UPDATE on FilmNomination
    - Prevent duplicates after edits (including changing year/category/film)
    - Enforce single winner when turning a row to winner=TRUE */

-- CREATE TRIGGER starts a trigger definition named 'trg_filmnomination_bu_rules'.
CREATE TRIGGER trg_filmnomination_bu_rules
-- BEFORE UPDATE means this runs before an existing row is updated, allowing validation and aborting if needed.
BEFORE UPDATE ON FilmNomination
-- FOR EACH ROW indicates row-level trigger, run once per affected row (OLD=pre-update values, NEW=post-update values).
FOR EACH ROW
-- BEGIN starts the compound body of the update trigger.
BEGIN
  -- Local variable v_dup stores count of potential duplicates in the destination slot after the update.
  DECLARE v_dup INT DEFAULT 0;
  -- Local variable v_winners stores how many winners exist in the target slot (excluding this row).
  DECLARE v_winners INT DEFAULT 0;

  -- Comment: check if the updated row would duplicate an existing nomination; exclude itself by PK.
  -- Duplicate nomination check (exclude self)
  -- SELECT COUNT(*) INTO gathers the number of rows conflicting with the proposed NEW values.
  SELECT COUNT(*) INTO v_dup
  -- FROM FilmNomination scans the same table for conflicting rows.
  FROM FilmNomination
  -- WHERE matches the target festival slot after update.
  WHERE festival_id = NEW.festival_id
    -- AND matches the target edition year after update.
    AND year        = NEW.year
    -- AND matches the target category after update.
    AND category_id = NEW.category_id
    -- AND matches the target film after update.
    AND film_id     = NEW.film_id
    -- Exclude the current row by primary key (avoid self-counting).
    AND fnomination_id <> OLD.fnomination_id;

  -- IF any duplicate would result, raise an error and block the update.
  IF v_dup > 0 THEN
    -- SIGNAL SQLSTATE '45000' throws a controlled exception.
    SIGNAL SQLSTATE '45000'
      -- Provide a helpful error message to the client.
      SET MESSAGE_TEXT = 'Duplicate film nomination for this edition/category';
  -- END IF ends the duplicate check block.
  END IF;

  -- Comment: enforce single-winner only when flipping from not-winner to winner (prevents unnecessary blocking).
  -- Single winner check only when switching to TRUE
  -- IF tests a transition: NEW.is_winner becomes TRUE while OLD was NULL or FALSE.
  IF NEW.is_winner = TRUE AND (OLD.is_winner IS NULL OR OLD.is_winner = FALSE) THEN
    -- Count existing winners in the target slot (excluding this row), store in v_winners.
    SELECT COUNT(*) INTO v_winners
    -- FROM FilmNomination checks the same table.
    FROM FilmNomination
    -- WHERE scopes by target festival slot.
    WHERE festival_id = NEW.festival_id
      -- AND scopes by target year.
      AND year        = NEW.year
      -- AND scopes by target category.
      AND category_id = NEW.category_id
      -- Only rows currently marked winner.
      AND is_winner   = TRUE
      -- Exclude this row using its primary key (OLD) to avoid self-conflict.
      AND fnomination_id <> OLD.fnomination_id;

    -- If another winner exists, abort the update to enforce single-winner rule.
    IF v_winners > 0 THEN
      -- SIGNAL SQLSTATE '45000' raises an application error.
      SIGNAL SQLSTATE '45000'
        -- Error message indicates conflict with an existing winner.
        SET MESSAGE_TEXT = 'Another winner already exists for this edition/category';
    -- END IF closes single-winner enforcement block.
    END IF;
  -- END IF closes “toggle to TRUE” condition.
  END IF;
-- END closes the BEFORE UPDATE trigger body.
END$$

-- Restore the default MySQL statement terminator back to ';' for ordinary statements to follow.
DELIMITER ;

-- Marker heading for the STORED PROCEDURES section; no operational effect.
-- STORED PROCEDURES

-- Switch delimiter again to '$$' to define multi-statement stored procedures safely.
DELIMITER $$

-- Block comment describing Procedure P1: validates EditionCategory exists, then inserts; relies on triggers for further rules.
 /* P1: Safe insert for a film nomination.
    - Validates EditionCategory exists.
    - Relies on the triggers to block dups / second winners. */

-- CREATE PROCEDURE defines a stored routine named 'sp_add_film_nomination' with input parameters.
CREATE PROCEDURE sp_add_film_nomination(
    -- IN declares an input parameter p_festival (festival_id) of type INT.
    IN p_festival   INT,
    -- IN declares input parameter p_year (edition year) of type SMALLINT.
    IN p_year       SMALLINT,
    -- IN declares input parameter p_category (category_id) of type INT.
    IN p_category   INT,
    -- IN declares input parameter p_film (film_id) of type INT.
    IN p_film       INT,
    -- IN declares input parameter p_is_winner (boolean winner flag).
    IN p_is_winner  BOOLEAN
)
-- BEGIN starts the procedure body.
BEGIN
  -- Local int variable v_ec will hold the count of matching EditionCategory rows.
  DECLARE v_ec INT DEFAULT 0;

  -- Comment: pre-check composite FK target so we can raise a friendly error instead of raw FK failure.
  -- EditionCategory must exist (FK is composite; check first for clearer error)
  -- SELECT COUNT(*) INTO v_ec stores how many EditionCategory rows match the given (festival, year, category).
  SELECT COUNT(*) INTO v_ec
  -- FROM scans the EditionCategory linking table.
  FROM EditionCategory
  -- WHERE filters by the provided input parameters p_festival, p_year, and p_category.
  WHERE festival_id = p_festival AND year = p_year AND category_id = p_category;

  -- IF no EditionCategory exists (v_ec = 0), raise an error and abort.
  IF v_ec = 0 THEN
    -- SIGNAL raises a user-defined exception with generic SQLSTATE '45000'.
    SIGNAL SQLSTATE '45000'
      -- MESSAGE_TEXT gives a descriptive reason for failure back to the caller.
      SET MESSAGE_TEXT = 'EditionCategory does not exist for given festival/year/category';
  -- END IF closes the existence check block.
  END IF;

  -- INSERT adds a new row to FilmNomination using the provided inputs; triggers will enforce rules.
  INSERT INTO FilmNomination (festival_id, year, category_id, film_id, is_winner)
  -- VALUES binds each column (left) to a parameter (right) in order.
  VALUES (p_festival, p_year, p_category, p_film, p_is_winner);
-- END closes the stored procedure body; next '$$' ends CREATE PROCEDURE.
END$$

-- Block comment describing Procedure P2: ensures a single winner by clearing others, then setting/creating the desired winner.
 /* P2: Set the sole winner for a year+category.
    - Clears any existing winners.
    - If the film isn’t nominated yet, inserts it as the winner. */

-- CREATE PROCEDURE defines a routine named 'sp_set_winner' with input parameters to identify slot and film.
CREATE PROCEDURE sp_set_winner(
    -- IN parameter p_festival selects the festival (matches festival_id).
    IN p_festival INT,
    -- IN parameter p_year selects the edition year.
    IN p_year     SMALLINT,
    -- IN parameter p_category selects the category (matches category_id).
    IN p_category INT,
    -- IN parameter p_film identifies the target film to become the winner.
    IN p_film     INT
)
-- BEGIN starts the procedure’s compound body.
BEGIN
  -- Local v_rows will capture how many rows were affected by the "set winner" UPDATE; used to detect missing nomination.
  DECLARE v_rows INT DEFAULT 0;

  -- Comment: first clear any winners in the target slot so we can enforce a single winner.
  -- Clear any current winners in that slot
  -- UPDATE sets is_winner to FALSE for all nominations in the specified (festival, year, category).
  UPDATE FilmNomination
  SET is_winner = FALSE
  -- WHERE targets only the specified slot defined by the input parameters.
  WHERE festival_id = p_festival
    -- AND further restricts to the specific edition year.
    AND year        = p_year
    -- AND further restricts to the specific category id.
    AND category_id = p_category;

  -- Comment: now try to set the intended film as the winner within the same slot.
  -- Try to mark an existing nomination as winner
  -- UPDATE sets is_winner = TRUE for the intended film in the target slot, if such a nomination exists.
  UPDATE FilmNomination
  SET is_winner = TRUE
  -- WHERE scopes to the same slot defined above.
  WHERE festival_id = p_festival
    -- AND restricts to the given edition year.
    AND year        = p_year
    -- AND restricts to the given category id.
    AND category_id = p_category
    -- AND targets the specific film id to win.
    AND film_id     = p_film;

  -- SET assigns the number of rows affected by the previous UPDATE to v_rows; ROW_COUNT() is a MySQL function.
  SET v_rows = ROW_COUNT();

  -- Comment: if no row was updated (v_rows = 0), the film wasn’t nominated in that slot; insert it as the winner now.
  -- If no nomination existed, add it as the winner
  -- IF checks whether previous UPDATE set nothing; if so, we insert via the safe proc which also validates and triggers checks.
  IF v_rows = 0 THEN
    -- CALL invokes another stored procedure; here it inserts the film as a winner (p_is_winner = TRUE).
    CALL sp_add_film_nomination(p_festival, p_year, p_category, p_film, TRUE);
  -- END IF closes the conditional insertion block.
  END IF;
-- END closes the stored procedure body; next '$$' terminates the CREATE PROCEDURE.
END$$

-- Restore the standard statement delimiter to ';' so normal SQL statements work as expected after this script.
DELIMITER ;
