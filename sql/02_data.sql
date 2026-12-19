-- Fictional data for the application schema and Phase 3 queries.
USE music_platform;

CREATE TABLE seed_numbers (n INT UNSIGNED PRIMARY KEY);
START TRANSACTION;
INSERT INTO seed_numbers VALUES
    (1), (2), (3), (4), (5), (6), (7), (8), (9), (10),
    (11), (12), (13), (14), (15), (16), (17), (18), (19), (20);

INSERT INTO subscription_plans (subs_id, name) VALUES
    (1, 'Free'), (2, 'Student'), (3, 'Premium Individual'), (4, 'Premium Duo');

INSERT INTO genre (id, name) VALUES
    (1, 'Pop'), (2, 'Rock'), (3, 'Jazz'), (4, 'Electronic'), (5, 'Classical'),
    (6, 'Folk'), (7, 'Blues'), (8, 'Hip Hop'), (9, 'Ambient'), (10, 'Soul'),
    (11, 'Funk'), (12, 'Disco'), (13, 'Reggae'), (14, 'Country'), (15, 'Metal'),
    (16, 'Indie'), (17, 'Techno'), (18, 'House'), (19, 'Gospel'), (20, 'Latin');

-- These mock accounts deliberately have unusable application password values.
INSERT INTO user (id, subscription_plan_id, name, email, password_hash, joined_at)
SELECT n, 1 + MOD(n - 1, 4), CONCAT('Listener ', LPAD(n, 2, '0')),
       CONCAT('listener', n, '@example.test'), 'disabled-demo-account', '2026-01-01'
FROM seed_numbers
UNION ALL
SELECT 20 + n, 1 + MOD(n - 1, 4), CONCAT('Artist Account ', LPAD(n, 2, '0')),
       CONCAT('artist', n, '@example.test'), 'disabled-demo-account', '2026-01-01'
FROM seed_numbers;

INSERT INTO regular_user (user_id) SELECT n FROM seed_numbers;
INSERT INTO artist (artist_id, name)
SELECT 20 + n, CONCAT('Stage Artist ', LPAD(n, 2, '0')) FROM seed_numbers;
INSERT INTO albums (album_id, name, artist_id)
SELECT n, CONCAT('Album ', LPAD(n, 2, '0')), 20 + n FROM seed_numbers;

INSERT INTO songs (song_id, name, length, album_id)
SELECT n, CONCAT('Track ', LPAD(n, 2, '0')), 120 + 6 * n, n FROM seed_numbers
UNION ALL
SELECT 20 + n, CONCAT('Bonus Track ', LPAD(n, 2, '0')), 155 + 8 * n, n
FROM seed_numbers WHERE n <= 4;

INSERT INTO lyrics (song_id, lyrics)
SELECT n, CONCAT('Original demonstration text for track ', n, '.')
FROM seed_numbers;

INSERT INTO song_genres (song_id, genre_id)
SELECT n, n FROM seed_numbers
UNION ALL
SELECT 20 + n, n FROM seed_numbers WHERE n <= 4
UNION ALL
SELECT n, n + 10 FROM seed_numbers WHERE n <= 4;

INSERT INTO playlists (playlist_id, user_id, is_public)
SELECT n, n, MOD(n, 3) <> 0 FROM seed_numbers;

INSERT INTO playlist_songs (playlist_id, song_id, added_at)
SELECT n, n, '2026-02-01 10:00:00' FROM seed_numbers WHERE n <= 18
UNION ALL
SELECT n, n + 1, '2026-02-02 10:00:00' FROM seed_numbers WHERE n <= 10;

INSERT INTO user_follows (follower_id, followed_id, followed_at)
SELECT n, n + 20, '2026-02-03 10:00:00' FROM seed_numbers
UNION ALL
SELECT n, 1 + MOD(n, 20), '2026-02-04 10:00:00' FROM seed_numbers WHERE n <= 5;

INSERT INTO user_likes (user_id, song_id, liked_at)
SELECT u.n, s.n, '2026-02-05 10:00:00'
FROM seed_numbers AS u
CROSS JOIN seed_numbers AS s
WHERE u.n <= 15 AND s.n <= 15 AND MOD(u.n + 2 * s.n, 5) = 0;

-- 20 listeners x 12 events, with repeated plays across four dates.
INSERT INTO listening_history (user_id, song_id, listened_at)
SELECT u.n, 1 + MOD(u.n + MOD(e.n - 1, 3) - 1, 20),
       TIMESTAMPADD(DAY, e.n, '2026-03-01 09:00:00')
FROM seed_numbers AS u
CROSS JOIN seed_numbers AS e
WHERE e.n <= 12;

COMMIT;
DROP TABLE seed_numbers;
