USE world_layoffs;
SELECT 'raw' AS layer, COUNT(*) AS rows_count FROM layoffs_raw
UNION ALL SELECT 'staging',COUNT(*) FROM layoffs_staging
UNION ALL SELECT 'cleaned',COUNT(*) FROM layoffs_cleaned;
SELECT COUNT(*) AS missing_both_metrics FROM layoffs_cleaned
WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL;
SELECT COUNT(*) AS missing_industry FROM layoffs_cleaned WHERE industry IS NULL;
SELECT COUNT(*) AS missing_date FROM layoffs_cleaned WHERE `date` IS NULL;
SELECT * FROM layoffs_cleaned WHERE total_laid_off < 0
 OR percentage_laid_off < 0 OR percentage_laid_off > 1 OR funds_raised < 0;
SELECT company,location,total_laid_off,`date`,percentage_laid_off,industry,
 source,stage,funds_raised,country,date_added,COUNT(*) AS copies
FROM layoffs_cleaned
GROUP BY company,location,total_laid_off,`date`,percentage_laid_off,industry,
 source,stage,funds_raised,country,date_added HAVING COUNT(*)>1;
