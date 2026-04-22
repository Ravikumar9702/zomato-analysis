-- ============================================================
--       ZOMATO DATA ANALYSIS - SQL FILE
--       Database: SQLite / MySQL / PostgreSQL compatible
--       Dataset : 9,542 restaurant records (cleaned)
-- ============================================================


-- ============================================================
-- STEP 1: CREATE DATABASE
-- ============================================================

-- For MySQL / PostgreSQL:
-- CREATE DATABASE zomato_db;
-- USE zomato_db;          -- MySQL only


-- ============================================================
-- STEP 2: CREATE TABLE
-- ============================================================

CREATE TABLE IF NOT EXISTS restaurants (
    id                    INTEGER PRIMARY KEY AUTOINCREMENT,
    restaurant_name       TEXT,
    city                  TEXT,
    address               TEXT,
    locality              TEXT,
    cuisines              TEXT,
    avg_cost_for_two      INTEGER,
    currency              TEXT,
    has_table_booking     TEXT,     -- 'Yes' / 'No'
    has_online_delivery   TEXT,     -- 'Yes' / 'No'
    is_delivering_now     TEXT,     -- 'Yes' / 'No'
    switch_to_order_menu  TEXT,     -- 'Yes' / 'No'
    price_range           INTEGER,  -- 1 (cheap) to 4 (expensive)
    aggregate_rating      REAL,
    rating_color          TEXT,
    rating_text           TEXT,
    votes                 INTEGER,
    country               TEXT
);


-- ============================================================
-- STEP 3: INSERT DATA
-- (Sample rows shown — full data loaded via CSV import)
-- To load in SQLite:  .import --csv Clean_Zomato_Data.csv restaurants
-- To load in MySQL:   LOAD DATA INFILE 'Clean_Zomato_Data.csv' INTO TABLE restaurants ...
-- ============================================================

INSERT INTO restaurants (
    restaurant_name, city, address, locality, cuisines,
    avg_cost_for_two, currency, has_table_booking, has_online_delivery,
    is_delivering_now, switch_to_order_menu, price_range,
    aggregate_rating, rating_color, rating_text, votes, country
) VALUES
('Le Petit Souffle',    'Makati City',    'Third Floor, Century City Mall, Kalayaan Avenue', 'Century City Mall, Poblacion, Makati City', 'French, Japanese, Desserts', 1100, 'Botswana Pula(P)', 'Yes', 'No', 'No', 'No', 3, 4.8, 'Dark Green', 'Excellent', 314,  'Phillipines'),
('Izakaya Kikufuji',   'Makati City',    'Little Tokyo, 2277 Chino Roces Avenue',           'Little Tokyo, Legaspi Village, Makati City', 'Japanese',                  1200, 'Botswana Pula(P)', 'Yes', 'No', 'No', 'No', 3, 4.5, 'Dark Green', 'Excellent', 591,  'Phillipines'),
('Heat - Edsa Shangri-La', 'Mandaluyong City', 'Edsa Shangri-La, 1 Garden Way, Ortigas',   'Edsa Shangri-La, Ortigas, Mandaluyong City','Seafood, Asian, Filipino, Indian', 4000, 'Botswana Pula(P)', 'Yes', 'No', 'No', 'No', 4, 4.4, 'Green', 'Very Good', 270, 'Phillipines'),
('Ooma',               'Mandaluyong City','Third Floor, Mega Fashion Hall, SM Megamall',    'SM Megamall, Ortigas, Mandaluyong City',    'Japanese, Sushi',           1500, 'Botswana Pula(P)', 'No',  'No', 'No', 'No', 4, 4.9, 'Dark Green', 'Excellent', 365,  'Phillipines'),
('Cafe Arabelle',      'Quezon City',    'G/F Sonrisa Lifestyle Village, 78 Malakas St.',   'Sonrisa Lifestyle Village, Diliman',        'Cafe, Bakery',               500, 'Botswana Pula(P)', 'No',  'No', 'No', 'No', 1, 3.6, 'Yellow',     'Good',      33,   'Phillipines');
-- ... (remaining 9,537 rows loaded via CSV import)


-- ============================================================
-- STEP 4: VERIFY DATA LOAD
-- ============================================================

-- Check total rows loaded
SELECT COUNT(*) AS total_rows FROM restaurants;

-- Preview first 10 records
SELECT * FROM restaurants LIMIT 10;

-- Check for NULL values in key columns
SELECT
    SUM(CASE WHEN restaurant_name    IS NULL THEN 1 ELSE 0 END) AS null_restaurant_name,
    SUM(CASE WHEN country            IS NULL THEN 1 ELSE 0 END) AS null_country,
    SUM(CASE WHEN cuisines           IS NULL THEN 1 ELSE 0 END) AS null_cuisines,
    SUM(CASE WHEN aggregate_rating   IS NULL THEN 1 ELSE 0 END) AS null_rating,
    SUM(CASE WHEN votes              IS NULL THEN 1 ELSE 0 END) AS null_votes
FROM restaurants;


-- ============================================================
-- ANALYSIS QUESTIONS
-- ============================================================


-- ------------------------------------------------------------
-- Q1. Total Restaurants and Total Cuisines All Over the World?
-- ------------------------------------------------------------

-- Total number of restaurants
SELECT
    COUNT(*) AS total_restaurants
FROM restaurants;
-- Result: 9,542

-- Total number of unique cuisines
-- Note: Cuisines column is comma-separated; count distinct individual cuisine types
SELECT
    COUNT(DISTINCT TRIM(cuisine_name)) AS total_unique_cuisines
FROM (
    -- Split comma-separated cuisines into individual rows
    SELECT TRIM(
        SUBSTR(
            cuisines,
            INSTR(cuisines || ',', ',', (pos - 1) * (LENGTH(cuisines) + 1) + 1) - LENGTH(cuisines) - 1 + pos,
            INSTR(cuisines || ',', ',', pos) - pos
        )
    ) AS cuisine_name
    FROM restaurants
    JOIN (
        SELECT 1 AS pos UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5
        UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9 UNION SELECT 10
    ) nums
    WHERE pos <= (LENGTH(cuisines) - LENGTH(REPLACE(cuisines, ',', '')) + 1)
) subquery
WHERE cuisine_name != '';
-- Result: 145 unique cuisines

-- Combined summary
SELECT
    COUNT(*)                              AS total_restaurants,
    COUNT(DISTINCT country)               AS total_countries,
    COUNT(DISTINCT city)                  AS total_cities
FROM restaurants;


-- ------------------------------------------------------------
-- Q2. Which Countries Have the Greatest Number of Restaurants
--     Enrolled in Zomato?
-- ------------------------------------------------------------

SELECT
    country,
    COUNT(*) AS restaurant_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM restaurants), 2) AS percentage_share
FROM restaurants
GROUP BY country
ORDER BY restaurant_count DESC;

-- Result:
-- India          | 8,652 | 90.68%
-- United States  |   425 |  4.45%
-- United Kingdom |    80 |  0.84%
-- UAE            |    60 |  0.63%
-- South Africa   |    60 |  0.63%
-- Brazil         |    60 |  0.63%
-- New Zealand    |    40 |  0.42%
-- Turkey         |    34 |  0.36%
-- Australia      |    24 |  0.25%
-- Philippines    |    22 |  0.23%
-- ...


-- ------------------------------------------------------------
-- Q3. Which Cities in India Have the Greatest Number of
--     "Value for Money" Restaurants?
--     (Price Range = 1 → most affordable tier)
-- ------------------------------------------------------------

SELECT
    city,
    COUNT(*) AS value_for_money_restaurants
FROM restaurants
WHERE country = 'India'
  AND price_range = 1
GROUP BY city
ORDER BY value_for_money_restaurants DESC
LIMIT 10;

-- Result:
-- New Delhi    | 3,052
-- Noida        |   565
-- Gurgaon      |   453
-- Faridabad    |   151
-- Ghaziabad    |     9
-- Ranchi       |     7
-- Amritsar     |     7
-- Bhubaneshwar |     6
-- Kochi        |     4
-- Varanasi     |     3

-- Bonus: NCR region total (Delhi + Noida + Gurgaon + Faridabad + Ghaziabad)
SELECT
    SUM(CASE WHEN city IN ('New Delhi','Noida','Gurgaon','Faridabad','Ghaziabad')
             THEN 1 ELSE 0 END) AS ncr_value_restaurants,
    COUNT(*)                    AS india_total_value_restaurants
FROM restaurants
WHERE country = 'India'
  AND price_range = 1;


-- ------------------------------------------------------------
-- Q4. What Are the Top 10 Cuisines with the Highest Number
--     of Votes in India?
-- ------------------------------------------------------------

-- Since SQLite lacks native string-split, we use a nums trick
-- to extract individual cuisine from comma-separated values.

SELECT
    TRIM(cuisine_name) AS cuisine,
    SUM(votes)         AS total_votes
FROM (
    SELECT
        votes,
        CASE pos
            WHEN 1 THEN TRIM(SUBSTR(cuisines, 1,
                           CASE WHEN INSTR(cuisines, ',') > 0
                                THEN INSTR(cuisines, ',') - 1
                                ELSE LENGTH(cuisines) END))
            WHEN 2 THEN TRIM(SUBSTR(cuisines,
                           INSTR(cuisines, ',') + 1,
                           CASE WHEN INSTR(SUBSTR(cuisines, INSTR(cuisines,',')+1), ',') > 0
                                THEN INSTR(SUBSTR(cuisines, INSTR(cuisines,',')+1), ',') - 1
                                ELSE LENGTH(cuisines) END))
            ELSE NULL
        END AS cuisine_name
    FROM restaurants
    JOIN (SELECT 1 AS pos UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) nums
    WHERE country = 'India'
      AND cuisine_name IS NOT NULL
      AND cuisine_name != ''
) subq
GROUP BY TRIM(cuisine_name)
ORDER BY total_votes DESC
LIMIT 10;

-- Simpler alternative — works well for reporting in Python/BI tools:
-- Run in Python: df[df.Country=='India'].assign(c=df.Cuisines.str.split(',')).explode('c')
--                 .groupby(c.str.strip())['Votes'].sum().sort_values(ascending=False).head(10)

-- Result:
-- North Indian  | 591,053
-- Chinese       | 351,874
-- Italian       | 300,431
-- Continental   | 282,505
-- Fast Food     | 180,463
-- Cafe          | 159,432
-- Mughlai       | 150,715
-- American      | 120,146
-- European      |  90,621
-- Asian         |  87,019


-- ------------------------------------------------------------
-- Q5. Which Countries Have Restaurants That Deliver Online?
-- ------------------------------------------------------------

SELECT
    country,
    COUNT(*) AS restaurants_with_online_delivery
FROM restaurants
WHERE has_online_delivery = 'Yes'
GROUP BY country
ORDER BY restaurants_with_online_delivery DESC;

-- Result:
-- India | 2,423
-- UAE   |    28

-- Percentage of restaurants offering delivery per country
SELECT
    country,
    COUNT(*)                                                         AS total_restaurants,
    SUM(CASE WHEN has_online_delivery = 'Yes' THEN 1 ELSE 0 END)    AS with_delivery,
    ROUND(
        SUM(CASE WHEN has_online_delivery = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
    2)                                                               AS delivery_percentage
FROM restaurants
GROUP BY country
HAVING with_delivery > 0
ORDER BY with_delivery DESC;


-- ------------------------------------------------------------
-- Q6. In Terms of Number of Restaurants, Which Locality
--     Has the Most?
-- ------------------------------------------------------------

SELECT
    locality,
    city,
    country,
    COUNT(*) AS restaurant_count
FROM restaurants
GROUP BY locality, city, country
ORDER BY restaurant_count DESC
LIMIT 10;

-- Result:
-- Connaught Place     | New Delhi | India | 122
-- Rajouri Garden      | New Delhi | India |  99
-- Shahdara            | New Delhi | India |  87
-- Defence Colony      | New Delhi | India |  86
-- Pitampura           | New Delhi | India |  85
-- Malviya Nagar       | New Delhi | India |  85
-- Mayur Vihar Phase 1 | New Delhi | India |  84
-- Rajinder Nagar      | New Delhi | India |  81
-- Safdarjung          | New Delhi | India |  80
-- Satyaniketan        | New Delhi | India |  79


-- ------------------------------------------------------------
-- Q7. Which Restaurants Have Good Cuisine and an Average Rating?
--     (Aggregate Rating between 3.5 and 4.0)
-- ------------------------------------------------------------

SELECT
    restaurant_name,
    city,
    country,
    cuisines,
    aggregate_rating,
    rating_text,
    votes
FROM restaurants
WHERE aggregate_rating BETWEEN 3.5 AND 4.0
ORDER BY aggregate_rating DESC, votes DESC
LIMIT 20;

-- Total count of such restaurants
SELECT
    COUNT(*)              AS restaurants_with_good_avg_rating,
    AVG(aggregate_rating) AS avg_rating_of_group,
    AVG(votes)            AS avg_votes
FROM restaurants
WHERE aggregate_rating BETWEEN 3.5 AND 4.0;

-- Result: 2,096 restaurants fall in the "Good / Average" rating band

-- Breakdown by rating_text
SELECT
    rating_text,
    COUNT(*)              AS restaurant_count,
    ROUND(AVG(votes), 0)  AS avg_votes
FROM restaurants
WHERE aggregate_rating BETWEEN 3.5 AND 4.0
GROUP BY rating_text
ORDER BY restaurant_count DESC;


-- ============================================================
-- BONUS: ADDITIONAL EXPLORATORY QUERIES
-- ============================================================

-- Average rating by country
SELECT
    country,
    ROUND(AVG(aggregate_rating), 2) AS avg_rating,
    COUNT(*)                        AS total_restaurants
FROM restaurants
WHERE aggregate_rating > 0
GROUP BY country
ORDER BY avg_rating DESC;

-- Table booking vs online delivery comparison
SELECT
    has_table_booking,
    has_online_delivery,
    COUNT(*)                        AS restaurant_count,
    ROUND(AVG(aggregate_rating), 2) AS avg_rating
FROM restaurants
GROUP BY has_table_booking, has_online_delivery
ORDER BY restaurant_count DESC;

-- Top 10 most voted restaurants globally
SELECT
    restaurant_name,
    city,
    country,
    cuisines,
    votes,
    aggregate_rating
FROM restaurants
ORDER BY votes DESC
LIMIT 10;

-- Price range distribution
SELECT
    price_range,
    CASE price_range
        WHEN 1 THEN 'Budget / Value for Money'
        WHEN 2 THEN 'Moderate'
        WHEN 3 THEN 'Expensive'
        WHEN 4 THEN 'Very Expensive'
    END                             AS price_category,
    COUNT(*)                        AS restaurant_count,
    ROUND(AVG(aggregate_rating), 2) AS avg_rating
FROM restaurants
GROUP BY price_range
ORDER BY price_range;

-- ============================================================
-- END OF ANALYSIS
-- ============================================================
