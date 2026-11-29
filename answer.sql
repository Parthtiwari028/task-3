-- Shiptivitas Task 3: Analytics
-- Feature release date: 2018-06-02
-- Database: SQLite (timestamps are Unix seconds)

-- PART 1: Daily active users (unique users with at least one login per calendar day).
-- A recursive calendar keeps days with zero logins in the output so averages are not biased.
WITH RECURSIVE
bounds AS (
    SELECT
        date(MIN(login_timestamp), 'unixepoch') AS first_day,
        date(MAX(login_timestamp), 'unixepoch') AS last_day
    FROM login_history
),
calendar(day) AS (
    SELECT first_day FROM bounds
    UNION ALL
    SELECT date(calendar.day, '+1 day')
    FROM calendar, bounds
    WHERE calendar.day < bounds.last_day
),
daily_users AS (
    SELECT
        date(login_timestamp, 'unixepoch') AS day,
        COUNT(DISTINCT user_id) AS daily_active_users
    FROM login_history
    GROUP BY date(login_timestamp, 'unixepoch')
)
SELECT
    calendar.day AS activity_date,
    COALESCE(daily_users.daily_active_users, 0) AS daily_active_users,
    CASE
        WHEN calendar.day < '2018-06-02' THEN 'Before Kanban release'
        ELSE 'On/after Kanban release'
    END AS release_period
FROM calendar
LEFT JOIN daily_users ON daily_users.day = calendar.day
ORDER BY calendar.day;


-- Optional summary: compare the mean DAU for the two complete observation periods.
WITH RECURSIVE
bounds AS (
    SELECT date(MIN(login_timestamp), 'unixepoch') AS first_day,
           date(MAX(login_timestamp), 'unixepoch') AS last_day
    FROM login_history
),
calendar(day) AS (
    SELECT first_day FROM bounds
    UNION ALL
    SELECT date(day, '+1 day') FROM calendar, bounds WHERE day < last_day
),
daily_users AS (
    SELECT date(login_timestamp, 'unixepoch') AS day,
           COUNT(DISTINCT user_id) AS dau
    FROM login_history
    GROUP BY date(login_timestamp, 'unixepoch')
),
daily AS (
    SELECT calendar.day,
           COALESCE(daily_users.dau, 0) AS dau
    FROM calendar
    LEFT JOIN daily_users ON daily_users.day = calendar.day
)
SELECT
    CASE WHEN day < '2018-06-02' THEN 'Before Kanban release'
         ELSE 'On/after Kanban release' END AS release_period,
    COUNT(*) AS calendar_days,
    ROUND(AVG(dau), 2) AS average_daily_active_users
FROM daily
GROUP BY release_period
ORDER BY MIN(day);


-- PART 2: Number of actual status changes by card.
-- Initial card-creation rows have oldStatus = NULL; exclude them.
-- LEFT JOIN retains cards with zero recorded status changes.
SELECT
    card.id AS card_id,
    card.name AS card_name,
    COUNT(history.id) AS status_change_count
FROM card
LEFT JOIN card_change_history AS history
    ON history.cardID = card.id
   AND history.oldStatus IS NOT NULL
   AND history.oldStatus <> history.newStatus
GROUP BY card.id, card.name
ORDER BY status_change_count DESC, card.id ASC;
