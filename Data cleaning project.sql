SELECT *
FROM (
    SELECT
        company,
        location,
        industry,
        total_laid_off,
        percentage_laid_off,
        `date`,
        stage,
        country,
        funds_raised_millions,
        ROW_NUMBER() OVER (
            PARTITION BY
                company,
                location,
                industry,
                total_laid_off,
                percentage_laid_off,
                `date`,
                stage,
                country,
                funds_raised_millions
        ) AS row_num
    FROM layoffs_staging
) duplicates
WHERE row_num > 1;

SELECT COUNT(*) AS duplicate_count
FROM (
    SELECT
        ROW_NUMBER() OVER (
            PARTITION BY
                company,
                location,
                industry,
                total_laid_off,
                percentage_laid_off,
                date,
                stage,
                country,
                funds_raised_millions
        ) AS row_num
    FROM layoffs_staging
) t
WHERE row_num > 1;

CREATE TABLE layoffs_staging_backup AS
SELECT * FROM layoffs_staging;

DELETE ls
FROM layoffs_staging AS ls
JOIN (
    SELECT
        company,
        location,
        industry,
        total_laid_off,
        percentage_laid_off,
        date,
        stage,
        country,
        funds_raised_millions,
        ROW_NUMBER() OVER (
            PARTITION BY
                company,
                location,
                industry,
                total_laid_off,
                percentage_laid_off,
                date,
                stage,
                country,
                funds_raised_millions
        ) AS row_num
    FROM layoffs_staging
) AS dup
    ON ls.company = dup.company
   AND ls.location = dup.location
   AND ls.industry = dup.industry
   AND ls.total_laid_off = dup.total_laid_off
   AND ls.percentage_laid_off = dup.percentage_laid_off
   AND ls.date = dup.date
   AND ls.stage = dup.stage
   AND ls.country = dup.country
   AND ls.funds_raised_millions = dup.funds_raised_millions
WHERE dup.row_num > 1;


SELECT *
FROM (
    SELECT
        ROW_NUMBER() OVER (
            PARTITION BY
                company,
                location,
                industry,
                total_laid_off,
                percentage_laid_off,
                date,
                stage,
                country,
                funds_raised_millions
        ) AS row_num
    FROM layoffs_staging
) t
WHERE row_num > 1;

delete 
from layoffs_staging
where row_num > 1;

SELECT * 
FROM layoffs_staging;

-- if we look at industry it looks like we have some null and empty rows, let's take a look at these
SELECT DISTINCT industry
FROM layoffs_staging
ORDER BY industry;

SELECT *
FROM layoffs_staging
WHERE industry IS NULL 
OR industry = ''
ORDER BY industry;

SELECT *
FROM layoffs_staging
WHERE company LIKE 'Bally%';
-- nothing wrong here
SELECT *
FROM layoffs_staging
WHERE company LIKE 'airbnb%';

SELECT *
FROM layoffs_staging
WHERE industry IS NULL 
OR industry = ''
ORDER BY industry;

-- now we need to populate those nulls if possible

UPDATE layoffs_staging as t1
JOIN layoffs_staging as t2
ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;

SELECT *
FROM layoffs_staging
WHERE industry IS NULL 
OR industry = ''
ORDER BY industry;

SELECT DISTINCT industry
FROM layoffs_staging
ORDER BY industry;

UPDATE layoffs_staging
SET industry = 'Crypto'
WHERE industry IN ('Crypto Currency');


SELECT distinct  country
FROM layoffs_staging
ORDER BY country;

UPDATE layoffs_staging
SET country = TRIM(TRAILING '.' FROM country);

-- now if we run this again it is fixed
SELECT DISTINCT country
FROM layoffs_staging
ORDER BY country;


-- Let's also fix the date columns:
SELECT *
FROM layoffs_staging;

-- we can use str to date to update this field
UPDATE layoffs_staging
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

-- now we can convert the data type properly
ALTER TABLE layoffs_staging
MODIFY COLUMN `date` DATE;

SELECT *
FROM layoffs_staging;




