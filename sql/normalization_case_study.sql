DROP SCHEMA IF EXISTS music_platform_norm_study;
CREATE SCHEMA music_platform_norm_study CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE music_platform_norm_study;

CREATE TABLE flat_user_likes (
    user_id              BIGINT UNSIGNED NOT NULL,
    user_name            VARCHAR(255) NOT NULL,
    email                VARCHAR(255) NOT NULL,
    subscription_plan_id INT UNSIGNED NOT NULL,
    plan_name            VARCHAR(50) NOT NULL,
    song_id              BIGINT UNSIGNED NOT NULL,
    song_name            VARCHAR(50) NOT NULL,
    length               INT UNSIGNED NOT NULL,
    album_id             BIGINT UNSIGNED NOT NULL,
    album_name           VARCHAR(50) NOT NULL,
    artist_id            BIGINT UNSIGNED NOT NULL,
    artist_name          VARCHAR(100) NOT NULL,
    liked_at             DATETIME NOT NULL
) ENGINE=InnoDB;

INSERT INTO flat_user_likes VALUES
(1,  'User_01', 'user01@musicplatform.io', 2, 'Student',            1,  'Song_Track_01', 155, 1,  'Album_Vol_01', 21, 'Artist_Stage_01', '2026-03-10 10:01:00'),
(1,  'User_01', 'user01@musicplatform.io', 2, 'Student',            9,  'Song_Track_09', 195, 5,  'Album_Vol_05', 25, 'Artist_Stage_05', '2026-03-10 10:16:00'),
(2,  'User_02', 'user02@musicplatform.io', 3, 'Premium Individual', 2,  'Song_Track_02', 160, 1,  'Album_Vol_01', 21, 'Artist_Stage_01', '2026-03-10 10:02:00'),
(2,  'User_02', 'user02@musicplatform.io', 3, 'Premium Individual', 10, 'Song_Track_10', 200, 5,  'Album_Vol_05', 25, 'Artist_Stage_05', '2026-03-10 10:17:00'),
(3,  'User_03', 'user03@musicplatform.io', 4, 'Premium Duo',        3,  'Song_Track_03', 165, 2,  'Album_Vol_02', 22, 'Artist_Stage_02', '2026-03-10 10:03:00'),
(3,  'User_03', 'user03@musicplatform.io', 4, 'Premium Duo',        11, 'Song_Track_11', 205, 6,  'Album_Vol_06', 26, 'Artist_Stage_06', '2026-03-10 10:18:00'),
(4,  'User_04', 'user04@musicplatform.io', 1, 'Free',               4,  'Song_Track_04', 170, 2,  'Album_Vol_02', 22, 'Artist_Stage_02', '2026-03-10 10:04:00'),
(4,  'User_04', 'user04@musicplatform.io', 1, 'Free',               12, 'Song_Track_12', 210, 6,  'Album_Vol_06', 26, 'Artist_Stage_06', '2026-03-10 10:19:00'),
(5,  'User_05', 'user05@musicplatform.io', 2, 'Student',            5,  'Song_Track_05', 175, 3,  'Album_Vol_03', 23, 'Artist_Stage_03', '2026-03-10 10:05:00'),
(5,  'User_05', 'user05@musicplatform.io', 2, 'Student',            13, 'Song_Track_13', 215, 7,  'Album_Vol_07', 27, 'Artist_Stage_07', '2026-03-10 10:20:00'),
(6,  'User_06', 'user06@musicplatform.io', 3, 'Premium Individual', 6,  'Song_Track_06', 180, 3,  'Album_Vol_03', 23, 'Artist_Stage_03', '2026-03-10 10:06:00'),
(6,  'User_06', 'user06@musicplatform.io', 3, 'Premium Individual', 14, 'Song_Track_14', 220, 7,  'Album_Vol_07', 27, 'Artist_Stage_07', '2026-03-10 10:21:00'),
(7,  'User_07', 'user07@musicplatform.io', 4, 'Premium Duo',        7,  'Song_Track_07', 185, 4,  'Album_Vol_04', 24, 'Artist_Stage_04', '2026-03-10 10:07:00'),
(7,  'User_07', 'user07@musicplatform.io', 4, 'Premium Duo',        15, 'Song_Track_15', 225, 8,  'Album_Vol_08', 28, 'Artist_Stage_08', '2026-03-10 10:22:00'),
(8,  'User_08', 'user08@musicplatform.io', 1, 'Free',               8,  'Song_Track_08', 190, 4,  'Album_Vol_04', 24, 'Artist_Stage_04', '2026-03-10 10:08:00'),
(8,  'User_08', 'user08@musicplatform.io', 1, 'Free',               16, 'Song_Track_16', 230, 8,  'Album_Vol_08', 28, 'Artist_Stage_08', '2026-03-10 10:23:00'),
(9,  'User_09', 'user09@musicplatform.io', 2, 'Student',            9,  'Song_Track_09', 195, 5,  'Album_Vol_05', 25, 'Artist_Stage_05', '2026-03-10 10:09:00'),
(9,  'User_09', 'user09@musicplatform.io', 2, 'Student',            17, 'Song_Track_17', 235, 9,  'Album_Vol_09', 29, 'Artist_Stage_09', '2026-03-10 10:24:00'),
(10, 'User_10', 'user10@musicplatform.io', 3, 'Premium Individual', 10, 'Song_Track_10', 200, 5,  'Album_Vol_05', 25, 'Artist_Stage_05', '2026-03-10 10:10:00'),
(10, 'User_10', 'user10@musicplatform.io', 3, 'Premium Individual', 18, 'Song_Track_18', 240, 9,  'Album_Vol_09', 29, 'Artist_Stage_09', '2026-03-10 10:25:00'),
(11, 'User_11', 'user11@musicplatform.io', 4, 'Premium Duo',        11, 'Song_Track_11', 205, 6,  'Album_Vol_06', 26, 'Artist_Stage_06', '2026-03-10 10:11:00'),
(11, 'User_11', 'user11@musicplatform.io', 4, 'Premium Duo',        19, 'Song_Track_19', 245, 10, 'Album_Vol_10', 30, 'Artist_Stage_10', '2026-03-10 10:26:00'),
(12, 'User_12', 'user12@musicplatform.io', 1, 'Free',               12, 'Song_Track_12', 210, 6,  'Album_Vol_06', 26, 'Artist_Stage_06', '2026-03-10 10:12:00'),
(12, 'User_12', 'user12@musicplatform.io', 1, 'Free',               20, 'Song_Track_20', 250, 10, 'Album_Vol_10', 30, 'Artist_Stage_10', '2026-03-10 10:27:00');

CREATE TABLE r1_subscription_plans (
    subs_id INT UNSIGNED PRIMARY KEY,
    name    VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE r2_users (
    id                   BIGINT UNSIGNED PRIMARY KEY,
    name                 VARCHAR(255) NOT NULL,
    email                VARCHAR(255) NOT NULL UNIQUE,
    subscription_plan_id INT UNSIGNED NOT NULL,
    FOREIGN KEY (subscription_plan_id) REFERENCES r1_subscription_plans(subs_id)
) ENGINE=InnoDB;

CREATE TABLE r3_artists (
    artist_id BIGINT UNSIGNED PRIMARY KEY,
    name      VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE r4_albums (
    album_id  BIGINT UNSIGNED PRIMARY KEY,
    name      VARCHAR(50) NOT NULL,
    artist_id BIGINT UNSIGNED NOT NULL,
    FOREIGN KEY (artist_id) REFERENCES r3_artists(artist_id)
) ENGINE=InnoDB;

CREATE TABLE r5_songs (
    song_id  BIGINT UNSIGNED PRIMARY KEY,
    name     VARCHAR(50) NOT NULL,
    length   INT UNSIGNED NOT NULL CHECK (length > 0),
    album_id BIGINT UNSIGNED NOT NULL,
    FOREIGN KEY (album_id) REFERENCES r4_albums(album_id)
) ENGINE=InnoDB;

CREATE TABLE r6_user_likes (
    user_id  BIGINT UNSIGNED NOT NULL,
    song_id  BIGINT UNSIGNED NOT NULL,
    liked_at DATETIME NOT NULL,
    PRIMARY KEY (user_id, song_id),
    FOREIGN KEY (user_id) REFERENCES r2_users(id),
    FOREIGN KEY (song_id) REFERENCES r5_songs(song_id)
) ENGINE=InnoDB;

INSERT INTO r1_subscription_plans (subs_id, name)
SELECT DISTINCT subscription_plan_id, plan_name FROM flat_user_likes;

INSERT INTO r2_users (id, name, email, subscription_plan_id)
SELECT DISTINCT user_id, user_name, email, subscription_plan_id FROM flat_user_likes;

INSERT INTO r3_artists (artist_id, name)
SELECT DISTINCT artist_id, artist_name FROM flat_user_likes;

INSERT INTO r4_albums (album_id, name, artist_id)
SELECT DISTINCT album_id, album_name, artist_id FROM flat_user_likes;

INSERT INTO r5_songs (song_id, name, length, album_id)
SELECT DISTINCT song_id, song_name, length, album_id FROM flat_user_likes;

INSERT INTO r6_user_likes (user_id, song_id, liked_at)
SELECT DISTINCT user_id, song_id, liked_at FROM flat_user_likes;

SELECT
    (SELECT COUNT(*) FROM flat_user_likes) AS flat_row_count,
    (SELECT COUNT(*)
     FROM r6_user_likes l
     JOIN r2_users u              ON l.user_id = u.id
     JOIN r1_subscription_plans p ON u.subscription_plan_id = p.subs_id
     JOIN r5_songs s              ON l.song_id = s.song_id
     JOIN r4_albums al            ON s.album_id = al.album_id
     JOIN r3_artists ar           ON al.artist_id = ar.artist_id) AS joined_row_count;

WITH reconstructed AS (
    SELECT
        u.id AS user_id,
        u.name AS user_name,
        u.email,
        p.subs_id AS subscription_plan_id,
        p.name AS plan_name,
        s.song_id,
        s.name AS song_name,
        s.length,
        al.album_id,
        al.name AS album_name,
        ar.artist_id,
        ar.name AS artist_name,
        l.liked_at
    FROM r6_user_likes l
    JOIN r2_users u              ON l.user_id = u.id
    JOIN r1_subscription_plans p ON u.subscription_plan_id = p.subs_id
    JOIN r5_songs s              ON l.song_id = s.song_id
    JOIN r4_albums al            ON s.album_id = al.album_id
    JOIN r3_artists ar           ON al.artist_id = ar.artist_id
)
SELECT 'Missing from reconstructed' AS diff_type, f.*
FROM flat_user_likes f
LEFT JOIN reconstructed r
  ON f.user_id = r.user_id AND f.user_name = r.user_name AND f.email = r.email
 AND f.subscription_plan_id = r.subscription_plan_id AND f.plan_name = r.plan_name
 AND f.song_id = r.song_id AND f.song_name = r.song_name AND f.length = r.length
 AND f.album_id = r.album_id AND f.album_name = r.album_name
 AND f.artist_id = r.artist_id AND f.artist_name = r.artist_name
 AND f.liked_at = r.liked_at
WHERE r.user_id IS NULL
UNION ALL
SELECT 'Spurious in reconstructed' AS diff_type, r.*
FROM reconstructed r
LEFT JOIN flat_user_likes f
  ON f.user_id = r.user_id AND f.user_name = r.user_name AND f.email = r.email
 AND f.subscription_plan_id = r.subscription_plan_id AND f.plan_name = r.plan_name
 AND f.song_id = r.song_id AND f.song_name = r.song_name AND f.length = r.length
 AND f.album_id = r.album_id AND f.album_name = r.album_name
 AND f.artist_id = r.artist_id AND f.artist_name = r.artist_name
 AND f.liked_at = r.liked_at
WHERE f.user_id IS NULL;
