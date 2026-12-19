// Transaction gösterimi: COMMIT ve ROLLBACK. Sunucu çalışırken: node test_transaction.js
const mysql = require('mysql2/promise');
const BASE = 'http://localhost:3000';
const H = { 'Content-Type': 'application/json' };
const post = async (url, body) => {
  const r = await fetch(BASE + url, { method: 'POST', headers: H, body: JSON.stringify(body) });
  return { status: r.status, body: await r.json() };
};

(async () => {
  const c = await mysql.createConnection({ host: 'localhost', user: process.env.DB_USER || 'mp_app',
    password: process.env.DB_PASS, database: 'music_platform', allowPublicKeyRetrieval: true });
  const songsIn = async (pid) =>
    (await c.query('SELECT song_id FROM playlist_songs WHERE playlist_id = ? ORDER BY song_id', [pid]))[0]
      .map((r) => r.song_id);

  // Hazırlık: kullanıcı 1'in ikinci bir listesi olsun
  const { body: np } = await post('/api/playlists', { userId: 1, isPublic: true });
  const A = 1, B = Number(np.playlistId);
  await post(`/api/playlists/${B}/songs`, { songId: 2 }); // B'de şarkı 2 zaten var
  console.log(`Başlangıç: liste #${A} = [${await songsIn(A)}], liste #${B} = [${await songsIn(B)}]\n`);

  console.log(`1) ROLLBACK senaryosu: şarkı 2'yi #${A} -> #${B} taşı (hedefte zaten var, INSERT başarısız olacak)`);
  let r = await post('/api/playlists/move', { userId: 1, songId: 2, fromId: A, toId: B });
  console.log(`   HTTP ${r.status} ${r.body.result}: ${r.body.error}`);
  console.log(`   Sonra: liste #${A} = [${await songsIn(A)}]  <- şarkı 2 hâlâ burada (DELETE geri alındı)\n`);

  console.log(`2) COMMIT senaryosu: şarkı 1'i #${A} -> #${B} taşı`);
  r = await post('/api/playlists/move', { userId: 1, songId: 1, fromId: A, toId: B });
  console.log(`   HTTP ${r.status} ${r.body.result}: ${r.body.message}`);
  console.log(`   Sonra: liste #${A} = [${await songsIn(A)}], liste #${B} = [${await songsIn(B)}]\n`);

  console.log(`3) ROLLBACK senaryosu: başkasının listesine taşıma (liste #2 kullanıcı 2'ye ait)`);
  r = await post('/api/playlists/move', { userId: 1, songId: 2, fromId: A, toId: 2 });
  console.log(`   HTTP ${r.status} ${r.body.result}: ${r.body.error}`);
  console.log(`   Sonra: liste #${A} = [${await songsIn(A)}]  <- değişmedi`);

  // UPDATE gösterimi
  console.log(`\n4) UPDATE: liste #${A} gizli yap`);
  const u = await fetch(`${BASE}/api/playlists/${A}`, { method: 'PATCH', headers: H, body: JSON.stringify({ userId: 1, isPublic: false }) });
  const [[pl]] = await c.query('SELECT is_public FROM playlists WHERE playlist_id = ?', [A]);
  console.log(`   HTTP ${u.status}, is_public = ${pl.is_public}`);
  await c.end();
})();
