DROP SCHEMA IF EXISTS music_platform;
CREATE SCHEMA music_platform CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE music_platform;

CREATE TABLE genre (
    id      INT UNSIGNED PRIMARY KEY,
    name    VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE subscription_plans (
    subs_id     INT UNSIGNED PRIMARY KEY,
    name        VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE user (
    id                   BIGINT UNSIGNED NOT NULL PRIMARY KEY AUTO_INCREMENT,
    subscription_plan_id INT UNSIGNED NOT NULL,
    name                 VARCHAR(255) NOT NULL,
    email                VARCHAR(255) NOT NULL UNIQUE,
    password_hash        VARCHAR(255) NOT NULL,
    joined_at            DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_user_plan FOREIGN KEY (subscription_plan_id) 
        REFERENCES subscription_plans(subs_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT chk_user_email CHECK (email LIKE '%_@__%.__%')
);

CREATE TABLE artist (
    artist_id   BIGINT UNSIGNED PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    
    CONSTRAINT fk_artist_user FOREIGN KEY (artist_id) 
        REFERENCES user(id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE
);

CREATE TABLE regular_user (
    user_id     BIGINT UNSIGNED PRIMARY KEY,
    
    CONSTRAINT fk_regular_user FOREIGN KEY (user_id) 
        REFERENCES user(id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE
);

CREATE TABLE playlists (
    playlist_id BIGINT UNSIGNED PRIMARY KEY,
    user_id     BIGINT UNSIGNED NOT NULL,
    is_public   TINYINT(1) NOT NULL DEFAULT 1,
    
    CONSTRAINT fk_playlist_user FOREIGN KEY (user_id) 
        REFERENCES user(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT chk_playlist_public CHECK (is_public IN (0, 1))
);

CREATE TABLE albums (
    album_id    BIGINT UNSIGNED PRIMARY KEY,
    name        VARCHAR(50) NOT NULL,
    artist_id   BIGINT UNSIGNED NOT NULL,
    
    CONSTRAINT fk_album_artist FOREIGN KEY (artist_id) 
        REFERENCES artist(artist_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE songs (
    song_id     BIGINT UNSIGNED PRIMARY KEY,
    name        VARCHAR(50) NOT NULL,
    length      INT UNSIGNED NOT NULL,
    album_id    BIGINT UNSIGNED NOT NULL,
    
    CONSTRAINT fk_song_album FOREIGN KEY (album_id) 
        REFERENCES albums(album_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT chk_song_length CHECK (length > 0)
);

CREATE TABLE lyrics (
    song_id     BIGINT UNSIGNED PRIMARY KEY,
    lyrics      TEXT NOT NULL,
    
    CONSTRAINT fk_lyrics_song FOREIGN KEY (song_id) 
        REFERENCES songs(song_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- ============================================================================
-- RELATIONS (M:N Junction Tables)
-- ============================================================================

CREATE TABLE user_follows (
    follower_id BIGINT UNSIGNED NOT NULL,
    followed_id BIGINT UNSIGNED NOT NULL,
    followed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    PRIMARY KEY (follower_id, followed_id),
    
    CONSTRAINT fk_follows_follower FOREIGN KEY (follower_id) 
        REFERENCES user(id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT fk_follows_followed FOREIGN KEY (followed_id) 
        REFERENCES user(id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT chk_no_self_follow CHECK (follower_id <> followed_id)
);

CREATE TABLE song_genres (
    song_id     BIGINT UNSIGNED NOT NULL,
    genre_id    INT UNSIGNED NOT NULL,
    
    PRIMARY KEY (song_id, genre_id),
    
    CONSTRAINT fk_sg_song FOREIGN KEY (song_id) 
        REFERENCES songs(song_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_sg_genre FOREIGN KEY (genre_id) 
        REFERENCES genre(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT
);

CREATE TABLE playlist_songs (
    playlist_id BIGINT UNSIGNED NOT NULL,
    song_id     BIGINT UNSIGNED NOT NULL,
    added_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    PRIMARY KEY (playlist_id, song_id),
    
    CONSTRAINT fk_ps_playlist FOREIGN KEY (playlist_id) 
        REFERENCES playlists(playlist_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_ps_song FOREIGN KEY (song_id) 
        REFERENCES songs(song_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE user_likes (
    user_id     BIGINT UNSIGNED NOT NULL,
    song_id     BIGINT UNSIGNED NOT NULL,
    liked_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    PRIMARY KEY (user_id, song_id),
    
    CONSTRAINT fk_likes_user FOREIGN KEY (user_id) 
        REFERENCES user(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_likes_song FOREIGN KEY (song_id) 
        REFERENCES songs(song_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE listening_history (
    user_id     BIGINT UNSIGNED NOT NULL,
    song_id     BIGINT UNSIGNED NOT NULL,
    listened_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    PRIMARY KEY (user_id, song_id, listened_at),
    
    CONSTRAINT fk_lh_user FOREIGN KEY (user_id) 
        REFERENCES user(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_lh_song FOREIGN KEY (song_id) 
        REFERENCES songs(song_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
