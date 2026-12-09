# План занятия: обычные и материализованные представления PostgreSQL

**Дисциплина:** Управление данными / Базы данных  
**Продолжительность:** 90 минут  
**База:** EduFlow Lite (данные США, цены в USD) (`students`, `courses`, `enrollments`), схема `public`  
**Формат:** короткое объяснение → выполнение SQL → наблюдение результата → самостоятельная практика.

## Цель

Научиться использовать `VIEW` как удобный способ повторного обращения к результату простого `SELECT`, изменять данные через простое представление, а также понимать, чем `MATERIALIZED VIEW` отличается от обычного и зачем нужен `REFRESH`.

**Ограничение занятия:** только простые запросы `SELECT`, `WHERE`, `ORDER BY`, `LIMIT`, `INSERT`, `UPDATE`, `DELETE` и команды работы с представлениями. Не используются `JOIN`, `GROUP BY`, агрегатные функции, `EXPLAIN`, транзакции, процедуры, триггеры и сложные выражения.

## Подготовка преподавателя

1. Создать **новую пустую** базу `eduflow_views` (при желании SQL-командой `CREATE DATABASE eduflow_views;`).
2. Подключиться к этой базе и выполнить `01_EduFlow_Lite_создание_базы.sql` **один раз**.
3. Убедиться, что есть 60 студентов, 24 курса и 120 записей. Таблицы содержат небольшие, понятные англоязычные данные США; дополнительная оптимизация не нужна.
4. Открыть `02_SQL_демонстрация_по_шагам.sql`. Запускать команды **по разделам**, а не весь файл целиком.
5. Раздать студентам только `04_Практические_задания_студентам.md`. Файл `05_Решения_для_преподавателя.sql` не раздавать.

## Распределение времени

| Время | Раздел | Что выполняют студенты |
|---|---|---|
| 0–10 мин | Знакомство с EduFlow и смысл VIEW | Простые `SELECT` из таблиц |
| 10–25 мин | Создание и использование VIEW | `CREATE VIEW`, `SELECT` из представления |
| 25–35 мин | Изменение и удаление VIEW | `CREATE OR REPLACE VIEW`, `DROP VIEW` |
| 35–50 мин | CRUD через обычное VIEW | `INSERT`, `UPDATE`, `DELETE` через представление |
| 50–65 мин | MATERIALIZED VIEW и REFRESH | Создание, изменение таблицы, сравнение и обновление |
| 65–85 мин | Самостоятельная практика | Пять основных заданий |
| 85–90 мин | Итоги и контроль | Обсуждение результатов и вопросов |

---

## 0–10 мин. Что такое представление?

**Проблемная ситуация.** Администратору учебного центра каждый день нужен список активных студентов. Вместо того чтобы постоянно писать один и тот же запрос, можно сохранить его как представление.

Сначала показать таблицы:

```sql
SELECT * FROM students ORDER BY id LIMIT 10;
SELECT * FROM courses ORDER BY id LIMIT 10;
SELECT * FROM enrollments ORDER BY id LIMIT 10;
```

Затем повторяющийся запрос:

```sql
SELECT id, full_name, city, status
FROM students
WHERE status = 'active';
```

**Объяснить:** `VIEW` — сохранённый запрос, к которому можно обращаться как к таблице. Обычное представление не хранит отдельную копию результата; оно показывает актуальные данные исходной таблицы.

**Вопрос группе:** что удобнее — каждый раз писать `WHERE status = 'active'` или один раз создать представление?

## 10–25 мин. Создание и использование VIEW

Создать представление:

```sql
CREATE VIEW v_active_students AS
SELECT id, full_name, city, status
FROM students
WHERE status = 'active';
```

Получить все строки представления и применить обычную фильтрацию:

```sql
SELECT * FROM v_active_students;

SELECT * FROM v_active_students
WHERE city = 'Chicago'
ORDER BY full_name;
```

Показать второе представление:

```sql
CREATE VIEW v_open_courses AS
SELECT id, title, category, price, status
FROM courses
WHERE status = 'open';

SELECT * FROM v_open_courses
ORDER BY price;
```

**Акцент:** к `VIEW` применяются привычные `SELECT`, `WHERE`, `ORDER BY`, `LIMIT`. В примерах используются запросы к одной таблице.

**Мини-вопрос:** исчезнет ли студент из `v_active_students`, если его статус в таблице изменится на `inactive`? (Да.)

## 25–35 мин. Изменение и удаление VIEW

Создать представление недорогих курсов:

```sql
CREATE VIEW v_affordable_courses AS
SELECT id, title, price
FROM courses
WHERE price <= 700;
```

Изменить условие отбора, **не меняя имена и порядок столбцов**:

```sql
CREATE OR REPLACE VIEW v_affordable_courses AS
SELECT id, title, price
FROM courses
WHERE price <= 1000;
```

Проверить и удалить:

```sql
SELECT * FROM v_affordable_courses ORDER BY price;
DROP VIEW v_affordable_courses;
SELECT * FROM courses ORDER BY id LIMIT 5;
```

**Объяснить:** `DROP VIEW` удаляет только представление, не исходную таблицу.

## 35–50 мин. INSERT, UPDATE, DELETE через VIEW

**Главная практическая особенность:** простое представление над одной таблицей, без сложных выражений, обычно допускает изменение строк.

Создать нового студента через представление:

```sql
INSERT INTO v_active_students (full_name, city, status)
VALUES ('Taylor Parker', 'Boston', 'active');
```

Проверить запись в исходной таблице:

```sql
SELECT * FROM students WHERE full_name = 'Taylor Parker';
```

Изменить город **через представление**:

```sql
UPDATE v_active_students
SET city = 'Chicago'
WHERE full_name = 'Taylor Parker';
```

Проверить:

```sql
SELECT * FROM students WHERE full_name = 'Taylor Parker';
```

Удалить тестовую строку **через представление**:

```sql
DELETE FROM v_active_students
WHERE full_name = 'Taylor Parker';
```

Убедиться, что строка исчезла и из таблицы:

```sql
SELECT * FROM students WHERE full_name = 'Taylor Parker';
```

**Объяснить:** в этих примерах `VIEW` не является копией таблицы; операции изменяют настоящие данные в `students`. Не все представления допускают изменение данных, но созданное здесь простое представление — допускает.

## 50–65 мин. MATERIALIZED VIEW: сохранённый результат

Создать материализованное представление с открытыми курсами:

```sql
CREATE MATERIALIZED VIEW mv_open_courses AS
SELECT id, title, category, price, status
FROM courses
WHERE status = 'open';
```

Сравнить одинаковую запись в обычном и материализованном представлениях:

```sql
SELECT * FROM v_open_courses WHERE id = 1;
SELECT * FROM mv_open_courses WHERE id = 1;
```

Изменить цену в **исходной таблице**:

```sql
UPDATE courses SET price = 990 WHERE id = 1;
```

Снова сравнить:

```sql
SELECT * FROM v_open_courses WHERE id = 1;
SELECT * FROM mv_open_courses WHERE id = 1;
```

**Наблюдение:** `VIEW` уже показывает новую цену, а `MATERIALIZED VIEW` — старую.

Обновить материализованное представление:

```sql
REFRESH MATERIALIZED VIEW mv_open_courses;
SELECT * FROM mv_open_courses WHERE id = 1;
```

Вернуть исходную цену, чтобы база осталась в первоначальном состоянии:

```sql
UPDATE courses SET price = 450 WHERE id = 1;
REFRESH MATERIALIZED VIEW mv_open_courses;
```

**Объяснить:** `MATERIALIZED VIEW` хранит результат запроса, который нужно обновлять командой `REFRESH`. Непосредственные `INSERT`, `UPDATE`, `DELETE` в материализованное представление не выполняются.

## 65–85 мин. Самостоятельная работа

Выдать `04_Практические_задания_студентам.md`. Пять основных заданий:

1. Создать простое представление студентов из определённого города.
2. Создать и затем изменить представление курсов с ограничением цены.
3. Выполнить `INSERT`, `UPDATE`, `DELETE` через простое представление.
4. Создать материализованное представление курсов.
5. Изменить исходную таблицу, сравнить результаты до и после `REFRESH` и вернуть исходное значение.

Дополнительные задания: представление отменённых записей и второе материализованное представление.

**Важно:** студенты создают объекты со своими именами из задания; это не мешает демонстрационным `v_active_students`, `v_open_courses`, `mv_open_courses`.

## 85–90 мин. Закрепление

Обсудить:

1. Что хранит обычное представление?
2. Можно ли использовать `SELECT` из представления как из таблицы?
3. Почему после `INSERT` через `v_active_students` строка появилась в `students`?
4. Что удаляет `DROP VIEW`?
5. Почему `MATERIALIZED VIEW` не показывает изменения сразу?
6. Для чего нужен `REFRESH MATERIALIZED VIEW`?

### Итоговая памятка

| Команда | Для чего нужна |
|---|---|
| `CREATE VIEW` | Создать обычное представление |
| `SELECT ... FROM view` | Читать данные через представление |
| `CREATE OR REPLACE VIEW` | Изменить определение обычного представления |
| `DROP VIEW` | Удалить обычное представление |
| `INSERT / UPDATE / DELETE` | Изменить данные через простое автоматически обновляемое представление |
| `CREATE MATERIALIZED VIEW` | Сохранить результат запроса |
| `REFRESH MATERIALIZED VIEW` | Обновить сохранённый результат |

**Результат:** студент умеет самостоятельно создать и использовать обычное представление, выполнить через него CRUD и объяснить отличие от материализованного представления без привлечения сложных SQL-конструкций.
