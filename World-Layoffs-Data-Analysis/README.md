# World Layoffs Data Analysis

A MySQL 8.0+ portfolio project for cleaning layoff records and exploring reported workforce reductions by year, company, country, industry and funding stage.

## Project structure

```
data/raw/layoffs.csv
data/processed/layoffs_cleaned.csv
sql/01_database_setup.sql
sql/02_data_cleaning.sql
sql/03_data_validation.sql
sql/04_exploratory_analysis.sql
sql/05_business_insights.sql
visuals/layoffs_by_year.png
visuals/top_companies.png
visuals/industry_analysis.png
reports/key_findings.md
```

## Run in MySQL Workbench

1. Connect to a MySQL 8.0+ server. Open and execute each SQL file in numeric order, using the entire file (not just the selected statement).
2. `01` creates `world_layoffs` and loads the supplied data via INSERT statements; no CSV import or LOCAL INFILE setting is needed. **It drops the three project tables** `layoffs_raw`, `layoffs_staging`, `layoffs_cleaned` if they already exist. Use a disposable database or back up existing tables first.
3. `02` creates typed staging and cleaned tables. `03` returns counts and validation exceptions. `04` and `05` return analysis results.
4. Compare the cleaned count with the provided CSV (3,973). The SQL has been prepared and the CSV analysis checked in Python; it has not been executed on a MySQL server in this environment. Verify on your server before presenting.

## Cleaning rules

Trim text, convert blanks to NULL, parse dates from month/day/year, cast numeric fields, standardize crypto industry variants, fill missing industry only where the company has one known industry, remove exact duplicates after normalization, and exclude rows with neither headcount nor percentage. Keep other missing values as NULL. The raw input is preserved. `funds_raised` is retained as provided; no currency conversion is applied.

## Results

The source has 4,754 rows; 3,973 remain after cleaning. Reported headcount totals 969,896. See [key findings](reports/key_findings.md) for interpretation and limitations.

![Reported layoffs by year](visuals/layoffs_by_year.png)

![Top companies](visuals/top_companies.png)

![Industry analysis](visuals/industry_analysis.png)

## Data provenance

Input: `layoffs.csv` supplied for this project. The original publisher and license were not provided. Confirm attribution and redistribution rights before making the repository public. The source includes records through December 2026; 2026 is not a full year. Source coverage and missing values limit comparisons.
