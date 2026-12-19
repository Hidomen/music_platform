USE music_platform;

CREATE SQL SECURITY DEFINER VIEW v_public_user_profiles AS
SELECT id AS user_id, name AS display_name
FROM user;

CREATE SQL SECURITY DEFINER VIEW v_song_catalog AS
SELECT s.song_id, s.name AS song_name, s.length AS duration_seconds,
       a.album_id, a.name AS album_name, ar.artist_id, ar.name AS artist_name
FROM songs AS s
JOIN albums AS a ON a.album_id = s.album_id
JOIN artist AS ar ON ar.artist_id = a.artist_id;

CREATE SQL SECURITY DEFINER VIEW v_song_engagement AS
SELECT s.song_id, s.name AS song_name,
       COALESCE(l.like_count, 0) AS like_count,
       COALESCE(h.play_count, 0) AS play_count
FROM songs AS s
LEFT JOIN (
    SELECT song_id, COUNT(*) AS like_count
    FROM user_likes
    GROUP BY song_id
) AS l ON l.song_id = s.song_id
LEFT JOIN (
    SELECT song_id, COUNT(*) AS play_count
    FROM listening_history
    GROUP BY song_id
) AS h ON h.song_id = s.song_id;

-- This log retains a snapshot even if a playlist or owner is later deleted.
CREATE TABLE playlist_visibility_audit (
    audit_id      BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    playlist_id   BIGINT UNSIGNED NOT NULL,
    old_is_public TINYINT(1) NOT NULL,
    new_is_public TINYINT(1) NOT NULL,
    changed_by    VARCHAR(288) NOT NULL,
    changed_at    TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
);

DELIMITER $$

CREATE PROCEDURE sp_record_listen (
    IN p_user_id BIGINT UNSIGNED,
    IN p_song_id BIGINT UNSIGNED,
    IN p_listened_at DATETIME
)
MODIFIES SQL DATA
SQL SECURITY DEFINER
BEGIN
    INSERT INTO listening_history (user_id, song_id, listened_at)
    VALUES (p_user_id, p_song_id, COALESCE(p_listened_at, CURRENT_TIMESTAMP));
END$$

CREATE FUNCTION fn_song_like_count (p_song_id BIGINT UNSIGNED)
RETURNS BIGINT UNSIGNED
NOT DETERMINISTIC
READS SQL DATA
SQL SECURITY INVOKER
BEGIN
    DECLARE v_like_count BIGINT UNSIGNED;
    SELECT COUNT(*) INTO v_like_count
    FROM user_likes
    WHERE song_id = p_song_id;
    RETURN v_like_count;
END$$

CREATE TRIGGER trg_playlist_visibility_audit
AFTER UPDATE ON playlists
FOR EACH ROW
BEGIN
    IF OLD.is_public <> NEW.is_public THEN
        INSERT INTO playlist_visibility_audit
            (playlist_id, old_is_public, new_is_public, changed_by)
        VALUES (NEW.playlist_id, OLD.is_public, NEW.is_public, USER());
    END IF;
END$$

-- A new listening event must be on or after the listener's account creation.
-- The rule reads a different table, which a CHECK constraint cannot do.
CREATE TRIGGER trg_listening_history_after_join
BEFORE INSERT ON listening_history
FOR EACH ROW
BEGIN
    DECLARE v_joined_at DATETIME;

    SELECT joined_at INTO v_joined_at
    FROM user
    WHERE id = NEW.user_id
    FOR SHARE;

    IF v_joined_at IS NOT NULL AND NEW.listened_at < v_joined_at THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Listening time cannot precede account creation';
    END IF;
END$$

DELIMITER ;
