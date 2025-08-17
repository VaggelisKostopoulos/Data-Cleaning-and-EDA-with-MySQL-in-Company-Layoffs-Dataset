SELECT * FROM layoffs;

-- 1. Remove Duplicates

-- creating another table to keep tha raw data in the first one

CREATE TABLE layoffs_staging
LIKE layoffs;

INSERT layoffs_staging
SELECT *
FROM layoffs;

SELECT * FROM layoffs_staging;

-- I am using CTE to create a new row_number

WITH CTE AS (
SELECT *, ROW_NUMBER() OVER(PARTITION BY company,industry,location,`date`, total_laid_off,percentage_laid_off,location,stage,country,funds_raised_millions) AS row_num
FROM layoffs_staging
)
SELECT *
FROM CTE
WHERE row_num >= 2;

-- I check out of those rows that have row_num > 2 how many are duplicates

SELECT *
FROM layoffs_staging
WHERE company IN ('Casper', 'Cazoo', 'Oda', 'Wildlife Studios', 'Yahoo')
ORDER BY location;

-- I create another table to remove the duplicate rows here

CREATE TABLE `layoffs_staging3` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT layoffs_staging3
SELECT *, ROW_NUMBER() OVER(PARTITION BY company,industry,location,`date`, total_laid_off,percentage_laid_off,location,stage,country,funds_raised_millions) AS row_num
FROM layoffs_staging;


SELECT * 
FROM layoffs_staging3
WHERE row_num > 1;

-- I remove the duplicate rows 

DELETE  
FROM layoffs_staging3
WHERE row_num > 1;

-- 2. Standarize the Data 

SELECT * FROM layoffs_staging3;

SELECT DISTINCT company 
FROM layoffs_staging3
GROUP BY company
ORDER BY company;

-- As we can see there are some spaces in the front of some companies and maybe back too

SELECT company, TRIM(company)
FROM layoffs_staging3;

UPDATE layoffs_staging3
SET company = TRIM(company);

SELECT country, TRIM(TRAILING '.' FROM country)		
FROM layoffs_staging3;

UPDATE layoffs_staging3
SET country = TRIM(TRAILING '.' FROM country);

-- there are no other columns with other trailing spaces

SELECT DISTINCT industry
FROM layoffs_staging3
ORDER BY industry;

SELECT DISTINCT industry
FROM layoffs_staging3
WHERE industry LIKE 'crypto%';

UPDATE layoffs_staging3
SET industry ='Crypto'
WHERE industry LIKE 'crypto%';

SELECT DISTINCT location
FROM layoffs_staging3
ORDER BY location;

SELECT location
FROM layoffs_staging3
WHERE location LIKE '%eldorf';

UPDATE layoffs_staging3
SET location = 'Dusseldorf'
WHERE location LIKE '%sseldorf';

SELECT location
FROM layoffs_staging3
WHERE location LIKE 'malm%';

UPDATE layoffs_staging3
SET location = 'Malmo'
WHERE location LIKE 'malm%';

-- 3. Change of Type

-- date is a text column so I have to change it

SELECT `date` , STR_TO_DATE(`date`, '%m/%d/%Y') AS years
FROM layoffs_staging3;

SELECT `date` , YEAR(STR_TO_DATE(`date`, '%m/%d/%Y')) AS years
FROM layoffs_staging3;

UPDATE layoffs_staging3
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

ALTER TABLE layoffs_staging3
MODIFY COLUMN `date` DATE;

-- 4. Null or blank values

SELECT * FROM layoffs_staging3;

-- I will check which industries have null or don't have values and populate them
SELECT *
FROM layoffs_staging3
WHERE industry IS NULL OR industry = ''
ORDER BY company;

SELECT *
FROM layoffs_staging3
WHERE company LIKE 'Bally%';

SELECT *
FROM layoffs_staging3 AS t1
LEFT JOIN layoffs_staging3 AS t2
	ON t1.company = t2.company
WHERE (t1.industry IS NULL OR t1.industry = '')
AND (t2.industry IS NOT NULL OR t2.industry != '');

SELECT *
FROM layoffs_staging3
WHERE company = 'Airbnb';

UPDATE layoffs_staging3
SET industry = 'Travel'
WHERE company = 'Airbnb';

UPDATE layoffs_staging3
SET industry = 'Transportation'
WHERE company = 'Carvana';

UPDATE layoffs_staging3
SET industry = 'Consumer'
WHERE company = 'Juul';

SELECT *
FROM layoffs_staging3
WHERE (total_laid_off IS NULL OR total_laid_off = '') AND (percentage_laid_off IS NULL OR percentage_laid_off = '') 
ORDER BY total_laid_off;

DELETE 
FROM layoffs_staging3
WHERE (total_laid_off IS NULL OR total_laid_off = '') 
AND (percentage_laid_off IS NULL OR percentage_laid_off = '') ;


-- 5. Remove any unnecessary columns

-- now I don't need the row_number column

ALTER TABLE layoffs_staging3
DROP COLUMN row_num;


SELECT * FROM layoffs_staging3;

SELECT * FROM layoffs_staging;

SELECT * FROM layoffs;

-- **EDA**


SELECT company,MAX(total_laid_off)
FROM layoffs_staging3
GROUP BY company
ORDER BY 2 DESC;

SELECT company,MAX(percentage_laid_off)
FROM layoffs_staging3
GROUP BY company
ORDER BY 2 DESC;

SELECT *
FROM layoffs_staging3
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC;

SELECT COUNT(*)
FROM layoffs_staging3
WHERE percentage_laid_off = 1;

SELECT company,YEAR(`date`)
FROM layoffs_staging3
WHERE percentage_laid_off = 1
ORDER BY 2;  


SELECT *
FROM layoffs_staging3
WHERE percentage_laid_off = 1
ORDER BY funds_raised_millions DESC;  

SELECT YEAR(`date`), COUNT(*) as 'Companies_went_down'
FROM layoffs_staging3
WHERE percentage_laid_off = 1
GROUP BY 1;  

SELECT YEAR(`date`), SUM(total_laid_off) as 'Employees laid off'
FROM layoffs_staging3
GROUP BY 1
ORDER BY 2 DESC;  

SELECT company, SUM(total_laid_off)
FROM layoffs_staging3
GROUP BY 1
ORDER BY 2 DESC;

SELECT company, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging3
GROUP BY 1,2
ORDER BY 3 DESC;

SELECT industry, SUM(total_laid_off)
FROM layoffs_staging3
GROUP BY industry
ORDER BY SUM(total_laid_off) DESC;

SELECT stage, SUM(total_laid_off)
FROM layoffs_staging3
GROUP BY stage
ORDER BY 2 DESC;

SELECT stage, MAX(total_laid_off)
FROM layoffs_staging3
GROUP BY stage
ORDER BY 2 DESC;

SELECT location, SUM(total_laid_off)
FROM layoffs_staging3
GROUP BY 1
ORDER BY SUM(total_laid_off) DESC;

SELECT country, SUM(total_laid_off)
FROM layoffs_staging3
GROUP BY country
ORDER BY 2 DESC;

SELECT country, SUM(funds_raised_millions)
FROM layoffs_staging3
GROUP BY country
ORDER BY 2 DESC
LIMIT 10;


SELECT `date`, SUM(funds_raised_millions)
FROM layoffs_staging3
GROUP BY 1
ORDER BY 2 DESC;

SELECT `date`, SUM(total_laid_off)
FROM layoffs_staging3
GROUP BY 1
ORDER BY 2 DESC;

SELECT location, industry, COUNT(*)
FROM layoffs_staging3
GROUP BY location,industry
ORDER BY 3 DESC;

SELECT industry, AVG(total_laid_off)
FROM layoffs_staging3
GROUP BY industry
ORDER BY 2 DESC;

-- Biggest layoffs by each company
WITH biggest_layoff AS (
    SELECT
        company,
        industry,
        location,
        total_laid_off, 
        RANK() OVER (PARTITION BY company ORDER BY total_laid_off DESC) AS ranks
    FROM layoffs_staging3
    GROUP BY company, industry, location, total_laid_off
)
SELECT *
FROM biggest_layoff
WHERE ranks = 1
ORDER BY total_laid_off DESC;


DELIMITER $
CREATE PROCEDURE big_lay_offs(IN total INT)
BEGIN
    SELECT *
    FROM layoffs_staging3
    WHERE total_laid_off >= total;
END $ 
DELIMITER ;

CALL big_lay_offs(8000);


SELECT SUBSTRING(`date`,6,2)AS 'Month' ,SUM(total_laid_off)
FROM layoffs_staging3
GROUP BY 1
ORDER BY 2 DESC; 

SELECT SUBSTRING(`date`,1,7)AS 'Year&Month' ,SUM(total_laid_off)
FROM layoffs_staging3
GROUP BY 1
ORDER BY 2 DESC; 


WITH CTE AS
(
SELECT SUBSTRING(`date`,1,7) AS `Year-Month`, SUM(total_laid_off) AS total_laid
FROM layoffs_staging3
WHERE SUBSTRING(`date`,1,7) IS NOT NULL
GROUP BY 1
)
SELECT `Year-Month`, total_laid, SUM(total_laid) OVER(ORDER BY `Year-Month`) as 'Rolling Total'
FROM CTE; 
