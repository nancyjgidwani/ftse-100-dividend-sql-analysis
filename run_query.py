import math
import sqlite3
import sys


DB_PATH = "ftse_dividend_project.db"


def main():
    query = sys.argv[1]
    conn = sqlite3.connect(DB_PATH)
    conn.create_function("POWER", 2, math.pow)
    conn.create_function("SQRT", 1, math.sqrt)
    cur = conn.cursor()
    rows = cur.execute(query).fetchall()
    headers = [description[0] for description in cur.description]

    print(" | ".join(headers))
    print("-" * 80)
    for row in rows:
        print(" | ".join(str(value) for value in row))

    conn.close()


if __name__ == "__main__":
    main()
