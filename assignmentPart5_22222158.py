# Header note explaining who authored the script; purely informational for assessors.
## Hasan Zaki Rizvi
# Header note with student ID; again informational and not executed.
## 22222158
# Example command to run the script showing CLI flags; this is a comment, not executed.
## python3 assignmentPart5_22222158.py --user dsuser --database Rizvi_22222158

# Import the standard library module for interacting with the operating system (env vars, paths, etc.).
import os
# Import the standard library module for system-specific parameters and functions (stderr, exit, argv).
import sys
# Import the command-line argument parsing library to build a CLI for this script.
import argparse
# Import a secure password prompt utility (does not echo input) for interactive password entry.
import getpass
# Import contextmanager decorator to easily create a with-statement context for DB connections.
from contextlib import contextmanager

# Import the MySQL Connector/Python top-level package to connect to a MySQL database.
import mysql.connector # type: ignore
# Import named error codes (e.g., ER_ACCESS_DENIED_ERROR), although not used directly here.
from mysql.connector import errorcode # type: ignore

# -----------------------------
# CLI / ENV CONFIG
# -----------------------------

# Define a function to parse command-line arguments and environment variables.
def parse_args():
    # Create an ArgumentParser that will produce help text and parse options for this program.
    p = argparse.ArgumentParser(description="Film Festival DB — Part 5 demo")
    # Add --host option; default comes from env MYSQL_HOST, falling back to localhost "127.0.0.1".
    p.add_argument("--host", default=os.getenv("MYSQL_HOST", "127.0.0.1"))
    # Add --port option as integer; default from env MYSQL_PORT, else 3306 (the default MySQL port).
    p.add_argument("--port", type=int, default=int(os.getenv("MYSQL_PORT", 3306)))
    # Add --user option; default from env MYSQL_USER (may be None to trigger interactive prompt later).
    p.add_argument("--user", default=os.getenv("MYSQL_USER"))
    # Add --password option; default from env MYSQL_PASS; if None we’ll prompt securely with getpass.
    p.add_argument("--password", default=os.getenv("MYSQL_PASS"))
    # Add --database option; default from env MYSQL_DB, else a fallback DB name (override in CLI).
    p.add_argument("--database", default=os.getenv("MYSQL_DB", "Rizvi_12345678"))
    # Parse argv and return a namespace with attributes host/port/user/password/database.
    return p.parse_args()

# -----------------------------
# DB UTILS
# -----------------------------

# Define a context manager to open/close a MySQL connection safely using the with-statement.
@contextmanager
def connect_db(cfg):
    # Initialize connection variable to None so we can reference it in the except block.
    conn = None
    # Start of the try block where we attempt to connect to MySQL.
    try:
        # Create a new MySQL connection using settings from cfg; autocommit disabled for explicit control.
        conn = mysql.connector.connect(
            host=cfg.host,
            port=cfg.port,
            user=cfg.user,
            password=cfg.password,
            database=cfg.database,
            autocommit=False,
        )
        # Yield the live connection back to the caller’s with-block body.
        yield conn
        # After the with-block completes without exception, close the database connection cleanly.
        conn.close()
    # Catch MySQL-specific connector errors (e.g., access denied, unknown DB, network issues).
    except mysql.connector.Error as e:
        # Print a readable error message to standard error for visibility in logs/CI.
        print(f"[MySQL ERROR] {e}", file=sys.stderr)
        # If a connection object exists and is still open, close it to free resources.
        if conn and conn.is_connected():
            conn.close()
        # Exit the program with status code 2 to indicate failure to callers/CI pipelines.
        sys.exit(2)

# Define a helper to pretty-print a result set from a cursor in a simple fixed-width table.
def print_result(cursor, title=None, limit=20):
    # If a title was provided, print a section header for clarity in output.
    if title:
        print(f"\n--- {title} ---")
    # Fetch all remaining rows from the cursor (be mindful for very large result sets).
    rows = cursor.fetchall()
    # Access the column names of the current result set to print a header row.
    cols = cursor.column_names
    # Compute the display width for each column based on header and up to 'limit' rows (for neat alignment).
    widths = [max(len(str(c)), *(len(str(r[i])) for r in rows[:limit])) for i, c in enumerate(cols)]
    # Build the header string by left-justifying each column name to its computed width and joining with pipes.
    hdr = " | ".join(str(c).ljust(widths[i]) for i, c in enumerate(cols))
    # Print the header line.
    print(hdr)
    # Print a separator line sized to the header length for visual separation.
    print("-" * len(hdr))
    # Iterate through up to 'limit' rows and print each field left-justified to its column width.
    for r in rows[:limit]:
        print(" | ".join(str(r[i]).ljust(widths[i]) for i in range(len(cols))))
    # If there were more rows than the display limit, print a note indicating how many were omitted.
    if len(rows) > limit:
        print(f"... ({len(rows) - limit} more rows)")

# -----------------------------
# QUERIES FROM PART 3
# -----------------------------

# Define a dictionary mapping labels to SQL query strings for reuse and display.
QUERIES = {
    # Key for the “ceremony calendar” query; value is a multi-line SQL string.
    "Q2_ceremony_calendar": """
        SELECT year AS edition_year,
               DATE_FORMAT(start_date, '%M %e, %Y') AS ceremony_date,
               DAYNAME(start_date) AS weekday
        FROM Edition
        ORDER BY year;
    """,
    # Key for “Best Picture winners by year”; value is the associated SQL with joins and filters.
    "Q5_best_picture_winners": """
        SELECT n.year, f.title AS best_picture
        FROM FilmNomination n
        JOIN Film f          ON f.film_id = n.film_id
        JOIN AwardCategory c ON c.category_id = n.category_id
        WHERE c.name = 'OUTSTANDING PICTURE' AND n.is_winner = TRUE
        ORDER BY n.year;
    """,
    # Key for “Top 5 most-nominated films (+wins)”; query counts nominations and sums boolean wins.
    "Q6_top5_most_nominated": """
        SELECT f.title,
               COUNT(*)                AS nominations,
               SUM(n.is_winner = TRUE) AS wins
        FROM FilmNomination n
        JOIN Film f ON f.film_id = n.film_id
        GROUP BY f.film_id, f.title
        ORDER BY nominations DESC, wins DESC, f.title
        LIMIT 5;
    """,
    # Key for “2020 winners by category (festival 1)”; LEFT JOIN allows categories with no winner.
    "Q7_2020_winners_by_category": """
        SELECT c.name AS category,
               COALESCE(f.title, '(no winner)') AS winner_film
        FROM EditionCategory ec
        JOIN AwardCategory c ON c.category_id = ec.category_id
        LEFT JOIN FilmNomination n
               ON n.festival_id = ec.festival_id
              AND n.year        = ec.year
              AND n.category_id = ec.category_id
              AND n.is_winner   = TRUE
        LEFT JOIN Film f ON f.film_id = n.film_id
        WHERE ec.festival_id = 1 AND ec.year = 2020
        ORDER BY c.name;
    """,
}

# -----------------------------
# CRUD DEMO (uses procs from Part 4)
# -----------------------------

# Define a function that demonstrates create/read/update/delete flows using stored procedures you wrote in Part 4.
def crud_demo(conn):
    # Docstring describing the three steps of the demo (insert, update winner, delete cleanup).
    """
    1) INSERT a new nomination (2025, Art Direction, 'Desert Skies') using sp_add_film_nomination
    2) UPDATE winner (2025 Best Picture -> 'Neon River') using sp_set_winner
    3) DELETE the inserted nomination to clean up
    """
    # Create a cursor object for executing SQL statements and calling stored procedures.
    cur = conn.cursor()

    # Print a section header to delineate the demo portion in console output.
    print("\n---- DEMO")

    # Print a message explaining the insert action about to happen, for clarity to the user.
    print("-> Inserting nomination (2025, ART DIRECTION, Desert Skies) via stored procedure...")
    # Call stored procedure sp_add_film_nomination with arguments (festival=1, year=2025, category=2, film=54, is_winner=False).
    cur.callproc("sp_add_film_nomination", (1, 2025, 2, 54, False))  # (festival, year, category, film, is_winner)
    # Commit the transaction so the inserted row becomes visible to subsequent queries and other sessions.
    conn.commit()

    # Execute a SELECT to fetch the inserted row details for confirmation and display.
    cur.execute("""
        SELECT year, c.name AS category, f.title AS film, is_winner
        FROM FilmNomination n
        JOIN Film f ON f.film_id = n.film_id
        JOIN AwardCategory c ON c.category_id = n.category_id
        WHERE n.festival_id=1 AND n.year=2025 AND n.category_id=2 AND n.film_id=54
        ORDER BY n.fnomination_id DESC LIMIT 1;
    """)
    # Pretty-print the result set with a label “After INSERT” to show current state.
    print_result(cur, "After INSERT")

    # Print a message explaining the winner update action that will be performed next.
    print("-> Setting 2025 Best Picture winner to 'Neon River' via stored procedure...")
    # Call stored procedure sp_set_winner to set film_id=55 as the sole winner for (festival=1, year=2025, category=1).
    cur.callproc("sp_set_winner", (1, 2025, 1, 55))  # (festival, year, category, film)
    # Commit the transaction so the winner change is persisted.
    conn.commit()

    # Execute a SELECT to verify which film is the winner for the 2025 OUTSTANDING PICTURE category.
    cur.execute("""
        SELECT year, c.name AS category, f.title AS winner_film
        FROM FilmNomination n
        JOIN AwardCategory c ON c.category_id = n.category_id
        JOIN Film f ON f.film_id = n.film_id
        WHERE n.festival_id=1 AND n.year=2025 AND c.name='OUTSTANDING PICTURE' AND n.is_winner=TRUE;
    """)
    # Pretty-print the winner verification result with a label “After UPDATE (winner set)”.
    print_result(cur, "After UPDATE (winner set)")

    # Print a message indicating the cleanup delete action to remove the demo nomination.
    print("-> Deleting the inserted 2025 Art Direction nomination for 'Desert Skies'...")
    # Execute a DELETE to remove the specific nomination row inserted earlier (keeps DB tidy after demo).
    cur.execute("""
        DELETE FROM FilmNomination
        WHERE festival_id=1 AND year=2025 AND category_id=2 AND film_id=54;
    """)
    # Commit so the deletion is finalized and visible outside this transaction.
    conn.commit()

    # Execute a SELECT COUNT(*) to confirm that the row no longer exists (should return 0).
    cur.execute("""
        SELECT COUNT(*) AS remaining
        FROM FilmNomination
        WHERE festival_id=1 AND year=2025 AND category_id=2 AND film_id=54;
    """)
    # Pretty-print the count with label “After DELETE (should be 0 rows)” to confirm the cleanup succeeded.
    print_result(cur, "After DELETE (should be 0 rows)")
    # Close the cursor to release server-side resources; good hygiene after finishing with it.
    cur.close()

# -----------------------------
# MAIN 
# -----------------------------

# Define the program’s entry point function housing argument parsing and execution flow.
def main():
    # Parse CLI args (with env fallbacks) into a simple namespace for configuration.
    cfg = parse_args()
    # If no user was provided via CLI/env, prompt interactively on stdin to get the username.
    if not cfg.user:
        cfg.user = input("MySQL user: ").strip()
    # If password is explicitly None (not provided), use a secure prompt that doesn’t echo to gather it.
    if cfg.password is None:
        cfg.password = getpass.getpass("MySQL password: ")

    # Use the connect_db context manager to open a DB connection and ensure it is closed afterwards.
    with connect_db(cfg) as conn:
        # Create a cursor to run SQL statements for the non-demo queries.
        cur = conn.cursor()

        # Loop over the QUERIES dict; for each key/sql pair, execute and print the results.
        for key, sql in QUERIES.items():
            # Execute the current SQL query against the database.
            cur.execute(sql)
            # Pretty-print the result with the query key as a section title.
            print_result(cur, title=key)

        # Call the CRUD demonstration using stored procedures and transactional commits.
        crud_demo(conn)

        # Close the cursor for the main query loop to release resources.
        cur.close()

# Standard Python idiom: only run main() when this file is executed directly (not when imported as a module).
if __name__ == "__main__":
    # Invoke the main function to start the program.
    main()
