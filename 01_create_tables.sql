-- Step 2: Create the 3 SQLite tables in DB Browser for SQLite

-- This table stores one row per company.
CREATE TABLE companies (
    ticker TEXT PRIMARY KEY,
    company_name TEXT NOT NULL,
    sector TEXT NOT NULL
);

-- This table stores one row per company per month.
-- date is saved as TEXT in YYYY-MM-DD format, which works well in SQLite.
CREATE TABLE stock_prices (
    ticker TEXT NOT NULL,
    company_name TEXT NOT NULL,
    date TEXT NOT NULL,
    close_price REAL NOT NULL,
    FOREIGN KEY (ticker) REFERENCES companies (ticker)
);

-- This table stores one row per dividend event.
CREATE TABLE dividends (
    ticker TEXT NOT NULL,
    company_name TEXT NOT NULL,
    ex_date TEXT NOT NULL,
    dividend_per_share REAL NOT NULL,
    FOREIGN KEY (ticker) REFERENCES companies (ticker)
);

-- Optional check queries after import
SELECT COUNT(*) AS companies_rows FROM companies;
SELECT COUNT(*) AS stock_prices_rows FROM stock_prices;
SELECT COUNT(*) AS dividends_rows FROM dividends;
