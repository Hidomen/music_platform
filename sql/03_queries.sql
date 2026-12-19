USE music_platform;

-- 01 | Multi-table JOIN | Which album and artist does each song belong to?
SELECT s.song_id, s.name AS song_name, a.name AS album_name, ar.name AS artist_name
FROM songs AS s
JOIN albums AS a ON a.album_id = s.album_id
JOIN artist AS ar ON ar.artist_id = a.artist_id
ORDER BY s.song_id;

-- 02 | Multi-table JOIN | Who owns each populated playlist, and what songs does it contain?
SELECT p.playlist_id, u.name AS owner_name, s.song_id, s.name AS song_name
FROM playlists AS p
JOIN user AS u ON u.id = p.user_id
JOIN playlist_songs AS ps ON ps.playlist_id = p.playlist_id
JOIN songs AS s ON s.song_id = ps.song_id
ORDER BY p.playlist_id, s.song_id;

-- 03 | Multi-table JOIN | Which listeners liked which songs, and on what subscription plan?
SELECT u.id AS user_id, u.name AS user_name, p.name AS plan_name,
       s.name AS song_name, l.liked_at
FROM user_likes AS l
JOIN user AS u ON u.id = l.user_id
JOIN subscription_plans AS p ON p.subs_id = u.subscription_plan_id
JOIN songs AS s ON s.song_id = l.song_id
ORDER BY u.id, s.song_id;

-- 04 | LEFT JOIN | How many tracks are in each playlist, including empty playlists?
SELECT p.playlist_id, COUNT(ps.song_id) AS track_count
FROM playlists AS p
LEFT JOIN playlist_songs AS ps ON ps.playlist_id = p.playlist_id
GROUP BY p.playlist_id
ORDER BY p.playlist_id;

-- 05 | LEFT JOIN | Which songs have lyrics, including songs with no lyrics entry?
SELECT s.song_id, s.name AS song_name, l.song_id IS NOT NULL AS has_lyrics
FROM songs AS s
LEFT JOIN lyrics AS l ON l.song_id = s.song_id
ORDER BY s.song_id;

-- 06 | GROUP BY and HAVING | Which songs have at least three likes?
SELECT s.song_id, s.name AS song_name, COUNT(*) AS like_count
FROM songs AS s
JOIN user_likes AS l ON l.song_id = s.song_id
GROUP BY s.song_id, s.name
HAVING COUNT(*) >= 3
ORDER BY like_count DESC, s.song_id;

-- 07 | GROUP BY and HAVING | Which listeners played the same song at least twice?
SELECT user_id, song_id, COUNT(*) AS play_count
FROM listening_history
GROUP BY user_id, song_id
HAVING COUNT(*) >= 2
ORDER BY user_id, song_id;

-- 08 | Nested subquery | Which songs are longer than the average song?
SELECT song_id, name AS song_name, length
FROM songs
WHERE length > (SELECT AVG(length) FROM songs)
ORDER BY length DESC, song_id;

-- 09 | Correlated subquery | Which songs are longer than their own album's average track?
SELECT s.song_id, s.name AS song_name, s.album_id, s.length
FROM songs AS s
WHERE s.length > (
    SELECT AVG(album_song.length)
    FROM songs AS album_song
    WHERE album_song.album_id = s.album_id
)
ORDER BY s.album_id, s.song_id;

-- 10 | NOT EXISTS | Which songs have never received a like?
SELECT s.song_id, s.name AS song_name
FROM songs AS s
WHERE NOT EXISTS (
    SELECT 1
    FROM user_likes AS l
    WHERE l.song_id = s.song_id
)
ORDER BY s.song_id;

-- 11 | UNION | Which distinct accounts have either liked a song or followed another user?
SELECT user_id FROM user_likes
UNION
SELECT follower_id AS user_id FROM user_follows
ORDER BY user_id;

-- 12 | WITH (CTE) | What are the five songs with the most distinct listeners?
WITH listener_counts AS (
    SELECT song_id, COUNT(DISTINCT user_id) AS listener_count
    FROM listening_history
    GROUP BY song_id
)
SELECT s.song_id, s.name AS song_name, c.listener_count
FROM listener_counts AS c
JOIN songs AS s ON s.song_id = c.song_id
ORDER BY c.listener_count DESC, s.song_id
LIMIT 5;

-- 13 | Selection and projection | Which playlists are public, and who owns them?
SELECT playlist_id, user_id
FROM playlists
WHERE is_public = 1
ORDER BY playlist_id;

-- 14 | ORDER BY and LIMIT | What are listener 1's five latest listening events?
SELECT h.listened_at, s.song_id, s.name AS song_name
FROM listening_history AS h
JOIN songs AS s ON s.song_id = h.song_id
WHERE h.user_id = 1
ORDER BY h.listened_at DESC, s.song_id
LIMIT 5;

-- 15 | DISTINCT | Which artists have at least one song included in a public playlist?
SELECT DISTINCT ar.artist_id, ar.name AS artist_name
FROM artist AS ar
JOIN albums AS a ON a.artist_id = ar.artist_id
JOIN songs AS s ON s.album_id = a.album_id
JOIN playlist_songs AS ps ON ps.song_id = s.song_id
JOIN playlists AS p ON p.playlist_id = ps.playlist_id
WHERE p.is_public = 1
ORDER BY ar.artist_id;
