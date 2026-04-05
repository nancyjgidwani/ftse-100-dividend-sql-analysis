import pandas as pd
import yfinance as yf


# 15 FTSE 100 companies across 5 sectors.
# Yahoo Finance uses the ".L" suffix for London-listed shares.
COMPANIES = [
    {"ticker": "AZN.L", "company_name": "AstraZeneca", "sector": "Healthcare"},
    {"ticker": "GSK.L", "company_name": "GSK", "sector": "Healthcare"},
    {"ticker": "ULVR.L", "company_name": "Unilever", "sector": "Consumer Staples"},
    {"ticker": "DGE.L", "company_name": "Diageo", "sector": "Consumer Staples"},
    {"ticker": "TSCO.L", "company_name": "Tesco", "sector": "Consumer Staples"},
    {"ticker": "LSEG.L", "company_name": "London Stock Exchange Group", "sector": "Financials"},
    {"ticker": "HLMA.L", "company_name": "Halma", "sector": "Industrials"},
    {"ticker": "REL.L", "company_name": "RELX", "sector": "Industrials"},
    {"ticker": "LGEN.L", "company_name": "Legal & General", "sector": "Financials"},
    {"ticker": "MNG.L", "company_name": "M&G", "sector": "Financials"},
    {"ticker": "NG.L", "company_name": "National Grid", "sector": "Utilities"},
    {"ticker": "SSE.L", "company_name": "SSE", "sector": "Utilities"},
    {"ticker": "UU.L", "company_name": "United Utilities", "sector": "Utilities"},
    {"ticker": "INF.L", "company_name": "Informa", "sector": "Communication Services"},
    {"ticker": "WPP.L", "company_name": "WPP", "sector": "Communication Services"},
]

START_DATE = "2014-01-01"
END_DATE = "2024-12-31"
OUTPUT_FOLDER = "data"


def build_companies_table():
    """Create the companies table from the fixed company list."""
    companies_df = pd.DataFrame(COMPANIES)
    return companies_df[["ticker", "company_name", "sector"]]


def build_stock_prices_table(companies_df):
    """
    Download monthly closing prices for each company.

    interval="1mo" returns monthly rows, which fits the SQL project better
    than daily data and keeps the dataset beginner-friendly.
    """
    all_prices = []

    for _, row in companies_df.iterrows():
        ticker = row["ticker"]
        company_name = row["company_name"]

        price_df = yf.Ticker(ticker).history(
            start=START_DATE,
            end=END_DATE,
            interval="1mo",
            auto_adjust=False,
            actions=False,
        )

        if price_df.empty:
            print(f"No price data found for {ticker}")
            continue

        price_df = price_df.reset_index()
        price_df["date"] = pd.to_datetime(price_df["Date"]).dt.date
        price_df["close_price"] = price_df["Close"].round(2)
        price_df["ticker"] = ticker
        price_df["company_name"] = company_name

        price_df = price_df[["ticker", "company_name", "date", "close_price"]]
        all_prices.append(price_df)
        print(f"Downloaded monthly prices for {ticker}")

    return pd.concat(all_prices, ignore_index=True)


def build_dividends_table(companies_df):
    """
    Download dividend events and keep only 2014-2024 observations.

    yfinance returns every dividend payment date, so we filter the period
    and rename the columns to match the SQLite table design.
    """
    all_dividends = []

    for _, row in companies_df.iterrows():
        ticker = row["ticker"]
        company_name = row["company_name"]

        dividend_series = yf.Ticker(ticker).dividends
        if dividend_series.empty:
            print(f"No dividend data found for {ticker}")
            continue

        dividend_df = dividend_series.reset_index()
        dividend_df.columns = ["ex_date", "dividend_per_share"]
        dividend_df["ex_date"] = pd.to_datetime(dividend_df["ex_date"])

        dividend_df = dividend_df[
            (dividend_df["ex_date"] >= START_DATE) & (dividend_df["ex_date"] <= END_DATE)
        ].copy()

        if dividend_df.empty:
            print(f"No dividends in chosen date range for {ticker}")
            continue

        dividend_df["ex_date"] = dividend_df["ex_date"].dt.date
        dividend_df["dividend_per_share"] = dividend_df["dividend_per_share"].round(4)
        dividend_df["ticker"] = ticker
        dividend_df["company_name"] = company_name

        dividend_df = dividend_df[
            ["ticker", "company_name", "ex_date", "dividend_per_share"]
        ]
        all_dividends.append(dividend_df)
        print(f"Downloaded dividends for {ticker}")

    return pd.concat(all_dividends, ignore_index=True)


def main():
    companies_df = build_companies_table()
    stock_prices_df = build_stock_prices_table(companies_df)
    dividends_df = build_dividends_table(companies_df)

    companies_df.to_csv(f"{OUTPUT_FOLDER}/companies.csv", index=False)
    stock_prices_df.to_csv(f"{OUTPUT_FOLDER}/stock_prices.csv", index=False)
    dividends_df.to_csv(f"{OUTPUT_FOLDER}/dividends.csv", index=False)

    print("\nCSV export complete.")
    print(f"companies rows: {len(companies_df)}")
    print(f"stock_prices rows: {len(stock_prices_df)}")
    print(f"dividends rows: {len(dividends_df)}")


if __name__ == "__main__":
    main()
