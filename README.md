# SE 2230 Phase 3 — Music Platform

Section 1, Project 9.1  
Asude Yaban, Hidayet Çayırcık, Doruk İset

## Setup

Use a clean local MySQL server (8.0.18 or later). Open the files in
MySQL Workbench and run each complete script as the local database administrator.

| Order | File | Contents |
| --- | --- | --- |
| 1 | `sql/01_schema.sql` | Tables and constraints |
| 2 | `sql/02_data.sql` | Sample data, including 240 listening events |
| 3 | `sql/03_queries.sql` | 15 queries with a short question above each |
| 4 | `sql/04_objects.sql` | Views, procedure, function and triggers |
| 5 | `sql/05_roles.sql` | Two roles, their grants and two local test accounts |

Script 05 returns one generated password for each test account. Keep them
private and use them to open the two connections below. Run the scripts on
a fresh instance if the database, roles or test accounts already exist.

See `docs/phase3_sql_layer.pdf` for the relational algebra for Q01, Q10 and Q13
and the test results.

## Test the roles

Run each statement separately in Workbench. Each account uses its own
connection on the same local server.

**Catalog reader — `mp_read_demo`**

```sql
SELECT CURRENT_ROLE();
SELECT * FROM music_platform.v_public_user_profiles LIMIT 3;
SELECT * FROM music_platform.v_song_catalog LIMIT 3;
SELECT email, password_hash FROM music_platform.user LIMIT 1;
```

The role is `mp_catalog_reader`. Both views are readable. The last query
returns error 1142 because the role has no access to the user table.

**Listening writer — `mp_writer_demo`**

```sql
SELECT CURRENT_ROLE();
START TRANSACTION;
CALL music_platform.sp_record_listen(1, 1, '2026-04-01 12:00:00');
COMMIT;

CALL music_platform.sp_record_listen(1, 1, '2025-12-31 12:00:00');

INSERT INTO music_platform.listening_history (user_id, song_id, listened_at)
VALUES (1, 1, '2026-04-02 12:00:00');
```

The role is `mp_listen_writer`. The first call adds an event. Use an unused
timestamp if repeating it. The second call returns error 1644 because the
event is dated before account creation. The direct insert returns error 1142.

## Check the function and audit trigger

Run as the database administrator.

```sql
USE music_platform;
SELECT fn_song_like_count(1) AS song_1_likes,
       fn_song_like_count(24) AS song_24_likes;

START TRANSACTION;
UPDATE playlists SET is_public = 0 WHERE playlist_id = 1;
UPDATE playlists SET is_public = 0 WHERE playlist_id = 1;
SELECT playlist_id, old_is_public, new_is_public
FROM playlist_visibility_audit WHERE playlist_id = 1;
ROLLBACK;
```

The function returns 3 and 0. The audit query returns one row for the
change from 1 to 0. The rollback restores the original visibility.

## Schema note

The Phase 2 tables are used here. Both follow foreign keys use RESTRICT
so MySQL can enforce the self-follow CHECK. To delete an account with
follows, remove its follow rows first.
