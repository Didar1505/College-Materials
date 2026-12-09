-- EduFlow Lite. SQL-демонстрация для занятия.
-- Требуется заранее выполнить 01_EduFlow_Lite_создание_базы.sql.
-- ВАЖНО: выполнять разделы по очереди, чтобы наблюдать результат.

-- 0–10 мин. Знакомство с таблицами.
SELECT * FROM students ORDER BY id LIMIT 10;
SELECT * FROM courses ORDER BY id LIMIT 10;
SELECT * FROM enrollments ORDER BY id LIMIT 10;

SELECT id, full_name, city, status
FROM students
WHERE status = 'active';

-- 10–25 мин. Обычные представления.
CREATE VIEW v_active_students AS
SELECT id, full_name, city, status
FROM students
WHERE status = 'active';

SELECT * FROM v_active_students;
SELECT * FROM v_active_students
WHERE city = 'Chicago'
ORDER BY full_name;

CREATE VIEW v_open_courses AS
SELECT id, title, category, price, status
FROM courses
WHERE status = 'open';

SELECT * FROM v_open_courses ORDER BY price;

-- 25–35 мин. Изменение и удаление представления.
CREATE VIEW v_affordable_courses AS
SELECT id, title, price
FROM courses
WHERE price <= 700;

SELECT * FROM v_affordable_courses ORDER BY price;

CREATE OR REPLACE VIEW v_affordable_courses AS
SELECT id, title, price
FROM courses
WHERE price <= 1000;

SELECT * FROM v_affordable_courses ORDER BY price;
DROP VIEW v_affordable_courses;
SELECT * FROM courses ORDER BY id LIMIT 5;

-- 35–50 мин. CRUD через обычное представление.
INSERT INTO v_active_students (full_name, city, status)
VALUES ('Taylor Parker', 'Boston', 'active');

SELECT * FROM students WHERE full_name = 'Taylor Parker';

UPDATE v_active_students
SET city = 'Chicago'
WHERE full_name = 'Taylor Parker';

SELECT * FROM students WHERE full_name = 'Taylor Parker';

DELETE FROM v_active_students
WHERE full_name = 'Taylor Parker';

SELECT * FROM students WHERE full_name = 'Taylor Parker';

-- 50–65 мин. Материализованное представление.
CREATE MATERIALIZED VIEW mv_open_courses AS
SELECT id, title, category, price, status
FROM courses
WHERE status = 'open';

SELECT * FROM v_open_courses WHERE id = 1;
SELECT * FROM mv_open_courses WHERE id = 1;

-- В исходной базе у курса id=1 цена 450 USD.
UPDATE courses SET price = 990 WHERE id = 1;

-- Сравните: обычное VIEW уже изменилось, MATERIALIZED VIEW ещё нет.
SELECT * FROM v_open_courses WHERE id = 1;
SELECT * FROM mv_open_courses WHERE id = 1;

REFRESH MATERIALIZED VIEW mv_open_courses;
SELECT * FROM mv_open_courses WHERE id = 1;

-- Вернуть исходное значение после демонстрации.
UPDATE courses SET price = 450 WHERE id = 1;
REFRESH MATERIALIZED VIEW mv_open_courses;
SELECT * FROM courses WHERE id = 1;

-- Дальше — самостоятельная работа из отдельного файла.
