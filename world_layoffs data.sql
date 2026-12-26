CREATE DATABASE IF NOT EXISTS world_layoffs;
USE world_layoffs;

SELECT DATABASE();

SHOW TABLES;

DESCRIBE layoffs;

SELECT * FROM layoffs LIMIT 10;

SELECT COUNT(*) AS raw_rows
FROM layoffs;

SELECT * 
FROM world_layoffs.layoffs;

-- first thing we want to do is create a staging table. This is the one we will work in and clean the data. We want a table with the raw data in case something happens
CREATE TABLE world_layoffs.layoffs_staging 
LIKE world_layoffs.layoffs;

INSERT layoffs_staging 
SELECT * FROM world_layoffs.layoffs;

-- now when we are data cleaning we usually follow a few steps
-- 1. check for duplicates and remove any
-- 2. standardize data and fix errors
-- 3. Look at null values and see what 
-- 4. remove any columns and rows that are not necessary - few ways


-- 1. Remove Duplicates

# First let's check for duplicates



SELECT *
FROM world_layoffs.layoffs_staging
;

SELECT company, industry, total_laid_off,`date`,
		ROW_NUMBER() OVER (
			PARTITION BY company, industry, total_laid_off,`date`) AS row_num
	FROM 
		world_layoffs.layoffs_staging;



SELECT *
FROM (
	SELECT company, industry, total_laid_off,`date`,
		ROW_NUMBER() OVER (
			PARTITION BY company, industry, total_laid_off,`date`
			) AS row_num
	FROM 
		world_layoffs.layoffs_staging
) duplicates
WHERE 
	row_num > 1;
    
-- let's just look at oda to confirm
SELECT *
FROM world_layoffs.layoffs_staging
WHERE company = 'Oda'
;
-- it looks like these are all legitimate entries and shouldn't be deleted. We need to really look at every single row to be accurate

-- these are our real duplicates 
SELECT *
FROM (
    SELECT
        company,
        location,
        total_laid_off,
        `date`,
        percentage_laid_off,
        industry,
        source,
        stage,
        funds_raised,
        country,
        date_added,
        ROW_NUMBER() OVER (
            PARTITION BY
                company,
                location,
                total_laid_off,
                `date`,
                percentage_laid_off,
                industry,
                source,
                stage,
                funds_raised,
                country,
                date_added
        ) AS row_num
    FROM world_layoffs.layoffs_staging
) AS duplicates
WHERE row_num > 1;
    DESCRIBE world_layoffs.layoffs_staging;
    DESCRIBE world_layoffs.layoffs;
    

-- these are the ones we want to delete where the row number is > 1 or 2or greater essentially

-- now you may want to write it like this:
USE world_layoffs;

SELECT *
FROM (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY
                company, location, total_laid_off,
                `date`, percentage_laid_off, industry,
                source, stage, funds_raised,
                country, date_added
        ) AS row_num
    FROM layoffs_staging
) AS duplicates
WHERE row_num > 1;

-- Duplicate removal
CREATE TABLE layoffs_staging2 AS
SELECT *,
    ROW_NUMBER() OVER (
        PARTITION BY
            company, location, total_laid_off,
            `date`, percentage_laid_off, industry,
            source, stage, funds_raised,
            country, date_added
    ) AS row_num
FROM layoffs_staging;

-- only deleted from extra copies

SELECT *
FROM layoffs_staging2
WHERE row_num > 1;

-- verifies the output 
DELETE FROM layoffs_staging2
WHERE row_num > 1;

SELECT COUNT(*) AS before_count
FROM layoffs_staging;

SELECT COUNT(*) AS after_count
FROM layoffs_staging2;

ALTER TABLE layoffs_staging2
DROP COLUMN row_num;

USE world_layoffs;

CREATE TABLE layoffs_staging2 AS
SELECT *,
    ROW_NUMBER() OVER (
        PARTITION BY company, location, industry,
            total_laid_off, percentage_laid_off,
            `date`, stage, country, funds_raised,
            source, date_added
    ) AS row_num
FROM world_layoffs.layoffs_staging;

-- Check duplicate rows
DESCRIBE world_layoffs.layoffs_staging2;
SELECT COUNT(*) AS remaining_duplicates
FROM (
    SELECT ROW_NUMBER() OVER (
        PARTITION BY company, location, industry,
            total_laid_off, percentage_laid_off,
            `date`, stage, country, funds_raised,
            source, date_added
    ) AS rn
    FROM world_layoffs.layoffs_staging2
) AS d
WHERE rn > 1;

-- one solution, which I think is a good one. Is to create a new column and add those row numbers in. Then delete where row numbers are over 2, then delete that column
-- so let's do it!!

ALTER TABLE world_layoffs.layoffs_staging ADD row_num INT;


SELECT *
FROM world_layoffs.layoffs_staging
;

USE world_layoffs;

SELECT DISTINCT industry
FROM layoffs_staging2
ORDER BY industry;

SELECT *
FROM layoffs_staging2
WHERE industry IS NULL
   OR TRIM(industry) = '';
   
-- 2. Standardize Data
SELECT * 
FROM world_layoffs.layoffs_staging2;

-- if we look at industry it looks like we have some null and empty rows, let's take a look at these
SELECT DISTINCT industry
FROM world_layoffs.layoffs_staging2
ORDER BY industry;

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL 
OR industry = ''
ORDER BY industry;

-- let's take a look at these
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE company LIKE 'Bally%';
-- nothing wrong here
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE company LIKE 'airbnb%';

-- it looks like airbnb is a travel, but this one just isn't populated.
-- I'm sure it's the same for the others. What we can do is
-- write a query that if there is another row with the same company name, it will update it to the non-null industry values
-- makes it easy so if there were thousands we wouldn't have to manually check them all

-- we should set the blanks to nulls since those are typically easier to work with
UPDATE world_layoffs.layoffs_staging2
SET industry = NULL
WHERE industry = '';

SELECT COUNT(*) AS missing_industry
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL;
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL;
-- now if we check those are all null
SELECT DISTINCT company, industry
FROM world_layoffs.layoffs_staging2
WHERE company = 'Appsmith'
  AND NULLIF(TRIM(industry), '') IS NOT NULL;
  
  -- now we need to populate those nulls if possible

UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;

-- I also noticed the Crypto has multiple different variations. We need to standardize that - let's say all to Crypto
SELECT DISTINCT industry
FROM world_layoffs.layoffs_staging2
ORDER BY industry;

UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry IN ('Crypto Currency', 'CryptoCurrency');


-- 3. Look at Null Values

-- the null values in total_laid_off, percentage_laid_off, and funds_raised_millions all look normal. I don't think I want to change that
-- I like having them null because it makes it easier for calculations during the EDA phase

-- so there isn't anything I want to change with the null values




-- 4. remove any columns and rows we need to

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL;


SELECT *
FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

-- Delete Useless data we can't really use
DELETE FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

SELECT * 
FROM world_layoffs.layoffs_staging2;

ALTER TABLE layoffs_staging2
DROP COLUMN row_num;


SELECT * 
FROM world_layoffs.layoffs_staging2;