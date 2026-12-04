# Sarawak Crafts

## Run locally with XAMPP

1. Put the project in `htdocs/sarawak-crafts`. Start Apache and MySQL in the XAMPP Control Panel.
2. Open `http://localhost/phpmyadmin/` and import `database/schema.sql`. This creates the `sarawak_crafts` database. To populate the catalog, select that database and import `database/seed.sql` once.
3. Open `http://localhost/sarawak-crafts/` and use **Account → Register**. New accounts are saved in the local `sarawak_crafts.users` table, which you can browse in phpMyAdmin.

The defaults use MySQL on `127.0.0.1`, port `3306` or `3307`, with XAMPP's default `root` account. If your local MySQL credentials or port differ, copy `config/db.example.php` to `config/db.local.php` and fill in your local settings. Accounts registered on the hosted site are stored in its separate database.
