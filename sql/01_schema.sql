DROP SCHEMA IF EXISTS music_platform;
CREATE SCHEMA music_platform;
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
    
    FOREIGN KEY (subscription_plan_id) REFERENCES subscription_plans(subs_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CHECK (email LIKE '%_@__%.__%')
);

CREATE TABLE artist (
    artist_id   BIGINT UNSIGNED PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    
    FOREIGN KEY (artist_id) REFERENCES user(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE regular_user (
    user_id     BIGINT UNSIGNED PRIMARY KEY,
    
    FOREIGN KEY (user_id) REFERENCES user(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE playlists (
    playlist_id BIGINT UNSIGNED PRIMARY KEY,
    user_id     BIGINT UNSIGNED NOT NULL,
    is_public   TINYINT(1) NOT NULL DEFAULT 1,
    
    FOREIGN KEY (user_id) REFERENCES user(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CHECK (is_public IN (0, 1))
);

CREATE TABLE albums (
    album_id    BIGINT UNSIGNED PRIMARY KEY,
    name        VARCHAR(50) NOT NULL,
    artist_id   BIGINT UNSIGNED NOT NULL,
    
    FOREIGN KEY (artist_id) REFERENCES artist(artist_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE songs (
    song_id     BIGINT UNSIGNED PRIMARY KEY,
    name        VARCHAR(50) NOT NULL,
    length      INT UNSIGNED NOT NULL,
    album_id    BIGINT UNSIGNED NOT NULL,
    
    FOREIGN KEY (album_id) REFERENCES albums(album_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CHECK (length > 0)
);

CREATE TABLE lyrics (
    song_id     BIGINT UNSIGNED PRIMARY KEY,
    lyrics      TEXT NOT NULL,
    
    FOREIGN KEY (song_id) REFERENCES songs(song_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- RELATIONS

-- Use RESTRICT on both follow FKs so MySQL can enforce the self-follow CHECK.
CREATE TABLE user_follows (
    follower_id BIGINT UNSIGNED NOT NULL,
    followed_id BIGINT UNSIGNED NOT NULL,
    followed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    PRIMARY KEY (follower_id, followed_id),
    
    FOREIGN KEY (follower_id) REFERENCES user(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,
    FOREIGN KEY (followed_id) REFERENCES user(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,
    CHECK (follower_id <> followed_id)
);

CREATE TABLE song_genres (
    song_id     BIGINT UNSIGNED NOT NULL,
    genre_id    INT UNSIGNED NOT NULL,
    
    PRIMARY KEY (song_id, genre_id),
    
    FOREIGN KEY (song_id) REFERENCES songs(song_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (genre_id) REFERENCES genre(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT
);

CREATE TABLE playlist_songs (
    playlist_id BIGINT UNSIGNED NOT NULL,
    song_id     BIGINT UNSIGNED NOT NULL,
    added_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    PRIMARY KEY (playlist_id, song_id),
    
    FOREIGN KEY (playlist_id) REFERENCES playlists(playlist_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (song_id) REFERENCES songs(song_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE user_likes (
    user_id     BIGINT UNSIGNED NOT NULL,
    song_id     BIGINT UNSIGNED NOT NULL,
    liked_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    PRIMARY KEY (user_id, song_id),
    
    FOREIGN KEY (user_id) REFERENCES user(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (song_id) REFERENCES songs(song_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE listening_history (
    user_id     BIGINT UNSIGNED NOT NULL,
    song_id     BIGINT UNSIGNED NOT NULL,
    listened_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    PRIMARY KEY (user_id, song_id, listened_at),
    
    FOREIGN KEY (user_id) REFERENCES user(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (song_id) REFERENCES songs(song_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
