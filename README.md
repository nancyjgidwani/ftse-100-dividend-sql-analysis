# FTSE 100 Dividend Consistency & Price Stability Analysis

## Project Overview

This project analyses 15 FTSE 100 companies across 5 sectors to answer a simple business question:

**Which FTSE 100 companies have grown dividends most consistently over 10 years, and does that correlate with lower share price volatility?**

The analysis combines dividend history and monthly share price data from 2014 to 2024. The goal is to identify companies that may offer a more dependable income profile while also showing relatively stable market performance.

This project was built using:

- Python and `yfinance` to collect and export the data
- SQLite to store and query the data
- SQL to calculate dividend consistency, growth, yield, and price volatility

## Business Context

For income-focused investors, dividend consistency can be a useful signal of financial resilience and management confidence. However, a high dividend alone does not necessarily mean a stock is lower risk.

This analysis looks at both sides of the question:

- **Dividend strength**: Did the company keep paying and growing dividends over time?
- **Price stability**: Did the company’s share price move less sharply than peers?

By combining these measures, the project aims to highlight companies that balance shareholder income growth with lower volatility.

## Dataset

The project uses three tables:

- `companies`: ticker, company name, sector
- `stock_prices`: monthly closing prices from 2014 to 2024
- `dividends`: dividend payments from 2014 to 2024

Sample coverage:

- 15 FTSE 100 companies
- 5 sectors
- 1,911 monthly stock price records
- 353 dividend payment records

## Approach

The analysis was built in stages:

1. Identify companies that paid dividends every year from 2014 to 2024.
2. Measure which companies increased annual dividends every year.
3. Calculate 5-year dividend CAGR to assess recent dividend growth momentum.
4. Estimate dividend yield using 2024 total dividends and the latest 2024 share price.
5. Measure price volatility using the standard deviation of monthly returns.
6. Rank companies using a combined score based on:
   - dividend growth consistency
   - 5-year dividend CAGR
   - price stability

## Key Findings

### 1. Dividend consistency was strong across most of the sample

12 of the 15 companies paid dividends in every year from 2014 to 2024. This suggests that steady dividend payments are common among established FTSE 100 firms in defensive and mature sectors.

### 2. Only a smaller group achieved uninterrupted annual dividend growth

The strictest measure of dividend consistency was whether annual dividends increased every year. Only four companies met this test:

- Halma
- Legal & General
- RELX
- United Utilities

This shows that maintaining dividend payments is far easier than growing them every year.

### 3. Recent dividend growth leaders were not always the highest-yielding stocks

London Stock Exchange Group delivered the strongest 5-year dividend CAGR in the sample. Tesco, RELX, and Halma also performed well on recent growth.

By contrast, the highest 2024 dividend yields came from:

- M&G
- Legal & General
- National Grid

This highlights an important investment trade-off: higher yield does not automatically mean stronger long-term dividend growth.

### 4. Lower volatility and stronger dividend growth did overlap for some companies

RELX had the lowest monthly price volatility in the sample and also ranked very strongly on dividend growth measures. National Grid and Diageo also combined relatively stable share prices with respectable dividend characteristics.

This suggests that, in some cases, stronger dividend consistency can align with lower share price volatility, although the relationship is not universal.

### 5. RELX ranked strongest overall in the combined model

Using a combined ranking of:

- dividend growth consistency
- 5-year dividend CAGR
- monthly price stability

RELX ranked first overall. National Grid and London Stock Exchange Group also placed highly, though for different reasons:

- RELX stood out for both strong growth and very low volatility
- National Grid combined good consistency with stable prices
- London Stock Exchange Group delivered excellent growth, but with weaker price stability than the top defensive names

## Conclusion

The analysis suggests that the best all-round dividend profiles were not necessarily the highest-yielding stocks. Instead, the strongest candidates were companies that combined:

- repeat dividend growth
- positive medium-term dividend momentum
- relatively stable share prices

In this sample, **RELX** emerged as the strongest balance of dividend consistency and price stability.

More broadly, the findings suggest that dividend quality may be more informative than dividend yield alone when screening FTSE 100 companies for defensiveness and consistency.

## Files Included

- [data_pull.py](C:/Users/nancy/my-portfolio/sql-ftse-dividend-project/data_pull.py): Python script used to download the data
- [ftse_dividend_project.db](C:/Users/nancy/my-portfolio/sql-ftse-dividend-project/ftse_dividend_project.db): SQLite database
- [01_create_tables.sql](C:/Users/nancy/my-portfolio/sql-ftse-dividend-project/01_create_tables.sql): table creation script
- [load_into_sqlite.py](C:/Users/nancy/my-portfolio/sql-ftse-dividend-project/load_into_sqlite.py): helper script used to load the CSV files into SQLite

## Skills Demonstrated

- Data collection using Python
- Data cleaning and table design
- SQL joins, aggregation, CTEs, and window functions
- Financial analysis using dividend growth, yield, and volatility measures
- Translating technical analysis into business-facing insight
