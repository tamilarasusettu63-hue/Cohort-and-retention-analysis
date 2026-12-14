# Cohort and retention analysis

## What I did
Used SQL on a sample database (240 customers, orders from Jan to Jun 2026) to group customers into monthly cohorts by first order and measure how many came back in later months. I wrote 4 queries with CTEs and CASE WHEN, and made a retention heatmap from the results.

## Files
- `schema.sql`, `cohort.db` the data
- `queries.sql` the 4 queries
- `results/` the output of each query
- `retention-heatmap.png` the heatmap
- `screenshots/` my screenshots of running the queries

## Note
In Q3, a 0.0 in the lower right is not real churn. It means that month has not happened yet, because the data ends in June 2026.

## How to run
Open `cohort.db` in DB Browser for SQLite, or run `sqlite3 cohort.db < queries.sql`.

## Choices I made
(explain in your own words: why cohort = month of first order, why DISTINCT customers, why a percentage of cohort size)

## One thing I would do differently
(write one thing in your own words)
