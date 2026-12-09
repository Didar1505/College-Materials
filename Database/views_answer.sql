-- Решения для преподавателя. Студентам не раздавать.
-- Запускать на EduFlow Lite после демонстрации.

-- 1. Студенты из Чикаго.
CREATE VIEW v_students_chicago AS
SELECT id, full_name, city
FROM students
WHERE city = 'Chicago';

SELECT * FROM v_students_chicago ORDER BY full_name;

-- 2. Курсы до 700, затем до 900.
CREATE VIEW v_courses_budget AS
SELECT id, title, price
FROM courses
WHERE price <= 700;

SELECT * FROM v_courses_budget ORDER BY price;

CREATE OR REPLACE VIEW v_courses_budget AS
SELECT id, title, price
FROM courses
WHERE price <= 900;

SELECT * FROM v_courses_budget ORDER BY price;

-- 3. CRUD через простое VIEW.
CREATE VIEW v_students_active_practice AS
SELECT id, full_name, city, status
FROM students
WHERE status = 'active';

INSERT INTO v_students_active_practice (full_name, city, status)
VALUES ('Casey Reed', 'Chicago', 'active');

SELECT * FROM students WHERE full_name = 'Casey Reed';

UPDATE v_students_active_practice
SET city = 'Boston'
WHERE full_name = 'Casey Reed';

SELECT * FROM students WHERE full_name = 'Casey Reed';

DELETE FROM v_students_active_practice
WHERE full_name = 'Casey Reed';

SELECT * FROM students WHERE full_name = 'Casey Reed';

-- 4. Материализованное представление открытых курсов.
CREATE MATERIALIZED VIEW mv_open_courses_practice AS
SELECT id, title, price, status
FROM courses
WHERE status = 'open';

SELECT * FROM mv_open_courses_practice ORDER BY price;

-- 5. Изменение данных и REFRESH.
SELECT * FROM courses WHERE id = 1;
SELECT * FROM mv_open_courses_practice WHERE id = 1;

UPDATE courses SET price = 1250 WHERE id = 1;

SELECT * FROM courses WHERE id = 1;
SELECT * FROM mv_open_courses_practice WHERE id = 1;

REFRESH MATERIALIZED VIEW mv_open_courses_practice;
SELECT * FROM mv_open_courses_practice WHERE id = 1;

UPDATE courses SET price = 450 WHERE id = 1;
REFRESH MATERIALIZED VIEW mv_open_courses_practice;

-- 6. Отменённые записи.
CREATE VIEW v_cancelled_enrollments AS
SELECT id, student_id, course_id, status
FROM enrollments
WHERE status = 'cancelled';

SELECT * FROM v_cancelled_enrollments LIMIT 10;
DROP VIEW v_cancelled_enrollments;
SELECT * FROM enrollments ORDER BY id LIMIT 5;

-- 7. Неактивные студенты.
CREATE VIEW v_inactive_students AS
SELECT id, full_name, city, status
FROM students
WHERE status = 'inactive';

SELECT * FROM v_inactive_students ORDER BY full_name;

-- 8. Второе материализованное представление.
CREATE MATERIALIZED VIEW mv_expensive_courses AS
SELECT id, title, price
FROM courses
WHERE price > 1000;

SELECT * FROM mv_expensive_courses ORDER BY price;

-- Курс id=2 стоит 350, поэтому изначально отсутствует в представлении.
UPDATE courses SET price = 1500 WHERE id = 2;
SELECT * FROM courses WHERE id = 2;
SELECT * FROM mv_expensive_courses WHERE id = 2;

REFRESH MATERIALIZED VIEW mv_expensive_courses;
SELECT * FROM mv_expensive_courses WHERE id = 2;

UPDATE courses SET price = 350 WHERE id = 2;
REFRESH MATERIALIZED VIEW mv_expensive_courses;

-- Краткие ответы:
-- VIEW: сохраняет запрос и читает актуальные данные.
-- MATERIALIZED VIEW: хранит результат и обновляется по REFRESH.
-- Простое VIEW над одной таблицей допускает INSERT/UPDATE/DELETE.
-- DROP VIEW не удаляет таблицу.
