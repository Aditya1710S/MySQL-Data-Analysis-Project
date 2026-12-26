USE world_layoffs;
DROP TABLE IF EXISTS layoffs_cleaned;
DROP TABLE IF EXISTS layoffs_staging;
CREATE TABLE layoffs_staging AS
SELECT raw_id,
 NULLIF(TRIM(company),'') AS company,
 NULLIF(TRIM(location),'') AS location,
 CAST(NULLIF(TRIM(total_laid_off),'') AS DECIMAL(14,2)) AS total_laid_off,
 STR_TO_DATE(NULLIF(TRIM(`date`),''),'%c/%e/%Y') AS `date`,
 CAST(NULLIF(TRIM(percentage_laid_off),'') AS DECIMAL(8,4)) AS percentage_laid_off,
 CASE WHEN TRIM(industry) IN ('Crypto Currency','CryptoCurrency') THEN 'Crypto'
      ELSE NULLIF(TRIM(industry),'') END AS industry,
 NULLIF(TRIM(source),'') AS source,
 NULLIF(TRIM(stage),'') AS stage,
 CAST(NULLIF(TRIM(funds_raised),'') AS DECIMAL(16,2)) AS funds_raised,
 NULLIF(TRIM(country),'') AS country,
 STR_TO_DATE(NULLIF(TRIM(date_added),''),'%c/%e/%Y') AS date_added
FROM layoffs_raw;
ALTER TABLE layoffs_staging ADD PRIMARY KEY (raw_id);
-- Fill missing industry only when a company has exactly one known industry.
-- DISTINCT removes exact duplicates after normalization and enrichment.
CREATE TABLE layoffs_cleaned AS
SELECT DISTINCT s.company,s.location,s.total_laid_off,s.`date`,
 s.percentage_laid_off, COALESCE(s.industry,m.industry) AS industry,
 s.source,s.stage,s.funds_raised,s.country,s.date_added
FROM layoffs_staging s
LEFT JOIN (
 SELECT company, MIN(industry) AS industry
 FROM layoffs_staging WHERE industry IS NOT NULL
 GROUP BY company HAVING COUNT(DISTINCT industry)=1
) m ON s.company=m.company
WHERE s.total_laid_off IS NOT NULL OR s.percentage_laid_off IS NOT NULL;
