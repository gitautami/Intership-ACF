# ACF Eduhub - Panduan Deploy Cepat ke cPanel Rumahweb (`public_html/acf`)

Target URL: `https://registermember.xyz/acf` (atau `http://registermember.xyz/acf` jika SSL belum aktif).

## 1. Persiapan PHP di cPanel
1. Buka **Select PHP Version** (atau **MultiPHP Manager**) di cPanel Rumahweb.
2. Pilih **PHP 8.1, 8.2, atau 8.3**.
3. Pastikan ekstensi berikut aktif: `pdo_mysql`, `mysqli`, `gd`, `fileinfo`, `curl`, `mbstring`, `openssl`.
4. Di menu **PHP Options** / **MultiPHP INI Editor**, set `upload_max_filesize = 64M` dan `post_max_size = 64M` (agar upload PDF Flipbook hingga 60MB berjalan normal).

## 2. Buat & Import Database MySQL
1. Buka **MySQL Databases** di cPanel.
2. Buat database baru (contoh: `u12345_acf`), buat user MySQL baru, lalu tambahkan user ke database dengan **ALL PRIVILEGES**.
3. Buka **phpMyAdmin**, klik nama database yang baru dibuat di panel kiri.
4. Klik tab **Import**, pilih file lokal `database/acf_database.sql` (jangan upload folder `database/` ke `public_html`), lalu klik **Go / Import**.

## 3. Upload & Extract File Website
1. Buka **File Manager** di cPanel -> masuk ke folder `public_html`.
2. Buat folder baru bernama `acf` (`public_html/acf`).
3. Upload file `acf-rumahweb-public_html.zip` ke dalam `public_html/acf`, lalu klik kanan -> **Extract**.
4. Setelah selesai extract, **hapus** file `acf-rumahweb-public_html.zip` dari server.
   - Catatan: Jika File Manager cPanel menolak ukuran ZIP (~345 MB) karena limit upload browser, upload file ZIP via **FTP (FileZilla)** ke `public_html/acf` lalu Extract lewat File Manager.

## 4. Konfigurasi `.env` di Server
1. Di cPanel File Manager, aktifkan **Settings -> Show Hidden Files (dotfiles)** agar file `.htaccess` dan `.env.example` terlihat.
2. Salin `.env.example` menjadi `.env` di dalam `public_html/acf/.env`.
3. Edit `public_html/acf/.env` dan isi:
   - `DB_HOST=localhost`
   - `DB_PORT=3306`
   - `DB_NAME=` nama database cPanel Anda
   - `DB_USER=` username database cPanel Anda
   - `DB_PASS=` password database cPanel Anda
   - `GEMINI_API_KEY=` API key Google AI Studio (untuk Chatbot Ceri-A)
   - `APP_SECRET=` string acak minimal 32 karakter
   - `CORS_ALLOWED_ORIGINS=https://registermember.xyz,http://registermember.xyz`
4. Pastikan izin folder upload (`FRONTEND/assets/uploads` dan subfoldernya) adalah `0755`.

## 5. Checklist Verifikasi Pasca-Upload
- [ ] Buka `https://registermember.xyz/acf/` -> menampilkan beranda dengan URL bersih (tanpa `FRONTEND/html/index.html`) dan tanpa aset 404.
- [ ] Buka `https://registermember.xyz/acf/kabar` -> 52 artikel dari MySQL tampil.
- [ ] Buka `https://registermember.xyz/acf/admin` -> login portal admin berhasil (segera ganti password default setelah login).
- [ ] Uji Chatbot Ceri-A -> membalas normal.
- [ ] Uji keamanan: akses `https://registermember.xyz/acf/.env` dan `https://registermember.xyz/acf/BACKEND/config/database.php` harus mengembalikan **403 Forbidden**.
- [ ] Jika SSL pada `registermember.xyz` sudah aktif, hapus tanda `#` pada blok Force HTTPS di `.htaccess`.

## 5b. Cara Update Cepat dengan Patch ZIP (`acf-rumahweb-patch.zip`)
Jika aset 339 MB sudah terupload di `public_html/acf/`, cukup upload `acf-rumahweb-patch.zip` (< 1 MB) ke `public_html/acf/` lalu klik **Extract** (file `.env` di server tidak akan tertimpa). Setelah extract, hapus file `acf-rumahweb-patch.zip` dari server.

## 6. Strategi Rollback
1. Sebelum update versi baru, rename folder `public_html/acf` menjadi `public_html/acf_backup_YYYYMMDD` dan export backup database dari phpMyAdmin.
2. Jika deploy bermasalah, hapus folder `acf` baru lalu rename kembali `acf_backup_YYYYMMDD` menjadi `acf` (estimasi rollback < 2 menit).
