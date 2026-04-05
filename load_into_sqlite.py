import sqlite3
from pathlib import Path

import pandas as pd


PROJECT_DIR = Path(__file__).resolve().parent
DATA_DIR = PROJECT_DIR / "data"
DB_PATH = PROJECT_DIR / "ftse_dividend_project.db"


def main():
    companies = pd.read_csv(DATA_DIR / "companies.csv")
    stock_prices = pd.read_csv(DATA_DIR / "stock_prices.csv")
    dividends = pd.read_csv(DATA_DIR / "dividends.csv")

    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()

    cursor.executescript(
        """
        DROP TABLE IF EXISTS dividends;
        DROP TABLE IF EXISTS stock_prices;
        DROP TABLE IF EXISTS companies;

        CREATE TABLE companies (
            ticker TEXT PRIMARY KEY,
            company_name TEXT NOT NULL,
            sector TEXT NOT NULL
        );

        CREATE TABLE stock_prices (
            ticker TEXT NOT NULL,
            company_name TEXT NOT NULL,
            date TEXT NOT NULL,
            close_price REAL NOT NULL,
            FOREIGN KEY (ticker) REFERENCES companies (ticker)
        );

        CREATE TABLE dividends (
            ticker TEXT NOT NULL,
            company_name TEXT NOT NULL,
            ex_date TEXT NOT NULL,
            dividend_per_share REAL NOT NULL,
            FOREIGN KEY (ticker) REFERENCES companies (ticker)
        );
        """
    )

    companies.to_sql("companies", conn, if_exists="append", index=False)
    stock_prices.to_sql("stock_prices", conn, if_exists="append", index=False)
    dividends.to_sql("dividends", conn, if_exists="append", index=False)

    checks = {
        "companies": cursor.execute("SELECT COUNT(*) FROM companies").fetchone()[0],
        "stock_prices": cursor.execute("SELECT COUNT(*) FROM stock_prices").fetchone()[0],
        "dividends": cursor.execute("SELECT COUNT(*) FROM dividends").fetchone()[0],
    }

    conn.commit()
    conn.close()

    print(f"Database created: {DB_PATH}")
    print(f"companies rows: {checks['companies']}")
    print(f"stock_prices rows: {checks['stock_prices']}")
    print(f"dividends rows: {checks['dividends']}")


if __name__ == "__main__":
    main()
