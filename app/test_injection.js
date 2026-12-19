// SQL enjeksiyon testi. Önce sunucu çalışıyor olmalı (npm start).
// Çalıştır:  node test_injection.js
const mysql = require('mysql2/promise');
const BASE = 'http://localhost:3000';
const PAYLOAD = "' OR '1'='1";
let failed = 0;

const check = (name, ok, detail) => {
  console.log((ok ? 'BAŞARISIZ OLDU (güvenli) ✔ ' : 'ENJEKSİYON ÇALIŞTI ✘ ') + name + (detail ? ' -> ' + detail : ''));
  if (!ok) failed++;
};
const get = async (url) => { const r = await fetch(BASE + url); return { status: r.status, body: await r.json() }; };
const post = async (url, body) => {
  const r = await fetch(BASE + url, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) });
  return { status: r.status, body: await r.json() };
};

(async () => {
  // KONTROL: payload'ın gerçekten çalışan bir enjeksiyon olduğunu kanıtlamak için,
  // string birleştirmeyle yazılmış ZAFİYETLİ bir sorgu (uygulamada böyle sorgu YOK).
  const c = await mysql.createConnection({ host: 'localhost', user: process.env.DB_USER || 'mp_app',
    password: process.env.DB_PASS, database: 'music_platform' });
  const [[legit]] = await c.query('SELECT COUNT(*) AS n FROM listening_history WHERE user_id = 1');
  const [[vuln]] = await c.query("SELECT COUNT(*) AS n FROM listening_history WHERE user_id = '" + PAYLOAD + "'");
  console.log(`KONTROL  user_id=1 için ${legit.n} satır; birleştirmeli (zafiyetli) sorguda payload ${vuln.n} satır döndürdü.\n`);

  const enc = encodeURIComponent(PAYLOAD);

  let r = await get('/api/history/' + enc);
  check("GET  /api/history/' OR '1'='1", r.status === 200 && r.body.length === 0, `${r.body.length} satır döndü`);

  r = await get('/api/playlists/' + enc);
  check("GET  /api/playlists/' OR '1'='1", r.status === 200 && r.body.length === 0, `${r.body.length} liste döndü`);

  r = await get('/api/songs?user=' + enc);
  check("GET  /api/songs?user=' OR '1'='1", r.status === 200 && r.body.every((s) => !s.liked), 'hiçbir şarkı "beğenilmiş" görünmüyor');

  r = await get('/api/songs/' + enc + '/lyrics');
  check("GET  /api/songs/' OR '1'='1/lyrics", r.body.lyrics === 'Bu şarkı için söz yok.', 'tüm sözler dönmedi');

  const [[before]] = await c.query('SELECT COUNT(*) AS n FROM user_likes');
  r = await post('/api/like', { userId: PAYLOAD, songId: 1 });
  const [[after]] = await c.query('SELECT COUNT(*) AS n FROM user_likes');
  check("POST /api/like userId=' OR '1'='1", before.n === after.n, `HTTP ${r.status}, beğeni sayısı ${before.n} -> ${after.n}`);

  r = await post('/api/like', { userId: 1, songId: "1; DROP TABLE user_likes; --" });
  const [[still]] = await c.query('SELECT COUNT(*) AS n FROM user_likes');
  check('POST /api/like songId="1; DROP TABLE user_likes; --"', still.n === before.n, `tablo duruyor (${still.n} satır)`);

  const [[psBefore]] = await c.query('SELECT COUNT(*) AS n FROM playlist_songs');
  r = await post('/api/playlists/' + enc + '/songs', { songId: 1 });
  const [[psAfter]] = await c.query('SELECT COUNT(*) AS n FROM playlist_songs');
  check("POST /api/playlists/' OR '1'='1/songs", r.status !== 200 && psBefore.n === psAfter.n,
    `HTTP ${r.status}, playlist_songs ${psBefore.n} -> ${psAfter.n}`);

  await c.end();
  console.log(failed ? `\n${failed} test başarısız: enjeksiyon açığı var!` : '\nTüm enjeksiyon denemeleri engellendi.');
  process.exit(failed ? 1 : 0);
})();
