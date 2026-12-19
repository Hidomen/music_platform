const express = require('express');
const path = require('path');
const mysql = require('mysql2/promise');

const app = express();
app.use(express.json());
const publicDir = path.join(__dirname, 'public');
app.use(express.static(publicDir));
app.get('/', (req, res) => res.sendFile(path.join(publicDir, 'index.html')));

// MySQL bağlantısı: kısıtlı kullanıcı + şifre ortam değişkeninden (kodda şifre yok)
const DB_USER = process.env.DB_USER || 'mp_app';
const DB_PASS = process.env.DB_PASS;
if (!DB_PASS) {
  console.error('DB_PASS ortam değişkeni tanımlı değil. Örnek (PowerShell): $env:DB_PASS="sifre"; npm start');
  process.exit(1);
}
if (DB_USER.toLowerCase() === 'root') {
  console.error('Güvenlik: root ile bağlanılamaz. sql/05_roles.sql içindeki mp_app kullanıcısını kullan.');
  process.exit(1);
}
const db = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: DB_USER,
  password: DB_PASS,
  database: 'music_platform',
  allowPublicKeyRetrieval: true, // yerel (localhost) MySQL için gerekli
});

const wrap = (fn) => (req, res) =>
  fn(req, res).catch((e) => res.status(500).json({ error: e.sqlMessage || e.message }));

// Kullanıcılar (sadece regular_user'lar; giriş yok, demo hesap seçilir)
app.get('/api/users', wrap(async (req, res) => {
  const [rows] = await db.execute(
    `SELECT u.id, u.name, sp.name AS plan
     FROM regular_user r JOIN user u ON u.id = r.user_id
     JOIN subscription_plans sp ON sp.subs_id = u.subscription_plan_id
     ORDER BY u.id`);
  res.json(rows);
}));

// Şarkı kataloğu (v_song_catalog + türler + beğeni sayısı + kullanıcı beğenmiş mi)
app.get('/api/songs', wrap(async (req, res) => {
  const userId = Number(req.query.user) || 0;
  const [rows] = await db.execute(
    `SELECT c.*,
            (SELECT GROUP_CONCAT(g.name SEPARATOR ', ')
               FROM song_genres sg JOIN genre g ON g.id = sg.genre_id
              WHERE sg.song_id = c.song_id) AS genres,
            fn_song_like_count(c.song_id) AS likes,
            EXISTS(SELECT 1 FROM user_likes ul
                    WHERE ul.song_id = c.song_id AND ul.user_id = ?) AS liked
     FROM v_song_catalog c ORDER BY c.song_id`, [userId]);
  res.json(rows);
}));

// Şarkı sözleri
app.get('/api/songs/:id/lyrics', wrap(async (req, res) => {
  const [rows] = await db.execute('SELECT lyrics FROM lyrics WHERE song_id = ?', [req.params.id]);
  res.json({ lyrics: rows.length ? rows[0].lyrics : 'Bu şarkı için söz yok.' });
}));

// Beğen / beğenmekten vazgeç
app.post('/api/like', wrap(async (req, res) => {
  const { userId, songId } = req.body;
  const [del] = await db.execute('DELETE FROM user_likes WHERE user_id = ? AND song_id = ?', [userId, songId]);
  if (del.affectedRows === 0) {
    await db.execute('INSERT INTO user_likes (user_id, song_id) VALUES (?, ?)', [userId, songId]);
  }
  res.json({ liked: del.affectedRows === 0 });
}));

// Şarkı dinle -> listening_history (04_objects.sql'deki prosedür)
app.post('/api/listen', wrap(async (req, res) => {
  const { userId, songId } = req.body;
  await db.execute('CALL sp_record_listen(?, ?, NOW())', [userId, songId]);
  res.json({ ok: true });
}));

// Dinleme geçmişi
app.get('/api/history/:userId', wrap(async (req, res) => {
  const [rows] = await db.execute(
    `SELECT h.listened_at, c.song_name, c.artist_name
     FROM listening_history h JOIN v_song_catalog c ON c.song_id = h.song_id
     WHERE h.user_id = ? ORDER BY h.listened_at DESC LIMIT 20`, [req.params.userId]);
  res.json(rows);
}));

// Kullanıcının çalma listeleri ve şarkıları
app.get('/api/playlists/:userId', wrap(async (req, res) => {
  const [lists] = await db.execute(
    'SELECT playlist_id, is_public FROM playlists WHERE user_id = ? ORDER BY playlist_id', [req.params.userId]);
  for (const p of lists) {
    const [songs] = await db.execute(
      `SELECT c.song_id, c.song_name, c.artist_name
       FROM playlist_songs ps JOIN v_song_catalog c ON c.song_id = ps.song_id
       WHERE ps.playlist_id = ? ORDER BY ps.added_at`, [p.playlist_id]);
    p.songs = songs;
  }
  res.json(lists);
}));

// Yeni çalma listesi (playlist_id AUTO_INCREMENT olmadığı için MAX+1)
app.post('/api/playlists', wrap(async (req, res) => {
  const [[{ next }]] = await db.execute('SELECT COALESCE(MAX(playlist_id), 0) + 1 AS next FROM playlists');
  await db.execute('INSERT INTO playlists (playlist_id, user_id, is_public) VALUES (?, ?, ?)',
    [next, req.body.userId, req.body.isPublic ? 1 : 0]);
  res.json({ playlistId: next });
}));

// Listeye şarkı ekle (şarkı zaten listedeyse sessizce başarılı say)
app.post('/api/playlists/:id/songs', wrap(async (req, res) => {
  try {
    await db.execute('INSERT INTO playlist_songs (playlist_id, song_id) VALUES (?, ?)',
      [req.params.id, req.body.songId]);
  } catch (e) {
    if (e.code !== 'ER_DUP_ENTRY') throw e;
  }
  res.json({ ok: true });
}));

// Listeden şarkı çıkar
app.delete('/api/playlists/:id/songs/:songId', wrap(async (req, res) => {
  await db.execute('DELETE FROM playlist_songs WHERE playlist_id = ? AND song_id = ?',
    [req.params.id, req.params.songId]);
  res.json({ ok: true });
}));

// GÜNCELLEME: çalma listesini herkese açık / gizli yap (sadece listenin sahibi)
app.patch('/api/playlists/:id', wrap(async (req, res) => {
  const [r] = await db.execute(
    'UPDATE playlists SET is_public = ? WHERE playlist_id = ? AND user_id = ?',
    [req.body.isPublic ? 1 : 0, req.params.id, req.body.userId]);
  if (r.affectedRows === 0) return res.status(404).json({ error: 'Liste bulunamadı veya sana ait değil' });
  res.json({ ok: true });
}));

// TRANSACTION: şarkıyı bir listeden diğerine taşı (önce sil, sonra ekle).
// Her iki adım da başarılıysa COMMIT; herhangi biri başarısız olursa ROLLBACK,
// böylece şarkı kaynak listede kalır (ortada kaybolmaz).
app.post('/api/playlists/move', async (req, res) => {
  const { userId, songId, fromId, toId } = req.body;
  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();

    const [[own]] = await conn.execute(
      'SELECT COUNT(*) AS n FROM playlists WHERE user_id = ? AND playlist_id IN (?, ?)',
      [userId, fromId, toId]);
    if (String(fromId) === String(toId) || Number(own.n) !== 2) {
      throw new Error('İki liste de sana ait ve farklı olmalı');
    }

    const [del] = await conn.execute(
      'DELETE FROM playlist_songs WHERE playlist_id = ? AND song_id = ?', [fromId, songId]);
    if (del.affectedRows === 0) throw new Error('Şarkı kaynak listede yok');

    await conn.execute(
      'INSERT INTO playlist_songs (playlist_id, song_id) VALUES (?, ?)', [toId, songId]);

    await conn.commit();
    res.json({ ok: true, result: 'COMMIT', message: 'Şarkı taşındı' });
  } catch (e) {
    await conn.rollback();
    const reason = e.code === 'ER_DUP_ENTRY' ? 'Şarkı hedef listede zaten var' : (e.sqlMessage || e.message);
    res.status(400).json({ ok: false, result: 'ROLLBACK', error: reason });
  } finally {
    conn.release();
  }
});

app.listen(3000, () => console.log('http://localhost:3000'));
