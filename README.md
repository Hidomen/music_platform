# SE 2230 · Music Platform

Section 1, Project 9.1  
Asude Yaban, Hidayet Çayırcık, Doruk İset

## Requirements

- MySQL 8.0.18 or later on the local machine. Use MySQL Workbench or the MySQL client.
- Node.js 22 or later and npm.

## Set up MySQL

On a fresh MySQL instance, open each complete script in Workbench and run it
as the local database administrator in this order.

| Order | Script | Contents |
| --- | --- | --- |
| 1 | `sql/01_schema.sql` | Tables, keys and constraints |
| 2 | `sql/02_data.sql` | Sample data, including 240 listening events |
| 3 | `sql/03_queries.sql` | 15 numbered queries |
| 4 | `sql/04_objects.sql` | Views, procedure, function and triggers |
| 5 | `sql/05_roles.sql` | Two test roles and the restricted application account |

Script 05 generates a password for each of `mp_read_demo`,
`mp_writer_demo` and `mp_app`. Copy the generated **mp_app** password for
the next step. Keep the passwords outside source files and screenshots.
The schema creation script does not delete an existing database.

If you already ran scripts 01–04 and installed the earlier Flask demo on
the same database, run only the `CREATE USER 'mp_app'@'localhost'` statement
and its `mp_app` grants from script 05, provided the new account has not
already been created.

Optional checks after setup:

- `sql/06_normalization_check.sql` checks the Phase 2 sample in one session.
  Expected counts are 24 flat rows, 24 joined rows, 0 missing and 0 extra.
- `sql/07_index_example.sql` compares EXPLAIN before and after adding the
  listening timestamp index. Run it once per clean setup.

## Run the application

Open PowerShell in the extracted project folder and run:

```powershell
cd app
npm ci
$env:DB_USER = "mp_app"
$env:DB_HOST = "127.0.0.1"
$env:DB_PASS = Read-Host "mp_app password from 05_roles.sql"
npm start
```

On macOS or Linux, the equivalent is:

```sh
cd app
npm ci
export DB_USER=mp_app DB_HOST=127.0.0.1
read -rs DB_PASS
export DB_PASS
npm start
```

Open <http://localhost:3000/> and keep the terminal open. The local demo
uses MySQL on port 3306. Choose a sample listener, then use **Şarkılar**,
**Çalma Listeleri**, and **Geçmiş**. The play button records a listening
event for that listener.

## Verify the transaction

On the seeded demo database, open a second terminal in `app/`. Set
`DB_USER` and `DB_PASS` as above and run `node test_transaction.js` while
the server is running. The test updates the demo data.

- A move to a playlist that already contains the song returns ROLLBACK.
  The song stays in its original playlist.
- A valid move returns COMMIT. The song leaves the source playlist and
  appears in the destination playlist.
- A move to a different user's playlist returns ROLLBACK.
- The visibility update sets the source playlist to private.

For the ER diagram, design and test results, see `docs/er_diagram.png`
and `docs/report.pdf`.
