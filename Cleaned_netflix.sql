use netflix;
SELECT * from netflix_8000;


SET SQL_SAFE_UPDATES =0;

					-- DATA CLEANING --
-- Finding dublicates
SELECT director,country,type,release_year,title,count(*) FROM netflix_8000 group by director,country,
type,release_year,title having count(*)>1;

-- Standardize type
UPDATE netflix_8000 SET type = CASE WHEN LOWER(type) LIKE "%movie%" THEN 'Movie'
WHEN LOWER(type) LIKE "%tv%" THEN "TV Show" ELSE NULL END;

-- Empty values to NULL
UPDATE netflix_8000 set director=trim(director);
UPDATE netflix_8000
SET director = NULL WHERE director = '';

UPDATE netflix_8000
SET cast =trim(cast);
UPDATE netflix_8000
SET cast = NULL WHERE cast = '';

UPDATE netflix_8000
SET country =trim(country);
UPDATE netflix_8000
SET country = NULL WHERE country = '';

UPDATE netflix_8000
SET duration = trim(duration);
UPDATE netflix_8000
SET duration = NULL WHERE duration = '';

UPDATE netflix_8000
SET date_added = NULL WHERE date_added = '';

UPDATE netflix_8000
SET release_year= NULL WHERE release_year= '';

UPDATE netflix_8000
SET rating = NULL WHERE rating = '';

UPDATE netflix_8000
SET description = NULL WHERE description = '';

UPDATE netflix_8000 
SET release_year=floor(release_year);

-- Date Format
UPDATE netflix_8000
SET date_added = 
CASE 
    -- Format: 13-12-2021 (DD-MM-YYYY)
    WHEN date_added LIKE '__-__-____' THEN STR_TO_DATE(date_added, '%d-%m-%Y')
    
    -- Format: 2021-08-08 (Already Standard YYYY-MM-DD)
    WHEN date_added LIKE '____-__-__' THEN STR_TO_DATE(date_added, '%Y-%m-%d')
    
    -- Format: 10/25/2023 (MM/DD/YYYY)
    WHEN date_added LIKE '%/%/%' THEN STR_TO_DATE(date_added, '%m/%d/%Y')
    
    -- Format: August 26, 2017 (Month Name Day, Year)
    WHEN date_added LIKE '%, %' THEN STR_TO_DATE(date_added, '%M %e, %Y')
    
    ELSE NULL 
END;
 
-- Duration split
ALTER TABLE netflix_8000 
ADD COLUMN duration_min INT, 
ADD COLUMN duration_seasons INT;

UPDATE netflix_8000
SET 
    duration_min = CASE 
        WHEN duration LIKE '%min%' THEN CAST(SUBSTRING_INDEX(duration, ' ', 1) AS UNSIGNED)
        ELSE NULL 
    END,
    duration_seasons = CASE 
        WHEN duration LIKE '%Season%' THEN CAST(SUBSTRING_INDEX(duration, ' ', 1) AS UNSIGNED)
        ELSE NULL 
    END;

-- Standardize country
UPDATE netflix_8000 SET country=trim(country);

-- Handle Missing Values 
UPDATE netflix_8000 SET country="Unknown" WHERE country IS NULL;
UPDATE netflix_8000 SET rating="Not Rated" WHERE rating IS NULL;

-- Assign New unique id
ALTER TABLE netflix_8000 ADD COLUMN new_id INT AUTO_INCREMENT PRIMARY KEY;

-- Standardize director column
UPDATE netflix_8000 SET director= replace(director,"Dir.","Director");

			-- INSIGHTS QUERY --

-- Total number of movies and shows
SELECT type,count(*)
FROM netflix_8000 GROUP BY type;

-- Total number of movies directed by each director / Highest movie/show directed by director /2nd highest
SELECT director,count(*)
FROM netflix_8000 GROUP BY director;

SELECT director,count(*)
FROM netflix_8000 GROUP BY director ORDER BY count(*) DESC;

SELECT director,count(*)
FROM netfliX_8000 GROUP BY director ORDER BY count(*) DESC LIMIT 1 OFFSET 1;

-- By subquery 2nd highest movie directed by director
SELECT director,COUNT(*) as movie_count
FROM netflix_8000 GROUP BY director HAVING movie_count<
(SELECT MAX(cnt) FROM (SELECT COUNT(*) as cnt FROM netflix_8000
GROUP BY director) as sub) ORDER BY movie_count DESC LIMIT 1;

-- No. of movies/TV Shows in each genre and which genre has highest no. of shows
SELECT listed_in,COUNT(*) FROM netflix_8000
GROUP BY listed_in ORDER BY count(*) DESC;

-- No. of movies/TV Shows in each country and which country has highest no. of film/shows
SELECT country,type,count(*) FROM netflix_8000
GROUP BY country,type ORDER BY count(*) DESC;
-- By subquery
SELECT country,count(*) as total_count FROM netflix_8000
GROUP BY country HAVING total_count < (SELECT MAX(cnt) FROM 
(SELECT country,count(*) as cnt FROM netflix_8000
GROUP BY country) as sub) ORDER BY total_count DESC LIMIT 1;

-- Total no.of shows/movies by each rating
SELECT rating,COUNT(*) as Total_count FROM netflix_8000
GROUP BY rating ORDER BY Total_count DESC;

-- 2nd highest rating by windows function
SELECT * FROM (SELECT rating,count(*), rank() over ( ORDER BY count(*) DESC)
 AS rnk FROM netflix_8000 group by rating) sub WHERE rnk=2; 
 
 -- Movies/Shows which released before 2000
 SELECT release_year,count(*) as total_count FROM netflix_8000
 GROUP BY release_year HAVING release_year <2000 ORDER BY total_count DESC;
 -- 2nd highest
  SELECT release_year,count(*) as total_count FROM netflix_8000
 GROUP BY release_year HAVING release_year <2000 ORDER BY total_count DESC LIMIT 1 OFFSET 1;
 
  -- Movies/Shows which released after 2000
SELECT release_year,count(*) as total_count FROM netflix_8000
 GROUP BY release_year HAVING release_year >2000 ORDER BY total_count DESC;
 -- 2nd highest
  SELECT release_year,count(*) as total_count FROM netflix_8000
 GROUP BY release_year HAVING release_year >2000 ORDER BY total_count DESC LIMIT 1 OFFSET 1;
 
 -- content trend by year
 SELECT DISTINCT(listed_in),release_year,count(*) as total_count
 FROM netflix_8000 GROUP BY listed_in,release_year ORDER BY total_count DESC;
 
 -- Longest movie
 SELECT title,duration_min FROM netflix_8000
 WHERE type="Movie" ORDER BY duration_min DESC
 LIMIT 1;
 
 -- Longest TV shows
  SELECT title,duration_seasons FROM netflix_8000
 WHERE type="TV Show" ORDER BY duration_seasons DESC
 LIMIT 1;
 
 -- Last 5 year trend
 SELECT release_year, COUNT(*) AS total
FROM netflix_8000
WHERE release_year >= YEAR(CURDATE()) - 5
GROUP BY release_year
ORDER BY release_year;

-- top 3 TV Show by each genre
SELECT * FROM (SELECT type,listed_in,title ,row_number() over(partition by listed_in )as rnk from netflix_8000 
WHERE type="TV Show")sub WHERE rnk<=3;

-- AVG movie duration by each country
SELECT country,ROUND(avg(duration_min),2) as Avg_duration
FROM netflix_8000 GROUP BY country;

-- Growth insight
 SELECT type,release_year, COUNT(*) AS total
FROM netflix_8000
GROUP BY type,release_year
ORDER BY release_year DESC;

-- Most popular genre by each country
SELECT country,listed_in,count(*)
FROM netflix_8000
GROUP BY country,listed_in;
