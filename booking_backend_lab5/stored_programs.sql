USE booking_db;

CREATE TABLE IF NOT EXISTS hotel_perks_lab5 (
    perk_id INT AUTO_INCREMENT PRIMARY KEY,
    hotel_id INT NOT NULL,
    perk_title VARCHAR(100) NOT NULL,
    perk_price DECIMAL(10,2) DEFAULT 0.00
);

CREATE TABLE IF NOT EXISTS hotel_delete_log_lab5 (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    hotel_id INT NOT NULL,
    hotel_name VARCHAR(150) NOT NULL,
    deleted_at DATETIME NOT NULL
);

DROP TRIGGER IF EXISTS trg_perk_insert_check_hotel;
DELIMITER //
CREATE TRIGGER trg_perk_insert_check_hotel
BEFORE INSERT ON hotel_perks_lab5
FOR EACH ROW
BEGIN
    DECLARE v_cnt INT DEFAULT 0;
    SELECT COUNT(*) INTO v_cnt FROM hotels WHERE hotel_id = NEW.hotel_id;
    IF v_cnt = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hotel does not exist';
    END IF;
END//
DELIMITER ;

DROP TRIGGER IF EXISTS trg_perk_update_check_hotel;
DELIMITER //
CREATE TRIGGER trg_perk_update_check_hotel
BEFORE UPDATE ON hotel_perks_lab5
FOR EACH ROW
BEGIN
    DECLARE v_cnt INT DEFAULT 0;
    SELECT COUNT(*) INTO v_cnt FROM hotels WHERE hotel_id = NEW.hotel_id;
    IF v_cnt = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hotel does not exist';
    END IF;
END//
DELIMITER ;

DROP TRIGGER IF EXISTS trg_hotel_delete_log;
DELIMITER //
CREATE TRIGGER trg_hotel_delete_log
AFTER DELETE ON hotels
FOR EACH ROW
BEGIN
    INSERT INTO hotel_delete_log_lab5 (hotel_id, hotel_name, deleted_at)
    VALUES (OLD.hotel_id, OLD.hotel_name, NOW());
END//
DELIMITER ;

DROP TRIGGER IF EXISTS trg_perk_title_check;
DELIMITER //
CREATE TRIGGER trg_perk_title_check
BEFORE INSERT ON hotel_perks_lab5
FOR EACH ROW
BEGIN
    IF CHAR_LENGTH(NEW.perk_title) < 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Perk title too short';
    END IF;
END//
DELIMITER ;

DROP TRIGGER IF EXISTS trg_perk_price_nonneg;
DELIMITER //
CREATE TRIGGER trg_perk_price_nonneg
BEFORE INSERT ON hotel_perks_lab5
FOR EACH ROW
BEGIN
    IF NEW.perk_price < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Perk price cannot be negative';
    END IF;
END//
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_add_hotel_perk;
DELIMITER //
CREATE PROCEDURE sp_add_hotel_perk(
    IN p_hotel_id INT,
    IN p_perk_title VARCHAR(100),
    IN p_perk_price DECIMAL(10,2)
)
BEGIN
    INSERT INTO hotel_perks_lab5 (hotel_id, perk_title, perk_price)
    VALUES (p_hotel_id, p_perk_title, p_perk_price);
END//
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_link_user_hotel_review;
DELIMITER //
CREATE PROCEDURE sp_link_user_hotel_review(
    IN p_first_name VARCHAR(100),
    IN p_last_name VARCHAR(100),
    IN p_hotel_name VARCHAR(150),
    IN p_rating INT,
    IN p_comment VARCHAR(255)
)
BEGIN
    DECLARE v_user_id INT DEFAULT NULL;
    DECLARE v_hotel_id INT DEFAULT NULL;

    SELECT user_id INTO v_user_id
    FROM users
    WHERE first_name = p_first_name AND last_name = p_last_name
    LIMIT 1;

    SELECT hotel_id INTO v_hotel_id
    FROM hotels
    WHERE hotel_name = p_hotel_name
    LIMIT 1;

    IF v_user_id IS NULL OR v_hotel_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User or hotel not found';
    END IF;

    INSERT INTO reviews (user_id, hotel_id, rating, comment)
    VALUES (v_user_id, v_hotel_id, p_rating, p_comment);
END//
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_insert_ten_nonames;
DELIMITER //
CREATE PROCEDURE sp_insert_ten_nonames(
    IN p_hotel_id INT,
    IN p_start_num INT
)
BEGIN
    DECLARE i INT DEFAULT 0;
    WHILE i < 10 DO
        INSERT INTO hotel_perks_lab5 (hotel_id, perk_title, perk_price)
        VALUES (p_hotel_id, CONCAT('Noname', p_start_num + i), 0.00);
        SET i = i + 1;
    END WHILE;
END//
DELIMITER ;

DROP FUNCTION IF EXISTS fn_avg_perk_price_by_hotel;
DELIMITER //
CREATE FUNCTION fn_avg_perk_price_by_hotel(p_hotel_id INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_avg DECIMAL(10,2);
    SELECT IFNULL(AVG(perk_price), 0.00) INTO v_avg
    FROM hotel_perks_lab5
    WHERE hotel_id = p_hotel_id;
    RETURN v_avg;
END//
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_get_avg_perk_price;
DELIMITER //
CREATE PROCEDURE sp_get_avg_perk_price(IN p_hotel_id INT)
BEGIN
    SELECT p_hotel_id AS hotel_id, fn_avg_perk_price_by_hotel(p_hotel_id) AS avg_perk_price;
END//
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_split_hotels_cursor;
DELIMITER //
CREATE PROCEDURE sp_split_hotels_cursor()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_hotel_id INT;
    DECLARE v_chain_id INT;
    DECLARE v_location_id INT;
    DECLARE v_hotel_name VARCHAR(150);
    DECLARE v_stars INT;
    DECLARE v_ts VARCHAR(32);
    DECLARE v_tbl1 VARCHAR(128);
    DECLARE v_tbl2 VARCHAR(128);

    DECLARE cur_hotels CURSOR FOR
        SELECT hotel_id, chain_id, location_id, hotel_name, stars FROM hotels;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    SET v_ts = REPLACE(REPLACE(REPLACE(NOW(), '-', ''), ':', ''), ' ', '_');
    SET v_tbl1 = CONCAT('hotels_part_a_', v_ts);
    SET v_tbl2 = CONCAT('hotels_part_b_', v_ts);

    SET @sql1 = CONCAT('CREATE TABLE `', v_tbl1, '` LIKE hotels');
    PREPARE stmt1 FROM @sql1;
    EXECUTE stmt1;
    DEALLOCATE PREPARE stmt1;

    SET @sql2 = CONCAT('CREATE TABLE `', v_tbl2, '` LIKE hotels');
    PREPARE stmt2 FROM @sql2;
    EXECUTE stmt2;
    DEALLOCATE PREPARE stmt2;

    OPEN cur_hotels;
    read_loop: LOOP
        FETCH cur_hotels INTO v_hotel_id, v_chain_id, v_location_id, v_hotel_name, v_stars;
        IF done THEN
            LEAVE read_loop;
        END IF;

        IF RAND() < 0.5 THEN
            SET @ins = CONCAT(
                'INSERT INTO `', v_tbl1, '` (hotel_id, chain_id, location_id, hotel_name, stars) VALUES (',
                v_hotel_id, ', ',
                IFNULL(v_chain_id, 'NULL'), ', ',
                IFNULL(v_location_id, 'NULL'), ', ',
                QUOTE(v_hotel_name), ', ',
                IFNULL(v_stars, 'NULL'), ')'
            );
        ELSE
            SET @ins = CONCAT(
                'INSERT INTO `', v_tbl2, '` (hotel_id, chain_id, location_id, hotel_name, stars) VALUES (',
                v_hotel_id, ', ',
                IFNULL(v_chain_id, 'NULL'), ', ',
                IFNULL(v_location_id, 'NULL'), ', ',
                QUOTE(v_hotel_name), ', ',
                IFNULL(v_stars, 'NULL'), ')'
            );
        END IF;

        PREPARE stmt_ins FROM @ins;
        EXECUTE stmt_ins;
        DEALLOCATE PREPARE stmt_ins;
    END LOOP;
    CLOSE cur_hotels;

    SELECT v_tbl1 AS table_one, v_tbl2 AS table_two;
END//
DELIMITER ;