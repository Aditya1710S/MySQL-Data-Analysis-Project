USE world_layoffs;
SELECT COUNT(*) AS records, SUM(total_laid_off) AS known_layoffs,
 COUNT(total_laid_off) AS records_with_headcount,
 COUNT(DISTINCT company) AS companies FROM layoffs_cleaned;
SELECT YEAR(`date`) AS year, SUM(total_laid_off) AS known_layoffs,
 COUNT(*) AS records FROM layoffs_cleaned WHERE `date` IS NOT NULL
GROUP BY YEAR(`date`) ORDER BY year;
SELECT country, SUM(total_laid_off) AS known_layoffs FROM layoffs_cleaned
GROUP BY country ORDER BY known_layoffs DESC LIMIT 10;
SELECT industry, SUM(total_laid_off) AS known_layoffs FROM layoffs_cleaned
GROUP BY industry ORDER BY known_layoffs DESC;
