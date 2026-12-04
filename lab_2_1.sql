-- Завдання 1
SELECT DISTINCT maker, type 
FROM Product 
WHERE type = 'PC' 
ORDER BY maker DESC;

-- Завдання 2
SELECT DISTINCT date 
FROM Pass_in_trip 
WHERE place LIKE '%c';

-- Завдання 3
SELECT DISTINCT p.name, pit.date
FROM Passenger p
JOIN Pass_in_trip pit ON p.ID_psg = pit.ID_psg;

-- Завдання 4
SELECT country, class 
FROM Classes 
WHERE country = 'Ukraine'
UNION
SELECT country, class 
FROM Classes 
WHERE NOT EXISTS (SELECT 1 FROM Classes WHERE country = 'Ukraine');

-- Завдання 5
SELECT DISTINCT p1.maker 
FROM Product p1
LEFT JOIN Product p2
  ON p1.maker = p2.maker
 AND p2.type = 'Printer'
WHERE p1.type = 'Laptop'
  AND p2.maker IS NULL;
  

-- Завдання 6
SELECT 
  CONCAT('код: ', code) AS code, 
  CONCAT('модель: ', model) AS model, 
  CONCAT('колір: ', color) AS color, 
  CONCAT('тип: ', type) AS type, 
  CONCAT('ціна: ', price) AS price 
FROM Printer;

-- Завдання 7
WITH CountryYearCounts AS (
    SELECT c.country, s.launched, COUNT(s.name) AS cnt
    FROM Classes c
    JOIN Ships s ON c.class = s.class
    GROUP BY c.country, s.launched
),
MaxCounts AS (
    SELECT country, MAX(cnt) as max_cnt
    FROM CountryYearCounts
    GROUP BY country
)
SELECT m.country, m.max_cnt AS 'кількість кораблів', MIN(cyc.launched) AS 'рік'
FROM MaxCounts m
JOIN CountryYearCounts cyc ON m.country = cyc.country AND m.max_cnt = cyc.cnt
GROUP BY m.country, m.max_cnt;

-- Завдання 8
SELECT DISTINCT p1.maker,
       (SELECT COUNT(*) FROM PC JOIN Product p2 ON PC.model = p2.model WHERE p2.maker = p1.maker) AS pc,
       (SELECT COUNT(*) FROM Laptop JOIN Product p3 ON Laptop.model = p3.model WHERE p3.maker = p1.maker) AS laptop,
       (SELECT COUNT(*) FROM Printer JOIN Product p4 ON Printer.model = p4.model WHERE p4.maker = p1.maker) AS printer
FROM Product p1;

-- Завдання 9
SELECT DISTINCT p1.maker,
       CASE
           WHEN (SELECT COUNT(*) FROM Laptop JOIN Product p2 ON Laptop.model = p2.model WHERE p2.maker = p1.maker) > 0
           THEN CONCAT('yes(', (SELECT COUNT(*) FROM Laptop JOIN Product p2 ON Laptop.model = p2.model WHERE p2.maker = p1.maker), ')')
           ELSE 'no'
       END AS laptop
FROM Product p1;

-- Завдання 10
SELECT class
FROM (
    SELECT class, name FROM Ships
    UNION
    SELECT Classes.class, Outcomes.ship
    FROM Outcomes
    JOIN Classes ON Outcomes.ship = Classes.class
) AS combined_ships
GROUP BY class
HAVING COUNT(name) = 1;