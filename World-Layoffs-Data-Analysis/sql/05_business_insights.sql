USE world_layoffs;
-- Which companies have the largest reported headcount reductions?
SELECT company, SUM(total_laid_off) AS known_layoffs
FROM layoffs_cleaned GROUP BY company ORDER BY known_layoffs DESC LIMIT 10;
-- Which years saw the largest reported headcount reductions?
SELECT YEAR(`date`) AS year, SUM(total_laid_off) AS known_layoffs
FROM layoffs_cleaned WHERE `date` IS NOT NULL
GROUP BY YEAR(`date`) ORDER BY known_layoffs DESC;
-- Which funding stages have the most recorded events?
SELECT stage, COUNT(*) AS records, SUM(total_laid_off) AS known_layoffs
FROM layoffs_cleaned GROUP BY stage ORDER BY records DESC;
-- Compare average reported proportions only where available.
SELECT industry, COUNT(percentage_laid_off) AS records_with_pct,
 ROUND(AVG(percentage_laid_off)*100,2) AS avg_pct
FROM layoffs_cleaned GROUP BY industry ORDER BY avg_pct DESC;
