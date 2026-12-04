USE booking_db;

-- 1. Вивести всі готелі мережі "Hilton" у місті "Прага", де є вільні номери на Новий рік
SELECT DISTINCT h.hotel_name
FROM hotels h
JOIN hotel_chains hc ON h.chain_id = hc.chain_id
JOIN locations l ON h.location_id = l.location_id
JOIN rooms r ON h.hotel_id = r.hotel_id
WHERE hc.chain_name = 'Hilton' 
  AND l.city = 'Прага'
  AND r.room_id NOT IN (
      SELECT room_id 
      FROM bookings 
      WHERE '2025-12-31' BETWEEN check_in_date AND check_out_date
  );

-- 2. Обчислити середню оцінку готелів для кожної мережі готелів
SELECT hc.chain_name, AVG(rev.rating) AS average_rating
FROM hotel_chains hc
JOIN hotels h ON hc.chain_id = h.chain_id
JOIN reviews rev ON h.hotel_id = rev.hotel_id
GROUP BY hc.chain_name;

-- 3. Порахувати кількість бронювань за кожним користувачем (> 3 бронювань)
SELECT u.first_name, u.last_name, COUNT(b.booking_id) AS total_bookings
FROM users u
JOIN bookings b ON u.user_id = b.user_id
GROUP BY u.user_id, u.first_name, u.last_name
HAVING COUNT(b.booking_id) > 3;

-- 4. Вивести повну інформацію про бронювання (JOIN кількох таблиць)
SELECT 
    u.first_name, 
    u.last_name, 
    h.hotel_name, 
    l.city, 
    b.check_in_date, 
    b.check_out_date, 
    p.payment_status, 
    u.email
FROM bookings b
JOIN users u ON b.user_id = u.user_id
JOIN rooms r ON b.room_id = r.room_id
JOIN hotels h ON r.hotel_id = h.hotel_id
JOIN locations l ON h.location_id = l.location_id
LEFT JOIN payments p ON b.booking_id = p.booking_id;

-- 5. Знайти готелі, середня оцінка яких вища за середню оцінку по всій мережі (Складний підзапит)
SELECT h.hotel_name, AVG(rev.rating) AS hotel_avg_rating
FROM hotels h
JOIN reviews rev ON h.hotel_id = rev.hotel_id
GROUP BY h.hotel_id, h.hotel_name, h.chain_id
HAVING AVG(rev.rating) > (
    SELECT AVG(r2.rating)
    FROM hotels h2
    JOIN reviews r2 ON h2.hotel_id = r2.hotel_id
    WHERE h2.chain_id = h.chain_id
);