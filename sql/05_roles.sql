-- Run once as the local installation administrator.
CREATE ROLE 'mp_catalog_reader', 'mp_listen_writer';

GRANT SELECT ON music_platform.v_public_user_profiles TO 'mp_catalog_reader';
GRANT SELECT ON music_platform.v_song_catalog TO 'mp_catalog_reader';
GRANT SELECT ON music_platform.v_song_engagement TO 'mp_catalog_reader';
GRANT EXECUTE ON PROCEDURE music_platform.sp_record_listen TO 'mp_listen_writer';

-- MySQL returns two generated passwords. Keep them private and use them
-- to open the separate role test connections documented in README.md.
CREATE USER 'mp_read_demo'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
CREATE USER 'mp_writer_demo'@'localhost' IDENTIFIED BY RANDOM PASSWORD;

GRANT 'mp_catalog_reader' TO 'mp_read_demo'@'localhost';
GRANT 'mp_listen_writer' TO 'mp_writer_demo'@'localhost';
SET DEFAULT ROLE 'mp_catalog_reader' TO 'mp_read_demo'@'localhost';
SET DEFAULT ROLE 'mp_listen_writer' TO 'mp_writer_demo'@'localhost';

-- ------------------------------------------------------------------
-- Web uygulaması (app/) için kısıtlı kullanıcı. Uygulama root ile bağlanmaz.
-- MySQL rastgele bir şifre üretip ekrana yazar; o şifreyi DB_PASS ortam
-- değişkenine koy (kaynak koduna veya dosyaya yazma).
-- Kullanıcı tablosunda sadece id, name, subscription_plan_id okunabilir:
-- email ve password_hash sütunlarına erişim YOK.
-- ------------------------------------------------------------------
CREATE USER 'mp_app'@'localhost' IDENTIFIED BY RANDOM PASSWORD;

GRANT SELECT ON music_platform.v_song_catalog      TO 'mp_app'@'localhost';
GRANT SELECT ON music_platform.song_genres         TO 'mp_app'@'localhost';
GRANT SELECT ON music_platform.genre               TO 'mp_app'@'localhost';
GRANT SELECT ON music_platform.lyrics              TO 'mp_app'@'localhost';
GRANT SELECT ON music_platform.regular_user        TO 'mp_app'@'localhost';
GRANT SELECT ON music_platform.subscription_plans  TO 'mp_app'@'localhost';
GRANT SELECT ON music_platform.listening_history   TO 'mp_app'@'localhost';
GRANT SELECT (id, name, subscription_plan_id) ON music_platform.user TO 'mp_app'@'localhost';

GRANT SELECT, INSERT, DELETE ON music_platform.user_likes     TO 'mp_app'@'localhost';
GRANT SELECT, INSERT         ON music_platform.playlists      TO 'mp_app'@'localhost';
GRANT SELECT, INSERT, DELETE ON music_platform.playlist_songs TO 'mp_app'@'localhost';

GRANT EXECUTE ON PROCEDURE music_platform.sp_record_listen   TO 'mp_app'@'localhost';
GRANT EXECUTE ON FUNCTION  music_platform.fn_song_like_count TO 'mp_app'@'localhost';
GRANT UPDATE (is_public) ON music_platform.playlists TO 'mp_app'@'localhost';
