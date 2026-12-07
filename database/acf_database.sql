-- ==============================================================================
-- DATABASE SCHEMA: ACF EDUHUB (db_acf)
-- Diimpor langsung melalui phpMyAdmin / MySQL CLI
-- Berisi seluruh 52 artikel publikasi lengkap dari website ACF
-- ==============================================================================

CREATE DATABASE IF NOT EXISTS `db_acf` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `db_acf`;

-- ------------------------------------------------------------------------------
-- 1. TABEL: admin_users (Autentikasi Akun Administrator)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `admin_users` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `username` VARCHAR(50) NOT NULL UNIQUE,
  `password` VARCHAR(255) NOT NULL,
  `full_name` VARCHAR(100) NOT NULL DEFAULT 'Administrator ACF',
  `email` VARCHAR(100) NULL,
  `role` VARCHAR(20) NOT NULL DEFAULT 'superadmin',
  `last_login` DATETIME NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Default Superadmin Account (username: SuperAdminACF, password default: CERIA2627 — disimpan dalam hash bcrypt)
INSERT INTO `admin_users` (`id`, `username`, `password`, `full_name`, `email`, `role`)
VALUES (1, 'SuperAdminACF', '$2y$10$1AhmrWiKmVhyj/OQnLBn3OaPnDbSfpdSqcky2fhZUUIGQE7EmT6zy', 'Admin Utama ACF Eduhub', 'admin@acf.or.id', 'superadmin')
ON DUPLICATE KEY UPDATE `username` = VALUES(`username`);

-- ------------------------------------------------------------------------------
-- 2. TABEL: categories (Kategori Kabar & Artikel)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `categories` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `slug` VARCHAR(100) NOT NULL UNIQUE,
  `label` VARCHAR(150) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `categories` (`slug`, `label`) VALUES
('kabar-sekolah-daya-setara', 'Artikel Sekolah Daya Setara'),
('kabar-sekolah-juara', 'Artikel Sekolah Juara'),
('artikel', 'Artikel Pendidikan'),
('liputan', 'Liputan Lapangan'),
('vokasi', 'Program Vokasi'),
('opini', 'Kolaborasi & Opini')
ON DUPLICATE KEY UPDATE `label` = VALUES(`label`);

-- ------------------------------------------------------------------------------
-- 3. TABEL: articles (Data Kabar & Artikel Publikasi - 52 Artikel Lengkap)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `articles`;
CREATE TABLE `articles` (
  `id` VARCHAR(50) NOT NULL PRIMARY KEY,
  `title` VARCHAR(255) NOT NULL,
  `slug` VARCHAR(255) NULL,
  `category_slug` VARCHAR(100) NOT NULL,
  `category_label` VARCHAR(150) NOT NULL,
  `author` VARCHAR(100) DEFAULT 'Tim Redaksi ACF',
  `date_display` VARCHAR(50) DEFAULT 'Terbaru',
  `cover_image` TEXT NULL,
  `excerpt` TEXT NULL,
  `content` LONGTEXT NOT NULL,
  `status` ENUM('Terbit', 'Draf') DEFAULT 'Terbit',
  `views` INT DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_cat_slug` (`category_slug`),
  INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `articles` (`id`, `title`, `slug`, `category_slug`, `category_label`, `author`, `date_display`, `cover_image`, `excerpt`, `content`, `status`) VALUES
('ART-4140', 'Sabar, Ikhlas, Ridha: Pesan Kiai Gontor di Usia 100 Tahun', 'sabar-ikhlas-ridha-pesan-kiai-gontor-di-usia-100-tahun', 'artikel', 'Artikel', 'cerianak', '24 Sep 2026', 'https://acf.or.id/wp-content/uploads/2026/09/36.png', 'Resepsi Kesyukuran 100 Tahun Pondok Modern Darussalam Gontor yang digelar di Ponorogo pada Sabtu, 19 September 2026, menjadi momen yang tak biasa. Bukan karena kemeriahan acaranya,...', '<p>Resepsi Kesyukuran 100 Tahun Pondok Modern Darussalam Gontor yang digelar di Ponorogo pada Sabtu, 19 September 2026, menjadi momen yang tak biasa. Bukan karena kemeriahan acaranya, tapi karena pidato dari Pimpinan Gontor, KH Hasan Abdullah Sahal, yang disampaikan langsung di hadapan Presiden Prabowo Subianto. Gaya bicaranya yang blak-blakan, diselingi guyonan, namun tetap sarat pesan, membuat pidato ini menjadi sorotan luas di berbagai media.</p>



<p><strong>Seabad Perjalanan, Tetap Memilih Pendidikan</strong></p>



<p>Mengawali pidatonya, Kiai Hasan mengenang asal-usul nama Gontor dengan cara yang jenaka. Menurutnya, dulu Gontor sempat diplesetkan sebagai &#8220;nggon kotor&#8221; alias tempat yang penuh kemaksiatan, namun kini telah bertransformasi menjadi &#8220;nggon inspirator&#8221;. Di usianya yang genap satu abad, ia menegaskan bahwa Gontor tetap dan akan terus memilih jalur pendidikan sebagai caranya membina umat dan bangsa, bukan jalur kekuasaan atau jabatan.</p>



<p><strong>Menyikapi Sejarah, Bukan Sekadar Mengenangnya</strong></p>



<p>Kiai Hasan turut menyinggung soal sejarah, mengutip pesan Presiden pertama RI Soekarno soal &#8220;jasmerah&#8221; atau jangan sekali-kali melupakan sejarah. Namun baginya, Gontor tidak ingin berhenti hanya pada mengenang sejarah. &#8220;Cerdaslah menyikapi sejarah, karena kita akan membangun sejarah,&#8221; ujarnya, menegaskan posisi Gontor sebagai pelaku sejarah, bukan sekadar penonton.</p>



<figure class="wp-block-image size-full is-resized"><img loading="lazy" decoding="async" width="720" height="450" src="https://acf.or.id/wp-content/uploads/2026/09/38.png" alt="" class="wp-image-4143" style="width:500px" srcset="https://acf.or.id/wp-content/uploads/2026/09/38.png 720w, https://acf.or.id/wp-content/uploads/2026/09/38-480x300.png 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 720px, 100vw" /></figure>



<p><strong>Menyentil Fenomena &#8220;Cari Muka&#8221;</strong></p>



<p>Di tengah pidatonya, Kiai Hasan juga menyentil fenomena yang menurutnya kerap terjadi di berbagai forum: orang-orang yang sibuk &#8220;cari muka&#8221;, mengejar nama, uang, dan jabatan. Ia bahkan sempat menegur riuh tepuk tangan hadirin yang dinilainya tidak pada tempatnya, sebuah gaya khas yang membuat pidatonya terasa jujur dan tidak dibuat-buat.</p>



<p><strong>Pemimpin Harus Sederhana, Tanpa Jarak</strong></p>



<p>Salah satu pesan yang paling banyak dikutip dari pidato ini adalah soal kepemimpinan. Kiai Hasan menegaskan bahwa tidak boleh ada jarak antara pemimpin dan yang dipimpin, dan kehidupan seorang pemimpin semestinya sesederhana kehidupan mereka yang dipimpinnya. Ia turut mengingatkan bahwa momen ini adalah peringatan, bukan sekadar perayaan atau pesta seremonial.</p>



<p><strong>Tiga Bilah &#8220;Setir&#8221; Pendidikan Gontor: Sabar, Ikhlas, Ridha</strong></p>



<p>Salah satu bagian pidato yang paling menarik perhatian adalah analogi yang digunakan Kiai Hasan mengenai kebiasaan Presiden Prabowo yang gemar menyetir kendaraan sendiri. Dari situ, ia menganalogikan pendidikan Gontor juga memiliki &#8220;setir&#8221;, yang terdiri dari tiga bilah utama: sabar dalam menghadapi proses, ikhlas dalam beramal, dan ridha dalam menerima hasil. Tiga nilai sederhana ini, menurutnya, menjadi salah satu kunci mengapa Gontor mampu bertahan dan terus berkembang selama seratus tahun.</p>



<p><strong>Husnudzon antara Gontor dan Pemerintah</strong></p>



<p>Kiai Hasan turut menegaskan pentingnya sikap saling percaya, atau husnudzon, antara Gontor dan pemerintah. Ia menyampaikan bahwa hubungan baik ini akan terus terjaga selama kedua belah pihak saling menjaga prasangka baik satu sama lain.</p>



<p><strong>Penyerahan Buku dan Mushaf Gontor</strong></p>



<p>Sebagai penutup rangkaian acara, pihak Gontor menyerahkan dua karya kepada Presiden: buku berjudul &#8220;Gontor untuk Indonesia&#8221; yang mendokumentasikan kiprah para alumni Gontor di berbagai bidang, serta Mushaf Al-Qur&#8217;an Gontor yang ditulis dan dicetak sendiri oleh para santri di percetakan milik pondok.</p>



<p><strong>Pesan yang Melampaui Satu Forum</strong></p>



<p>Pidato Kiai Hasan Abdullah Sahal ini menjadi pengingat bahwa nilai-nilai sederhana seperti kesabaran, keikhlasan, dan kerelaan menerima hasil, jika dijaga secara konsisten, dapat menjadi fondasi yang membuat sebuah institusi pendidikan bertahan hingga satu abad. Pesan ini kiranya relevan bukan hanya bagi dunia pesantren, tetapi juga bagi siapa saja yang tengah membangun sesuatu yang ingin bertahan lama.</p>



<figure class="wp-block-image size-full is-resized"><img loading="lazy" decoding="async" width="720" height="450" src="https://acf.or.id/wp-content/uploads/2026/09/37.png" alt="" class="wp-image-4142" style="width:500px" srcset="https://acf.or.id/wp-content/uploads/2026/09/37.png 720w, https://acf.or.id/wp-content/uploads/2026/09/37-480x300.png 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 720px, 100vw" /></figure>



<p></p>



<h3 class="wp-block-heading">Sumber</h3>



<ol class="wp-block-list">
<li>CNN Indonesia, &#8220;Pidato Kiai Gontor Depan Prabowo: Soal Pencari Ijazah hingga Sorry Yee&#8221; — <a href="https://www.cnnindonesia.com/nasional/20260920134310-20-1406034/pidato-kiai-gontor-depan-prabowo-soal-pencari-ijazah-hingga-sorry-yee">https://www.cnnindonesia.com/nasional/20260920134310-20-1406034/pidato-kiai-gontor-depan-prabowo-soal-pencari-ijazah-hingga-sorry-yee</a></li>



<li>IDN Times Jatim, &#8220;Isi Lengkap Pidato Pimpinan Gontor KH Hasan di Depan Prabowo&#8221; — <a href="https://jatim.idntimes.com/news/jawa-timur/isi-lengkap-pidato-pimpinan-gontor-kh-hasan-di-depan-prabowo-00-hc4tp-ncfbs8">https://jatim.idntimes.com/news/jawa-timur/isi-lengkap-pidato-pimpinan-gontor-kh-hasan-di-depan-prabowo-00-hc4tp-ncfbs8</a></li>



<li>IDN Times Jatim, &#8220;Di Depan Prabowo, KH Hasan Singgung Orang yang &#8216;Cari Muka''&#8221; — <a href="https://jatim.idntimes.com/news/jawa-timur/di-depan-prabowo-kh-hasan-singgung-orang-yang-cari-muka-00-hc4tp-62btny">https://jatim.idntimes.com/news/jawa-timur/di-depan-prabowo-kh-hasan-singgung-orang-yang-cari-muka-00-hc4tp-62btny</a></li>



<li>Suara.com, &#8220;Kiai Sahal Gontor ke Prabowo: Saya Ngomong Agak Tidak Enak, Sorry ye&#8230;&#8221; — <a href="https://www.suara.com/news/2026/09/21/100625/kiai-sahal-gontor-ke-prabowo-saya-ngomong-agak-tidak-enak-sorry-ye">https://www.suara.com/news/2026/09/21/100625/kiai-sahal-gontor-ke-prabowo-saya-ngomong-agak-tidak-enak-sorry-ye</a></li>



<li>swarajombang.com, &#8220;100 Tahun Pondok Gontor, KH Abdullah Sahal: Bapak Presiden, Kami Tetap Memilih Pendidikan!&#8221; — <a href="https://swarajombang.com/100-tahun-pondok-gontor-kh-abdullah-sahal-bapak-presiden-kami-tetap-memilih-pendidikan/">https://swarajombang.com/100-tahun-pondok-gontor-kh-abdullah-sahal-bapak-presiden-kami-tetap-memilih-pendidikan/</a></li>
</ol>', 'Terbit'),
('ART-4131', 'Kebaikan Ramadan Kini Menghangatkan 260 Anak Palestina', 'makanan-hangat-untuk-anak-paletina-part-1', 'program-sosial', 'Program Sosial', 'cerianak', '15 Sep 2026', 'https://acf.or.id/wp-content/uploads/2026/09/33.png', 'Kebaikan yang dititipkan saat Ramadan tidak berhenti ketika bulan suci berakhir. Pada 1 September 2026, amanah tersebut hadir dalam bentuk makanan hangat untuk anak-anak Palestina ...', '<p>Kebaikan yang dititipkan saat Ramadan tidak berhenti ketika bulan suci berakhir. Pada 1 September 2026, amanah tersebut hadir dalam bentuk makanan hangat untuk anak-anak Palestina yang tinggal di tengah situasi yang sulit.</p>



<p>Melalui program <strong>Makanan Hangat untuk Anak Palestina</strong>, ACF EduHub berkolaborasi dengan Baitul Mal Muamalat (BMM) melaksanakan penyaluran bantuan makanan hangat tahap pertama kepada <strong>260 anak Palestina</strong>.</p>



<p>Penyaluran dilaksanakan di dua lokasi pengungsian di wilayah Gaza Utara, yaitu:<br>Al-Tahrir Shelter Center<br>Al-Quds Shelter Center</p>



<figure class="wp-block-image size-full is-resized"><img loading="lazy" decoding="async" width="720" height="450" src="https://acf.or.id/wp-content/uploads/2026/09/34.png" alt="" class="wp-image-4133" style="width:500px" srcset="https://acf.or.id/wp-content/uploads/2026/09/34.png 720w, https://acf.or.id/wp-content/uploads/2026/09/34-480x300.png 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 720px, 100vw" /></figure>



<p>Sebanyak lima relawan terlibat dalam proses penyiapan dan pembagian makanan kepada para penerima manfaat. Bagi anak-anak di pengungsian, satu porsi makanan hangat bukan sekadar pengisi rasa lapar. Di dalamnya terdapat perhatian, kepedulian, dan pesan bahwa mereka tidak menghadapi keadaan ini sendirian.</p>



<p>Bantuan ini merupakan hasil dari kebaikan yang dihimpun melalui ACF EduHub pada Ramadan 2026. Meskipun proses penggalangan dan penyaluran berlangsung pada waktu yang berbeda, setiap amanah tetap dijaga hingga akhirnya sampai kepada saudara-saudara kita di Palestina.</p>



<p>ACF EduHub menyampaikan terima kasih kepada keluarga besar <strong>Sekolah Juara, Sekolah Daya Setara, serta seluruh donatur</strong> yang telah menitipkan bantuan untuk Palestina. Dukungan yang diberikan kini telah diwujudkan menjadi makanan hangat yang dinikmati langsung oleh anak-anak di pengungsian.</p>



<p>Penyaluran tahap pertama ini menjadi bukti bahwa sekecil apa pun kebaikan yang diberikan, dampaknya dapat berarti besar bagi mereka yang membutuhkan. Namun, kebutuhan masyarakat Palestina belum berhenti. Dukungan terhadap pangan, kebutuhan dasar, perlindungan, dan pendidikan anak masih perlu terus dihadirkan.</p>



<figure class="wp-block-image size-full is-resized"><img loading="lazy" decoding="async" width="720" height="450" src="https://acf.or.id/wp-content/uploads/2026/09/35.png" alt="" class="wp-image-4134" style="width:500px" srcset="https://acf.or.id/wp-content/uploads/2026/09/35.png 720w, https://acf.or.id/wp-content/uploads/2026/09/35-480x300.png 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 720px, 100vw" /></figure>



<p>Mari terus membersamai anak-anak Palestina. Sebab, <strong>kebaikan kita hari ini dapat menjaga harapan dan masa depan mereka.</strong></p>



<p>Kamu juga bisa ikut membantu anak-anak Palestina yang membutuhkan dengan donasi melalui <a href="https://sharinghappiness.org/Kebaikanmuuntukanakpalestina">link berikut</a>.</p>



<p></p>



<p></p>



<p></p>', 'Terbit'),
('ART-4126', 'Kepercayaan yang Bertumbuh: ACF EduHub Raih Predikat “Very Good” dari SWA Media Group', 'acf-eduhub-meraih-penghargaan-dari-swa-media', 'artikel', 'Artikel', 'cerianak', '15 Sep 2026', 'https://acf.or.id/wp-content/uploads/2026/09/30.png', 'Jakarta, 10 September 2026 — Perjalanan menghadirkan pendidikan yang berdampak tidak hanya dibangun melalui berbagai program, tetapi juga melalui kepercayaan yang terus dijaga.ACF ...', '<p><strong>Jakarta, 10 September 2026</strong> — Perjalanan menghadirkan pendidikan yang berdampak tidak hanya dibangun melalui berbagai program, tetapi juga melalui kepercayaan yang terus dijaga.<br>ACF EduHub memperoleh <strong>Special Recognition pada kategori Social Enterprise dengan predikat “Very Good”</strong> dalam ajang <strong>Indonesia Most Reputable Companies Champions 2026</strong> yang diselenggarakan oleh SWA Media Group bersama Business Digest.</p>



<figure class="wp-block-image size-full is-resized"><img loading="lazy" decoding="async" width="720" height="450" src="https://acf.or.id/wp-content/uploads/2026/09/32.png" alt="" class="wp-image-4129" style="width:500px" srcset="https://acf.or.id/wp-content/uploads/2026/09/32.png 720w, https://acf.or.id/wp-content/uploads/2026/09/32-480x300.png 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 720px, 100vw" /></figure>



<p>Penghargaan ini menjadi bentuk apresiasi terhadap perjalanan ACF EduHub dalam membangun reputasi sebagai social enterprise di bidang pendidikan. Melalui berbagai program dan layanan, ACF EduHub terus berupaya memperluas akses sekaligus meningkatkan kualitas pendidikan bagi anak-anak Indonesia.</p>



<p>Kepercayaan yang Dibangun Melalui Langkah Nyata<br>Bagi ACF EduHub, reputasi tidak hanya berbicara tentang bagaimana sebuah lembaga dikenal, tetapi juga tentang bagaimana kepercayaan dijaga melalui tindakan yang konsisten.<br>Kepercayaan tersebut tumbuh dari perjalanan bersama anak-anak, orang tua, pendidik, sekolah, mitra, donatur, dan seluruh tim yang terlibat dalam berbagai program ACF EduHub.</p>



<p>Melalui ekosistem pendidikan yang dimiliki, ACF EduHub berupaya menghadirkan langkah nyata dalam:<br>Memperluas akses pendidikan bagi anak-anak.<br>Mendampingi sekolah dan lembaga pendidikan.<br>Mengembangkan kapasitas dan kompetensi pendidik.<br>Menghadirkan program sosial dan kemanusiaan di bidang pendidikan.<br>Membangun kolaborasi untuk menciptakan dampak yang berkelanjutan.</p>



<p>Berbagai langkah tersebut dijalankan melalui program dan unit pendidikan seperti Sekolah Juara, PKBM Ceria dan DayaSetara, Guruverse, serta program sosial pendidikan dan kemanusiaan yang menjangkau masyarakat lebih luas.<br>Penghargaan Bukan Garis Akhir<br>Predikat <strong>“Very Good”</strong> ini bukan sekadar pencapaian, tetapi juga menjadi pengingat bagi ACF EduHub untuk terus menjaga kepercayaan yang telah diberikan.</p>



<p>Penghargaan ini mendorong kami untuk terus meningkatkan kualitas program, memperkuat kolaborasi, dan memastikan bahwa setiap langkah yang dilakukan mampu memberikan manfaat nyata bagi anak, guru, sekolah, dan masyarakat.<br>Kami menyadari bahwa pencapaian ini tidak mungkin hadir tanpa kontribusi dari banyak pihak. Oleh karena itu, ACF EduHub menyampaikan terima kasih kepada seluruh anak, orang tua, pendidik, sekolah, mitra, donatur, relawan, dan tim yang telah tumbuh dan bergerak bersama.</p>



<figure class="wp-block-image size-full is-resized"><img loading="lazy" decoding="async" width="720" height="450" src="https://acf.or.id/wp-content/uploads/2026/09/31.png" alt="" class="wp-image-4128" style="width:500px" srcset="https://acf.or.id/wp-content/uploads/2026/09/31.png 720w, https://acf.or.id/wp-content/uploads/2026/09/31-480x300.png 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 720px, 100vw" /></figure>



<p><em>Kemal E. Gani (Chairman of SWA Media Group) &amp; Ivan Supangat (Direktur ACF Eduhub)</em></p>



<p><strong>Penghargaan ini juga menjadi bagian dari perjalanan kita bersama.</strong><br>Mari terus menghadirkan pendidikan yang memberi arti, menjaga masa depan anak-anak, dan menciptakan dampak yang semakin luas bagi Indonesia.</p>



<p><strong>Ikuti perjalanan dan berbagai aksi pendidikan ACF EduHub selanjutnya melalui website serta media sosial resmi kami.</strong><br>Sumber informasi penghargaan: <a href="https://swa.co.id/read/477175/swa-dan-business-digest-apresiasi-perusahaan-dengan-reputasi-kuat-dan-engagement-karyawan-terbaik">SWA Media Group</a><br><br><br></p>', 'Terbit'),
('ART-4122', 'Pray for Indonesia: Saat Barat sampai Timur Negeri Diuji Bersamaan', 'pray-for-indonesia', 'artikel', 'Artikel', 'cerianak', '8 Sep 2026', 'https://acf.or.id/wp-content/uploads/2026/09/29.png', 'Dalam beberapa pekan terakhir, Indonesia menghadapi rangkaian musibah yang datang hampir bersamaan, membentang dari ujung barat hingga ujung timur negeri. Situasi ini menjadi pengi...', '<p>Dalam beberapa pekan terakhir, Indonesia menghadapi rangkaian musibah yang datang hampir bersamaan, membentang dari ujung barat hingga ujung timur negeri. Situasi ini menjadi pengingat betapa rentannya negeri kepulauan ini terhadap bencana alam, sekaligus momen untuk saling menguatkan dan mendoakan.</p>



<p><strong>Sumatera: Luka yang Belum Sepenuhnya Sembuh</strong></p>



<p>Di Sumatera, sejumlah wilayah masih berjuang memulihkan diri dari bencana banjir bandang dan tanah longsor yang melanda pada November 2025. Menurut WALHI Sumatera Utara, per awal September 2026 kondisi di beberapa daerah seperti Tapanuli Tengah, Sibolga, hingga Kota Medan masih rentan terhadap banjir susulan setiap kali hujan turun dengan intensitas tinggi. Kota Padang, Sumatera Barat, bahkan sempat dilanda banjir bandang lagi pada 3 Agustus 2026, akibat empat sungai besar yang meluap hampir bersamaan. Analisis citra satelit menunjukkan kondisi daerah aliran sungai di kawasan tersebut memang belum pulih sepenuhnya sejak bencana tahun lalu, sehingga risiko banjir susulan tetap tinggi.</p>



<p><strong>Kalimantan: Diselimuti Kabut Asap Karhutla</strong></p>



<p>Di Kalimantan, kebakaran hutan dan lahan (karhutla) menjadi krisis yang terus meluas. Per awal September 2026, Kalimantan Selatan mencatat lebih dari 2.500 kejadian karhutla dengan luas lahan terbakar mencapai lebih dari 16 ribu hektare, sementara Kalimantan Tengah baru menetapkan status tanggap darurat pada akhir Agustus 2026 seiring meningkatnya titik panas di berbagai wilayah. Kabut asap yang ditimbulkan sempat menurunkan jarak pandang hingga di bawah 500 meter di sejumlah bandara, memicu ribuan kasus gangguan pernapasan, serta mengganggu aktivitas belajar mengajar di berbagai daerah terdampak.</p>



<p><strong>Nusa Tenggara Timur: Masih dalam Masa Pemulihan</strong></p>



<p>Di kawasan timur, Nusa Tenggara Timur masih dalam proses pemulihan pascagempa bermagnitudo 7,7 yang mengguncang Laut Flores pada 15 Agustus 2026. Ribuan satuan pendidikan sempat terdampak, ratusan sekolah rusak berat, dan ratusan ribu murid terhenti belajar untuk sementara waktu.</p>



<p><strong>Rangkaian Erupsi Gunung Api yang Hampir Bersamaan</strong></p>



<p>Melengkapi rangkaian musibah ini, sejumlah gunung api di Indonesia tercatat erupsi hampir bersamaan dalam pekan-pekan terakhir, mulai dari Gunung Sinabung di Sumatera Utara, Anak Krakatau di Selat Sunda, Semeru di Jawa Timur, hingga Ili Lewotolok, Lewotobi Laki-Laki, dan Ibu di kawasan timur Indonesia. Meski para ahli kebencanaan menyebut rangkaian erupsi ini tidak saling berkaitan secara geologis, dampaknya tetap dirasakan luas oleh masyarakat di sekitar masing-masing gunung, mulai dari gangguan penerbangan hingga penerapan pembelajaran jarak jauh di sejumlah sekolah.</p>



<p><strong>Menguatkan Satu Sama Lain</strong></p>



<p>Ketika bencana datang beruntun dari berbagai penjuru negeri, yang paling dibutuhkan bukan hanya bantuan logistik semata, tapi juga dukungan moral dan doa dari sesama warga bangsa. Anak-anak di wilayah-wilayah terdampak, yang aktivitas belajarnya ikut terganggu oleh bencana ini, memerlukan perhatian khusus agar semangat belajar mereka tidak ikut padam di tengah situasi sulit.</p>



<p>Mari sejenak berhenti dari kesibukan masing-masing, dan menyertakan saudara-saudara kita yang tengah menghadapi ujian ini dalam doa. Semoga Allah beri perlindungan, kekuatan, dan kemudahan bagi seluruh saudara kita yang terdampak, serta mempercepat proses pemulihan di setiap wilayah yang terdampak.</p>



<p>Selain melalui doa, ACF Eduhub saat ini masih membuka ruang bagi siapa saja yang ingin turut membantu pemulihan pendidikan di Flores, NTT, melalui bantuan darurat, trauma healing, dan sekolah darurat bagi anak-anak terdampak gempa. Dukungan dapat disalurkan lewat <a href="https://sharinghappiness.org/HarapanuntukkorbanbencanadiFloresNTT">link ini</a>.</p>



<p>Pray for Indonesia.</p>



<p></p>



<p></p>



<p></p>



<p></p>', 'Terbit'),
('ART-4089', '81 Tahun Merdeka: Rombak Buku Pelajaran Cuma Puncak Gunung Es dari PR Pendidikan Kita', 'pr-pendidikan-indonesia', 'artikel-pendidikan', 'Artikel Pendidikan', 'cerianak', '13 Agu 2026', 'https://acf.or.id/wp-content/uploads/2026/08/28.png', 'Presiden Prabowo Subianto belum lama ini mendorong perombakan besar-besaran terhadap buku pelajaran SD hingga SMA, setelah menemukan langsung dalam kunjungannya ke sekolah bahwa ba...', '<p>Presiden Prabowo Subianto belum lama ini mendorong perombakan besar-besaran terhadap buku pelajaran SD hingga SMA, setelah menemukan langsung dalam kunjungannya ke sekolah bahwa banyak buku ajar mudah rusak dan hurufnya terlalu kecil untuk dibaca siswa. Buku ajar Indonesia pun turut dibandingkan dengan negara tetangga seperti Malaysia, Thailand, Brunei Darussalam, dan Timor-Leste, dengan target rampung akhir 2026.</p>



<p>Kebijakan ini terdengar seperti langkah maju yang patut diapresiasi. Tapi kalau ditelusuri lebih jauh, isu buku pelajaran ini sebenarnya cuma puncak gunung es dari PR pendidikan Indonesia yang jauh lebih besar. Momen ini terasa relevan untuk direnungkan, mengingat kita sedang berada di bulan Agustus, bulan peringatan 81 tahun kemerdekaan Indonesia dengan tema resmi &#8220;Indonesia Berdaulat, Adil, dan Makmur&#8221;. Delapan puluh satu tahun bukan waktu yang singkat, tapi ternyata PR di bidang pendidikan masih cukup panjang.</p>



<p><strong>Yang Paling Mendesak: Keselamatan Anak di Sekolah</strong></p>



<p>PR paling urgen ada pada aspek keselamatan anak. Kasus kekerasan di satuan pendidikan tercatat melonjak 604 persen dalam lima tahun terakhir, dari 91 kasus pada 2020 menjadi 614 kasus pada 2025, dengan sekolah formal jenjang SD-SMA menyumbang porsi terbesar (57 persen) dan siswa sebagai korban mayoritas.</p>



<p>Selain kekerasan, kondisi fisik sekolah juga jadi ancaman harian. Lebih dari 60 persen ruang kelas SD tercatat dalam kondisi rusak pada tahun ajaran 2024/2025, dengan 10 persen di antaranya rusak berat. Ini bukan sekadar soal kenyamanan belajar, melainkan soal keselamatan anak yang setiap hari duduk di ruang kelas tersebut.</p>



<p><strong>Kualitas Belajar yang Masih Tertinggal</strong></p>



<p>Dari sisi kualitas pembelajaran, Presiden Prabowo sendiri mengakui skor PISA Indonesia masih berada di bawah Malaysia, Thailand, dan Vietnam. Salah satu akar persoalannya ada pada kompetensi guru: sebuah studi menemukan hanya 12 persen guru SD yang merasa benar-benar menguasai materi literasi membaca, dan 21 persen untuk matematika.</p>



<p><strong>Pemerataan Akses yang Belum Merata</strong></p>



<p>Kesenjangan infrastruktur dan mutu pendidikan antara kota besar dan daerah 3T (terdepan, terluar, tertinggal) juga masih lebar. Di sisi lain, kesejahteraan guru honorer kerap jadi korban pertama setiap kali ada kebijakan efisiensi anggaran, padahal peran mereka sama pentingnya dalam menjaga keberlangsungan proses belajar mengajar.</p>



<p><strong>Isu Buku Ajar dan Persoalan Anggaran</strong></p>



<p>Kembali ke isu buku pelajaran yang jadi sorotan awal, persoalan bahan yang mudah rusak dan huruf yang terlalu kecil memang sedang dalam proses perbaikan. Namun perbaikan ini muncul tidak lama setelah sektor pendidikan sempat terkena kebijakan efisiensi anggaran negara di awal 2025, yang antara lain membuat ratusan ribu mahasiswa penerima KIP Kuliah sempat tertunda pencairan dananya, serta memunculkan kekhawatiran atas potensi tidak terpenuhinya mandat konstitusi berupa alokasi minimal 20 persen APBN untuk pendidikan. Pemerintah saat itu menegaskan program esensial seperti BOS, PIP, dan tunjangan sertifikasi guru tidak terdampak, meski sejumlah pihak termasuk JPPI dan Komisi X DPR RI tetap menyuarakan kekhawatiran jangka panjangnya.</p>



<p>Satu PR lain yang sifatnya lebih kronis adalah kurikulum yang kerap berubah setiap kali terjadi pergantian menteri, sampai memunculkan sindiran yang sudah akrab di telinga: ganti menteri, ganti kurikulum.</p>



<p><strong>Titik Terang di Tengah PR yang Panjang</strong></p>



<p>Terlepas dari panjangnya daftar PR ini, ada juga langkah maju yang patut diapresiasi: rencana rombak total buku ajar, evaluasi menyeluruh dari SD hingga SMA, hingga upaya membandingkan kualitas pendidikan kita dengan negara tetangga sebagai bahan perbaikan.</p>



<p>Delapan puluh satu tahun kemerdekaan adalah momentum yang baik untuk merayakan, sekaligus jujur mengakui bahwa perjalanan menuju pendidikan yang aman, merata, dan berkualitas masih terus berlangsung. Sambil menunggu kebijakan-kebijakan besar ini membuahkan hasil, selalu ada ruang bagi berbagai pihak untuk ikut bergerak dari sisi lain. Di ACF Eduhub, semangat ini coba diterjemahkan lewat program-program yang berjalan setiap hari: Sekolah Juara yang membangun pendidikan berkarakter sejak dini, Guruverse.id yang mendukung guru untuk terus berkembang, serta Sekolah Daya Setara yang membuka akses belajar bagi anak-anak yang selama ini kesulitan menjangkau pendidikan formal.</p>



<p>Merdeka bukan hanya soal bebas dari penjajahan, tapi juga soal memastikan setiap anak Indonesia punya kesempatan yang sama untuk belajar dan bertumbuh, dengan aman. Dirgahayu Republik Indonesia ke-81.</p>



<hr class="wp-block-separator has-alpha-channel-opacity"/>



<h3 class="wp-block-heading">Sumber</h3>



<ol class="wp-block-list">
<li>Tirto.id, &#8220;Daftar Program Pendidikan yang Terdampak Efisiensi Anggaran 2025&#8221; — <a href="https://tirto.id/daftar-program-pendidikan-yang-terdampak-efisiensi-anggaran-2025-g8W8">https://tirto.id/daftar-program-pendidikan-yang-terdampak-efisiensi-anggaran-2025-g8W8</a></li>



<li>Kompas.com, &#8220;Anggaran Pendidikan Kena Imbas Efisiensi, Apa Saja Rinciannya?&#8221; — <a href="https://www.kompas.com/tren/read/2025/02/13/170000765/anggaran-pendidikan-kena-imbas-efisiensi-apa-saja-rinciannya-">https://www.kompas.com/tren/read/2025/02/13/170000765/anggaran-pendidikan-kena-imbas-efisiensi-apa-saja-rinciannya-</a></li>



<li>GoodStats, &#8220;Bagaimana Nasib Pagu Anggaran Kementerian Pendidikan di Tengah Diet APBN?&#8221; — <a href="https://goodstats.id/article/bagaimana-nasib-pagu-anggaran-kementerian-pendidikan-di-tengah-diet-apbn-2xLUP">https://goodstats.id/article/bagaimana-nasib-pagu-anggaran-kementerian-pendidikan-di-tengah-diet-apbn-2xLUP</a></li>



<li>NU Online, &#8220;Pemangkasan Anggaran Pendidikan Berdampak pada Pembangunan Infrastruktur dan Masa Depan Anak Bangsa&#8221; — <a href="https://nu.or.id/nasional/pemangkasan-anggaran-pendidikan-berdampak-pada-pembangunan-infrastruktur-dan-masa-depan-anak-bangsa-UW9Wh">https://nu.or.id/nasional/pemangkasan-anggaran-pendidikan-berdampak-pada-pembangunan-infrastruktur-dan-masa-depan-anak-bangsa-UW9Wh</a></li>



<li>detikX, &#8220;Masa Depan Pendidikan Usai Pemangkasan Anggaran&#8221; — <a href="https://news.detik.com/x/detail/spotlight/20250210/Masa-Depan-Pendidikan-Usai-Pemangkasan-Anggaran/">https://news.detik.com/x/detail/spotlight/20250210/Masa-Depan-Pendidikan-Usai-Pemangkasan-Anggaran/</a></li>



<li>RRI.co.id, &#8220;Presiden Prabowo Ingin Perbaharui Buku Pelajaran Siswa&#8221; — <a href="https://rri.co.id/nasional/2635368/presiden-prabowo-ingin-perbaharui-buku-pelajaran-siswa">https://rri.co.id/nasional/2635368/presiden-prabowo-ingin-perbaharui-buku-pelajaran-siswa</a></li>



<li>Presidenri.go.id, &#8220;Dari Buku Ajar hingga Budaya Membaca, Presiden Prabowo Perkuat Fondasi SDM Indonesia&#8221; — <a href="https://presidenri.go.id/berita-lainnya/dari-buku-ajar-hingga-budaya-membaca-presiden-prabowo-perkuat-fondasi-sdm-indonesia/">https://presidenri.go.id/berita-lainnya/dari-buku-ajar-hingga-budaya-membaca-presiden-prabowo-perkuat-fondasi-sdm-indonesia/</a></li>



<li>Tribunpekanbaru.com, &#8220;Gebrakan Prabowo Ingin Ubah Buku Pelajaran SD-SMA, JPPI Sebut Jangan Sampai Jadi Proyek Baru&#8221; — <a href="https://pekanbaru.tribunnews.com/riau-region/1111590/gebrakan-prabowo-ingin-ubah-buku-pelajaran-sd-sma-jppi-sebut-jangan-sampai-jadi-proyek-baru">https://pekanbaru.tribunnews.com/riau-region/1111590/gebrakan-prabowo-ingin-ubah-buku-pelajaran-sd-sma-jppi-sebut-jangan-sampai-jadi-proyek-baru</a></li>



<li>Kompas.com, &#8220;Prabowo Akui Skor PISA RI Rendah: Kualitas Pendidikan Kita di Bawah Thailand, Malaysia, Vietnam&#8221; — <a href="https://nasional.kompas.com/read/2026/08/06/20004431/prabowo-akui-skor-pisa-ri-rendah-kualitas-pendidikan-kita-di-bawah-thailand">https://nasional.kompas.com/read/2026/08/06/20004431/prabowo-akui-skor-pisa-ri-rendah-kualitas-pendidikan-kita-di-bawah-thailand</a></li>



<li>infopendidikan.bic.id, &#8220;Evaluasi Kritis 81 Tahun Pendidikan Indonesia (1945–2026)&#8221; — <a href="https://infopendidikan.bic.id/evaluasi-kritis-81-tahun-pendidikan-indonesia/">https://infopendidikan.bic.id/evaluasi-kritis-81-tahun-pendidikan-indonesia/</a></li>



<li>SMERU Research Institute, &#8220;Skor siswa Indonesia dalam penilaian global PISA melorot, kualitas guru dan disparitas mutu penyebab utama&#8221; — <a href="https://rise.smeru.or.id/id/blog/skor-siswa-indonesia-dalam-penilaian-global-pisa-melorot-kualitas-guru-dan-disparitas-mutu">https://rise.smeru.or.id/id/blog/skor-siswa-indonesia-dalam-penilaian-global-pisa-melorot-kualitas-guru-dan-disparitas-mutu</a></li>



<li>Universitas Bimus, &#8220;Potret Kualitas Pendidikan di Indonesia: Tantangan &amp; Harapan&#8221; — <a href="https://bimus.ac.id/berita/potret-kualitas-pendidikan-di-indonesia-tantangan-harapan/">https://bimus.ac.id/berita/potret-kualitas-pendidikan-di-indonesia-tantangan-harapan/</a></li>



<li>New Indonesia, &#8220;Analisis Laporan JPPI 2025&#8221; — <a href="https://www.new-indonesia.org/2026/01/7188/analisis-laporan-jppi-2025/">https://www.new-indonesia.org/2026/01/7188/analisis-laporan-jppi-2025/</a></li>
</ol>



<p></p>



<p></p>



<p></p>', 'Terbit'),
('ART-4086', 'Tujuh Kisah, Satu Semangat yang Sama: Perjalanan Lulusan Sekolah Daya Setara 2025/2026', '7-lulusan-sekolah-daya-setara', 'kabar-sekolah-daya-setara', 'Artikel Sekolah Daya Setara', 'cerianak', '7 Agu 2026', 'https://acf.or.id/wp-content/uploads/2026/08/27.png', 'Sebuah langkah kecil hari ini akan menjadi lompatan besar di masa depan. Kalimat itu terasa pas untuk menggambarkan momen yang dirayakan Sekolah Daya Setara pada 19 Juli 2026 di PK...', '<p>Sebuah langkah kecil hari ini akan menjadi lompatan besar di masa depan. Kalimat itu terasa pas untuk menggambarkan momen yang dirayakan Sekolah Daya Setara pada 19 Juli 2026 di PKBM Daya Setara Lembang: pelepasan peserta didik Tahun Ajaran 2025/2026 yang telah berhasil menyelesaikan perjalanan belajarnya melalui jalur pendidikan kesetaraan Paket B dan Paket C.</p>



<p>Di balik setiap ijazah yang diraih, ada jalan berliku yang berbeda-beda. Beberapa harus berhenti sekolah karena keadaan ekonomi, beberapa lainnya memilih bekerja lebih dulu sebelum kembali ke bangku belajar, dan tak sedikit yang sempat kehilangan arah sebelum akhirnya menemukan kembali alasan untuk terus belajar. Berikut adalah tujuh kisah dari mereka yang telah membuktikan bahwa pendidikan tetap bisa diraih, kapan pun seseorang siap untuk kembali.</p>



<p><strong>Nizar Maulana Yusuf — Paket C, PKBM Rumah Quran</strong> Saat masih duduk di bangku SMA, Nizar harus berhenti sekolah karena kondisi ekonomi keluarganya mengharuskan ia turut mencari penghasilan. Ketika keadaan mulai memungkinkan, ia memutuskan melanjutkan pendidikan lewat Paket C agar memiliki bekal yang lebih kuat untuk meraih peluang kerja maupun studi lanjutan.</p>



<p><strong>Hamdan Hadiatna — Paket C, PKBM Lembang</strong> Hamdan sempat menghentikan pendidikannya karena memilih bekerja demi membantu memenuhi kebutuhan keluarga. Kini, sambil bekerja sebagai petugas kebersihan di sebuah sekolah, ia membuktikan bahwa kesibukan bekerja bukan penghalang untuk tetap menyelesaikan pendidikan.</p>



<p><strong>Fitria Agustina Putri Hermansyah — Paket B, PKBM Ngamprah</strong> Fitria sempat berhenti sekolah setelah keluarganya berpindah tempat tinggal, yang membuatnya kesulitan melanjutkan pendidikan formal. Melalui PKBM, ia mendapat kembali kesempatan untuk belajar hingga akhirnya menuntaskan Paket B.</p>



<p><strong>Muhamad Arya Dira Putera Suteja — Paket C, PKBM Ngamprah</strong> Arya harus menunda pendidikannya karena memilih bekerja sejak usia muda. Sebagai pegawai laundry, ia membagi waktunya antara pekerjaan dan belajar, hingga akhirnya berhasil menyelesaikan Paket C.</p>



<p><strong>Muhammad Arafah Fadillah — Paket C, PKBM Lembang</strong> Arafah pernah kehilangan semangat belajar setelah mengalami sejumlah perubahan dalam kondisi keluarganya. Dukungan orang-orang di sekitarnya membantunya bangkit kembali dan melanjutkan pendidikan lewat PKBM.</p>



<p><strong>April Liani — Paket C, PKBM Sukabumi</strong> April sempat berhenti sekolah karena harus mendampingi keluarganya dalam situasi yang sulit. Begitu ada kesempatan, ia memilih kembali belajar agar dapat membuka lebih banyak pilihan untuk masa depannya.</p>



<p><strong>Muhamad Akbar — Paket C, PKBM Lembang</strong> Akbar pernah menganggap sekolah bukan prioritas karena lebih fokus mencari pengalaman kerja. Seiring waktu, ia menyadari bahwa pendidikan tetap penting sebagai bekal pengembangan diri, sehingga memilih menuntaskan Paket C melalui PKBM.</p>



<p><strong>Satu Titik Awal yang Berbeda, Satu Garis Akhir yang Sama</strong></p>



<p>Ketujuh kisah ini menunjukkan bahwa jalan menuju pendidikan tidak selalu lurus. Ada yang harus berhenti karena ekonomi, ada yang menunda karena bekerja, dan ada yang sempat kehilangan arah sebelum menemukannya kembali. Namun semuanya bertemu di titik yang sama: keberanian untuk kembali belajar, dari mana pun mereka memulai.</p>



<p>Sekolah Daya Setara bangga menjadi bagian dari perjalanan ini. Semoga ilmu yang telah diperoleh menjadi bekal untuk meraih cita-cita, membuka lebih banyak peluang, serta memberi manfaat bagi keluarga, masyarakat, dan lingkungan sekitar.</p>



<p>Selamat dan sukses untuk seluruh lulusan Sekolah Daya Setara Tahun Ajaran 2025/2026. Teruslah melangkah dengan penuh keyakinan, karena masa depan yang cerah selalu dimulai dari keberanian untuk terus belajar.</p>



<p><em>Sekolah Daya Setara — Setara dalam Langkah, Berdaya dalam Karya.</em></p>', 'Terbit'),
('ART-4081', 'Sebuah Langkah Kecil Hari Ini, Lompatan Besar di Masa Depan: Selamat kepada Lulusan Sekolah Daya Setara 2025/2026', 'murid-sekolah-daya-setara-lulus', 'kabar-sekolah-daya-setara', 'Artikel Sekolah Daya Setara', 'cerianak', '7 Agu 2026', 'https://acf.or.id/wp-content/uploads/2026/08/25.png', 'Sebuah langkah kecil hari ini akan menjadi lompatan besar di masa depan. Kalimat itu terasa pas untuk menggambarkan momen yang dirayakan Sekolah Daya Setara pada 19 Juli 2026 di PK...', '<p>Sebuah langkah kecil hari ini akan menjadi lompatan besar di masa depan. Kalimat itu terasa pas untuk menggambarkan momen yang dirayakan Sekolah Daya Setara pada 19 Juli 2026 di PKBM Daya Setara Lembang: pelepasan peserta didik Tahun Ajaran 2025/2026 yang telah berhasil menyelesaikan perjalanan belajarnya melalui jalur pendidikan kesetaraan Paket B dan Paket C.</p>



<p>Bagi Sekolah Daya Setara, hari kelulusan bukan sekadar seremoni akhir tahun ajaran. Ia adalah penanda bahwa pendidikan yang setara dan terbuka bagi siapa saja, tanpa memandang latar belakang atau titik awal masing-masing, benar-benar bisa membawa seseorang sampai ke garis akhir yang selama ini mungkin terasa jauh.</p>



<figure class="wp-block-image size-full is-resized"><img loading="lazy" decoding="async" width="720" height="450" src="https://acf.or.id/wp-content/uploads/2026/08/26.png" alt="" class="wp-image-4083" style="width:500px" srcset="https://acf.or.id/wp-content/uploads/2026/08/26.png 720w, https://acf.or.id/wp-content/uploads/2026/08/26-480x300.png 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 720px, 100vw" /></figure>



<p><strong>Bukan Akhir, Melainkan Awal yang Baru</strong></p>



<p>Hari kelulusan sering dimaknai sebagai penutup sebuah babak. Namun bagi para lulusan Sekolah Daya Setara, hari ini lebih tepat dilihat sebagai titik awal untuk melangkah lebih jauh — membawa serta ilmu, pengalaman, dan semangat yang telah dibangun selama masa belajar, untuk kemudian memberi manfaat bagi keluarga, masyarakat, dan bangsa.</p>



<p>Perjalanan menuju hari ini tentu tidak selalu mudah. Pendidikan kesetaraan sering ditempuh oleh mereka yang harus membagi waktu antara belajar dan tanggung jawab lain dalam hidupnya. Karena itu, setiap kelulusan di jalur ini adalah bukti nyata bahwa kesempatan untuk meraih masa depan yang lebih baik terbuka bagi siapa saja yang mau terus berjuang dan belajar.</p>



<p><strong>Selamat kepada Para Lulusan</strong></p>



<p>Sekolah Daya Setara dengan bangga mengucapkan selamat kepada tujuh peserta didik yang telah menyelesaikan pendidikannya pada Tahun Ajaran 2025/2026:</p>



<ul class="wp-block-list">
<li>Nizar Maulana Yusuf (Paket C)</li>



<li>Hamdan Hadiatna (Paket C)</li>



<li>Fitria Agustina Putri Hermansyah (Paket B)</li>



<li>Muhamad Arya Dira Putera Suteja (Paket C)</li>



<li>Muhammad Arafah Fadillah (Paket C)</li>



<li>April Liani (Paket C)</li>



<li>Muhamad Akbar (Paket C)</li>
</ul>



<p>Kami bangga menjadi bagian dari perjalanan kalian. Semoga ilmu yang telah diperoleh menjadi bekal untuk meraih cita-cita, membuka lebih banyak peluang, serta memberikan manfaat bagi keluarga, masyarakat, dan lingkungan sekitar.</p>



<p><strong>Teruslah Melangkah</strong></p>



<p>Kelulusan ini menjadi pengingat bahwa masa depan yang cerah selalu dimulai dari keberanian untuk terus belajar, kapan pun dan dari titik mana pun seseorang memulai. Teruslah bermimpi, belajar, dan berkarya — karena setiap pencapaian, sekecil apa pun awalnya, adalah bukti bahwa kesempatan itu nyata bagi siapa saja yang mau berjuang.</p>



<p>Selamat dan sukses untuk seluruh lulusan Sekolah Daya Setara Tahun Ajaran 2025/2026.</p>



<p><em>Sekolah Daya Setara — Setara dalam Langkah, Berdaya dalam Karya</em></p>



<p></p>



<p></p>', 'Terbit'),
('ART-4077', 'Belajar dari Spider-Man: Brand New Day soal Tanggung Jawab, Guru, dan Kesetaraan dalam Pendidikan', 'belajar-dari-spider-man', 'artikel-pendidikan', 'Artikel Pendidikan', 'cerianak', '5 Agu 2026', 'https://acf.or.id/wp-content/uploads/2026/08/24.png', 'Spider-Man: Brand New Day baru saja tayang di bioskop akhir Juli lalu, dan seperti biasa, dunia maya langsung ramai membahasnya. Kali ini ceritanya soal Peter Parker yang tetap men...', '<p>Spider-Man: Brand New Day baru saja tayang di bioskop akhir Juli lalu, dan seperti biasa, dunia maya langsung ramai membahasnya. Kali ini ceritanya soal Peter Parker yang tetap menjalankan tugasnya sebagai Spider-Man, bahkan setelah dunia di sekitarnya melupakannya. Sekilas ini cuma cerita superhero, tapi kalau ditarik lebih dalam, ada beberapa pelajaran yang relevan banget dengan dunia pendidikan sehari-hari.</p>



<p><strong>Tanggung Jawab yang Tidak Datang Bersama Kostum</strong></p>



<p>Kalimat paling melekat dari semesta Spider-Man selalu sama: kekuatan besar datang bersama tanggung jawab besar. Tapi tanggung jawab sebenarnya bukan sesuatu yang otomatis muncul begitu saja saat seseorang punya &#8220;kekuatan&#8221; atau kesempatan lebih besar — termasuk pada anak-anak.</p>



<p>Tanggung jawab pada anak biasanya tumbuh dari hal-hal kecil: mengerjakan tugas tanpa harus diingatkan berkali-kali, atau berani mengakui kesalahan sebelum ketahuan orang lain. Yang membuat kebiasaan ini menetap bukan hanya kemauan anak itu sendiri, tapi juga ruang yang diberikan orang dewasa di sekitarnya untuk mencoba, salah, lalu belajar lagi — bukan sekadar dimarahi setiap kali keliru.</p>



<p><strong>Pahlawan yang Bekerja Tanpa Sorotan</strong></p>



<p>Salah satu detail yang cukup menyentuh dari film ini adalah bagaimana Peter kehilangan jejaknya sendiri di ingatan orang-orang yang pernah dekat dengannya — dunia masih mengenal Spider-Man, tapi tidak lagi mengenal Peter Parker. Meski begitu, ia tetap menjalankan perannya sebagai Spider-Man. Tidak ada tepuk tangan, tidak ada pengakuan instan, tapi ia tetap melanjutkan.</p>



<p>Kalau dipikir-pikir, ini menggambarkan cukup banyak realitas keseharian guru. Datang lebih pagi dari muridnya, menyiapkan materi hingga larut malam, menghadapi murid yang sedang tidak dalam mood terbaiknya, sampai berhadapan dengan sistem yang kadang melelahkan sebelum sempat mulai mengajar — semua ini berjalan tanpa banyak sorotan.</p>



<p>Bedanya dengan superhero di layar lebar, guru tidak punya kekuatan super untuk menyelesaikan semuanya secara instan. Yang mereka miliki hanyalah kesabaran yang harus terus &#8220;diisi ulang&#8221; setiap hari, dan itu jauh lebih berat kalau dijalani sendirian tanpa dukungan yang memadai.</p>



<p><strong>Villain yang Tidak Selalu Terlihat</strong></p>



<p>Dalam semesta superhero, ancaman biasanya jelas terlihat: ada wujud, ada nama, ada motif. Tapi dalam kehidupan nyata anak-anak dan remaja, &#8220;villain&#8221; mereka sering kali jauh lebih halus: rasa malas yang datang tepat saat waktunya belajar, tekanan sosial dari circle pertemanan, atau rasa minder karena merasa berbeda dari teman-teman sebayanya.</p>



<p>Villain semacam ini tidak bisa dikalahkan dengan satu pukulan heroik. Yang dibutuhkan justru ruang belajar yang aman, tempat anak tidak perlu menghadapi tekanan-tekanan itu sendirian, apa pun latar belakang atau titik awal mereka.</p>



<p><strong>Satu Benang Merah: Semua Orang Berhak atas Awal yang Baru</strong></p>



<p>Ketiga hal ini — tanggung jawab, apresiasi terhadap yang bekerja tanpa sorotan, dan ruang aman untuk belajar — sebenarnya bermuara pada satu semangat yang sama dengan judul filmnya sendiri: setiap orang berhak mendapatkan kesempatan untuk memulai dari awal, kapan pun mereka siap.</p>



<p>Di ACF Eduhub, semangat ini coba diterjemahkan lewat program-program yang berjalan setiap hari: <a href="https://acf.or.id/sekolah-juara/">Sekolah Juara</a> yang melatih tanggung jawab dan karakter anak sejak dini, <a href="https://guruverse.id">Guruverse.id</a> yang hadir sebagai ruang bagi guru untuk terus berkembang dan tidak berjuang sendirian, serta <a href="https://acf.or.id/sekolah-daya-setara">Sekolah Daya Setara</a> yang membuka akses belajar yang aman dan setara bagi anak-anak dari berbagai latar belakang.</p>



<p>Tidak semua orang akan menjadi superhero. Tapi setiap orang, entah itu murid, guru, atau siapa pun yang terlibat dalam proses belajar, berhak mendapatkan kesempatan untuk terus bertumbuh — brand new day mereka masing-masing.</p>



<hr class="wp-block-separator has-alpha-channel-opacity"/>



<h3 class="wp-block-heading">Sumber</h3>



<ol class="wp-block-list">
<li>Marvel.com, &#8220;Spider-Man: Brand New Day (Movie, 2026)&#8221; — <a href="https://www.marvel.com/movies/spider-man-brand-new-day">https://www.marvel.com/movies/spider-man-brand-new-day</a></li>



<li>Rotten Tomatoes, &#8220;Spider-Man: Brand New Day: Release Date, Cast, Trailers &amp; More&#8221; — <a href="https://editorial.rottentomatoes.com/article/everything-we-know-about-spider-man-brand-new-day/">https://editorial.rottentomatoes.com/article/everything-we-know-about-spider-man-brand-new-day/</a></li>
</ol>



<p></p>



<p></p>



<p></p>', 'Terbit'),
('ART-4072', '10 Istilah Pendidikan yang Berubah Lewat Permendikdasmen 2026: Apa Maknanya untuk Sekolah Kita?', 'istilah-pendidikan-di-indonesia-2026', 'artikel-pendidikan', 'Artikel Pendidikan', 'cerianak', '31 Jul 2026', 'https://acf.or.id/wp-content/uploads/2026/07/23-1.png', 'Awal tahun ini, Kementerian Pendidikan Dasar dan Menengah (Kemendikdasmen) menerbitkan serangkaian Peraturan Menteri Pendidikan Dasar dan Menengah (Permendikdasmen) Nomor 1, 3, dan...', '<p>Awal tahun ini, Kementerian Pendidikan Dasar dan Menengah (Kemendikdasmen) menerbitkan serangkaian Peraturan Menteri Pendidikan Dasar dan Menengah (Permendikdasmen) Nomor 1, 3, dan 6 Tahun 2026, menggantikan Permendikbudristek Nomor 16 Tahun 2022 yang selama ini menjadi rujukan. Perubahan ini membawa dampak yang lebih dalam dari sekadar administrasi: sepuluh istilah dasar yang selama ini akrab digunakan di dunia pendidikan ikut bergeser maknanya.</p>



<p>Perubahan istilah ini bukan sekadar urusan tata bahasa kebijakan. Di baliknya ada pergeseran cara pandang terhadap anak, guru, dan sekolah, menuju pendekatan yang lebih humanis dan berpusat pada murid.</p>



<p><strong>Dari Peserta Didik Menjadi Murid</strong></p>



<p>Istilah &#8220;peserta didik&#8221; kini disempurnakan menjadi &#8220;murid&#8221;. Perubahan ini menegaskan bahwa anak adalah subjek aktif yang mengalami, memilih, dan bertumbuh melalui proses pendidikan, bukan sekadar penerima layanan administratif. Sejalan dengan itu, &#8220;Kegiatan Belajar Mengajar&#8221; berubah menjadi &#8220;Pengalaman Belajar&#8221;, menggeser fokus dari apa yang dilakukan guru ke apa yang benar-benar dialami dan dimaknai murid.</p>



<p><strong>Proses yang Memuliakan, Hasil yang Bertumbuh</strong></p>



<p>&#8220;Proses Pembelajaran&#8221; kini disebut &#8220;Proses Memuliakan Murid&#8221;, sebuah istilah yang menegaskan bahwa pembelajaran harus menjaga martabat anak dan bebas dari segala bentuk kekerasan, baik fisik, verbal, psikologis, maupun struktural. Sementara itu, &#8220;Hasil Belajar&#8221; berubah menjadi &#8220;Perkembangan Murid&#8221;, menandai pergeseran fokus dari capaian akhir semata ke progres masing-masing anak.</p>



<p><strong>Menilai untuk Memahami, Mendisiplinkan tanpa Menghukum</strong></p>



<p>Dua istilah lain yang berubah cukup signifikan adalah &#8220;Penilaian&#8221; menjadi &#8220;Asesmen&#8221;, di mana evaluasi dipahami sebagai alat untuk memahami dan membantu proses belajar murid, bukan alat untuk menghakimi. Perubahan yang tidak kalah penting adalah &#8220;Hukuman&#8221; menjadi &#8220;Disiplin Positif&#8221; — pendekatan kedisiplinan yang diarahkan pada pembentukan tanggung jawab dan kesadaran diri anak, bukan sekadar pemberian sanksi ketika ia melakukan kesalahan.</p>



<p><strong>Sekolah sebagai Budaya, Guru sebagai Fasilitator</strong></p>



<p>&#8220;Lingkungan Sekolah&#8221; kini disebut &#8220;Budaya Sekolah Aman dan Nyaman&#8221;, memperluas makna sekolah dari sekadar ruang fisik menjadi konstruksi budaya yang terdiri dari nilai, relasi, dan rasa aman secara psikologis bagi semua orang di dalamnya. Sejalan dengan itu, &#8220;Pengajaran&#8221; berubah menjadi &#8220;Fasilitasi Belajar&#8221; — menegaskan peran guru bukan lagi sebagai pusat pengetahuan, melainkan pendamping yang menuntun murid menemukan pengetahuannya sendiri.</p>



<p><strong>Kurikulum yang Hidup, Partisipasi yang Meluas</strong></p>



<p>Dua istilah terakhir melengkapi pergeseran ini. &#8220;Kurikulum&#8221; tidak lagi dipahami sekadar sebagai dokumen, melainkan &#8220;Kurikulum sebagai Pengalaman Hidup&#8221; yang harus terwujud dalam praktik keseharian sekolah. Sementara &#8220;Pelibatan Orang Tua&#8221; diperluas menjadi &#8220;Partisipasi Semesta Pendidikan Bermutu&#8221;, yang mengajak tidak hanya orang tua, tetapi juga masyarakat dan dunia usaha untuk turut menjadi mitra dalam membangun ekosistem pendidikan yang berkualitas.</p>



<p><strong>Menuju Praktik, Bukan Sekadar Istilah</strong></p>



<p>Pergeseran sepuluh istilah ini menggambarkan arah kebijakan pendidikan nasional yang semakin humanis dan berpusat pada murid. Tantangan sesungguhnya kini ada pada bagaimana nilai-nilai di balik istilah baru ini benar-benar hidup dalam praktik sehari-hari di ruang kelas, bukan berhenti sebagai kata-kata baru di atas kertas kebijakan.</p>



<p>ACF Eduhub, lewat<a href="https://acf.or.id/sekolah-juara/"> Sekolah Juara</a> dan<a href="https://acf.or.id/sekolah-daya-setara/"> Sekolah Daya Setara</a>, turut menyambut arah perubahan ini sebagai langkah maju bagi dunia pendidikan Indonesia.</p>



<hr class="wp-block-separator has-alpha-channel-opacity"/>



<h3 class="wp-block-heading">Sumber</h3>



<ol class="wp-block-list">
<li>Tribunnews.com, &#8220;Kenali 10 Perubahan Istilah dalam Dunia Pendidikan Menurut Permendikdasmen 2026, Ini Daftarnya&#8221; — <a href="https://www.tribunnews.com/pendidikan/7851917/kenali-10-perubahan-istilah-dalam-dunia-pendidikan-menurut-permendikdasmen-2026-ini-daftarnya">https://www.tribunnews.com/pendidikan/7851917/kenali-10-perubahan-istilah-dalam-dunia-pendidikan-menurut-permendikdasmen-2026-ini-daftarnya</a></li>



<li>Tribunsumsel.com, &#8220;Peserta Didik Menjadi Murid, 10 Perubahan Istilah Pendidikan Pasca Permendikdasmen No 1-6 Tahun 2026&#8221; — <a href="https://sumsel.tribunnews.com/lifestyle/1008165/peserta-didik-menjadi-murid-10-perubahan-istilah-pendidikan-pasca-permendikdasmen-no-1-6-tahun-2026">https://sumsel.tribunnews.com/lifestyle/1008165/peserta-didik-menjadi-murid-10-perubahan-istilah-pendidikan-pasca-permendikdasmen-no-1-6-tahun-2026</a></li>



<li>BBPMP Jawa Tengah (Kemendikdasmen), &#8220;Permendikdasmen Nomor 1 Tahun 2026: Paradigma Baru Standar Proses Pembelajaran&#8221; — <a href="https://bbpmpjateng.kemendikdasmen.go.id/permendikdasmen-nomor-1-tahun-2026-paradigma-baru-standar-proses-pembelajaran/">https://bbpmpjateng.kemendikdasmen.go.id/permendikdasmen-nomor-1-tahun-2026-paradigma-baru-standar-proses-pembelajaran/</a></li>



<li>MIN 4 Tebo (Kemenag), &#8220;Perubahan Paradigma: Mengenal Istilah Baru dalam Dunia Pendidikan Pasca Terbitnya Permendikdasmen 2026&#8221; — <a href="https://min4tebo.mdrsh.id/news/58899/perubahan-paradigma-mengenal-istilah-baru-dalam-dunia-pendidikan-pasca-terbitnya-permendikdasmen-2026.html">https://min4tebo.mdrsh.id/news/58899/perubahan-paradigma-mengenal-istilah-baru-dalam-dunia-pendidikan-pasca-terbitnya-permendikdasmen-2026.html</a></li>



<li>Melintas.id, &#8220;Cermati Perubahan dalam Istilah Pendidikan Pasca terbitnya Permendikdasmen Nomor 1-6 Tahun 2026&#8221; — <a href="https://www.melintas.id/ragam/347111126/cermati-perubahan-dalam-istilah-pendidikan-pasca-terbitnya-permendikdasmen-nomor-1-6-tahun-2026">https://www.melintas.id/ragam/347111126/cermati-perubahan-dalam-istilah-pendidikan-pasca-terbitnya-permendikdasmen-nomor-1-6-tahun-2026</a></li>
</ol>



<p></p>



<p></p>



<p></p>', 'Terbit'),
('ART-4068', 'Ketika Anak Kehilangan Orang Tua Secara Mendadak: Apa yang Perlu Kita Pahami dan Lakukan', 'ketika-anak-kehilangan-orang-tua-secara-mendadak-apa-yang-perlu-kita-pahami-dan-lakukan', 'parenting', 'Parenting', 'cerianak', '28 Jul 2026', 'https://acf.or.id/wp-content/uploads/2026/07/22.png', 'Belum lama ini, publik dikejutkan oleh sebuah video yang menunjukkan seorang anak menangis histeris di samping jenazah ayahnya. Sang ayah diduga mencuri seekor ayam, lalu menjadi k...', '<p>Belum lama ini, publik dikejutkan oleh sebuah video yang menunjukkan seorang anak menangis histeris di samping jenazah ayahnya. Sang ayah diduga mencuri seekor ayam, lalu menjadi korban main hakim sendiri oleh massa. Video itu menyebar luas, memicu simpati sekaligus perdebatan. Namun di balik viralnya momen tersebut, ada satu pertanyaan yang jarang dibahas secara serius: apa yang sebenarnya sedang dialami anak itu, dan siapa yang seharusnya hadir untuknya setelah kamera berhenti merekam dan tagar berhenti tren.</p>



<p>Sebagai lembaga yang bergerak di bidang pendidikan anak, ACF Eduhub melihat kejadian ini bukan sekadar berita yang lewat, tapi pengingat penting tentang dua hal: bagaimana kita mendampingi anak yang mengalami kehilangan traumatis, dan bagaimana mencegah tragedi yang menciptakan kehilangan seperti ini.</p>



<p><strong>Kehilangan yang Berbeda dari Kedukaan Biasa</strong></p>



<p>Kehilangan orang tua adalah salah satu pengalaman paling berat yang bisa dialami seorang anak, dan cara kehilangan itu terjadi sangat menentukan bagaimana dampaknya akan dibawa. Ketika seorang anak kehilangan orang tuanya secara mendadak dan penuh kekerasan, ia tidak hanya berduka — ia juga berpotensi mengalami trauma yang memengaruhi rasa aman terhadap dunia di sekitarnya.</p>



<p>Anak-anak, terutama di usia sekolah dasar, sering belum memiliki kosakata emosi yang cukup untuk menjelaskan apa yang mereka rasakan. Trauma pada usia ini biasanya tidak muncul lewat kata-kata, melainkan lewat perubahan perilaku: sulit tidur, mudah takut, menarik diri dari teman-temannya, atau justru terlihat tenang secara mengkhawatirkan karena sedang menahan banyak hal sendirian.</p>



<p><strong>Dukungan yang Dibutuhkan Setelah Sorotan Media Meredup</strong></p>



<p>Ironisnya, momen paling rentan bagi anak seperti ini sering terjadi setelah perhatian publik mereda. Saat video berhenti dibagikan dan tagar tidak lagi tren, anak tersebut tetap harus menjalani hari-harinya tanpa satu orang tuanya. Dukungan yang dibutuhkan bukan simpati sesaat, melainkan pendampingan psikologis yang konsisten dan berjangka panjang.</p>



<p>Sekolah dan lingkungan terdekat anak memainkan peran besar di sini. Beberapa hal yang bisa dilakukan antara lain: memastikan anak tidak terus-menerus terpapar ulang video atau komentar tentang kejadian yang menimpanya, menjaga rutinitas hariannya tetap stabil sebisa mungkin, serta menyediakan ruang aman untuk bicara ketika ia siap — tanpa memaksanya untuk &#8220;membuka diri&#8221; lebih cepat dari kesiapannya.</p>



<p><strong>Akar Masalah yang Juga Perlu Direnungkan</strong></p>



<p>Di luar aspek psikologis anak, kejadian ini juga menyingkap persoalan lain yang tak kalah penting: main hakim sendiri yang berujung pada hilangnya nyawa. Ketika kemarahan kolektif diselesaikan dengan kekerasan alih-alih jalur hukum, yang menanggung akibat paling panjang justru bukan pelaku, melainkan keluarga yang ditinggalkan — dalam kasus ini, seorang anak yang harus tumbuh tanpa ayahnya.</p>



<p>Mencegah tragedi serupa terulang tidak bisa hanya mengandalkan penegakan hukum semata. Dibutuhkan juga upaya jangka panjang menanamkan empati dan kesadaran untuk menyelesaikan masalah secara adil sejak usia dini — sesuatu yang menjadi bagian dari pendidikan karakter anak.</p>



<p><strong>Peran Pendidikan dalam Memutus Rantai Ini</strong></p>



<p>ACF Eduhub percaya bahwa pendidikan karakter bukan sekadar mata pelajaran tambahan, melainkan fondasi untuk mencegah kekerasan sosial di masa depan. Anak-anak yang dibiasakan berempati, memahami konsekuensi tindakan, dan percaya pada jalur hukum yang adil akan tumbuh menjadi bagian dari masyarakat yang lebih mampu menahan diri dari amarah kolektif yang merusak.</p>



<p>Melindungi anak tidak berhenti pada memastikan mereka aman secara fisik. Melindungi anak juga berarti menjaga agar orang tua mereka tetap ada untuk mendampingi mereka tumbuh — dan itu adalah tanggung jawab bersama, bukan hanya tanggung jawab satu pihak.</p>



<p><em>Kalau Anda atau anak di sekitar Anda membutuhkan pendampingan setelah mengalami kehilangan yang traumatis, jangan ragu untuk mencari bantuan dari psikolog anak atau konselor terdekat.</em></p>



<p></p>



<p></p>



<p></p>', 'Terbit'),
('ART-4064', 'Hari Anak Nasional 2026: Saatnya Pendidikan Jadi Rumah Kedua yang Aman bagi Anak Indonesia', 'hari-anak-nasional-2026', 'artikel-pendidikan', 'Artikel Pendidikan', 'cerianak', '21 Jul 2026', 'https://acf.or.id/wp-content/uploads/2026/07/21.png', 'Setiap tanggal 23 Juli, Indonesia memperingati Hari Anak Nasional — momen untuk mengingat kembali bahwa anak bukan hanya generasi penerus bangsa, tetapi individu yang punya hak pen...', '<p>Setiap tanggal 23 Juli, Indonesia memperingati Hari Anak Nasional — momen untuk mengingat kembali bahwa anak bukan hanya generasi penerus bangsa, tetapi individu yang punya hak penuh untuk dicintai, dilindungi, dan diberi kesempatan tumbuh. Tahun ini, peringatan HAN memasuki usianya yang ke-42 dengan tema &#8220;Sayang Anak, Lindungi dan Bangun Masa Depan&#8221;, yang menegaskan tiga pesan utama: kasih sayang, perlindungan dari kekerasan, dan investasi bagi masa depan anak.</p>



<p>Bagi ACF Eduhub, tema ini terasa sangat dekat dengan misi yang selama ini dijalankan. Sebagai lembaga pendidikan sosial, ACF Eduhub percaya bahwa sekolah seharusnya menjadi ruang yang tidak kalah hangat dari rumah — tempat anak merasa disayangi sekaligus diberi bekal untuk masa depan.</p>



<p><strong>Kasih Sayang yang Diwujudkan lewat Pendidikan Berkarakter</strong></p>



<p>Melalui Sekolah Juara, ACF Eduhub menghadirkan pendidikan formal dengan Kurikulum Langit yang menyeimbangkan pengembangan akademik, non-akademik, dan kecintaan terhadap Al-Qur&#8217;an. Kasih sayang di sini diwujudkan bukan hanya lewat kata-kata, tetapi lewat pengasuhan positif dan pembelajaran holistik yang didampingi tenaga pengajar profesional — sejalan dengan pesan HAN 2026 bahwa kasih sayang perlu diwujudkan lewat komunikasi yang baik dan lingkungan belajar yang mendukung tumbuh kembang anak.</p>



<p><strong>Perlindungan lewat Lingkungan Bebas Kekerasan</strong></p>



<p>Salah satu subtema resmi HAN 2026, &#8220;Lindungi Teman: Berbeda Itu Biasa, Berteman Itu Luar Biasa, Setara Tanpa Kekerasan&#8221;, menggarisbawahi pentingnya lingkungan belajar yang aman dari perundungan. Ini pula yang menjadi semangat Sekolah Daya Setara — layanan pendidikan kesetaraan dengan kurikulum nasional, keterampilan vokasi, ijazah resmi, hingga homeschooling SMP berbasis online yang secara eksplisit dirancang sebagai lingkungan aman dan zero bully.</p>



<p>Bagi anak-anak yang selama ini kesulitan mengakses pendidikan formal karena berbagai keterbatasan, kehadiran jalur pendidikan yang setara sekaligus aman menjadi bentuk perlindungan nyata — bukan hanya dari kekerasan fisik, tapi juga dari rasa terpinggirkan.</p>



<p><strong>Membangun Masa Depan lewat Guru yang Berdaya</strong></p>



<p>Pesan ketiga dari tema HAN 2026 adalah investasi masa depan anak, dan ACF Eduhub meyakini bahwa investasi itu dimulai dari guru. Lewat Guruverse.ID, sebuah Learning &amp; Teaching Management System (LTMS), ACF Eduhub membekali para pendidik dengan modul, pelatihan, dan komunitas untuk terus berkembang secara pedagogik, profesional, maupun personal. Guru yang kompeten dan berdaya adalah lapisan pertama perlindungan bagi anak di ruang kelas, sekaligus penentu kualitas masa depan yang akan mereka bangun bersama murid-muridnya.</p>



<p><strong>Momentum untuk Semua Pihak</strong></p>



<p>Hari Anak Nasional bukan hanya seremoni tahunan milik pemerintah atau sekolah. Subtema HAN 2026 juga mengajak anak-anak membayangkan diri mereka sebagai pemimpin Indonesia di tahun 2045 — sebuah pengingat bahwa investasi pendidikan hari ini akan menentukan wajah bangsa satu generasi ke depan.</p>



<p>ACF Eduhub mengajak seluruh elemen masyarakat — orang tua, sekolah, komunitas, hingga pembuat kebijakan — untuk menjadikan momentum HAN 2026 sebagai titik tolak memperkuat komitmen bersama: menyayangi anak dengan tulus, melindungi mereka dari segala bentuk kekerasan, dan membangun masa depan lewat pendidikan yang berkarakter dan setara untuk semua.</p>



<p><em>Selamat Hari Anak Nasional 2026. Sayang anak, sayang Indonesia.</em></p>



<p><strong>Sumber:</strong></p>



<ol class="wp-block-list">
<li>Kementerian Pemberdayaan Perempuan dan Perlindungan Anak (Kemen PPPA), <em>Pedoman Hari Anak Nasional ke-42 Tahun 2026</em> — kemenpppa.go.id</li>



<li>detikNews, &#8220;Tema dan Logo Resmi Hari Anak Nasional 2026: Makna dan Filosofi&#8221; — <a href="https://news.detik.com/berita/d-8567099/tema-dan-logo-resmi-hari-anak-nasional-2026-makna-dan-filosofi">https://news.detik.com/berita/d-8567099/tema-dan-logo-resmi-hari-anak-nasional-2026-makna-dan-filosofi</a></li>



<li>RRI.co.id, &#8220;Kemen PPPA Rilis Tema Resmi Hari Anak Nasional 2026&#8221; — <a href="https://rri.co.id/banjarmasin/info-kementerian/2583131/kemen-pppa-rilis-tema-resmi-hari-anak-nasional-2026">https://rri.co.id/banjarmasin/info-kementerian/2583131/kemen-pppa-rilis-tema-resmi-hari-anak-nasional-2026</a></li>



<li>Haibunda, &#8220;Pedoman Hari Anak Nasional 2026: Jadwal, Acara, Tema, hingga Panduan Lengkap&#8221; — <a href="https://www.haibunda.com/parenting/20260715094859-61-394629/pedoman-hari-anak-nasional-2026-jadwal-acara-tema-hingga-panduan-lengkap">https://www.haibunda.com/parenting/20260715094859-61-394629/pedoman-hari-anak-nasional-2026-jadwal-acara-tema-hingga-panduan-lengkap</a></li>
</ol>



<p></p>



<p></p>



<p></p>', 'Terbit'),
('ART-4058', 'Aturan Baru MPLS 2026: Lima Hari, Gratis, dan Bebas Perpeloncoan', 'aturan-baru-mpls-2026-lima-hari-gratis-dan-bebas-perpeloncoan', 'artikel-pendidikan', 'Artikel Pendidikan', 'cerianak', '16 Jul 2026', 'https://acf.or.id/wp-content/uploads/2026/07/19.png', 'Tahun ajaran baru 2026/2027 membawa angin segar bagi dunia pendidikan Indonesia. Kementerian Pendidikan Dasar dan Menengah (Kemendikdasmen) resmi menerbitkan aturan baru mengenai M...', '<p>Tahun ajaran baru 2026/2027 membawa angin segar bagi dunia pendidikan Indonesia. Kementerian Pendidikan Dasar dan Menengah (Kemendikdasmen) resmi menerbitkan aturan baru mengenai Masa Pengenalan Lingkungan Sekolah (MPLS) melalui <strong>Peraturan Menteri Pendidikan Dasar dan Menengah (Permendikdasmen) Nomor 12 Tahun 2026</strong>. Aturan ini menggantikan regulasi lama yang sudah berlaku sejak tahun 2016, dengan semangat menciptakan MPLS yang lebih ramah, aman, dan menyenangkan bagi peserta didik baru.</p>



<h2 class="wp-block-heading">Apa Itu MPLS?</h2>



<p>MPLS adalah rangkaian kegiatan pembuka bagi siswa baru di awal tahun ajaran. Tujuannya bukan sekadar seremonial, melainkan membantu siswa mengenal lingkungan sekolah, guru, teman-teman baru, kurikulum, hingga budaya sekolah, sehingga mereka bisa beradaptasi dan merasa nyaman sejak hari pertama masuk sekolah.</p>



<h2 class="wp-block-heading">Kapan MPLS 2026 Dilaksanakan?</h2>



<p>Tahun ajaran 2026/2027 dimulai serentak pada <strong>Senin, 13 Juli 2026</strong> di sebagian besar wilayah Indonesia. Dengan demikian, MPLS diperkirakan berlangsung pada <strong>13–17 Juli 2026</strong>, meski jadwal ini dapat menyesuaikan kalender pendidikan di masing-masing daerah atau satuan pendidikan.</p>



<h2 class="wp-block-heading">Poin-Poin Penting Aturan Baru</h2>



<h3 class="wp-block-heading">1. Durasi Bertambah Jadi 5 Hari</h3>



<p>Salah satu perubahan paling mencolok adalah durasi pelaksanaan yang bertambah dari tiga hari menjadi <strong>lima hari</strong>, dilaksanakan pada minggu pertama awal tahun ajaran dan selama jam pelajaran sekolah—tidak boleh dilakukan di luar jam sekolah atau malam hari.</p>



<h3 class="wp-block-heading">2. Gratis, Tanpa Pungutan Biaya</h3>



<p>MPLS wajib diselenggarakan tanpa memungut biaya apa pun dari siswa baru maupun orang tua/wali murid.</p>



<h3 class="wp-block-heading">3. Bebas Perpeloncoan dan Kekerasan</h3>



<p>Ini menjadi jantung dari aturan baru ini. Kemendikdasmen secara tegas melarang:</p>



<ul class="wp-block-list">
<li>Perpeloncoan, perundungan, dan segala bentuk kekerasan fisik maupun verbal</li>



<li>Pungutan biaya dalam bentuk apa pun</li>



<li>Aktivitas yang tidak relevan dengan tujuan dan materi MPLS</li>



<li>Atribut yang tidak edukatif atau tidak berkaitan dengan kegiatan MPLS</li>



<li>Pelibatan alumni sebagai penyelenggara kegiatan</li>
</ul>



<h3 class="wp-block-heading">4. Rincian Kegiatan per Hari</h3>



<p>Berdasarkan buku panduan MPLS Ramah, rangkaian kegiatan selama lima hari kurang lebih sebagai berikut:</p>



<ul class="wp-block-list">
<li><strong>Hari 1:</strong> Pengenalan sekolah, guru, teman, dan upacara pembukaan</li>



<li><strong>Hari 2:</strong> Penguatan karakter, budaya sekolah, dan aktivitas kebersamaan</li>



<li><strong>Hari 3:</strong> Literasi, numerasi, asesmen awal, dan pengenalan potensi diri</li>



<li><strong>Hari 4:</strong> Edukasi kesehatan, keamanan digital, dan perlindungan diri</li>



<li><strong>Hari 5:</strong> Pengenalan ekstrakurikuler, unjuk bakat, refleksi, dan penutupan</li>
</ul>



<h3 class="wp-block-heading">5. Materi Wajib dan Materi Pilihan</h3>



<p>Materi utama yang wajib diberikan meliputi Gerakan Tujuh Kebiasaan Anak Indonesia Hebat, Pagi Ceria, sopan santun bermedia sosial, serta budaya Senyum, Salam, Sapa, Sopan, dan Santun (5S). Sekolah juga dapat menambahkan materi pilihan sesuai kebutuhan, seperti edukasi NAPZA (narkotika, psikotropika, dan zat adiktif lainnya) dan antikorupsi.</p>



<h3 class="wp-block-heading">6. Keterlibatan Siswa Senior Diperketat</h3>



<p>Murid senior di jenjang SMP, SMA, atau SMK hanya boleh dilibatkan sebagai pendamping jika panitia guru mengalami keterbatasan jumlah. Itu pun harus memenuhi syarat ketat, seperti merupakan pengurus OSIS, MPK, atau ekstrakurikuler, atau memiliki prestasi dan kemampuan interpersonal yang baik.</p>



<h3 class="wp-block-heading">7. Sosialisasi ke Orang Tua</h3>



<p>Sekolah wajib mensosialisasikan program, materi, jadwal, larangan, hingga mekanisme pengaduan MPLS kepada orang tua atau wali murid, paling lambat lima hari kerja sebelum kegiatan dimulai.</p>



<figure class="wp-block-image size-full is-resized"><img loading="lazy" decoding="async" width="720" height="450" src="https://acf.or.id/wp-content/uploads/2026/07/20.png" alt="" class="wp-image-4060" style="width:520px" srcset="https://acf.or.id/wp-content/uploads/2026/07/20.png 720w, https://acf.or.id/wp-content/uploads/2026/07/20-480x300.png 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 720px, 100vw" /></figure>



<p></p>



<h2 class="wp-block-heading">Sanksi Bagi yang Melanggar</h2>



<p>Kemendikdasmen tidak main-main dalam menegakkan aturan ini. Kegiatan MPLS yang melanggar ketentuan wajib dihentikan oleh Kementerian atau Dinas Pendidikan setempat. Panitia yang terbukti melanggar dapat dikenai sanksi bertingkat, mulai dari:</p>



<ul class="wp-block-list">
<li>Teguran tertulis</li>



<li>Penundaan atau pengurangan hak</li>



<li>Pembebasan tugas</li>



<li>Pemberhentian sementara atau tetap dari jabatan</li>
</ul>



<h2 class="wp-block-heading">Penutup</h2>



<p>Dengan hadirnya Permendikdasmen Nomor 12 Tahun 2026, MPLS diharapkan tak lagi menjadi ajang senioritas atau perpeloncoan, melainkan benar-benar menjadi fondasi awal yang aman, inklusif, dan menyenangkan bagi tumbuh kembang siswa baru. Orang tua dan siswa disarankan untuk selalu mengecek informasi jadwal dan ketentuan MPLS resmi dari sekolah masing-masing, karena pelaksanaannya bisa sedikit berbeda di tiap daerah.</p>



<p><em>Sumber: Peraturan Menteri Pendidikan Dasar dan Menengah Nomor 12 Tahun 2026 tentang Masa Pengenalan Lingkungan Sekolah (MPLS)</em></p>



<p></p>



<p></p>



<p></p>', 'Terbit'),
('ART-4053', 'Haflah Tahfidz Qur’an SD Persa Juara Medan', 'haflah-tahfidz-quran-sd-persa-juara-medan', 'kabar-sekolah-juara', 'Artikel Sekolah Juara', 'cerianak', '3 Jul 2026', 'https://acf.or.id/wp-content/uploads/2026/07/18.png', 'Senin, 15 Juni 2026 sebanyak 61 orang siswa siswi SD Persa Juara Medan diwisuda Quran pada acara Haflah Tahfidz Quran di gedung BGGTK Sumut. Acara ini di buka dengan kata sambutan ...', '<p>Senin, 15 Juni 2026 sebanyak 61 orang siswa siswi SD Persa Juara Medan diwisuda Quran pada acara Haflah Tahfidz Quran di gedung BGGTK Sumut.</p>



<p>Acara ini di buka dengan kata sambutan oleh Ibu Sri Budiarti S.S sebagai kepala sekolah SD Persa Juara Medan memberikan penguatan tentang Al Quran. Selanjutnya penampilan parade juz 30 dan 29 tasmi&#8217; akbar yang di bacakan setiap siswa siswi masing masing satu atau dua ayat.</p>



<p>Satu persatu siswa siswi di panggil untuk maju ke depan diberikan sertifikat tahfidz dan mahkota oleh Ibu Sri Budiarti, sekaligus dibacakan nama kedua orang tua dan jumlah hafalannya. Ada yang hafal 1 juz, 2 juz, 3 juz sampai hafalan terbanyak 6 juz.</p>



<p>Suasana haru pecah saat siswa siswi memberikan mahkota kepada ibu nya masing masing, membayangkan kebahagian yang luar biasa mendapatkan mahkota yang sebenarnya dari Allah</p>



<p>Barakallah kepada semua siswa siswi yang telah menyelesaikan hafalannya, teruslah bersama Al Qur&#8217;an agar menjadi Ahlul Quran dan keluarga Allah di antara manusia.</p>



<p></p>



<p></p>



<p></p>', 'Terbit'),
('ART-4046', 'Penyuluhan Pencegahan dan Pemberantasan Penyalahgunaan Narkoba: Membangun Generasi Cerdas, Sehat, dan Berprestasi', 'penyuluhan-pencegahan-dan-pemberantasan-penyalahgunaan-narkoba-membangun-generasi-cerdas-sehat-dan-berprestasi', 'kabar-sekolah-juara', 'Artikel Sekolah Juara', 'cerianak', '3 Jul 2026', 'https://acf.or.id/wp-content/uploads/2026/07/15.png', 'Tangerang – SD Juara Al Hakim menyelenggarakan kegiatan Penyuluhan Pencegahan dan Pemberantasan Penyalahgunaan Narkoba (P4GN) yang menghadirkan narasumber dari Satresnarkoba Polres...', '<p>Tangerang – SD Juara Al Hakim menyelenggarakan kegiatan Penyuluhan Pencegahan dan Pemberantasan Penyalahgunaan Narkoba (P4GN) yang menghadirkan narasumber dari Satresnarkoba Polres Metro Tangerang Kota, AKP Philipus Sudarmanto, S.H., M.H., selaku Kanit 3 Satresnarkoba. (Kamis, 10 Juni 2026).<br><br>Kegiatan ini bertujuan memberikan edukasi kepada peserta didik mengenai bahaya penyalahgunaan narkotika, dampaknya terhadap kesehatan, serta pentingnya membangun kesadaran sejak dini untuk menjauhi segala bentuk penyalahgunaan zat adiktif.<br></p>



<figure class="wp-block-image size-full is-resized"><img loading="lazy" decoding="async" width="720" height="450" src="https://acf.or.id/wp-content/uploads/2026/07/16.png" alt="" class="wp-image-4048" style="width:500px" srcset="https://acf.or.id/wp-content/uploads/2026/07/16.png 720w, https://acf.or.id/wp-content/uploads/2026/07/16-480x300.png 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 720px, 100vw" /></figure>



<p><br>Dalam pemaparannya, AKP Philipus Sudarmanto menjelaskan berbagai jenis narkoba yang kerap beredar di masyarakat, di antaranya ganja, sabu-sabu, ekstasi, dan heroin. Beliau juga menerangkan karakteristik masing-masing jenis narkoba beserta cara penyalahgunaannya yang dapat menimbulkan kerusakan fisik, mental, hingga mengancam masa depan penggunanya.<br><br>Bukan hanya itu, beliau juga menjelaskan gejala ketergantungan narkoba, seperti tubuh yang terasa nyeri, otot menjadi kaku, hingga sakit kepala yang sangat hebat. Kondisi tersebut menunjukkan betapa besar dampak negatif narkoba terhadap kesehatan dan kualitas hidup seseorang.<br><br>Lebih dalam dari itu, narasumber menekankan pentingnya menghindari berbagai perilaku yang sering menjadi pintu masuk menuju penyalahgunaan narkoba dan tindakan kriminal, seperti merokok, penggunaan vape, mengonsumsi minuman keras, melakukan bullying, gemar berkelahi yang berpotensi mengarah pada tawuran, serta perilaku pelecehan seksual. Peserta didik juga diingatkan untuk tidak membiasakan begadang karena dapat menurunkan kesehatan fisik maupun konsentrasi belajar.<br></p>



<figure class="wp-block-image size-full is-resized"><img loading="lazy" decoding="async" width="720" height="450" src="https://acf.or.id/wp-content/uploads/2026/07/17.png" alt="" class="wp-image-4049" style="width:500px" srcset="https://acf.or.id/wp-content/uploads/2026/07/17.png 720w, https://acf.or.id/wp-content/uploads/2026/07/17-480x300.png 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 720px, 100vw" /></figure>



<p><br>Di akhir penyuluhan, AKP Philipus Sudarmanto berpesan untuk setiap murid menjaga pergaulan, mengisi waktu dengan kegiatan yang positif, serta menjadikan belajar sebagai tugas dan tanggung jawab utama untuk mencapai kesuksesan di masa depan.<br><br>Kegiatan diakhiri dengan tanya jawab untyuk mengikat pemahaman murid. Sebagai bentuk komitmen bersama dalam mewujudkan lingkungan sekolah yang aman dan bebas dari penyalahgunaan narkoba, seluruh peserta didik mengikuti Gerakan Cap Tangan &#8220;Say No to Drugs&#8221;. Dipandu oleh MC, setiap peserta didik mencelupkan telapak tangannya ke dalam pewarna yang telah disediakan, kemudian menempelkan cap tangan pada selembar kain putih. Kegiatan ini menjadi simbol tekad dan komitmen seluruh warga sekolah untuk mengatakan &#8220;Tidak pada Narkoba&#8221; serta mendukung terwujudnya SD Juara Al Hakim sebagai Sekolah Bebas Narkoba.</p>



<p>Kontributor: Dian Islamiati Harahap</p>



<p></p>



<p></p>



<p></p>', 'Terbit'),
('ART-4030', 'Tasyakuran Tahsin Metode Tilawati: Apresiasi atas Perjalanan Belajar Al-Qur’an Siswa SD Juara Cilegon', 'tasyakuran-tahsin-metode-tilawati-apresiasi-atas-perjalanan-belajar-al-quran-siswa-sd-juara-cilegon', 'kabar-sekolah-juara', 'Artikel Sekolah Juara', 'cerianak', '29 Jun 2026', 'https://acf.or.id/wp-content/uploads/2026/06/12.png', 'Cilegon, 18 Juni 2026SD Juara Cilegon menyelenggarakan kegiatan Tasyakuran Tahsin Metode Tilawati sebagai bentuk rasa syukur dan apresiasi atas pencapaian para siswa yang telah men...', '<p>Cilegon, 18 Juni 2026<br>SD Juara Cilegon menyelenggarakan kegiatan Tasyakuran Tahsin Metode Tilawati sebagai bentuk rasa syukur dan apresiasi atas pencapaian para siswa yang telah menyelesaikan pembelajaran Tilawati mulai dari jilid 1 hingga jilid 6. Kegiatan ini menjadi momen istimewa untuk memberikan penghargaan atas kesungguhan, kedisiplinan, dan semangat siswa dalam mempelajari serta memperbaiki bacaan Al-Qur’an.</p>



<p>Sebagai bagian dari rangkaian acara, dilaksanakan uji publik untuk mengukur kemampuan bacaan peserta tasyakuran. Uji publik tersebut dilakukan secara langsung oleh Kepala Cabang Tilawati Provinsi Banten sehingga menjadi pengalaman berharga sekaligus bentuk evaluasi dan penguatan kualitas pembelajaran Al-Qur’an yang telah dijalani siswa.</p>



<figure class="wp-block-image size-full is-resized"><img loading="lazy" decoding="async" width="720" height="450" src="https://acf.or.id/wp-content/uploads/2026/06/13.png" alt="" class="wp-image-4032" style="width:680px" srcset="https://acf.or.id/wp-content/uploads/2026/06/13.png 720w, https://acf.or.id/wp-content/uploads/2026/06/13-480x300.png 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 720px, 100vw" /></figure>



<p>Sebagai bentuk penghargaan atas pencapaian tersebut, seluruh peserta tasyakuran menerima sertifikat penghargaan yang diserahkan langsung oleh Kepala Sekolah SD Juara Cilegon. Penyerahan sertifikat ini menjadi simbol apresiasi atas proses belajar yang telah dilalui serta motivasi untuk terus melanjutkan interaksi yang baik dengan Al-Qur’an.</p>



<p>Kegiatan ini bertujuan untuk menumbuhkan rasa syukur, meningkatkan semangat belajar Al-Qur’an, serta membangun kepercayaan diri siswa dalam membaca Al-Qur’an dengan baik dan benar sesuai metode Tilawati.</p>



<p>Harapannya, melalui kegiatan ini para siswa semakin mencintai Al-Qur’an, menjaga kualitas bacaan yang telah dipelajari, dan terus melanjutkan pembelajaran menuju tahapan yang lebih baik, serta menjadi generasi yang berakhlak mulia dan dekat dengan nilai-nilai Al-Qur’an.</p>



<p></p>



<p></p>



<p></p>', 'Terbit'),
('ART-4027', 'Siswa SD Juara Cilegon Raih Prestasi pada Lomba PORSADIN VII Kecamatan Cibeber Kota Cilegon', 'siswa-sd-juara-cilegon-raih-prestasi-pada-lomba-porsadin-vii-kecamatan-cibeber-kota-cilegon', 'kabar-sekolah-juara', 'Artikel Sekolah Juara', 'cerianak', '29 Jun 2026', 'https://acf.or.id/wp-content/uploads/2026/06/Foto-Artikel-2026-14.png', 'Cilegon, 13 Juni 2026Alhamdulillah, siswa-siswi SD Juara Cilegon kembali menorehkan prestasi dalam kegiatan Pekan Olahraga dan Seni Antar Diniyah (PORSADIN) VII Kecamatan Cibeber, ...', '<p>Cilegon, 13 Juni 2026<br>Alhamdulillah, siswa-siswi SD Juara Cilegon kembali menorehkan prestasi dalam kegiatan Pekan Olahraga dan Seni Antar Diniyah (PORSADIN) VII Kecamatan Cibeber, Kota Cilegon. Kegiatan ini menjadi ajang untuk mengembangkan bakat, menumbuhkan rasa percaya diri, serta membangun semangat sportivitas dan ukhuwah antar peserta didik.</p>



<p>Pada kesempatan ini, siswa-siswii SD Juara Cilegon berhasil membawa pulang beberapa prestasi dari berbagai cabang lomba, di antaranya:</p>



<p>🏆 Juara 1 Tahfidz</p>



<p>🏆 Juara 1 Shalawat</p>



<p>🏆 Juara 1 Murottal wal Imla</p>



<p>🏆 Juara 1 Puisi Islami</p>



<p>🏆 Juara 2 Pidato Bahasa Indonesia</p>



<p>🏆 Juara 2 Pidato Bahasa Arab<br>putra</p>



<p>🏆Juara 2 Pidato Bahasa Arab Putri</p>



<p>🏆 Juara 2 Kaligrafi</p>



<p>🏆 Juara 3 Tahfidz</p>



<p>🏆 Juara 3 Pidato Bahasa Indonesia</p>



<p>🏆 Juara 3 Murottal wal Imla</p>



<p>Prestasi ini merupakan hasil dari kerja keras ananda, bimbingan para guru, serta dukungan penuh dari orang tua yang telah mendampingi selama proses persiapan hingga pelaksanaan lomba.</p>



<p>Keluarga besar SD Juara Cilegon mengucapkan selamat kepada seluruh peserta yang telah meraih prestasi dan apresiasi setinggi-tingginya kepada seluruh siswa yang telah berpartisipasi. Semoga pengalaman ini menjadi penyemangat untuk terus belajar, berprestasi, dan menebarkan nilai-nilai Islami dalam setiap langkah.</p>



<p></p>



<p></p>



<p></p>', 'Terbit'),
('ART-4011', 'Bukan Sekadar Tulisan: Menggali Kekuatan Buku Esai sebagai Media Refleksi', 'bukan-sekadar-tulisan-menggali-kekuatan-buku-esai-sebagai-media-refleksi', 'kabar-sekolah-juara', 'Artikel Sekolah Juara', 'cerianak', '10 Jun 2026', 'https://acf.or.id/wp-content/uploads/2026/06/11.png', 'Oleh: Aditya Jessika Susanti Said, S.Pd., Gr. Tangerang, Jumat 27 Maret 2026 Hari Guru Nasional selalu menjadi momen yang sarat makna bagi dunia pendidikan di Indonesia. Di tengah ...', '<p>Oleh: Aditya Jessika Susanti Said, S.Pd., Gr.</p>



<p>Tangerang, Jumat 27 Maret 2026 Hari Guru Nasional selalu menjadi momen yang sarat makna bagi dunia pendidikan di Indonesia. Di tengah berbagai perayaan dan ucapan terima kasih yang mengalir, seorang guru bernama Ibu Susan memilih cara yang berbeda untuk merayakannya melalui tulisan. Ia menuangkan pengalaman, kegelisahan, sekaligus harapannya dalam sebuah buku esai yang menggugah.</p>



<p>Buku tersebut lahir dari perjalanan panjangnya sebagai pendidik. Dalam setiap lembarannya, Ibu Susan tidak hanya menuliskan kisah-kisah inspiratif, tetapi juga keluh kesah yang selama ini sering terpendam. Ia bercerita tentang tantangan yang dihadapi guru di era modern, mulai dari tuntutan administratif yang tinggi hingga perubahan karakter peserta didik yang semakin kompleks.<br>Namun di balik semua itu, Ibu Susan tetap menegaskan satu hal penting: guru adalah pilar utama pendidikan. Tanpa peran guru yang kuat, proses pembentukan generasi masa depan tidak akan berjalan dengan optimal. Melalui esainya, ia ingin mengingatkan bahwa profesi guru bukan sekadar pekerjaan, melainkan panggilan jiwa yang membutuhkan dedikasi, kesabaran, dan ketulusan.</p>



<figure class="wp-block-image size-full is-resized"><img loading="lazy" decoding="async" width="720" height="450" src="https://acf.or.id/wp-content/uploads/2026/06/10.png" alt="" class="wp-image-4012" style="width:420px" srcset="https://acf.or.id/wp-content/uploads/2026/06/10.png 720w, https://acf.or.id/wp-content/uploads/2026/06/10-480x300.png 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 720px, 100vw" /></figure>



<p>Momentum Hari Guru Nasional, menurutnya, seharusnya tidak dimaknai secara dangkal. Ia menyoroti bagaimana peringatan ini sering kali hanya berhenti pada seremoni, seperti upacara dan pemberian ucapan terima kasih di media sosial. Padahal, ada makna yang jauh lebih dalam yang perlu direnungkan bersama.<br>Dalam salah satu bagian bukunya, Ibu Susan menuliskan kutipan yang menjadi inti dari pesannya:<br><em>&#8220;Peringatan hari guru seharusnya tidak berhenti pada seremonial dan ucapan terima kasih belaka, melainkan menjadi momentum refleksi.&#8221;</em><br>Kutipan tersebut menjadi pengingat bahwa Hari Guru adalah waktu yang tepat untuk mengevaluasi kondisi pendidikan secara menyeluruh. Bukan hanya bagi guru, tetapi juga bagi pemerintah, orang tua, dan masyarakat luas. Refleksi ini penting untuk melihat sejauh mana dukungan yang telah diberikan kepada guru, serta apa saja yang masih perlu diperbaiki.<br>Melalui bukunya, Ibu Susan berharap masyarakat dapat lebih menghargai peran guru, tidak hanya dalam kata-kata, tetapi juga dalam tindakan nyata. Ia juga ingin para guru lain merasa bahwa mereka tidak sendiri dalam menghadapi berbagai tantangan.</p>



<p>Pada akhirnya, karya Ibu Susan bukan sekadar kumpulan esai, melainkan suara hati seorang pendidik yang tulus. Di momen Hari Guru Nasional, tulisannya menjadi pengingat bahwa perubahan besar dalam pendidikan dimulai dari kesadaran kecil untuk peduli dan menghargai guru sebagai pilar bangsa.</p>



<p></p>



<p></p>



<p></p>', 'Terbit'),
('ART-3882', 'Realisasi Program Ramadhan ACF Eduhub: 345 Bantuan Tersalurkan', 'realisasi-program-ramadhan-acf-eduhub-345-bantuan-tersalurkan', 'program-sosial', 'Program Sosial', 'cerianak', '1 Apr 2026', 'https://acf.or.id/wp-content/uploads/2026/04/Foto-Artikel-Penyaluran-1-4.png', 'Bulan suci Ramadhan menjadi momentum penuh keberkahan untuk berbagi dan memperluas manfaat kepada sesama. Dalam semangat kepedulian dan penguatan nilai kemanusiaan, ACF Eduhub kemb...', '<p>Bulan suci Ramadhan menjadi momentum penuh keberkahan untuk berbagi dan memperluas manfaat kepada sesama. Dalam semangat kepedulian dan penguatan nilai kemanusiaan, ACF Eduhub kembali menghadirkan Program Ramadhan yang menyasar berbagai kelompok penerima manfaat di seluruh Indonesia.</p>



<p>Pada tahun ini, ACF Eduhub berhasil menyalurkan <strong>total 345 paket bantuan</strong> yang tersebar di <strong>21 wilayah se-Indonesia</strong>. Penyaluran ini dilakukan secara bertahap, baik selama bulan Ramadhan maupun setelahnya, sebagai bentuk komitmen dalam memastikan bantuan tepat sasaran dan memberi dampak berkelanjutan.</p>



<h3 class="wp-block-heading">Ragam Program Penyaluran</h3>



<figure class="wp-block-image size-large is-resized"><img loading="lazy" decoding="async" width="768" height="1024" src="https://acf.or.id/wp-content/uploads/2026/04/photo_2026-04-01_10-07-11-768x1024.jpg" alt="" class="wp-image-3883" style="width:433px;height:auto" srcset="https://acf.or.id/wp-content/uploads/2026/04/photo_2026-04-01_10-07-11-768x1024.jpg 768w, https://acf.or.id/wp-content/uploads/2026/04/photo_2026-04-01_10-07-11-480x640.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 768px, 100vw" /></figure>



<p>Program Ramadhan ACF Eduhub dirancang untuk menjangkau berbagai lapisan masyarakat yang membutuhkan, di antaranya:</p>



<ul class="wp-block-list">
<li><strong>73 Paket Lebaran Guru Honorer</strong><br>Sebagai bentuk apresiasi atas dedikasi para guru honorer yang terus berjuang dalam dunia pendidikan, paket ini diharapkan dapat menghadirkan kebahagiaan di hari raya.</li>



<li><strong>75 Paket Sembako untuk Keluarga Dhuafa</strong><br>Bantuan ini ditujukan untuk meringankan kebutuhan pokok keluarga prasejahtera agar dapat menjalani Ramadhan dengan lebih tenang.</li>



<li><strong>50 Paket Bantuan 4 in 1 untuk Anak-anak Peyintas Banjir Sumatra</strong><br>Paket ini menjadi bentuk kepedulian terhadap anak-anak yang terdampak bencana, dengan bantuan yang mencakup kebutuhan penting untuk mendukung pemulihan mereka.</li>



<li><strong>129 Paket Kado Lebaran Penjaga Sekolah</strong><br>Para penjaga sekolah yang sering kali luput dari perhatian turut menjadi bagian penting dalam ekosistem pendidikan. Melalui program ini, ACF Eduhub menghadirkan kebahagiaan bagi mereka di momen Idul Fitri.</li>



<li><strong>18 Paket Al-Qur’an untuk Yatim Penghafal Qur’an</strong><br>Dukungan ini diberikan untuk membantu anak-anak yatim penghafal Al-Qur’an agar semakin semangat dalam menjaga dan menghafal kalamullah.</li>
</ul>



<h3 class="wp-block-heading">Menebar Manfaat, Menguatkan Kepedulian</h3>



<p>Penyaluran Program Ramadhan ini tidak hanya menjadi kegiatan berbagi semata, tetapi juga menjadi wujud nyata dari nilai kepedulian, kebersamaan, dan keberlanjutan dalam membangun pendidikan dan kesejahteraan masyarakat.</p>



<p>ACF Eduhub percaya bahwa setiap bantuan yang disalurkan adalah amanah yang membawa harapan baru bagi para penerima manfaat. Dengan dukungan dari para donatur dan mitra, program ini dapat terus berjalan dan menjangkau lebih banyak lagi mereka yang membutuhkan.</p>



<h3 class="wp-block-heading">Terima Kasih untuk Para Donatur</h3>



<p>Keberhasilan penyaluran 345 paket ini tentu tidak lepas dari kontribusi para donatur yang telah mempercayakan amanahnya kepada ACF Eduhub. Semoga setiap kebaikan yang diberikan menjadi ladang pahala dan membawa keberkahan yang berlipat.</p>



<p>Mari terus bersama menebar manfaat dan menghadirkan lebih banyak senyum, tidak hanya di bulan Ramadhan, tetapi juga di hari-hari berikutnya.</p>



<p></p>', 'Terbit'),
('ART-3870', 'Laporan Keuangan ACF Eduhub tahun 2024 Meraih Opini Wajar Tanpa Pengecualian (WTP)', 'laporan-keuangan-acf-eduhub-tahun-2024-mendapat-predikat-wajar-tanpa-pengecualian-wtp', 'artikel', 'Artikel', 'cerianak', '16 Mar 2026', 'https://acf.or.id/wp-content/uploads/2026/03/ACF-WTP-2024.jpg', 'ACF Eduhub meraih Opini Wajar Tanpa Pengecualian (WTP) untuk Laporan Keuangan Tahun Buku yang berakhir pada 31 Desember 2024. Opini ini diterbitkan pada 27 November 2025 berdasarka...', '<p>ACF Eduhub meraih Opini Wajar Tanpa Pengecualian (WTP) untuk Laporan Keuangan Tahun Buku yang berakhir pada 31 Desember 2024. Opini ini diterbitkan pada 27 November 2025 berdasarkan hasil audit eksternal yang dilakukan oleh KAP Mohammad Sunusi &amp; Rekan.</p>



<p>Predikat ini bukan sekadar capaian administratif, tetapi menjadi bukti nyata komitmen kami dalam menjaga amanah, transparansi, dan akuntabilitas atas setiap dukungan yang dipercayakan oleh para donatur dan mitra.</p>



<p>Kami menyadari bahwa kepercayaan adalah fondasi utama dalam setiap langkah kebaikan. Oleh karena itu, ACF Eduhub terus berupaya menghadirkan pengelolaan lembaga yang profesional, terbuka, dan dapat dipertanggungjawabkan.</p>



<p>Ke depan, kami akan terus memperkuat sistem tata kelola, meningkatkan kualitas pelaporan, serta memastikan setiap program yang dijalankan memberikan dampak nyata bagi penerima manfaat.</p>



<p>Terima kasih kepada para donatur, mitra, dan seluruh pihak yang telah membersamai perjalanan ini. InsyaAllah, ACF Eduhub akan terus berikhtiar menjadi lembaga pendidikan yang profesional, terpercaya, serta memberikan kebermanfaatan yang lebih luas bagi masyarakat.</p>



<p></p>



<p></p>



<p></p>



<p></p>', 'Terbit'),
('ART-3846', '2 Medali Emas Berhasil Diraih Siswa SD Juara Jayapura', '2-medali-emas-berhasil-diraih-siswa-sd-juara-jayapura', 'kabar-sekolah-juara', 'Artikel Sekolah Juara', 'cerianak', '11 Mar 2026', 'https://acf.or.id/wp-content/uploads/2026/03/Foto-Artikel-Juara-SD-Juara-Jayapura.png', 'Jayapura, Februari 2026 — Prestasi membanggakan oleh peserta didik SD Juara Al Hikmah. Dua siswa kelas V, Fahma Adzakiya Rasyuqa dan M. Zhafran Abhimanyu Ilham, berhasil meraih Med...', '<p>Jayapura, Februari 2026  — Prestasi membanggakan oleh peserta didik SD Juara Al Hikmah. Dua siswa kelas V, Fahma Adzakiya Rasyuqa dan M. Zhafran Abhimanyu Ilham, berhasil meraih Medali Emas pada bidang Bahasa Inggris dalam Lomba Akademik Tingkat Nasional yang diselenggarakan oleh PT Kompetisi Nasional Indonesia.</p>



<p>Berdasarkan sertifikat penghargaan yang diterima, kedua siswa memperoleh nilai A+, menunjukkan penguasaan materi Bahasa Inggris yang sangat baik dan konsisten. Capaian ini mencerminkan kesungguhan belajar siswa serta pendampingan pembelajaran yang terarah dari sekolah.</p>



<p>Pihak sekolah menyampaikan bahwa keberhasilan ini menjadi bukti kuatnya budaya prestasi dan semangat berkompetisi yang terus ditumbuhkan sejak jenjang sekolah dasar. Prestasi ganda ini diharapkan dapat memotivasi siswa lain untuk berani berkompetisi dan mengembangkan potensi akademik secara optimal.</p>



<p></p>



<p></p>', 'Terbit'),
('ART-3751', 'Education Outlook 2026 Disambut Antusias, Begini Respons Para Pendidik!', 'education-outlook-2026-disambut-antusias-begini-respons-para-pendidik', 'guruverseid', 'Guruverse.ID', 'cerianak', '10 Des 2025', 'https://acf.or.id/wp-content/uploads/2025/12/Education-Outlook-2026-3.png', 'Education Outlook 2026 yang diselenggarakan oleh ACF Eduhub sukses menarik perhatian ratusan pendidik dari berbagai daerah. Dengan mengusung tema “Menuju Ekosistem Pendidikan yang ...', '<p>Education Outlook 2026 yang diselenggarakan oleh ACF Eduhub sukses menarik perhatian ratusan pendidik dari berbagai daerah. Dengan mengusung tema “Menuju Ekosistem Pendidikan yang Berkelanjutan”, acara ini menjadi ruang penting bagi guru, pemangku kebijakan, dan pemerhati pendidikan untuk memperkuat arah pembangunan pendidikan Indonesia di masa depan.</p>



<p>Acara berlangsung secara offline di Bandung dengan 150 peserta sesuai kuota, serta lebih dari 500 peserta online melalui Zoom. Tingginya jumlah peserta mencerminkan besarnya perhatian terhadap isu keberlanjutan pendidikan dan pengembangan kompetensi guru.</p>



<p>Education Outlook 2026 menghadirkan tokoh-tokoh berpengaruh yang berkontribusi dalam penguatan kualitas pendidikan Indonesia. Para narasumber yang hadir meliputi:</p>



<ul class="wp-block-list">
<li>Prof. Dr. Nunuk Suryani, M.Pd – Direktur Jenderal Guru dan Tenaga Kependidikan di wakilkan oleh Dr. Sugito Adi Warsito, M.Pd.Or sebagai Kepala BBGTK.</li>



<li>Prof. Dr. Juntika Nurihsan, M.Pd – Dekan Sekolah Pascasarjana UPI</li>



<li>Reni Astuti, S.Si., M.PSDM – Anggota DPR RI Komisi X</li>



<li>Kalingga Apriliya Mayani, S.Pd – Tenaga Pengajar dan Influencer Pendidikan</li>



<li>Dr. M. Sobirin, S.Pd., M.M.Pd – Founder Komunitas Guru Berdaya<br>Diskusi dipandu oleh Ivan Supangat, S.Pd.I., M.Pd, Direktur ACF Eduhub, yang bertindak sebagai moderator.</li>
</ul>



<p>Tema Menuju Ekosistem Pendidikan yang Berkelanjutan menjadi pusat pembahasan dalam seluruh sesi. Beberapa poin penting yang mengemuka antara lain:</p>



<ul class="wp-block-list">
<li>Tantangan pengembangan kompetensi guru di era transformasi digital</li>



<li>Pentingnya kolaborasi antara pemerintah, sekolah, komunitas, dan masyarakat</li>



<li>Penguatan karakter, kompetensi, dan kesejahteraan pendidik</li>



<li>Arah kebijakan pendidikan Indonesia dalam menghadapi perubahan global</li>



<li>Dengan pendekatan yang komprehensif, acara ini memberikan gambaran tentang bagaimana pendidikan Indonesia dapat bertumbuh lebih adaptif dan inklusif.</li>
</ul>



<p>Banyak peserta menyampaikan kesan mendalam setelah mengikuti Education Outlook 2026. Berdasarkan testimoni yang masuk, Salah satu peserta menuliskan, “Acaranya sangat menginspirasi. Banyak insight baru yang membuat saya pulang dengan semangat dan cara pandang baru tentang pendidikan.” Testimoni lain menyebutkan bahwa acara ini mampu menghadirkan ruang belajar yang hangat, inklusif, dan membangkitkan harapan.</p>



<h2 class="wp-block-heading"><a href="https://acf.or.id/education-outlook-2026/">Baca Juga : Education Outlook 2026 Sukses Digelar dengan Tema “Menuju Ekosistem Pendidikan Berkelanjutan”</a></h2>



<p>Melalui Education Outlook 2026, ACF Eduhub menegaskan komitmennya dalam mendukung pengembangan kompetensi guru, memperluas diskusi pendidikan, dan mengupayakan solusi untuk tantangan pendidikan nasional. ACF Eduhub percaya bahwa ekosistem pendidikan berkelanjutan hanya dapat terwujud melalui kolaborasi. Dengan semangat yang sama, para peserta diharapkan terus bergerak membawa perubahan positif bagi sekolah dan komunitas masing-masing.</p>



<p></p>



<p>Bagi peserta yang sudah presensi di acara ini, berikut kami bagikan link sertifikatnya <strong><a href="https://drive.google.com/drive/folders/1dcOrHOuFM3B88lb5YuPf9UzNdLz-7u22?usp=sharing" target="_blank" rel="noreferrer noopener">(klik di sini)</a></strong>.</p>



<p>Bagi yang ingin menyimak kembali Event Education Outlook 2026, bisa melalui link berikut <strong><a href="https://www.youtube.com/watch?v=ByKxwbM5rhU" target="_blank" rel="noreferrer noopener">(klik di sini)</a></strong>.</p>



<p></p>



<p></p>', 'Terbit'),
('ART-3746', 'Education Outlook 2026 Sukses Digelar dengan Tema “Menuju Ekosistem Pendidikan Berkelanjutan”', 'education-outlook-2026', 'guruverseid', 'Guruverse.ID', 'cerianak', '10 Des 2025', 'https://acf.or.id/wp-content/uploads/2025/12/Education-Outlook-2026-2.png', 'Bandung, 6 Desember 2025 — Education Outlook 2026 resmi digelar pada hari Sabtu lalu secara hybrid dan berhasil menarik antusiasme tenaga pendidik dari seluruh Indonesia. Bertempat...', '<p></p>



<p>Bandung, 6 Desember 2025 — Education Outlook 2026 resmi digelar pada hari Sabtu lalu secara hybrid dan berhasil menarik antusiasme tenaga pendidik dari seluruh Indonesia. Bertempat di Hotel Golden Flower Asia Afrika, Bandung, acara ini dihadiri oleh 150 peserta secara offline dan lebih dari 500 peserta online melalui Zoom, melibatkan guru, mahasiswa kependidikan, pemangku kebijakan, serta pemerhati pendidikan.</p>



<p>Penyelenggaraan Education Outlook 2026 selaras dengan fokus pemerintah dalam meningkatkan kompetensi guru melalui PPG, pengembangan pelatihan berbasis digital dan AI, serta penguatan platform Merdeka Mengajar. Inisiatif ini lahir dari kesadaran akan tantangan pendidikan Indonesia, termasuk kesenjangan kualitas guru, akses pengembangan yang belum merata, dan kebutuhan pembelajaran yang relevan dengan perubahan zaman. Digelar sebagai puncak peringatan Hari Guru Nasional 25 November 2025, acara ini diharapkan menjadi ruang kolaborasi berkelanjutan bagi para pendidik untuk bertukar gagasan, menghadirkan solusi, dan memperkuat kapasitas dalam membangun ekosistem pendidikan yang maju dan berdampak nyata bagi masa depan bangsa.</p>



<p>Pada acara ini, Bapak Ivan Supangat, Direktur ACF Eduhub, yang bertindak sebagai moderator, menyampaikan alasan di balik terselenggaranya Education Outlook 2026 dan undangan kepada para tenaga pendidik. Ia menegaskan keyakinannya bahwa masih ada harapan besar untuk memajukan pendidikan Indonesia melalui ACF Eduhub, lembaga pendidikan dan sosial yang berbasis di Bandung dan berkomitmen meningkatkan kualitas pendidikan melalui tiga program utama: pendidikan formal melalui 12 Sekolah Juara, pendidikan nonformal PKBM Ceria, serta program pelatihan guru yang telah memberdayakan 1.312 guru melalui program <em>Ceria Training Centre</em>. Acara ini diharapkan menjadi momentum memperkuat kolaborasi dan dampak nyata bagi transformasi pendidikan.</p>



<figure class="wp-block-image size-full is-resized"><img loading="lazy" decoding="async" width="720" height="450" src="https://acf.or.id/wp-content/uploads/2025/12/Education-Outlook-2026-1.png" alt="" class="wp-image-3747" style="width:500px" srcset="https://acf.or.id/wp-content/uploads/2025/12/Education-Outlook-2026-1.png 720w, https://acf.or.id/wp-content/uploads/2025/12/Education-Outlook-2026-1-480x300.png 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 720px, 100vw" /></figure>



<p>Pada sesi Keynote Speech, perwakilan Dirjen GTK melalui Kepala Balai Besar Guru dan Tenaga Kependidikan (BBGTK) Jawa Barat, Dr. Sugito Adi Warsito, M.Pd.Or, menekankan urgensi peningkatan kompetensi guru dan tenaga kependidikan. Beliau mengungkapkan bahwa hasil uji kompetensi guru tahun 2016 menunjukkan rata-rata nilai 42,3% yang berarti masih terdapat defisit kompetensi sebesar 56,7%. Untuk menggambarkan kondisi tersebut, ia menyampaikan analogi: <em>“Jika seorang pilot memiliki kompetensi 95% dan masih defisit 5%, kita akan ragu untuk naik pesawat. Lalu bagaimana jika guru memiliki defisit lebih dari 50%?”</em> Pesan ini menjadi pengingat bahwa kompetensi pendidik di Indonesia masih jauh dari kategori ideal, dan memerlukan upaya serius serta berkelanjutan. Ia menyampaikan apresiasi dan dukungan kepada ACF Eduhub yang terus berkontribusi dalam peningkatan kompetensi guru. Menurutnya, peran guru sangat menentukan tujuan pendidikan, karena <em>“Saya menyekolahkan anak saya agar ia menjadi baik, pintar, dan terampil dan itu hanya mungkin jika gurunya kompeten.” </em>hal ini menjadi pengingat bahwa masa depan bangsa ditentukan oleh kualitas guru hari ini, dan peningkatannya membutuhkan komitmen serta kolaborasi semua pihak.</p>



<h2 class="wp-block-heading"><a href="https://acf.or.id/education-outlook-2026-disambut-antusias-begini-respons-para-pendidik/">Baca Juga : Education Outlook 2026 Disambut Antusias, Begini Respons Para Pendidik!</a></h2>



<p>Dalam sesi diskusi bersama panelis, hadir Anggota DPR RI Komisi X yakni Ibu Reni Astuti, <a href="http://s.si">S.Si</a>., M.P.PSDM, Dekan Sekolah Pascasarjana Universitas Pendidikan Indonesia (UPI) yakni Dr. Juntika Nur Ihsan, <a href="http://m.pd">M.Pd</a>, Bapak Dr. Muhammad Sobirin, S.Pd., M.MPd. selaku founders dari <a href="http://guruverse.id">Guruverse.ID</a>  dan Ibu Lingga Bayasi yang merupakan influencer pendidikan.  Dalam diskusi ini Founder <a href="http://guruverse.id">Guruverse.ID</a> pernah mendengar istilah “butuh 1 kampung untuk mendidik 1 orang yang artinya kita harus betul-betul menghadirkan diri kita untuk bisa  saling ter-<em>connect </em>dengan pendidik yang lain agar bisa mendidik satu orang menjadi manusia yang seutuhnya” Dari kesadaran kolektif tersebut lahirlah kebutuhan akan ruang kolaboratif yang terstruktur dan berdampak, untuk melahirkan guru yang kompeten dan mampu mentransformasi murid dari sekadar tahu menjadi benar-benar paham. Semangat ini kemudian diwujudkan melalui Launching Guruverse.id, inisiatif baru ACF Eduhub yang memperkuat kompetensi guru melalui pelatihan, komunitas, mentoring, dan publikasi karya. Guruverse.id, transformasi dari Ceria Training Centre, resmi diluncurkan secara simbolis melalui pembunyian angklung bersama sebagai simbol harmoni dan sinergi dalam membangun pendidikan Indonesia.</p>



<figure class="wp-block-image size-full is-resized"><img loading="lazy" decoding="async" width="720" height="450" src="https://acf.or.id/wp-content/uploads/2025/12/Education-Outlook-2026-4.png" alt="" class="wp-image-3755" style="width:500px" srcset="https://acf.or.id/wp-content/uploads/2025/12/Education-Outlook-2026-4.png 720w, https://acf.or.id/wp-content/uploads/2025/12/Education-Outlook-2026-4-480x300.png 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 720px, 100vw" /></figure>



<p>Pada puncak rangkaian acara, diselenggarakan penganugerahan “Guru Berdaya”, sebuah bentuk apresiasi bagi para pendidik inovatif dan berdedikasi dari berbagai daerah. Suasana haru dan antusiasme peserta memenuhi ruangan saat tiga penerima Anugerah Guru Berdaya diumumkan sebagai simbol penghargaan atas kontribusi nyata para pendidik dalam memajukan kualitas pendidikan di Indonesia. Salah satu penerima penghargaan tersebut adalah Ibu Ersi, pendidik di PAUD SPS Anggrek II, Desa Tanjung Wangi, Kabupaten Bandung Barat, yang terus mengabdikan diri mendidik anak-anak di wilayah tersebut meskipun dalam keterbatasan fasilitas. Dedikasi beliau untuk memastikan PAUD SPS Anggrek II semakin berkembang dan tidak tertinggal menjadi alasan kuat atas terpilihnya beliau sebagai salah satu penerima Anugerah Guru Berdaya kategori Pendidikan Anak Usia Dini.&nbsp;Dengan mengangkat tema besar <em>“Menuju Ekosistem Pendidikan Berkelanjutan,”</em> Education Outlook 2026 menjadi tonggak awal dari komitmen ACF Eduhub untuk mempercepat peningkatan kualitas guru, karena membangun masa depan pendidikan Indonesia dimulai dari memuliakan dan memberdayakan guru hari ini.</p>', 'Terbit'),
('ART-3733', 'Tes Kemampuan Akademik (TKA) Jujur dan Gembira', 'tes-kemampuan-akademik-tka-jujur-dan-gembira', 'artikel-pendidikan', 'Artikel Pendidikan', 'cerianak', '3 Nov 2025', 'https://acf.or.id/wp-content/uploads/2025/11/Desain-tanpa-judul.png', 'Oleh: Ivan Supangat Hari ini (3/11), pelaksanaan Tes Kemampuan Akademik (TKA) secara bersamaan untuk jenjang SMA/K di seluruh Indonesia menjadi momen penting dalam upaya meningkatk...', '<p>Oleh: Ivan Supangat</p>



<p></p>



<p>Hari ini (3/11), pelaksanaan Tes Kemampuan Akademik (TKA) secara bersamaan untuk jenjang SMA/K di seluruh Indonesia menjadi momen penting dalam upaya meningkatkan kualitas pendidikan nasional. TKA hadir dengan prinsip objektif dan memberi kesempatan yang sama bagi semua peserta, menjadi alat pengukur yang lebih modern dan adil dibandingkan ujian nasional sebelumnya. TKA bukanlah ujian wajib dan tidak menentukan kelulusan, namun berfungsi sebagai indikator kemampuan akademik yang sangat penting dalam proses seleksi masuk ke jenjang pendidikan yang lebih tinggi atau jalur prestasi lainnya. TKA dirancang berbasis Computer-Based Test (CBT) dengan soal-soal yang menekankan pemahaman konsep, kemampuan berpikir kritis, penalaran, serta kemampuan memecahkan masalah, sehingga mendorong siswa untuk belajar secara mendalam, bukan hanya menghafal materi.</p>



<p>Jika kita bandingkan dengan PISA—asesmen global dari OECD untuk siswa usia 15 tahun di lebih dari 70 negara—TKA sangat senada dengan visi dunia, yakni menyiapkan generasi muda yang tidak hanya cerdas secara akademik tetapi juga mampu berpikir kritis dan beradaptasi dalam kehidupan nyata. Selain itu, data TKA yang terstandar memberi peluang lebih besar bagi sekolah dan pemerintah untuk memperbaiki mutu pembelajaran, merancang kebijakan yang lebih tajam, serta mendukung keadilan akses antarwilayah dan golongan masyarakat. Hasil survei PISA selama ini mengisyaratkan tantangan besar—misal, berdasarkan PISA 2022, lebih dari 80% siswa Indonesia berada di bawah standar literasi matematika internasional—dan TKA menjadi salah satu jawaban konkret untuk mempersempit kesenjangan sekaligus menjemput kemajuan yang lebih merata.</p>



<p>Dalam tinjauan pendidikan Islam, TKA dapat memperkuat tujuan menciptakan generasi yang berilmu, berakhlak, dan berintegritas. Dalam penerapannya, TKA tidak hanya mengevaluasi kemampuan akademik siswa secara objektif, tetapi juga menjadi sarana untuk melatih sikap jujur, bertanggung jawab, serta semangat berusaha. Guru dan siswa diminta untuk menjadikan setiap proses belajar dan ujian sebagai bentuk ibadah, bukan sekadar soal angka di kertas.</p>



<p>Manfaat TKA benar-benar terasa, tidak hanya membantu siswa memilih jurusan kuliah yang tepat di perguruan tinggi, tetapi juga membimbing guru memberikan bimbingan yang lebih personal dan efektif sesuai dengan minat serta potensi siswa. Hasil nilai dan peringkat nasional dari TKA bisa diunduh oleh sekolah dan digunakan untuk merancang strategi pembelajaran serta memperbaiki metode mengajar secara nyata di lapangan, seperti yang juga disepakati dalam penelitian dan diskusi bersama dinas pendidikan provinsi dan pusat.</p>



<p>Walaupun sempat ada petisi agar tidak ada TKA, namun bagi para guru dan siswa hendaknya jangan pernah takut untuk tetap semangat menghadapi era penilaian baru ini. Semangat dan kerja sama adalah hal yang sangat penting—guru memiliki peran besar dalam membentuk karakter siswa dan memandu mereka, sedangkan siswa diharapkan selalu jujur, berusaha keras, dan tulus dalam setiap proses belajar dan ujian. TKA adalah jalan untuk membuat pendidikan Indonesia menjadi lebih baik, adil, dan memberi manfaat bagi semua orang. Jangan sampai membuang kesempatan ini; manfaatkan TKA sebagai peluang bagus untuk berkembang, mengukur kemampuan diri dan meningkatkan kemampuan global.</p>



<p>Selamat mengikuti TKA dengan jujur dan gembira!</p>



<p></p>



<p>Sumber referensi:</p>



<ul class="wp-block-list">
<li>Kemendikbudristek. (2024). Panduan Pelaksanaan Tes Kemampuan Akademik (TKA) Nasional. Jakarta: Pusat Asesmen Pendidikan, Balitbang dan Perbukuan.</li>



<li>OECD. (2023). PISA 2022 Results (Volume I): The State of Learning Worldwide. Paris: OECD Publishing.</li>



<li>Taufiq, M. (2023). “Peran Tes Kemampuan Akademik dalam Menumbuhkan Kejujuran dan Tanggung Jawab Belajar.” Jurnal Pendidikan Karakter Islam, 8(2), 101–114.</li>
</ul>', 'Terbit'),
('ART-3688', 'Kok bisa Kemampuan Numerasi Anak Indonesia lebih rendah daripada Literasi', 'kok-bisa-kemampuan-numerasi-anak-indonesia-lebih-rendah-daripada-literasi', 'riset-studi', 'Riset & Studi', 'cerianak', '15 Agu 2025', 'https://acf.or.id/wp-content/uploads/2025/08/Foto-Artikel.png', 'Dalam Hasil penelitian yang dilakukan oleh CSIS (Centre for Strategic and International Studies) yang dipaparkan dalam acara bertajuk “Strategi sektor pendidikan menuju Indonesia E...', '<p>Dalam Hasil penelitian yang dilakukan oleh CSIS (Centre for Strategic and International Studies) yang dipaparkan dalam acara bertajuk “Strategi sektor pendidikan menuju Indonesia Emas 2045” menyebut bahwa kemampuan numerasi anak Indonesia lebih rendah daripada literasinya. Seperti kita tahu, numerasi sama pentingnya dengan literasi.</p>



<p></p>



<figure class="wp-block-image size-large is-resized"><img loading="lazy" decoding="async" width="1024" height="628" src="https://acf.or.id/wp-content/uploads/2025/08/photo_2025-08-15_09-08-46-1024x628.jpg" alt="" class="wp-image-3690" style="width:750px;height:auto" srcset="https://acf.or.id/wp-content/uploads/2025/08/photo_2025-08-15_09-08-46-1024x628.jpg 1024w, https://acf.or.id/wp-content/uploads/2025/08/photo_2025-08-15_09-08-46-980x601.jpg 980w, https://acf.or.id/wp-content/uploads/2025/08/photo_2025-08-15_09-08-46-480x294.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) and (max-width: 980px) 980px, (min-width: 981px) 1024px, 100vw" /></figure>



<p>Sobat bisa lihat dalam tabel di atas untuk lebih detailnya.</p>



<p>Kemampuan literasi numerasi (kemampuan memahami dan menggunakan informasi matematis dalam kehidupan sehari-hari) peserta didik Indonesia masih tergolong rendah. Pada berbagai studi, termasuk hasil asesmen PISA, skor literasi numerasi Indonesia berada jauh di bawah rata-rata negara OECD dan cenderung menurun dari tahun ke tahun. Skor numerasi Indonesia pada PISA 2022 menurun dibandingkan 2018, menunjukkan tantangan besar dalam penguasaan numerasi.</p>



<figure class="wp-block-image size-full is-resized"><img loading="lazy" decoding="async" width="1024" height="690" src="https://acf.or.id/wp-content/uploads/2025/08/photo_2025-08-15_09-09-18.jpg" alt="" class="wp-image-3691" style="width:761px;height:auto" srcset="https://acf.or.id/wp-content/uploads/2025/08/photo_2025-08-15_09-09-18.jpg 1024w, https://acf.or.id/wp-content/uploads/2025/08/photo_2025-08-15_09-09-18-980x660.jpg 980w, https://acf.or.id/wp-content/uploads/2025/08/photo_2025-08-15_09-09-18-480x323.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) and (max-width: 980px) 980px, (min-width: 981px) 1024px, 100vw" /></figure>



<p>Dalam penelitian disebutkan bahwa tingkat numerasi peserta didik rendah disebabkan oleh; 1) kesulitan memahami soal cerita matematika, 2) kurangnya motivasi belajar matematika, 3) kurangnya kesempatan pengembangan kemampuan berpikir kritis, 4) pembelajaran matematika yang masih tradisional, serta 5) kebiasaan dan budaya belajar yang kurang mendukung numerasi.</p>



<p>Lalu bagaimana caranya agar numerasi anak Indonesia bisa meningkat?<br>Setidaknya ada 4 hal yang bisa dilakukan :<br>1. Perbanyak variasi dalam menyajikan pembelajaran numerasi<br>2. Memperbanyak soal numerasi yang kontekstual<br>3. Cari metode dan media pembelajaran yang inovatif agar siswa lebih mudan dan fun dalam menyerap pembelajaran numerasi<br>4. Integrasi numerasi ke berbagai mata pelajaran.</p>



<p></p>



<p></p>', 'Terbit'),
('ART-3682', 'Menyalakan Kembali Api Harapan: Kisah Pejuang PKBM Ceria Taklukkan ANBK 2025', 'menyalakan-kembali-api-harapan-kisah-16-pejuang-pkbm-ceria-taklukkan-anbk-2025', 'kabar-sekolah-daya-setara', 'Artikel Sekolah Daya Setara', 'cerianak', '14 Agu 2025', 'https://acf.or.id/wp-content/uploads/2025/08/2.png', 'Bandung – Di sudut keheningan, sering terdengar keraguan yang membisik, “Kesempatanmu sudah lewat.” Sebuah kalimat yang mampu memadamkan semangat dan mengubur mimpi. Namun, di teng...', '<p>Bandung – Di sudut keheningan, sering terdengar keraguan yang membisik, &#8220;Kesempatanmu sudah lewat.&#8221; Sebuah kalimat yang mampu memadamkan semangat dan mengubur mimpi. Namun, di tengah riuhnya kota Bandung, ada sebuah cerita yang membuktikan sebaliknya. Sebuah kisah tentang keberanian untuk mencoba, tentang kepercayaan diri yang kembali menyala.</p>



<p>Pada tanggal 9 dan 10 Agustus 2025 yang bersejarah, udara di PKBM Bina Cipta, Ujungberung, terasa berbeda. Bukan sekadar udara biasa, melainkan udara yang dipenuhi ketegangan, harapan, dan tekad baja. Sebanyak 16 pejuang dari program Paket C PKBM Ceria Ngamprah dan Pusat melangkah masuk, bukan sebagai siswa biasa, tetapi sebagai gladiator di arena pembuktian diri: Asesmen Nasional Berbasis Komputer (ANBK).</p>



<p>Bagi mereka, layar komputer di hadapan bukanlah sekadar menampilkan soal-soal literasi dan numerasi. Layar itu adalah cermin dari perjuangan mereka. Setiap kata yang mereka baca adalah gema dari semangat belajar yang pernah terputus. Setiap angka yang mereka hitung adalah simbol dari langkah-langkah yang kembali mereka ayunkan menuju masa depan. Ini bukanlah sekadar ujian. Ini adalah deklarasi. Deklarasi bahwa belajar tidak mengenal usia, dan semangat tidak memiliki batas waktu.</p>



<figure class="wp-block-image size-full"><img loading="lazy" decoding="async" width="720" height="450" src="https://acf.or.id/wp-content/uploads/2025/08/1.png" alt="" class="wp-image-3683" srcset="https://acf.or.id/wp-content/uploads/2025/08/1.png 720w, https://acf.or.id/wp-content/uploads/2025/08/1-480x300.png 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 720px, 100vw" /></figure>



<p>Perjalanan ini adalah tentang menantang takdir. Tentang membuktikan kepada diri sendiri dan dunia bahwa menyerah hanyalah sebuah jeda, bukan akhir dari segalanya. Di wajah mereka, tergambar fokus dan kesungguhan—sebuah potret keberanian yang menggetarkan. Mereka membuktikan bahwa esensi pendidikan bukanlah tentang seberapa cepat kita berlari, melainkan tentang keberanian untuk terus melangkah, bahkan setelah terjatuh.</p>



<p>Keikutsertaan 16 warga belajar ini dalam ANBK telah menjadi lebih dari sekadar pemenuhan syarat akademis. Ia telah menjadi api yang menyulut kembali harapan, tidak hanya bagi mereka, tetapi bagi kita semua. Mereka adalah bukti hidup bahwa setiap langkah, sekecil apa pun, adalah bekal berharga untuk masa depan yang lebih cerah.</p>



<p>Kisah mereka adalah jantung dari PKBM Ceria. Sebuah semangat belajar tanpa batas, di mana setiap individu diberi ruang untuk tumbuh, berjuang, dan pada akhirnya, menang. Perjuangan mereka hari ini adalah mercusuar bagi mereka yang mungkin masih ragu di luar sana.</p>



<p>Karena di PKBM Ceria, kami tidak hanya membuka buku, kami membuka kembali kesempatan dan menyalakan kembali mimpi.</p>', 'Terbit'),
('ART-3512', 'Analisis Literasi dan Numerasi dalam Asesmen Kompetensi Minimum (AKM): Studi SD Juara Seluruh Indonesia', 'analisis-literasi-dan-numerasi-dalam-asesmen-kompetensi-minimum-akm-studi-sd-juara-seluruh-indonesia', 'riset-studi', 'Riset & Studi', 'cerianak', '11 Jul 2025', 'https://acf.or.id/wp-content/uploads/2025/07/Foto-Artikel-Juli-2025-01.jpg', 'Asesmen Kompetensi Minimum (AKM) merupakan tes kompetensi untuk mengukur pembelajaran kognitif siswa dengan dua kompetensi dasar yang diukur, yaitu literasi dan numerasi. Penelitia...', '<p>Asesmen Kompetensi Minimum (AKM) merupakan tes kompetensi untuk mengukur pembelajaran kognitif siswa dengan dua kompetensi dasar yang diukur, yaitu literasi dan numerasi. Penelitian ini bertujuan untuk menganalisis kemampuan literasi dan numerasi di SD Juara Se-Indonesia, serta mengidentifikasi faktor pendukung dan penghambat yang meningkatkan atau menurunkan literasi dan numerasi. Pendekatan penelitian ini adalah kualitatif dengan jenis penelitian komparatif-deskriptif. Sedangkan, untuk jenis data dalam penelitian ini menggunakan kualitatif dan kuantitatif. Data kuantatif bersumber dari data primer dari hasil wawancara mendalam dan data kuantitatif berasal dari data sekunder, seperti rapor pendidikan yang diterbitkan oleh Kemendikbud. Subjek penelitian data sekunder adalah 10 Sekolah Dasar Juara yang tersebar di seluruh Indonesia. Hasil penelitian menunjukkan bahwa rata-rata nilai dari tingkat literasi dan numerasi dari 10 sekolah Juara termasuk ke dalam kategori baik. Hal tersebut dikarenakan SD Juara Se-Indonesia memiliki lebih dari 70% murid yang mencapai kompetensi minimum literasi dan numerasi. Pada tahun 2024, tingkat literasinya mencapai 82.82% dan tingkat numerasi sebesar 74.85%. Setiap sekolah memiliki metode belajarnya masing-masing untuk meningkatkan literasi dan numerasi, seperti SDJ Jakarta Utara yang pengajaran yang menyenangkan dan kreativitas yang bervariasi. Namun, masih terdapat siswa yang memiliki minat belajar yang rendah, seperti yang terjadi di SD Juara Jayapura.<br><br>Bagaimana lengkapnya temuan dari studi ini, klik tombol di bawah untuk membaca</p>



<p></p>



<h2 class="wp-block-heading"><a href="https://acf.or.id/wp-content/uploads/2025/07/Analisis_Kemampuan_Literasi_dan_Numerasi_dalam_Asesmen_Kompetensi.pdf" data-type="link" data-id="https://acf.or.id/good-school/">Baca di Sini</a></h2>



<p></p>', 'Terbit'),
('ART-3507', 'PKBM Ceria Jayapura Diresmikan, Hadirkan Akses Pendidikan Non-Formal bagi Warga Papua', 'pkbm-ceria-jayapura-diresmikan-hadirkan-akses-pendidikan-non-formal-bagi-warga-papua', 'kabar-sekolah-daya-setara', 'Artikel Sekolah Daya Setara', 'cerianak', '17 Jun 2025', 'https://acf.or.id/wp-content/uploads/2025/06/photo_1_2025-06-17_16-13-06.jpg', 'Jayapura, 3 Mei 2025 – Upaya memperluas akses pendidikan non-formal di Papua kini mendapat penguatan melalui peresmian PKBM Ceria Jayapura pada Sabtu, 3 Mei 2025. Acara peresmian i...', '<p>Jayapura, 3 Mei 2025 – Upaya memperluas akses pendidikan non-formal di Papua kini mendapat penguatan melalui peresmian PKBM Ceria Jayapura pada Sabtu, 3 Mei 2025. Acara peresmian ini dilakukan oleh Bapak Ivan Supangat, Direktur ACF EduHub, didampingi oleh Bapak Damino, Kepala Sekolah SD Juara Jayapura.</p>



<p>PKBM Ceria Jayapura merupakan program pendidikan kesetaraan yang diinisiasi sebagai ruang belajar alternatif bagi masyarakat yang belum sempat menyelesaikan pendidikan formal. Kegiatan ini disupport penuh oleh Rumah Zakat, sebagai bagian dari komitmennya dalam mendukung pendidikan yang inklusif dan berkelanjutan di Indonesia, khususnya di wilayah timur.</p>



<figure class="wp-block-image size-large"><img loading="lazy" decoding="async" width="1024" height="640" src="https://acf.or.id/wp-content/uploads/2025/06/photo_2_2025-06-17_16-13-06-1024x640.jpg" alt="" class="wp-image-3509" srcset="https://acf.or.id/wp-content/uploads/2025/06/photo_2_2025-06-17_16-13-06-1024x640.jpg 1024w, https://acf.or.id/wp-content/uploads/2025/06/photo_2_2025-06-17_16-13-06-980x613.jpg 980w, https://acf.or.id/wp-content/uploads/2025/06/photo_2_2025-06-17_16-13-06-480x300.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) and (max-width: 980px) 980px, (min-width: 981px) 1024px, 100vw" /><figcaption class="wp-element-caption">PKBM Ceria</figcaption></figure>



<p>Acara peresmian dihadiri oleh berbagai tokoh dan mitra strategis yang memiliki kepedulian besar terhadap pendidikan di Papua. Hadir dalam kegiatan tersebut Ketua BGP Papua Ibu Fatkhurohmah, Ketua Prodi PGMI IAIN Fattahul Muluk Papua Bapak Didik Efendi, Pengawas Gugus IX Ibu Siti Sunah Zami, serta Branch Manager Rumah Zakat Jayapura, Bapak Yusup Siranda. Berbagai pihak yang turut menghadiri acara ini juga mendukung penuh kegiatan PKBM ini sebagai bagian dari ekosistem pendidikan yang lebih luas, yang mampu merangkul semua kalangan, termasuk anak putus sekolah dan masyarakat dewasa yang ingin melanjutkan pendidikan.</p>



<h2 class="wp-block-heading"><a href="https://acf.or.id/neng-komara-anak-petani-yang-raih-medali-emas-di-festival-islami-nasional-2025/" data-type="link" data-id="https://acf.or.id/good-school/">Baca Juga : Neng Komara, Anak Petani yang Raih Medali Emas di Festival Islami Nasional 2025</a></h2>



<p>PKBM Ceria Jayapura akan menyelenggarakan program pendidikan kesetaraan Paket A, B, dan C, serta pelatihan keterampilan berbasis kebutuhan lokal. Kehadirannya diharapkan menjadi solusi konkret dalam membangun masyarakat pembelajar di tanah Papua.</p>', 'Terbit'),
('ART-3499', 'Zea Elmaira Aryanto, raih 2 penghargaan Wisuda Tahfidz ke-4 SD Juara Semarang', 'zea-elmaira-aryanto-raih-2-penghargaan-wisuda-tahfidz-ke-4-sd-juara-semarang', 'kabar-sekolah-juara', 'Artikel Sekolah Juara', 'cerianak', '23 Mei 2025', 'https://acf.or.id/wp-content/uploads/2025/05/postingan123.jpg', 'Putri dari pasangan Bpk Rifki dan Ibu Erni tersebut meraih 2 penghargaan sekaligus dalam acara wisuda tahfidz SD Juara Semarang ke-4 yang dilaksanakan pada hari Ahad, 4 Mei 2025. S...', '<p>Putri dari pasangan Bpk Rifki dan Ibu Erni tersebut meraih 2 penghargaan sekaligus dalam acara wisuda tahfidz SD Juara Semarang ke-4 yang dilaksanakan pada hari Ahad, 4 Mei 2025.</p>



<p>Selain kategori siswa termuda, siswi yang akrab di panggil Zea ini juga mendapat penghargaan sebagai peserta terbaik 2 dalam ujian tahfidz yang telah dilaksanakan oleh tim penguji SD Juara Semarang pada 25 April 2025 lalu.</p>



<p>Terlihat senyum bahagia saat mendapatkan reward dari kepala sekolah, Zea berteriak kecil kepada ayahnya yang duduk di kursi tamu undangan dari atas panggung &#8220;Ayah, aku dapat 2&#8221;.</p>



<figure class="wp-block-image size-large is-resized"><img loading="lazy" decoding="async" width="1024" height="640" src="https://acf.or.id/wp-content/uploads/2025/05/3-1024x640.jpg" alt="" class="wp-image-3500" style="width:500px" srcset="https://acf.or.id/wp-content/uploads/2025/05/3-1024x640.jpg 1024w, https://acf.or.id/wp-content/uploads/2025/05/3-980x613.jpg 980w, https://acf.or.id/wp-content/uploads/2025/05/3-480x300.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) and (max-width: 980px) 980px, (min-width: 981px) 1024px, 100vw" /></figure>



<p>Kisahnya menjadi inspirasi bagi orangtua wali yang hadir pada saat acara wisuda tersebut. Menurut cerita ayahnya, pernah suatu ketika muroja&#8217;ah dirumah mengalami drama yang cukup panjang. Dari jadwal mengaji 1 jam yang dilakukan selepas maghrib, 55 menit berantem dan tersisa 5 menit untuk Zea bisa mengaji.</p>



<p>Kesabaran ayah dan ibunya dalam mendidik Zea kini menjadi buah yang manis. Mengingat Zea baru duduk di kelas 2, namun telah selesai menghafal juz 30. Sebuah capaian yang tidak semua siswa dapat melakukannya.</p>



<p>Dalam sambutannya sebagai perwakilan orangtua wali, Ayah Zea berpesan, &#8220;apa yang ditanam oleh orangtua dengan kuat kepada anak, akan menumbuhkan pohon yang kuat cabangnya menjulang ke langit. Beliau kemudian menyebutkan Q.S ibrahim : 24.</p>



<p>Beliau juga berpesan untuk senantiasa mendoakan anak dengan istiqomah, &#8220;barangkali usaha kita tidak sampai, tapi doa yang kita langitkan yang akan merubah perilaku anak-anak kita&#8221;.</p>



<p>Perlu diketahui, Wisuda tahfidz SD Juara Semarang tahun ini diikuti oleh 27 siswa dengan berbagai kategori hafalan. Mulai dari Juz 30 hingga juz 27.</p>



<p>Terbaik pertama diraih oleh Kak Muthia dari kelas 6 dan terbaik 3 diraih oleh Kak Kholid dari kelas 5. Sedangkan Peserta termuda duduk di kelas 2, Kak Aslan, Kak Zea, dan Kak Nisa.</p>



<p>Barakallah kak Zea dan teman-teman. Semoga istiqomah dalam menghafal yaa..</p>



<p>Kontributor : Syakir M Z</p>', 'Terbit'),
('ART-3502', 'Pembiasaan Pagi di SD Juara Cilegon', 'pembiasaan-pagi-di-sd-juara-cilegon', 'kabar-sekolah-juara', 'Artikel Sekolah Juara', 'cerianak', '23 Mei 2025', 'https://acf.or.id/wp-content/uploads/2025/05/2.jpg', 'Cilegon, 09 Mei 2025Membaca dzikir Al matsurat dan shalat Dhuha merupakan kegiatan rutin yang dilaksanakan di SD Juara Cilegon sebelum kegiatan belajar mengajar di mulai. Pembiasaa...', '<p>Cilegon, 09 Mei 2025<br>Membaca dzikir Al matsurat dan shalat Dhuha merupakan kegiatan rutin yang dilaksanakan di SD Juara Cilegon sebelum kegiatan belajar mengajar di mulai. Pembiasaan pagi ini secara rutin dilaksanakan setiap hari yaitu dari hari Senin &#8211; hari Jum&#8217;at, diawali dengan berwudhu, membaca Al matsurat dilanjutkan dengan sholat dhuha 2 rokaat bagi siswa kelas rendah dan 4 rokaat bagi siswa kelas atas.</p>



<p>Tujuan pembiasaan pagi ini salah satunya adalah untuk membentuk karakter anak menjadi pribadi yang Sholeh dan Sholehah, serta terbiasa melakukan ibadah Sunnah khususnya sholat Dhuha.</p>



<p>Selain itu pembiasaan pagi ini juga bertujuan untuk memberikan penanaman motivasi kepada siswa bahwa belajar itu harus diiringi dengan berdoa terlebih dahulu, memohon pertolongan kepada Allah SWT untuk memberikan kemudahan serta kecerdasan kepada diri kita.</p>



<p>&#8220;Alhamdulillah, kegiatan pembiasaan pagi ini berjalan dengan baik setiap hari bahkan disaat siswa liburpun, siswa masih tetap melakukan sholat Dhuha di rumah&#8221;<br>Ungkap Bu Ais selaku salah satu guru SD Juara Cilegon.</p>', 'Terbit'),
('ART-3496', 'Neng Komara, Anak Petani yang Raih Medali Emas di Festival Islami Nasional 2025', 'neng-komara-anak-petani-yang-raih-medali-emas-di-festival-islami-nasional-2025', 'kabar-sekolah-daya-setara', 'Artikel Sekolah Daya Setara', 'cerianak', '23 Mei 2025', 'https://acf.or.id/wp-content/uploads/2025/05/1.jpg', 'Lembang, [14 Maret 2025] – Neng Komara, seorang anak petani kecil dari Desa Mekarwangi, Lembang, telah meraih medali emas di Festival Islami Nasional 2025 kategori bahasa Indonesia...', '<p>Lembang, [14 Maret 2025] &#8211; Neng Komara, seorang anak petani kecil dari Desa Mekarwangi, Lembang, telah meraih medali emas di Festival Islami Nasional 2025 kategori bahasa Indonesia. Prestasi ini membuktikan bahwa Neng Komara dapat bersaing di tingkat nasional dan menjadi inspirasi bagi banyak orang.</p>



<p>Neng Komara, yang lahir pada tanggal 22 Mei 2004, merupakan anak dari pasangan Aep Acun dan Ai Komala. Meskipun putus sekolah di kelas 10 SMA Mekarwangi, ia tidak menyerah dan melanjutkan pendidikannya di PKBM Ceria melalui program kesetaraan.</p>



<p>Sambil belajar, Neng Komara juga bekerja sebagai packaging arumanis di rumah untuk memenuhi kebutuhan sehari-hari. Semangat dan dedikasi tinggi yang dimilikinya telah membawanya meraih prestasi yang gemilang.</p>



<p>&#8220;Kami sangat bangga dengan prestasi Neng Komara. Ia telah membuktikan bahwa dengan kerja keras dan dedikasi, seseorang dapat meraih kesuksesan meskipun berasal dari latar belakang yang sederhana,&#8221; kata Pak Aep Saepudin Kepala PKBM Ceria Lembang</p>



<p>Prestasi Neng Komara diharapkan dapat menjadi inspirasi bagi banyak orang, terutama bagi anak-anak muda yang berasal dari latar belakang yang sederhana.</p>', 'Terbit'),
('ART-3404', 'Keseruan Webinar Implementasi CASEL di Kelas', 'keseruan-webinar-implementasi-casel-di-kelas', 'guruverseid', 'Guruverse.ID', 'acforid', '13 Nov 2024', 'https://acf.or.id/wp-content/uploads/2024/11/Foto-Artikel-November-02.jpg', 'Pada 31 Oktober, Ceria Training Center, di bawah naungan Anak Ceria Foundation, menyelenggarakan webinar bertajuk “Guru Berdaya, Kelas Berkarakter: Implementasi CASEL di Kelas.” We...', '<p>Pada 31 Oktober, Ceria Training Center, di bawah naungan Anak Ceria Foundation, menyelenggarakan webinar bertajuk “Guru Berdaya, Kelas Berkarakter: Implementasi CASEL di Kelas.” Webinar ini dihadiri oleh guru-guru dari berbagai latar belakang yang ingin mengembangkan pendekatan sosial dan emosional dalam proses belajar mengajar.</p>



<p>Webinar dimulai dengan pembacaan ayat suci Al-Qur&#8217;an dan dilanjutkan dengan pembukaan, materi, serta sesi diskusi. Bu Furri Kurnia Aditama, selaku narasumber, menyampaikan pentingnya penerapan pembelajaran sosial emosional (CASEL) di sekolah untuk mendukung kesejahteraan emosional siswa dan meningkatkan pencapaian akademik. Ia menjelaskan lima kompetensi utama CASEL yang perlu dikembangkan di kelas, yaitu kesadaran diri, pengelolaan diri, kesadaran sosial, keterampilan berelasi, dan pengambilan keputusan yang bertanggung jawab.</p>



<p></p>



<figure class="wp-block-image size-full"><img loading="lazy" decoding="async" width="640" height="338" src="https://acf.or.id/wp-content/uploads/2024/11/Foto-Artikel-November-03.jpg" alt="" class="wp-image-3406" srcset="https://acf.or.id/wp-content/uploads/2024/11/Foto-Artikel-November-03.jpg 640w, https://acf.or.id/wp-content/uploads/2024/11/Foto-Artikel-November-03-480x254.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 640px, 100vw" /></figure>



<p></p>



<p>Saat sesi diskusi, salah satu peserta, Bu Susan, menanyakan mengenai tantangan yang sering dihadapi guru dalam menerapkan CASEL di kelas, terutama ketika harus berhadapan dengan anak-anak dari berbagai latar belakang emosional dan pengasuhan yang berbeda. Bu Furri menjawab dengan menekankan pentingnya kreativitas dan adaptasi dalam menghadapi tantangan tersebut. Salah satu strategi yang beliau gunakan adalah metode STOP, yaitu berhenti untuk mengendalikan diri, melakukan observasi dan refleksi, baru kemudian melanjutkan aktivitas.</p>



<h2 class="wp-block-heading"><a href="https://acf.or.id/intip-keseruan-webinar-educational-comic/" data-type="link" data-id="https://acf.or.id/good-school/">Baca Juga : Intip Keseruan Webinar Educational Comic</a></h2>



<p></p>



<figure class="wp-block-image size-full"><img loading="lazy" decoding="async" width="640" height="337" src="https://acf.or.id/wp-content/uploads/2024/11/Foto-Artikel-November-04.jpg" alt="" class="wp-image-3407" srcset="https://acf.or.id/wp-content/uploads/2024/11/Foto-Artikel-November-04.jpg 640w, https://acf.or.id/wp-content/uploads/2024/11/Foto-Artikel-November-04-480x253.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 640px, 100vw" /></figure>



<p>Acara ditutup dengan foto bersama dan doa, yang menjadi simbol harapan agar para guru dapat semakin berdaya dalam mengimplementasikan CASEL di kelas. Dengan penerapan CASEL, para guru tidak hanya membangun generasi yang cerdas secara akademis, namun juga kuat secara emosional dan sosial.</p>



<p>Webinar ini diharapkan memberikan inspirasi bagi guru-guru untuk terus mengembangkan inovasi dalam mendidik karakter siswa.</p>', 'Terbit'),
('ART-3400', 'Prestasi Emas Jibril Nasution di English and Math Olympiad', 'prestasi-emas-jibril-nasution-di-english-and-math-olympiad', 'kabar-sekolah-juara', 'Artikel Sekolah Juara', 'acforid', '7 Nov 2024', 'https://acf.or.id/wp-content/uploads/2024/11/Foto-Artikel-November-01.jpg', 'Ananda A A Jibril El Difa Nasution kembali menorehkan prestasi membanggakan. Setelah pada 13 Oktober 2024 lalu berhasil meraih Medali Perak dalam Kompetisi Junior Science Olympiad ...', '<p>Ananda A A Jibril El Difa Nasution kembali menorehkan prestasi membanggakan. Setelah pada 13 Oktober 2024 lalu berhasil meraih Medali Perak dalam Kompetisi Junior Science Olympiad yang diselenggarakan oleh POSI di kategori Bahasa Inggris, kini Jibril kembali menunjukkan kepiawaiannya di tingkat nasional. Pada 31 Oktober 2024, Jibril berhasil meraih Medali Emas dan meraih posisi Juara 1 dalam kategori English and Math Olympiad Competition dalam event Gemilang Prestasi Namira.</p>



<p>Kompetisi tersebut bukanlah tantangan yang mudah. Jibril harus bersaing dengan 132 siswa terbaik dari berbagai sekolah dasar unggulan dan internasional di Kota Medan. Dengan kemampuan dan persiapan yang matang, Jibril berhasil mengumpulkan nilai tertinggi dan menyingkirkan para peserta lainnya. Prestasi ini merupakan buah dari kerja keras, dedikasi, dan semangatnya dalam belajar.</p>



<p>Selain prestasi akademik, kemenangan ini juga mencerminkan tekad kuat Jibril untuk mencapai cita-citanya. Dukungan keluarga, guru, dan teman-teman tentu menjadi salah satu dorongan yang turut membawa Jibril hingga ke tahap ini.</p>



<p>Insya Allah, dalam waktu dekat Jibril akan kembali mengikuti berbagai kompetisi olimpiade lainnya. Mari kita doakan semoga Jibril terus diberikan kelancaran dan kesuksesan dalam setiap langkahnya. Tetap semangat belajar, Jibril, untuk meraih impian dan memberikan inspirasi bagi teman-teman sebaya.</p>



<p>Semoga prestasi yang diraih Jibril ini menjadi motivasi bagi siswa-siswa lainnya untuk terus berjuang dan berprestasi.<br><br>#anakceriafoundation #prestasi #SDJuaraMedan</p>', 'Terbit'),
('ART-3135', 'Aksi Solidaritas SD Juara Jakarta Selatan untuk Palestina', 'aksi-solidaritas-sd-juara-jakarta-selatan-untuk-palestina', 'kabar-sekolah-juara', 'Artikel Sekolah Juara', 'acforid', '10 Okt 2024', 'https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-10.jpg', 'Jakarta – SD Juara Jakarta Selatan menggelar aksi solidaritas untuk Palestina pada Senin pagi, 7 Oktober 2024. Acara ini diikuti oleh seluruh siswa, guru, dan staf sekolah sebagai ...', '<p>Jakarta – SD Juara Jakarta Selatan menggelar aksi solidaritas untuk Palestina pada Senin pagi, 7 Oktober 2024. Acara ini diikuti oleh seluruh siswa, guru, dan staf sekolah sebagai bentuk dukungan dan kepedulian terhadap kondisi yang terjadi di Palestina.</p>



<p>Acara dimulai dengan pengibaran dua bendera, yakni bendera Merah Putih dan bendera Palestina, sebagai simbol persatuan dan solidaritas antarbangsa. Upacara berlangsung dengan khidmat, diiringi rasa kebersamaan dari seluruh peserta yang hadir.</p>



<p>Dalam kesempatan tersebut, Ade Agung Saputra sebagai pembina upacara memberikan amanat yang menegaskan pernyataan sikap atas situasi yang sedang terjadi di Palestina, menyoroti pentingnya perdamaian dan hak asasi manusia di seluruh dunia. “Apa yang terjadi di Palestina adalah persoalan kemanusiaan yang harus kita pahami bersama. Kita, sebagai bagian dari dunia, harus bersatu untuk memperjuangkan hak-hak mereka yang tertindas. Karena sesungguhnya kemerdekaan itu ialah hak segala bangsa dan oleh sebab itu, maksa penjajahan di atas dunia harus dihapuskan. ” tegas Ade Agung Saputra dalam pidatonya.</p>



<p></p>



<h2 class="wp-block-heading"><a href="https://acf.or.id/aksi-solidaritas-sds-persa-setahun-serangan-israel-ke-palestina/" data-type="link" data-id="https://acf.or.id/good-school/">Baca Juga : Aksi Solidaritas SDS Persa Setahun Serangan Israel ke Palestina</a></h2>



<p></p>



<p>Beliau juga mengatakan dengan cara kita berempati dan partisipasi dalam kegiatan infak kepedulian, selalu mendoakan kebaikan untuk mereka, serta giat belajar adalah bentuk rasa bersyukur kepada Allah dan mencerminkan bahwa kita adalah warga negara yang berakhlak mulia.</p>



<figure class="wp-block-image size-full"><img loading="lazy" decoding="async" width="640" height="400" src="https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-11.jpg" alt="" class="wp-image-3138" srcset="https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-11.jpg 640w, https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-11-480x300.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 640px, 100vw" /></figure>



<p>Setelah amanat disampaikan, acara dilanjutkan dengan penggalangan donasi untuk saudara kita di Palestina. Alhamdulillah, donasi keluarga SD Juara JakSel untuk saudara kita di Palestina terkumpul sebesar Rp 3.085.000,-.<br>Acara pun ditutup dengan doa bersama, memohon agar perdamaian segera tercapai dan kekerasan dapat dihentikan. Doa dipimpin oleh Abdul Ghofur, yang mengajak seluruh hadirin untuk mendoakan keselamatan dan kesejahteraan bagi rakyat Palestina.</p>



<figure class="wp-block-image size-full"><img loading="lazy" decoding="async" width="640" height="400" src="https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-12.jpg" alt="Peduli Palestina" class="wp-image-3139" srcset="https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-12.jpg 640w, https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-12-480x300.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 640px, 100vw" /></figure>



<p>Acara ditutup dengan penuh rasa haru dan kekhidmatan, menunjukkan bahwa kepedulian terhadap sesama adalah hal penting yang harus terus dipupuk sejak dini.</p>



<p>From the river to sea, Palestine will be free! AllahuAkbar!✊🇵🇸</p>



<p>Kontributor: Qara Zahara Hanum<br><br>#AnakCeriaFoundation #Palestina #FreePalestine</p>', 'Terbit'),
('ART-3132', 'Aksi Solidaritas SDS Persa Setahun Serangan Israel ke Palestina', 'aksi-solidaritas-sds-persa-setahun-serangan-israel-ke-palestina', 'kabar-sekolah-juara', 'Artikel Sekolah Juara', 'acforid', '10 Okt 2024', 'https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-09.jpg', 'Setahun sudah serangan Israel ke Palestina terjadi sejak 7 Oktober 2023. Selama 365 hari rakyat Palestina khususnya di Jalur Gaza dan Rafa menghadapi serangan rudal, pemboman dan s...', '<p></p>



<p>Setahun sudah serangan Israel ke Palestina terjadi sejak 7 Oktober 2023. Selama 365 hari rakyat Palestina khususnya di Jalur Gaza dan Rafa menghadapi serangan rudal, pemboman dan suara tembakan. Namun jika dilihat dari Sejarah konflik Israel dan Palestina sudah berlangsung selama puluhan bahkan ratusan tahun.</p>



<p>Tidak terhitung lagi berapa orang yang telah gugur sebagai Syuhada. Hidup dalam keadaan terluka bahkan cacat. Berapa juta jiwa yang kehilangan rumah. Hidup kelaparan dan kedinginan. Hidup di tenda pengungsian, tanpa air bersih dan listrik.</p>



<p>Sebagai Bangsa yang menjunjung tinggi kemerdekaan, Indonesia menyokong penuh kemerdekaan Bangsa Palestina. Begitupun SDS Persa “Sekolah Juara Medan” merasa terpanggil untuk memberikan dukungan dan doa sebagai bentuk solidaritas kepada Bangsa Palestina.</p>



<p>Mengambil momentum satu tahun Agresi, hari ini Senin 07 Oktober 2024 SDS Persa “Sekolah Juara Medan” mengadakan kampanye aksi solidaritas Palestina. Bertepatan dengan upacara bendera, aksi solidaritas berlangsung khidmat. Dalam Kata Sambutannya Kepala Sekolah Ibu Sri Budiarti, mengajak warga sekolah terus memberikan dukungan dan mendoakan kemerdekaan bangsa palestina. Seluruh siswa juga diajak menyanyikan lagu Atuna Tufuli sambil mengibarkan bendera Palestina.<br><br>#AnakCeriaFoundation #Palestina #FreePalestine</p>', 'Terbit'),
('ART-3095', 'Beberapa Cara Mengatasi Stres Yang Bisa Anda Coba', 'beberapa-cara-mengatasi-stres-yang-bisa-anda-coba', 'artikel', 'Artikel', 'acforid', '9 Okt 2024', 'https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-08.jpg', 'Setiap orang pasti pernah mengalami stres. Entah itu karena beban pekerjaan, masalah pribadi, atau tekanan hidup sehari-hari, stres dapat berdampak negatif pada kesehatan fisik dan...', '<p>Setiap orang pasti pernah mengalami stres. Entah itu karena beban pekerjaan, masalah pribadi, atau tekanan hidup sehari-hari, stres dapat berdampak negatif pada kesehatan fisik dan mental jika tidak dikelola dengan baik. Untuk itu, dalam rangka Hari Kesehatan Jiwa, mari kita pelajari berbagai cara sederhana dan efektif untuk meredakan stres. Berikut beberapa metode yang dapat membantu menjaga kesehatan mental dan membawa keseimbangan dalam hidup.</p>



<h3 class="wp-block-heading">1. Olahraga Rutin</h3>



<p>Olahraga adalah salah satu cara paling efektif untuk mengatasi stres. Ketika kita berolahraga, tubuh melepaskan endorfin, hormon yang meningkatkan suasana hati dan mengurangi rasa sakit. Aktivitas fisik seperti jogging, yoga, atau berenang juga membantu mengalihkan perhatian dari pikiran negatif dan memberikan waktu untuk fokus pada diri sendiri.</p>



<p>Tidak perlu melakukan olahraga berat. Cukup dengan jalan santai di pagi hari atau yoga ringan di rumah bisa membantu mengurangi stres dan membuat tubuh merasa lebih bugar.</p>



<h3 class="wp-block-heading">2. Meditasi dan Mindfulness</h3>



<p>Meditasi dan mindfulness adalah teknik yang fokus pada menenangkan pikiran dan mengarahkan perhatian penuh pada saat ini. Dengan bermeditasi, kita melatih pikiran untuk melepaskan kekhawatiran masa lalu dan kecemasan tentang masa depan. Ini sangat efektif dalam membantu kita merasa lebih rileks dan fokus.</p>



<p>Penelitian telah menunjukkan bahwa meditasi dapat menurunkan kadar hormon stres dalam tubuh, meningkatkan kualitas tidur, dan mengurangi gejala depresi serta kecemasan.</p>



<h3 class="wp-block-heading">3. Hobi Kreatif</h3>



<p>Mengembangkan hobi kreatif seperti melukis, menulis, atau bermain musik adalah cara yang menyenangkan untuk melepaskan stres. Saat kita tenggelam dalam aktivitas yang kita nikmati, kita memberikan diri kita waktu untuk bersantai dan mengalihkan fokus dari tekanan sehari-hari.</p>



<p>Hobi juga memberi ruang untuk berekspresi secara positif. Dalam melukis, misalnya, kita bisa menyalurkan emosi yang mungkin sulit diungkapkan dengan kata-kata.</p>



<h3 class="wp-block-heading">4. Tidur yang Cukup dan Berkualitas</h3>



<p>Kurang tidur bisa memperburuk tingkat stres dan membuat kita lebih sulit mengelola emosi. Oleh karena itu, menjaga pola tidur yang baik sangat penting untuk kesehatan mental. Tidur yang cukup dan berkualitas membantu tubuh memulihkan diri dari kelelahan fisik dan mental, serta memperbaiki mood.</p>



<p>Cobalah untuk tidur setidaknya 7-8 jam per malam, hindari gadget sebelum tidur, dan ciptakan lingkungan tidur yang nyaman untuk mendapatkan kualitas tidur yang lebih baik.</p>



<p></p>



<h2 class="wp-block-heading"><a href="https://acf.or.id/manfaat-biji-nangka-sumber-nutrisi-yang-sering-diabaikan/" data-type="link" data-id="https://acf.or.id/good-school/">Baca Juga : Manfaat Biji Nangka</a></h2>



<p></p>



<h3 class="wp-block-heading">5. Berbagi Cerita dengan Orang Terdekat</h3>



<p>Terkadang, hal paling sederhana yang bisa kita lakukan untuk meredakan stres adalah dengan berbicara. Mengungkapkan apa yang kita rasakan kepada orang terdekat, baik itu teman atau keluarga, dapat membantu melegakan perasaan. Ketika kita berbagi cerita, kita mungkin menemukan perspektif baru atau hanya merasa lebih baik karena didengar.</p>



<p>Berbagi cerita juga dapat memperkuat hubungan sosial, yang merupakan salah satu aspek penting dalam menjaga kesehatan mental.</p>



<h3 class="wp-block-heading">6. Shalat dan Ibadah Lainnya</h3>



<p>Bagi yang beragama Islam, shalat adalah cara spiritual yang sangat efektif untuk melepaskan stres. Shalat bukan hanya ibadah, tetapi juga momen untuk merenung, menenangkan hati, dan mendekatkan diri kepada Allah. Dalam shalat, kita mengingat bahwa segala sesuatu berada di bawah kuasa Allah dan melepaskan diri dari rasa khawatir yang berlebihan.</p>



<p>Allah berfirman: <em>“Ketahuilah, hanya dengan mengingat Allah hati menjadi tenteram.”</em> (QS. Ar-Ra’d: 28). Ayat ini mengingatkan kita bahwa mendekatkan diri kepada-Nya dapat membawa kedamaian jiwa dan ketenangan batin.</p>



<h3 class="wp-block-heading">7. Mengatur Waktu dengan Baik</h3>



<p>Manajemen waktu yang baik bisa mengurangi perasaan kewalahan dan stres. Buatlah daftar prioritas dari tugas-tugas yang harus diselesaikan dan atur jadwal dengan realistis. Dengan mengelola waktu secara efektif, kita bisa mengurangi rasa tertekan dan memberi lebih banyak waktu untuk beristirahat.</p>



<p>Membagi waktu antara pekerjaan dan waktu pribadi secara seimbang juga penting agar tidak terjebak dalam rutinitas yang melelahkan.</p>



<h3 class="wp-block-heading">8. Menghabiskan Waktu di Alam</h3>



<p>Berjalan di taman, bersepeda di pegunungan, atau hanya duduk menikmati udara segar di pantai dapat membantu menurunkan stres. Alam memiliki kekuatan menenangkan yang alami, dan berada di alam terbuka bisa membuat kita merasa lebih tenang dan rileks.</p>



<p>Penelitian menunjukkan bahwa menghabiskan waktu di alam, bahkan hanya beberapa menit, dapat mengurangi tekanan darah, tingkat kecemasan, dan meningkatkan suasana hati.</p>



<h3 class="wp-block-heading">Kesimpulan</h3>



<p>Mengelola stres adalah bagian penting dari menjaga kesehatan jiwa. Setiap orang memiliki cara yang berbeda untuk meredakan stres, jadi penting untuk menemukan metode yang sesuai dengan kebutuhan masing-masing. Apakah itu melalui olahraga, meditasi, atau melalui ibadah seperti shalat, yang paling penting adalah memberikan diri kita waktu untuk beristirahat dan merawat kesehatan mental.</p>



<p>Mari rayakan Hari Kesehatan Jiwa dengan lebih peduli pada diri sendiri dan orang lain. Dengan menjaga kesehatan mental, kita bisa hidup lebih bahagia dan produktif!<br><br>#AnakCeriaFoundation #HariKesehatanJiwa #MentalHealth</p>', 'Terbit'),
('ART-3087', 'Intip Keseruan Webinar Educational Comic', 'intip-keseruan-webinar-educational-comic', 'guruverseid', 'Guruverse.ID', 'acforid', '9 Okt 2024', 'https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-03.jpg', 'Anak Ceria Foundation dengan bangga menyelenggarakan webinar bertajuk “Educational Comic” pada Sabtu, 21 September 2024. Acara ini menjadi wadah inspiratif untuk para pendidik, ora...', '<p>Anak Ceria Foundation dengan bangga menyelenggarakan webinar bertajuk “Educational Comic” pada Sabtu, 21 September 2024. Acara ini menjadi wadah inspiratif untuk para pendidik, orang tua, dan pemerhati pendidikan yang ingin menciptakan suasana belajar yang lebih menarik dan interaktif bagi anak-anak. Dipandu oleh Achmad Ghozali, S.Pd, seorang pendidik berpengalaman dan SEAMOLEC Trainer resmi, webinar ini menyajikan metode pembelajaran yang segar dan menyenangkan melalui penggunaan komik sebagai media edukatif.</p>



<h3 class="wp-block-heading">Menariknya Pembelajaran dengan Komik</h3>



<p>Pada sesi utama, Achmad Ghozali menjelaskan bagaimana komik dapat menjadi alat yang efektif dalam proses belajar mengajar. Komik tidak hanya menampilkan cerita yang menghibur, tetapi juga mampu menyampaikan materi pembelajaran dengan cara yang lebih visual dan mudah dipahami oleh anak-anak. Dengan kombinasi gambar dan teks, komik dapat menarik minat anak-anak untuk lebih terlibat dalam pelajaran, sehingga mereka tidak merasa bosan atau terbebani dengan materi yang diberikan.</p>



<figure class="wp-block-image size-full"><img loading="lazy" decoding="async" width="640" height="337" src="https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-05.jpg" alt="Educational Comic" class="wp-image-3088" srcset="https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-05.jpg 640w, https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-05-480x253.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 640px, 100vw" /><figcaption class="wp-element-caption">Educational Comic</figcaption></figure>



<p>Menurut Achmad, salah satu kelebihan komik adalah kemampuannya untuk memvisualisasikan konsep abstrak yang sulit dipahami melalui teks saja. “Ketika kita mengajarkan konsep yang rumit, terutama untuk anak-anak yang lebih muda, komik dapat membantu mereka untuk lebih memahami materi dengan cepat. Anak-anak secara alami tertarik pada gambar dan cerita, sehingga komik bisa menjadi media yang ideal,” ujar Achmad.</p>



<p></p>



<h2 class="wp-block-heading"><a href="https://acf.or.id/dampak-ketidakharmonisan-orang-tua-terhadap-anak-mengapa-kita-harus-peduli/" data-type="link" data-id="https://acf.or.id/good-school/">Baca Juga : Keseruan Webinar Stop Bullying</a></h2>



<p></p>



<h3 class="wp-block-heading">Sesi Tanya Jawab yang Interaktif</h3>



<p>Salah satu sorotan dari webinar ini adalah sesi tanya jawab yang berlangsung hangat dan interaktif. Para peserta diberikan kesempatan untuk bertanya dan berbagi pengalaman mereka dalam menggunakan metode komik di kelas atau di rumah. Pertanyaan-pertanyaan dari peserta mencakup berbagai topik, mulai dari bagaimana memulai membuat komik edukatif, hingga cara terbaik memanfaatkan komik dalam kurikulum yang sudah ada.</p>



<figure class="wp-block-image size-full"><img loading="lazy" decoding="async" width="640" height="337" src="https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-06.jpg" alt="Educational Comic" class="wp-image-3089" srcset="https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-06.jpg 640w, https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-06-480x253.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 640px, 100vw" /></figure>



<p>Sesi ini memberikan banyak wawasan baru bagi para peserta, yang merasa lebih percaya diri dalam mencoba pendekatan baru ini di lingkungan belajar masing-masing. Beberapa peserta bahkan berbagi cerita sukses mereka dalam menerapkan komik sebagai alat bantu belajar, menambah semangat seluruh peserta untuk terus berinovasi.</p>



<h3 class="wp-block-heading">Terima Kasih kepada Para Peserta</h3>



<figure class="wp-block-image size-full"><img loading="lazy" decoding="async" width="640" height="337" src="https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-07.jpg" alt="" class="wp-image-3090" srcset="https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-07.jpg 640w, https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-07-480x253.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 640px, 100vw" /><figcaption class="wp-element-caption">Educational Comic</figcaption></figure>



<p>Anak Ceria Foundation mengucapkan terima kasih yang sebesar-besarnya kepada semua peserta yang telah berpartisipasi dalam webinar ini. Antusiasme dan keterlibatan aktif dari para peserta membuat acara ini menjadi semakin bermakna. Bersama-sama, kita sedang membangun masa depan pendidikan yang lebih ceria dan menyenangkan bagi anak-anak Indonesia.</p>



<p>Anak Ceria Foundation bersama Ceria Training Center berkomitmen untuk terus mendukung perkembangan pendidikan yang kreatif dan inovatif melalui berbagai program pelatihan dan edukasi. Dengan langkah kecil seperti penggunaan komik dalam pendidikan, kita dapat menciptakan perubahan positif yang berdampak besar bagi masa depan anak-anak.</p>



<p>Mari terus menciptakan ruang belajar yang penuh keceriaan dan inovasi!</p>



<p></p>



<p>#AnakCeriaFoundation #CeriaTrainingCenter #EducationalComic #Comic</p>', 'Terbit'),
('ART-3064', 'Batik: Warisan Budaya Indonesia yang Mendunia', 'batik-warisan-budaya-indonesia-yang-mendunia', 'artikel', 'Artikel', 'acforid', '3 Okt 2024', 'https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-02.jpg', 'Setiap tanggal 2 Oktober, Indonesia merayakan Hari Batik Nasional sebagai bentuk penghargaan dan kebanggaan atas batik yang telah diakui sebagai warisan budaya dunia oleh UNESCO. B...', '<p>Setiap tanggal 2 Oktober, Indonesia merayakan <strong>Hari Batik Nasional</strong> sebagai bentuk penghargaan dan kebanggaan atas batik yang telah diakui sebagai warisan budaya dunia oleh UNESCO. Batik bukan sekadar kain bermotif indah, tetapi juga simbol identitas bangsa yang kaya akan makna historis, filosofis, dan kultural. Di dalam setiap helai batik, terkandung cerita yang merepresentasikan perjalanan panjang bangsa Indonesia.</p>



<h3 class="wp-block-heading">Sejarah Batik di Indonesia</h3>



<p>Batik telah ada di Indonesia sejak zaman kerajaan, terutama di pulau Jawa. Pada masa itu, batik menjadi pakaian eksklusif yang hanya dipakai oleh keluarga kerajaan, para bangsawan, dan tokoh penting. Motif batik dibuat secara manual dengan tangan melalui teknik yang rumit, sehingga setiap motif memiliki arti khusus. Misalnya, motif <strong>batik parang</strong> hanya boleh dipakai oleh raja dan kerabat istana karena melambangkan kekuasaan dan keberanian.</p>



<p>Selain itu, batik juga sering digunakan sebagai simbol status sosial dan spiritual. Batik yang dipakai dalam upacara adat atau acara keagamaan memiliki nilai sakral dan filosofi yang dalam. Inilah yang membuat batik bukan sekadar kain, tetapi juga wujud identitas budaya yang sarat makna.</p>



<h3 class="wp-block-heading">Pengakuan Sebagai Warisan Budaya Dunia</h3>



<p>Perjalanan batik dalam mendapatkan pengakuan internasional dimulai pada tahun 2009. Pada 2 Oktober 2009, batik resmi diakui oleh UNESCO sebagai <strong>Warisan Budaya Takbenda Dunia</strong>. Pengakuan ini merupakan penghargaan atas keunikan, kerumitan, dan keberlanjutan tradisi pembuatan batik yang masih dilestarikan oleh masyarakat Indonesia.</p>



<p>Pengakuan dari UNESCO bukan hanya sekadar status internasional, tetapi juga simbol kebanggaan bagi Indonesia sebagai bangsa yang memiliki warisan budaya yang begitu kaya. Oleh karena itu, Hari Batik Nasional diperingati setiap tahun untuk mengingatkan kita akan pentingnya melestarikan dan mengenalkan batik kepada generasi mendatang.</p>



<p>Seperti yang diungkapkan oleh ahli kebudayaan, <strong>Yudi Latif</strong>, “Pengakuan batik oleh UNESCO adalah bentuk apresiasi terhadap kekayaan budaya kita. Batik tidak hanya indah sebagai seni, tetapi juga menjadi bukti nyata bahwa Indonesia memiliki warisan budaya yang patut dijaga dan dilestarikan.”</p>



<h3 class="wp-block-heading">Batik: Keindahan Filosofi di Balik Motif</h3>



<p>Salah satu keistimewaan batik terletak pada keragaman motifnya yang sarat makna. Setiap motif batik mencerminkan nilai-nilai kehidupan, ajaran moral, serta harapan yang ingin disampaikan oleh pembuatnya. Misalnya, <strong>batik kawung</strong>, yang memiliki pola lingkaran simetris, melambangkan keseimbangan dan kebijaksanaan. Motif ini sering digunakan dalam upacara-upacara penting, seperti pernikahan, sebagai simbol harapan agar hidup pengantin senantiasa seimbang dan penuh harmoni.</p>



<p>Motif <strong>batik mega mendung</strong> dari Cirebon, dengan bentuk awan berlapis, menggambarkan ketenangan dan kesabaran. Sementara itu, <strong>batik lasem</strong> dari Jawa Tengah terkenal dengan pengaruh Tionghoa dalam motifnya, menunjukkan akulturasi budaya yang telah berlangsung berabad-abad di Indonesia.</p>



<p>Keindahan dan filosofi di balik setiap motif inilah yang menjadikan batik tidak hanya memikat mata, tetapi juga menyentuh hati dan jiwa.</p>



<h3 class="wp-block-heading">Batik sebagai Daya Tarik Wisatawan Asing</h3>



<p>Batik tidak hanya dicintai oleh masyarakat Indonesia, tetapi juga menjadi daya tarik bagi wisatawan mancanegara. Banyak turis yang datang ke Indonesia dengan tujuan untuk belajar membatik. Mereka tertarik melihat langsung proses pembuatannya yang detail dan membutuhkan ketelitian, mulai dari menggambar pola dengan canting, hingga proses pewarnaan dan pengeringan.</p>



<p>Kegiatan belajar membatik di pusat-pusat produksi batik seperti di Yogyakarta, Solo, dan Pekalongan menjadi aktivitas yang populer di kalangan wisatawan asing. Mereka tak hanya membeli batik sebagai souvenir, tetapi juga mencoba terlibat langsung dalam pembuatan batik untuk merasakan kekayaan seni tradisional ini. Seperti yang dilakukan youtuber iShowSpeed pada saat live streaming di Yogyakarta (21/9).</p>



<figure class="wp-block-image aligncenter size-full"><img loading="lazy" decoding="async" width="640" height="400" src="https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-04.jpg" alt="iShowSpeed batik" class="wp-image-3068" srcset="https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-04.jpg 640w, https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-04-480x300.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 640px, 100vw" /><figcaption class="wp-element-caption">iShowSpeed belajar membuat batik</figcaption></figure>



<p>Selain itu, batik sering menjadi pilihan dalam berbagai event internasional, seperti pameran dan pertunjukan mode. Desainer dari berbagai belahan dunia telah menggunakan batik dalam karya-karya mereka, memperkenalkan keindahan batik di pentas global.</p>



<p></p>



<h2 class="wp-block-heading"><a href="https://acf.or.id/dampak-ketidakharmonisan-orang-tua-terhadap-anak-mengapa-kita-harus-peduli/" data-type="link" data-id="https://acf.or.id/good-school/">Baca Juga : Filosofi Pesta Rakyat Saat Perayaan Kemerdekaan Republik Indonesia</a></h2>



<p></p>



<h3 class="wp-block-heading">Batik di Kancah Dunia</h3>



<p>Pengakuan batik di kancah internasional semakin kuat seiring dengan banyaknya tokoh dunia yang mengenakan batik dalam acara-acara resmi. Batik telah melintasi batas budaya dan negara, menjadi bagian dari mode dunia. Dalam banyak peragaan busana, batik sering tampil sebagai bagian dari koleksi haute couture para desainer ternama.</p>



<p>Kain batik kini tidak lagi terbatas pada pakaian tradisional, tetapi juga diaplikasikan dalam desain kontemporer yang modern dan elegan. Ini menunjukkan bahwa batik memiliki fleksibilitas untuk menyesuaikan diri dengan tren mode global, namun tetap mempertahankan identitas budaya aslinya.</p>



<h3 class="wp-block-heading">Menjaga Warisan Budaya: Bangga dengan Batik</h3>



<p>Sebagai bangsa Indonesia, sudah seharusnya kita merasa bangga menggunakan batik. Batik bukan hanya sekadar pakaian, tetapi juga simbol jati diri dan kekayaan budaya yang harus terus dijaga dan dilestarikan. Setiap kali kita memakai batik, kita tidak hanya menunjukkan rasa cinta pada tanah air, tetapi juga membantu memperkenalkan batik kepada dunia.</p>



<p>Hari Batik Nasional adalah momen yang tepat untuk merefleksikan pentingnya warisan budaya ini. Mari lestarikan batik dengan cara terus memakainya, mengajarkan kepada generasi muda, dan memperkenalkan keindahan batik ke seluruh penjuru dunia.</p>



<p>Seperti yang dikatakan oleh <strong>Presiden Joko Widodo</strong>, “Batik adalah karya seni yang menghubungkan kita dengan sejarah, budaya, dan identitas sebagai bangsa Indonesia. Melalui batik, kita bisa menunjukkan keunikan dan kekayaan bangsa kita di panggung dunia.”</p>



<h3 class="wp-block-heading">Penutup</h3>



<p>Batik adalah cermin dari kebanggaan dan identitas bangsa Indonesia. Dari motif-motif yang kaya akan filosofi hingga pengakuan internasional sebagai warisan budaya dunia, batik terus memikat hati banyak orang, baik di dalam negeri maupun di mancanegara. Selamat Hari Batik Nasional! Mari bersama-sama menjaga dan melestarikan warisan budaya kita yang tak ternilai ini.</p>



<p></p>



<p>#AnakCeriaFoundation #Batik #HariBatikNasional</p>', 'Terbit'),
('ART-3041', 'Kenapa Ada Peringatan Hari Kesaktian Pancasila?', 'kenapa-ada-peringatan-hari-kesaktian-pancasila', 'artikel', 'Artikel', 'acforid', '1 Okt 2024', 'https://acf.or.id/wp-content/uploads/2024/10/Foto-Artikel-Oktober-01.jpg', 'Hari Kesaktian Pancasila yang diperingati setiap tanggal 1 Oktober di Indonesia adalah salah satu momen penting dalam sejarah bangsa. Peringatan ini tidak hanya mengingatkan kita a...', '<p>Hari Kesaktian Pancasila yang diperingati setiap tanggal 1 Oktober di Indonesia adalah salah satu momen penting dalam sejarah bangsa. Peringatan ini tidak hanya mengingatkan kita akan pentingnya ideologi Pancasila sebagai dasar negara, tetapi juga sebagai bentuk penghormatan terhadap para pahlawan revolusi yang gugur pada peristiwa Gerakan 30 September (G30S) tahun 1965. Peristiwa tersebut menandai ancaman terhadap Pancasila dan dasar negara Indonesia, serta menjadi titik balik dalam sejarah politik Indonesia.</p>



<h3 class="wp-block-heading">Sejarah Singkat</h3>



<p>Pada malam tanggal 30 September 1965, sejumlah perwira tinggi TNI dibunuh oleh anggota Gerakan 30 September yang dikaitkan dengan Partai Komunis Indonesia (PKI). Tujuan gerakan ini adalah untuk menggulingkan pemerintahan Indonesia yang berdasarkan Pancasila dan menggantinya dengan ideologi komunis. Namun, gerakan tersebut berhasil digagalkan, dan pada tanggal 1 Oktober 1965, pemerintah kembali memegang kendali penuh atas situasi negara.</p>



<p>Oleh karena itu, 1 Oktober diperingati sebagai Hari Kesaktian Pancasila, yang menunjukkan bahwa Pancasila sebagai ideologi dasar negara tetap kuat dan tidak tergoyahkan oleh ancaman apapun.</p>



<p></p>



<h2 class="wp-block-heading"><a href="https://acf.or.id/dampak-ketidakharmonisan-orang-tua-terhadap-anak-mengapa-kita-harus-peduli/" data-type="link" data-id="https://acf.or.id/good-school/">Baca Juga : Mengapa Ada Peringatan G30S/PKI?</a></h2>



<p></p>



<h3 class="wp-block-heading">Makna Kesaktian Pancasila</h3>



<p>&#8220;Kesaktian&#8221; di sini merujuk pada kekuatan Pancasila dalam menjaga persatuan dan kesatuan bangsa di tengah berbagai ancaman, baik dari luar maupun dari dalam. Pancasila dianggap sebagai ideologi yang tidak dapat dihancurkan oleh kekuatan apapun, karena nilai-nilai di dalamnya merepresentasikan kepribadian bangsa Indonesia yang beragam.</p>



<p>Seperti yang diungkapkan oleh ahli sejarah, <strong>Anhar Gonggong</strong>, “Pancasila bukan hanya sekadar dasar negara, tapi juga sebuah simbol dari kemampuan bangsa Indonesia untuk terus bertahan di tengah berbagai ancaman dan ujian sejarah.”</p>



<h3 class="wp-block-heading">Nilai Pancasila dalam Menjaga Keutuhan Bangsa</h3>



<p>Pancasila memiliki lima sila yang mencerminkan kepercayaan, kebangsaan, kemanusiaan, kerakyatan, dan keadilan sosial. Kelima nilai tersebut menjadi pedoman bagi bangsa Indonesia untuk menjaga persatuan dan kesatuan di tengah perbedaan suku, agama, dan budaya.</p>



<p>Ahli filsafat politik, <strong>Yudi Latif</strong>, dalam bukunya &#8220;Negara Paripurna&#8221; menegaskan, “Pancasila adalah titik temu dari berbagai nilai luhur yang hidup di dalam masyarakat Indonesia. Nilai-nilai tersebut membentuk tatanan moral yang mampu menjaga keutuhan bangsa di tengah dinamika globalisasi.”</p>



<h3 class="wp-block-heading">Pancasila dan Masa Depan Indonesia</h3>



<p>Hari Kesaktian Pancasila bukan hanya tentang mengenang sejarah, tetapi juga menjadi refleksi bagi generasi muda untuk terus menjaga dan mengamalkan nilai-nilai Pancasila. Di era modern yang penuh tantangan global, mulai dari disintegrasi sosial hingga radikalisme, Pancasila menjadi benteng ideologis yang kokoh.</p>



<p>Seperti yang dikatakan oleh mantan presiden Indonesia, <strong>Soekarno</strong>, “Bangsa yang besar adalah bangsa yang tidak pernah melupakan sejarah bangsanya sendiri. Pancasila adalah penuntun dalam menghadapi segala tantangan zaman.”</p>



<h3 class="wp-block-heading">Pentingnya Peringatan Hari Kesaktian Pancasila</h3>



<p>Peringatan Hari Kesaktian Pancasila adalah pengingat bahwa nilai-nilai Pancasila harus terus dipegang teguh oleh setiap warga negara. Bukan hanya sebagai seremonial, tetapi juga sebagai momen untuk merefleksikan sejauh mana kita, sebagai bangsa, telah mengimplementasikan Pancasila dalam kehidupan sehari-hari.</p>



<p>Menurut <strong>Soe Hok Gie</strong>, seorang aktivis mahasiswa dan pemikir, &#8220;Pancasila bukanlah sekadar mantra, tetapi sebuah ajaran yang hidup di hati rakyat Indonesia. Jika kita lupa pada nilai-nilainya, maka kita berisiko kehilangan jati diri sebagai bangsa.&#8221;</p>



<h3 class="wp-block-heading">Penutup</h3>



<p>Hari Kesaktian Pancasila mengingatkan kita akan pentingnya ideologi ini sebagai dasar dan penopang kehidupan berbangsa dan bernegara. Dengan menjaga nilai-nilai Pancasila, kita dapat membangun masa depan yang lebih baik, lebih adil, dan lebih sejahtera bagi seluruh rakyat Indonesia. Sebagai generasi penerus, tugas kita adalah untuk terus memperkuat komitmen terhadap Pancasila agar tetap relevan di era modern dan mampu membawa Indonesia menuju cita-cita Indonesia Emas 2045.</p>



<p>Sebagaimana yang diungkapkan oleh <strong>Prof. Mahfud MD</strong>, “Pancasila adalah landasan yang menegaskan bahwa keberagaman bukanlah ancaman, tetapi justru kekuatan yang memperkokoh bangsa.”</p>



<p></p>



<p>#AnakCeriaFoundation #Pancasila #Indonesia</p>', 'Terbit'),
('ART-3037', 'Manfaat Biji Nangka: Sumber Nutrisi yang Sering Diabaikan', 'manfaat-biji-nangka-sumber-nutrisi-yang-sering-diabaikan', 'artikel', 'Artikel', 'acforid', '30 Sep 2024', 'https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September-08.jpg', 'Biji nangka sering kali dianggap sebagai limbah atau sisa yang tidak dimanfaatkan. Padahal, biji ini memiliki berbagai manfaat kesehatan yang luar biasa. Mulai dari kandungan prote...', '<p>Biji nangka sering kali dianggap sebagai limbah atau sisa yang tidak dimanfaatkan. Padahal, biji ini memiliki berbagai manfaat kesehatan yang luar biasa. Mulai dari kandungan protein nabati hingga manfaat antioksidan, biji nangka sebenarnya dapat menjadi tambahan yang bergizi dalam diet harian Anda.</p>



<h3 class="wp-block-heading">1. Sumber Protein Nabati</h3>



<p>Salah satu manfaat utama biji nangka adalah kandungan protein nabatinya yang tinggi. Protein penting untuk pertumbuhan sel, pembentukan jaringan, dan menjaga kekuatan otot. Ini bisa menjadi alternatif sehat bagi mereka yang ingin meningkatkan asupan protein dari sumber tumbuhan. Ahli gizi dari Universitas Gadjah Mada, Prof. Dr. Ali Khomsan, mengatakan, “Biji nangka merupakan salah satu sumber protein nabati yang baik. Bagi vegetarian atau orang yang mengurangi konsumsi daging, biji nangka dapat menjadi pengganti protein yang sehat dan mudah didapat.”</p>



<h3 class="wp-block-heading">2. Meningkatkan Kesehatan Pencernaan</h3>



<p>Biji nangka mengandung serat yang cukup tinggi, yang bermanfaat bagi kesehatan pencernaan. Serat membantu melancarkan sistem pencernaan dan mencegah sembelit. Konsumsi serat yang cukup juga dapat menurunkan risiko gangguan pencernaan seperti iritasi usus atau divertikulitis. Menurut ahli nutrisi Leona Victoria Djajadi, MSc, “Serat dalam biji nangka berperan penting dalam menjaga kesehatan usus dan membantu menjaga keseimbangan mikrobiota dalam tubuh. Ini sangat penting untuk kesehatan jangka panjang.”</p>



<h3 class="wp-block-heading">3. Meningkatkan Sistem Kekebalan Tubuh</h3>



<p>Biji nangka kaya akan berbagai vitamin seperti vitamin C, B, dan A yang berperan dalam memperkuat sistem kekebalan tubuh. Vitamin C, misalnya, dikenal sebagai antioksidan yang kuat untuk melawan radikal bebas serta infeksi. Dr. Paulina Tinduh, seorang ahli kesehatan masyarakat, menyatakan, “Vitamin C dalam biji nangka memberikan dukungan penting bagi sistem kekebalan tubuh, terutama untuk melawan infeksi ringan dan membantu tubuh dalam regenerasi jaringan.”</p>



<h3 class="wp-block-heading">4. Sumber Antioksidan</h3>



<p>Biji nangka kaya akan antioksidan seperti flavonoid, yang melindungi sel-sel tubuh dari kerusakan akibat radikal bebas. Antioksidan ini berperan dalam mengurangi risiko penyakit kronis seperti kanker dan penyakit jantung. Ahli biokimia Dr. Michael Greger, dalam bukunya <em>How Not to Die</em>, menjelaskan, “Antioksidan dari sumber alami, seperti biji nangka, memainkan peran penting dalam melawan peradangan dan kerusakan sel, yang merupakan faktor utama dalam banyak penyakit degeneratif.”</p>



<h3 class="wp-block-heading">5. Menjaga Kesehatan Kulit</h3>



<p>Kandungan protein dan serat yang ada dalam biji nangka juga baik untuk kesehatan kulit. Nutrisi ini membantu dalam regenerasi sel kulit dan melawan kerusakan akibat radikal bebas. Dengan mengonsumsi biji nangka secara rutin, kulit bisa tampak lebih cerah dan sehat. Ahli dermatologi Dr. David Bank menjelaskan, “Antioksidan seperti yang ditemukan dalam biji nangka membantu melindungi kulit dari kerusakan oksidatif, yang sering kali mempercepat penuaan kulit.”</p>



<h3 class="wp-block-heading">6. Menurunkan Kolesterol</h3>



<p>Biji nangka memiliki kandungan serat dan protein yang mampu menurunkan kadar kolesterol jahat (LDL) dalam tubuh. Mengonsumsi biji nangka secara rutin dapat membantu mencegah penyakit jantung dan masalah kardiovaskular lainnya. Ahli gizi Lisa Young, PhD, RD, menyatakan, “Kandungan serat dalam biji nangka membantu mengikat kolesterol jahat di dalam saluran pencernaan, yang kemudian dikeluarkan dari tubuh, sehingga menjaga kadar kolesterol tetap sehat.”</p>



<h3 class="wp-block-heading">7. Mencegah Anemia</h3>



<p>Kandungan zat besi dalam biji nangka dapat membantu mencegah anemia dengan meningkatkan produksi sel darah merah. Zat besi penting untuk produksi hemoglobin, yang bertugas mengangkut oksigen ke seluruh tubuh. Menurut Dr. Edwin Pakpahan, ahli hematologi, “Konsumsi makanan kaya zat besi seperti biji nangka dapat mencegah anemia defisiensi besi, terutama pada wanita usia subur dan orang yang berisiko kekurangan zat besi.”</p>



<h3 class="wp-block-heading">8. Menjaga Kesehatan Mata</h3>



<p>Biji nangka mengandung vitamin A, yang penting untuk menjaga kesehatan mata. Vitamin ini membantu meningkatkan penglihatan, terutama dalam kondisi cahaya rendah, dan dapat mencegah penyakit mata seperti degenerasi makula dan katarak. Ahli kesehatan mata Dr. Ronald P. Danis menyatakan, “Asupan vitamin A yang memadai sangat penting untuk menjaga kesehatan retina dan mengurangi risiko masalah penglihatan pada usia lanjut.”</p>



<h3 class="wp-block-heading">9. Sumber Energi</h3>



<p>Karbohidrat yang terkandung dalam biji nangka memberikan energi yang diperlukan tubuh untuk beraktivitas. Biji nangka juga mengandung pati resisten, yang melepaskan energi secara perlahan, sehingga menjaga kestabilan kadar gula darah. Ahli nutrisi Fiona Hunter menambahkan, “Pati resisten yang terdapat dalam biji nangka bekerja mirip dengan serat, memberikan energi secara berkelanjutan dan membantu menjaga kesehatan metabolik.”</p>



<h3 class="wp-block-heading">10. Mengandung Mineral Penting</h3>



<p>Biji nangka mengandung mineral seperti magnesium, kalium, fosfor, dan kalsium, yang penting untuk kesehatan tulang dan fungsi otot. Mineral-mineral ini juga membantu mengatur tekanan darah dan mencegah penyakit seperti osteoporosis. Dr. Stephanie C. Watson, ahli kesehatan tulang, menjelaskan, “Kandungan mineral dalam biji nangka bermanfaat untuk mempertahankan kepadatan tulang dan fungsi otot yang optimal, terutama pada orang yang sudah memasuki usia tua.”</p>



<h3 class="wp-block-heading">Cara Mengonsumsi Biji Nangka</h3>



<p>Biji nangka biasanya direbus atau dipanggang dan bisa dimakan langsung sebagai camilan sehat. Selain itu, biji ini bisa diolah menjadi tepung untuk bahan roti atau dicampur ke dalam salad, kari, atau sup untuk menambah rasa dan nutrisi.</p>



<h3 class="wp-block-heading">Kesimpulan</h3>



<p>Biji nangka yang sering diabaikan ternyata memiliki segudang manfaat kesehatan. Dari membantu pencernaan hingga meningkatkan kekebalan tubuh, biji ini adalah sumber nutrisi yang dapat diintegrasikan ke dalam diet harian. Seperti yang dikatakan oleh ahli gizi Dr. Walter Willett, “Sumber makanan lokal dan alami seperti biji nangka memberikan manfaat luar biasa yang sering kali tidak diketahui orang. Memasukkannya ke dalam menu harian bisa memberikan banyak keuntungan bagi kesehatan.”</p>', 'Terbit'),
('ART-3034', 'Mengapa Ada Peringatan G30S/PKI?', 'mengapa-ada-peringatan-g30s-pki', 'artikel', 'Artikel', 'acforid', '30 Sep 2024', 'https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September.jpg', 'Peringatan G30S/PKI di Indonesia memiliki akar sejarah yang sangat dalam, terkait dengan peristiwa tragis yang terjadi pada malam 30 September 1965. Gerakan 30 September atau yang ...', '<p>Peringatan G30S/PKI di Indonesia memiliki akar sejarah yang sangat dalam, terkait dengan peristiwa tragis yang terjadi pada malam 30 September 1965. Gerakan 30 September atau yang lebih dikenal sebagai G30S, adalah insiden penculikan dan pembunuhan terhadap tujuh perwira tinggi militer Indonesia oleh kelompok yang diduga terkait dengan Partai Komunis Indonesia (PKI). Peristiwa ini menjadi tonggak penting dalam sejarah Indonesia, yang mengubah wajah politik dan pemerintahan Indonesia secara drastis.</p>



<p>Mengapa peristiwa ini masih diperingati hingga sekarang? Berikut adalah beberapa alasan penting mengapa G30S/PKI menjadi bagian dari sejarah yang tak terlupakan di Indonesia:</p>



<h3 class="wp-block-heading">1. Menghormati Para Pahlawan Revolusi</h3>



<p>Peristiwa G30S/PKI menelan korban tujuh jenderal, yang dikenal sebagai Pahlawan Revolusi, yaitu mereka yang gugur dalam upaya mempertahankan kesatuan dan keamanan bangsa. Para perwira ini diculik dan dibunuh secara brutal, sehingga dikenang sebagai martir. Setiap tahun, pada tanggal 30 September dan 1 Oktober, masyarakat Indonesia memperingati hari ini untuk menghormati jasa mereka.</p>



<p>Sejarawan Taufik Abdullah mengatakan, “Peristiwa ini bukan hanya soal pembunuhan, tetapi juga simbol dari perlawanan terhadap kekuatan yang mengancam keamanan negara. Mengingat para Pahlawan Revolusi adalah cara untuk menjaga ingatan kolektif bangsa akan pentingnya stabilitas nasional.”</p>



<h2 class="wp-block-heading"><a href="https://acf.or.id/dampak-ketidakharmonisan-orang-tua-terhadap-anak-mengapa-kita-harus-peduli/" data-type="link" data-id="https://acf.or.id/good-school/">Baca Juga : Kenapa Ada Peringatan Hari Kesaktian Pancasila?</a></h2>



<p></p>



<h3 class="wp-block-heading">2. Mengingat Ancaman Ideologi Komunis</h3>



<p>Di bawah pemerintahan Orde Baru, PKI dianggap sebagai ancaman besar bagi negara. Setelah peristiwa G30S, PKI secara resmi dibubarkan dan ideologi komunisme dinyatakan terlarang. Peringatan G30S juga diwarnai oleh narasi tentang bahaya komunisme yang berpotensi memecah belah negara. Hingga kini, narasi tersebut masih berpengaruh, meskipun generasi muda yang tidak mengalami peristiwa ini seringkali memiliki pemahaman yang berbeda.</p>



<p>&#8220;PKI bukan sekadar organisasi politik, melainkan simbol dari ideologi yang bertentangan dengan semangat Pancasila,&#8221; ujar Profesor Benedict Anderson, ahli sejarah Asia Tenggara, dalam salah satu penelitiannya tentang politik Indonesia. &#8220;Reaksi pemerintah dan masyarakat terhadap PKI setelah peristiwa ini menunjukkan ketakutan yang mendalam terhadap kembalinya pengaruh komunisme.&#8221;</p>



<p>Setelah G30S/PKI, terjadi perubahan besar dalam pemerintahan Indonesia. Presiden Soekarno, yang saat itu menjadi presiden, mulai kehilangan dukungan militer dan politik. Tidak lama setelah itu, Jenderal Soeharto mengambil alih kekuasaan dan memulai era Orde Baru yang berlangsung hingga 1998. G30S menjadi penanda akhir dari Demokrasi Terpimpin dan awal dari pemerintahan yang lebih otoriter di bawah Soeharto.</p>



<h3 class="wp-block-heading">3. Perubahan Drastis dalam Struktur Politik</h3>



<p>Sejarawan John Roosa dalam bukunya <strong>&#8220;Pretext for Mass Murder&#8221;</strong> mengatakan, “G30S/PKI bukan hanya soal upaya kudeta, tetapi juga titik balik dalam sejarah Indonesia di mana kekuatan militer mulai mendominasi pemerintahan. Ini adalah momen penting yang mengubah arah politik negara untuk beberapa dekade ke depan.”</p>



<h3 class="wp-block-heading">4. Pembelajaran Sejarah Bagi Generasi Muda</h3>



<p>Peringatan G30S/PKI juga bertujuan untuk mengedukasi generasi muda tentang sejarah penting bangsa. Meskipun banyak kontroversi terkait interpretasi dan narasi resmi tentang peristiwa ini, penting bagi masyarakat Indonesia untuk memahami dampak dari konflik ideologi. Melalui peringatan ini, masyarakat diajak untuk merefleksikan pentingnya persatuan nasional di tengah perbedaan ideologi.</p>



<p>&#8220;Sejarah adalah cermin di mana kita melihat pengalaman masa lalu untuk belajar dari kesalahan dan membangun masa depan yang lebih baik,&#8221; kata Bonnie Triyana, seorang sejarawan dan editor majalah <em>Historia</em>. &#8220;Mengabaikan peristiwa seperti G30S dapat menyebabkan kita kehilangan pelajaran penting tentang bagaimana bangsa ini berjuang untuk menjaga kedaulatan.&#8221;</p>



<h3 class="wp-block-heading">Kesimpulan</h3>



<p>Peringatan G30S/PKI bukan hanya sekadar mengenang peristiwa sejarah yang tragis, tetapi juga pengingat tentang pentingnya menjaga stabilitas dan persatuan nasional. Peristiwa ini mengajarkan bangsa Indonesia tentang bahaya ekstremisme ideologis dan perlunya kehati-hatian dalam menjaga ketahanan negara dari ancaman internal maupun eksternal. Dengan terus memperingati G30S/PKI, masyarakat diharapkan dapat terus waspada terhadap bahaya ideologi yang dapat memecah belah bangsa.</p>



<p>Sebagai catatan, meskipun narasi resmi sering kali didominasi oleh pandangan Orde Baru, semakin banyak kajian baru yang mencoba menggali kebenaran peristiwa ini dengan perspektif yang lebih netral. Peringatan G30S adalah kesempatan bagi generasi muda untuk memahami berbagai sudut pandang sejarah, dan menilai bagaimana peristiwa ini membentuk Indonesia yang kita kenal hari ini.<br><br>#AnakCeriaFoundation #G30SPKI #Indonesia</p>', 'Terbit'),
('ART-2990', 'PKBM Ceria di Lembang Resmi di-Launching', 'pkbm-ceria-di-lembang-resmi-di-launching', 'kabar-sekolah-daya-setara', 'Artikel Sekolah Daya Setara', 'acforid', '12 Sep 2024', 'https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September-03.jpg', 'Bandung Barat, 7 September 2024 – Rumah Zakat dan ACF (Anak Ceria Foundation) berkolaborasi dengan Pemerintah Kabupaten Bandung Barat meresmikan Pusat Kegiatan Belajar Masyarakat (...', '<p>Bandung Barat, 7 September 2024 – <a href="https://www.rumahzakat.org" data-type="link" data-id="https://www.rumahzakat.org">Rumah Zakat</a> dan <a href="https://acf.or.id/" data-type="link" data-id="https://acf.or.id/">ACF (Anak Ceria Foundation)</a> berkolaborasi dengan Pemerintah Kabupaten Bandung Barat meresmikan Pusat Kegiatan Belajar Masyarakat (PKBM) di Desa Mekarwangi, Lembang. Acara ini dihadiri oleh perwakilan Dinas Pendidikan Kabupaten Bandung Barat, Ibu Neneng Lisnawati, M.Pd.</p>



<p>PKBM ini menyediakan program pendidikan kesetaraan gratis bagi masyarakat kurang mampu, termasuk Paket A, B, dan C, yang ditujukan untuk mereka yang tidak bisa mengakses pendidikan formal, seperti pekerja, ibu rumah tangga, dan anak putus sekolah.</p>



<figure class="wp-block-image size-full"><img loading="lazy" decoding="async" width="640" height="400" src="https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September-04.jpg" alt="" class="wp-image-2993" srcset="https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September-04.jpg 640w, https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September-04-480x300.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 640px, 100vw" /></figure>



<p>Dalam sambutannya, Ibu Neneng Lisnawati, M.Pd., Penilik Dinas Pendidikan Kabupaten Bandung Barat, menyampaikan, &#8220;Kami sangat mendukung upaya Rumah Zakat dan ACF dalam menyediakan akses pendidikan bagi masyarakat. PKBM ini merupakan wujud nyata bahwa setiap warga memiliki hak yang sama untuk belajar dan meningkatkan kualitas hidupnya.&#8221;</p>



<figure class="wp-block-image size-full"><img loading="lazy" decoding="async" width="640" height="400" src="https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September-06.jpg" alt="" class="wp-image-2995" srcset="https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September-06.jpg 640w, https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September-06-480x300.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 640px, 100vw" /></figure>



<p>Ibu Murni Alit Baginda, Direktur Program Rumah Zakat, menambahkan, &#8220;Kami berharap PKBM ini dapat menjadi jembatan bagi masyarakat yang selama ini sulit mengakses pendidikan formal, sehingga mereka dapat meningkatkan keterampilan dan pengetahuan yang relevan.&#8221;</p>



<figure class="wp-block-image size-full"><img loading="lazy" decoding="async" width="640" height="400" src="https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September-05.jpg" alt="" class="wp-image-2994" srcset="https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September-05.jpg 640w, https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September-05-480x300.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 640px, 100vw" /></figure>



<p>Pak Ivan, Direktur Anak Ceria Foundation, turut memberikan pandangannya, &#8220;Program ini tidak hanya memberikan kesempatan bagi mereka yang putus sekolah, tetapi juga untuk seluruh lapisan masyarakat yang ingin terus belajar, tanpa batasan usia atau kondisi ekonomi.</p>



<h2 class="wp-block-heading"><a href="https://acf.or.id/semangat-belajar-di-usia-senja/" data-type="link" data-id="https://acf.or.id/good-school/">Baca Juga : Semangat Belajar di Usia Senja</a></h2>



<p>Pendidikan kesetaraan dinilai penting dalam meningkatkan kualitas sumber daya manusia dan mendukung peningkatan Indeks Pembangunan Manusia (IPM). Program ini juga sejalan dengan komitmen Indonesia terhadap SDGs, khususnya dalam menjamin pendidikan inklusif dan merata bagi semua kalangan.</p>



<figure class="wp-block-image size-full"><img loading="lazy" decoding="async" width="640" height="400" src="https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September-07.jpg" alt="" class="wp-image-2996" srcset="https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September-07.jpg 640w, https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September-07-480x300.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 640px, 100vw" /></figure>



<p>Acara ini disambut dengan antusias oleh warga setempat, dengan penampilan lagu-lagu dari peserta PKBM. Tokoh masyarakat berharap program ini dapat terus berlanjut dan bermanfaat bagi warga Desa Mekarwangi.</p>



<p></p>



<p></p>



<p></p>', 'Terbit'),
('ART-2986', 'Mengapa Anak di Bawah Umur Bisa Melakukan Tindak Kriminal?', 'mengapa-anak-di-bawah-umur-bisa-melakukan-tindak-kriminal', 'parenting', 'Parenting', 'acforid', '12 Sep 2024', 'https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September-02.jpg', 'Tindak kriminal, termasuk pemerkosaan, yang dilakukan oleh anak di bawah umur adalah fenomena yang memprihatinkan. Faktor-faktor psikologis, sosial, dan lingkungan berperan besar d...', '<p>Tindak kriminal, termasuk pemerkosaan, yang dilakukan oleh anak di bawah umur adalah fenomena yang memprihatinkan. Faktor-faktor psikologis, sosial, dan lingkungan berperan besar dalam perilaku menyimpang ini. Dalam memahami alasan di balik perilaku tersebut, penting untuk mempertimbangkan berbagai aspek yang mempengaruhi perkembangan anak.</p>



<h4 class="wp-block-heading">1. <strong>Perkembangan Otak yang Belum Matang</strong></h4>



<p>Penelitian menunjukkan bahwa otak remaja, terutama bagian prefrontal cortex yang bertanggung jawab untuk pengambilan keputusan dan pengendalian impuls, belum sepenuhnya berkembang. Hal ini membuat mereka lebih mudah terpengaruh oleh dorongan emosi dan lebih sulit dalam memperkirakan konsekuensi dari tindakan mereka.</p>



<p>Menurut <strong>Dr. Paul Frick</strong>, seorang pakar perkembangan anak, &#8220;Remaja memiliki tingkat ketidakstabilan emosional yang tinggi dan cenderung mengambil risiko karena bagian otak yang mengontrol pengambilan keputusan, prefrontal cortex, belum berkembang sepenuhnya.&#8221;</p>



<h4 class="wp-block-heading">2. <strong>Pengaruh Lingkungan</strong></h4>



<p>Lingkungan yang penuh dengan kekerasan, minimnya perhatian dari orang tua, serta paparan terhadap konten dewasa seperti pornografi atau kekerasan di media sosial dapat memicu perilaku negatif pada anak-anak. Anak-anak yang tidak mendapat pengawasan atau didikan yang baik dari orang tua sering kali mencari panutan atau hiburan dari sumber yang tidak sehat.</p>



<p>Kurangnya keterlibatan orang tua atau figur otoritas yang positif membuat anak sulit memahami batasan sosial dan hukum, sehingga perilaku mereka bisa menjadi tidak terkendali.</p>



<h4 class="wp-block-heading">3. <strong>Pengalaman Trauma dan Penyalahgunaan</strong></h4>



<p>Anak-anak yang mengalami kekerasan fisik atau seksual di masa kecil memiliki risiko lebih tinggi untuk menunjukkan perilaku bermasalah di kemudian hari, termasuk agresi dan perilaku seksual yang menyimpang. Trauma masa kecil dapat mempengaruhi cara anak memproses emosi, sehingga mereka kesulitan dalam mengekspresikan diri dengan cara yang sehat.</p>



<p><strong>Dr. Deborah Capaldi</strong>, seorang peneliti dari Oregon Social Learning Center, menekankan pentingnya intervensi dini bagi anak-anak yang mengalami trauma, agar mereka dapat belajar mengelola emosi dan perilaku dengan baik.</p>



<p></p>



<h2 class="wp-block-heading"><a href="https://acf.or.id/dampak-ketidakharmonisan-orang-tua-terhadap-anak-mengapa-kita-harus-peduli/" data-type="link" data-id="https://acf.or.id/good-school/">Baca Juga : Dampak Ketidakharmonisan Orang Tua Terhadap Anak</a></h2>



<p></p>



<h4 class="wp-block-heading">4. <strong>Kurangnya Pendidikan Seksual</strong></h4>



<p>Tanpa pendidikan seksual yang benar, anak-anak sering kali tidak memahami apa yang disebut sebagai batasan diri dan orang lain. Mereka mungkin mendapatkan informasi dari sumber yang tidak tepat, seperti teman sebaya atau media online yang tidak sehat. Akibatnya, anak-anak tidak memiliki pemahaman yang cukup tentang konsep konsen, hubungan yang sehat, atau konsekuensi dari perilaku seksual yang salah.</p>



<p><strong>Dr. Elizabeth Schroeder</strong>, ahli pendidikan seksual, menyatakan bahwa pendidikan seksual yang komprehensif sejak dini dapat membantu anak memahami batasan interpersonal dan menghargai tubuh orang lain.</p>



<hr class="wp-block-separator has-alpha-channel-opacity"/>



<h3 class="wp-block-heading">Bagaimana Cara Mencegahnya?</h3>



<p>Mencegah tindak kriminal di kalangan anak-anak, termasuk pemerkosaan, memerlukan pendekatan holistik yang melibatkan keluarga, masyarakat, sekolah, dan pemerintah. Berikut beberapa cara yang dapat dilakukan untuk mencegahnya:</p>



<h4 class="wp-block-heading">1. <strong>Pendidikan Seksual yang Tepat</strong></h4>



<p>Pendidikan seksual yang komprehensif penting diajarkan sejak dini, bukan hanya tentang seks, tetapi juga tentang konsen, batasan, dan menghargai hak orang lain. Dengan pengetahuan ini, anak-anak akan lebih siap untuk memahami bagaimana menjaga hubungan yang sehat dan menghormati batasan orang lain.</p>



<h4 class="wp-block-heading">2. <strong>Pengawasan dan Perhatian Orang Tua</strong></h4>



<p>Peran orang tua sangat penting dalam membentuk perilaku anak. Orang tua harus memberikan perhatian yang cukup, memantau aktivitas anak, dan memberikan arahan yang tepat tentang moralitas dan etika. Komunikasi terbuka antara orang tua dan anak mengenai emosi, batasan, dan masalah seksual sangat penting untuk mencegah perilaku menyimpang.</p>



<h4 class="wp-block-heading">3. <strong>Lingkungan yang Aman dan Mendukung</strong></h4>



<p>Anak-anak harus dibesarkan dalam lingkungan yang aman dan penuh kasih sayang. Ketika mereka merasa didukung dan dicintai, anak akan lebih mudah membentuk perilaku yang positif dan menghormati aturan sosial.</p>



<h4 class="wp-block-heading">4. <strong>Pendekatan Psikologis dan Intervensi Dini</strong></h4>



<p>Jika anak menunjukkan tanda-tanda perilaku bermasalah, penting untuk segera mencari bantuan dari psikolog atau konselor. Intervensi dini dapat membantu mengidentifikasi masalah emosional atau psikologis yang dapat memicu perilaku kriminal. Penanganan profesional akan membantu anak memproses trauma, mengendalikan emosi, dan belajar perilaku yang lebih sehat.</p>



<hr class="wp-block-separator has-alpha-channel-opacity"/>



<h3 class="wp-block-heading">Kesimpulan</h3>



<p>Tindak kriminal dan pemerkosaan yang dilakukan oleh anak-anak di bawah umur adalah masalah serius yang memerlukan perhatian dari berbagai pihak. Perkembangan otak yang belum matang, lingkungan yang tidak sehat, trauma, serta kurangnya pendidikan seksual yang tepat adalah beberapa faktor yang dapat menyebabkan perilaku menyimpang tersebut.</p>



<p>Dengan pendidikan yang tepat, pengawasan orang tua, dukungan dari lingkungan, serta penanganan psikologis yang memadai, kita dapat mencegah perilaku kriminal pada anak-anak. Kesadaran dan kerjasama antara keluarga, sekolah, dan masyarakat adalah kunci untuk menciptakan generasi yang lebih baik.</p>



<p></p>



<p>#AnakCeriaFoundation  #psikologianak #anak #parenting</p>', 'Terbit'),
('ART-2933', 'Keseruan Webinar Stop Bullying', 'keseruan-webinar-stop-bullying', 'guruverseid', 'Guruverse.ID', 'acforid', '3 Sep 2024', 'https://acf.or.id/wp-content/uploads/2024/09/Foto-Artikel-September-01.jpg', 'Anak Ceria Foundation dengan bangga mengumumkan kesuksesan pelaksanaan webinar gratis bertajuk “Stop Bullying! Langkah Awal Menuju Lingkungan Belajar yang Positif,” yang telah berl...', '<p></p>



<p>Anak Ceria Foundation dengan bangga mengumumkan kesuksesan pelaksanaan webinar gratis bertajuk &#8220;Stop Bullying! Langkah Awal Menuju Lingkungan Belajar yang Positif,&#8221; yang telah berlangsung pada Kamis lalu. Acara ini dipandu oleh Silka Shafanisa, S.Psi, seorang konselor berpengalaman dan Kepala Departemen Program Pendidikan di Anak Ceria Foundation.</p>



<p>Webinar ini tidak hanya menghadirkan fakta-fakta penting seputar bullying, tetapi juga strategi penanganan yang komprehensif. Peserta diajak untuk memahami peran penting tidak hanya korban dan pelaku, tetapi juga penonton yang sering kali menjadi kunci dalam menghentikan rantai bullying.</p>



<figure class="wp-block-image size-large"><img loading="lazy" decoding="async" width="1024" height="575" src="https://acf.or.id/wp-content/uploads/2024/09/photo_2024-08-28_16-52-43-1024x575.jpg" alt="" class="wp-image-2935" srcset="https://acf.or.id/wp-content/uploads/2024/09/photo_2024-08-28_16-52-43-1024x575.jpg 1024w, https://acf.or.id/wp-content/uploads/2024/09/photo_2024-08-28_16-52-43-980x550.jpg 980w, https://acf.or.id/wp-content/uploads/2024/09/photo_2024-08-28_16-52-43-480x270.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) and (max-width: 980px) 980px, (min-width: 981px) 1024px, 100vw" /></figure>



<p>Kegiatan ini berlangsung dengan sangat seru dan interaktif, di mana para peserta aktif berpartisipasi dalam sesi tanya jawab, baik melalui kolom chat maupun langsung bertanya kepada narasumber. Partisipasi yang tinggi menunjukkan betapa relevannya topik ini bagi banyak orang yang peduli terhadap terciptanya lingkungan belajar yang lebih positif.</p>



<p>Webinar ini merupakan langkah awal dari banyak inisiatif lain yang akan dilakukan oleh Anak Ceria Foundation untuk memerangi bullying di lingkungan pendidikan.</p>



<p>Terima kasih kepada semua peserta yang telah berpartisipasi dan bersama-sama menciptakan perubahan untuk masa depan yang lebih baik!</p>



<p>Anak Ceria Foundation &amp; Ceria Training Center<br><br>#AnakCeriaFoundation #CeriaTrainingCenter</p>



<figure class="wp-block-image size-large"><img loading="lazy" decoding="async" width="1024" height="575" src="https://acf.or.id/wp-content/uploads/2024/09/photo_2024-08-28_17-13-10-1024x575.jpg" alt="" class="wp-image-2936" srcset="https://acf.or.id/wp-content/uploads/2024/09/photo_2024-08-28_17-13-10-1024x575.jpg 1024w, https://acf.or.id/wp-content/uploads/2024/09/photo_2024-08-28_17-13-10-980x550.jpg 980w, https://acf.or.id/wp-content/uploads/2024/09/photo_2024-08-28_17-13-10-480x270.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) and (max-width: 980px) 980px, (min-width: 981px) 1024px, 100vw" /></figure>', 'Terbit'),
('ART-2924', 'Dampak Ketidakharmonisan Orang Tua terhadap Anak', 'dampak-ketidakharmonisan-orang-tua-terhadap-anak-mengapa-kita-harus-peduli', 'parenting', 'Parenting', 'acforid', '26 Agu 2024', 'https://acf.or.id/wp-content/uploads/2024/08/Foto-Artikel-Agustus-10.jpg', 'Keluarga adalah fondasi utama bagi perkembangan anak. Di dalam lingkungan keluarga yang harmonis, anak-anak bisa tumbuh dengan rasa aman, penuh kasih sayang, dan memiliki dukungan ...', '<p>Keluarga adalah fondasi utama bagi perkembangan anak. Di dalam lingkungan keluarga yang harmonis, anak-anak bisa tumbuh dengan rasa aman, penuh kasih sayang, dan memiliki dukungan yang kuat. Namun, bagaimana jika ketidakharmonisan terjadi di dalam rumah? Apa yang terjadi pada anak-anak yang menjadi saksi konflik orang tua? Artikel ini akan membahas dampak ketidakharmonisan orang tua terhadap anak-anak dan mengapa penting bagi kita untuk memperhatikan hal ini.</p>



<h4 class="wp-block-heading"><strong>1. Dampak Emosional: Rasa Cemas dan Tidak Aman</strong></h4>



<p>Ketidakharmonisan orang tua seringkali menyebabkan anak merasa cemas dan tidak aman. Anak-anak yang sering menyaksikan orang tua mereka bertengkar cenderung mengalami gangguan emosional seperti rasa takut, cemas, dan depresi. Sebuah studi dari American Psychological Association menemukan bahwa 40% anak-anak dari keluarga yang tidak harmonis menunjukkan tanda-tanda kecemasan. Ketika anak merasa bahwa lingkungannya tidak stabil, mereka kehilangan rasa aman yang seharusnya menjadi landasan utama dalam kehidupan mereka.</p>



<h3 class="wp-block-heading has-luminous-vivid-amber-color has-text-color has-link-color wp-elements-4a98e9586561d86baaa96143b5563b8b"><a href="https://acf.or.id/good-school/" data-type="link" data-id="https://acf.or.id/good-school/">Baca Juga : Good School</a></h3>



<p></p>



<h4 class="wp-block-heading"><strong>2. Dampak Sosial: Kesulitan Berinteraksi</strong></h4>



<p>Anak-anak dari keluarga yang tidak harmonis sering kali mengalami kesulitan dalam interaksi sosial. Mereka mungkin merasa sulit untuk percaya pada orang lain dan cenderung menarik diri dari lingkungan sosial. Menurut penelitian yang dipublikasikan di <em>Journal of Child Psychology and Psychiatry</em>, anak dari keluarga yang tidak harmonis memiliki risiko dua kali lebih besar untuk mengalami masalah sosial dibandingkan anak-anak dari keluarga yang harmonis. Hal ini bisa berdampak pada kemampuan mereka untuk membentuk hubungan yang sehat dengan teman sebaya.</p>



<h4 class="wp-block-heading"><strong>3. Dampak Akademis: Penurunan Prestasi di Sekolah</strong></h4>



<p>Lingkungan rumah yang penuh dengan konflik dapat mempengaruhi kinerja akademis anak. Ketika anak mengalami stres akibat konflik orang tua, mereka cenderung kesulitan untuk berkonsentrasi dan fokus di sekolah. Survei oleh <em>National Center for Education Statistics</em> menunjukkan bahwa anak-anak dari keluarga yang mengalami konflik berkepanjangan cenderung memiliki nilai akademis yang lebih rendah. Anak-anak ini mungkin terlihat kurang tertarik untuk belajar, sering absen, atau bahkan terlibat dalam perilaku negatif.</p>



<h4 class="wp-block-heading"><strong>4. Dampak Jangka Panjang: Pengaruh pada Kehidupan Dewasa</strong></h4>



<p>Ketidakharmonisan dalam keluarga tidak hanya berdampak saat anak masih kecil, tetapi juga bisa memiliki efek jangka panjang. Anak-anak yang tumbuh dalam lingkungan yang tidak harmonis mungkin menghadapi kesulitan dalam membentuk hubungan pribadi dan profesional di masa dewasa. Penelitian dari <em>Harvard University</em> menunjukkan bahwa 30% orang dewasa yang tumbuh dalam keluarga tidak harmonis mengalami kesulitan dalam menjaga hubungan yang stabil. Mereka mungkin memiliki masalah dalam kepercayaan diri, komunikasi, dan mengatasi konflik dengan cara yang sehat.</p>



<h4 class="wp-block-heading"><strong>5. Bagaimana Orang Tua Bisa Membantu?</strong></h4>



<p>Menghargai perbedaan, berkomunikasi dengan baik, dan mencari bantuan profesional jika diperlukan adalah langkah-langkah penting yang bisa diambil orang tua untuk mengurangi dampak negatif pada anak. Konseling keluarga atau terapi pasangan dapat membantu orang tua menemukan cara yang lebih konstruktif untuk menangani konflik. Selain itu, penting bagi orang tua untuk mengedepankan kasih sayang dan perhatian kepada anak, menunjukkan bahwa mereka dihargai dan dicintai.</p>



<h4 class="wp-block-heading"><strong>Kesimpulan: Kesehatan Emosional Anak Adalah Investasi Jangka Panjang</strong></h4>



<p>Keharmonisan dalam keluarga adalah fondasi yang kuat bagi perkembangan anak yang sehat. Anak-anak adalah masa depan kita, dan menjaga kesejahteraan emosional mereka adalah investasi yang tidak ternilai. Dengan menciptakan lingkungan yang penuh cinta, pengertian, dan komunikasi yang baik, kita tidak hanya membantu anak-anak kita tumbuh dengan baik, tetapi juga membentuk masyarakat yang lebih sehat dan bahagia.</p>



<p>Mari kita bersama-sama menjaga keharmonisan dalam keluarga demi masa depan yang lebih baik untuk anak-anak kita.</p>



<p></p>



<p>AnakCeriaFoundation #Artikel #Parenting #Keluarga</p>', 'Terbit'),
('ART-2918', 'Semangat Belajar di Usia Senja', 'semangat-belajar-di-usia-senja', 'kabar-sekolah-daya-setara', 'Artikel Sekolah Daya Setara', 'acforid', '26 Agu 2024', 'https://acf.or.id/wp-content/uploads/2024/08/Foto-Artikel-Agustus-09.jpg', 'Kisah Pak Uun Sutisna, Buruh Tani yang Tekun Mengikuti Pelatihan Komputer di PKBM Ceria Bandung Barat Oleh : Arif Rahman S. A. Lembang, 10 Agustus 2024 — Sabtu pagi itu, di tengah ...', '<h2 class="wp-block-heading">Kisah Pak Uun Sutisna, Buruh Tani yang Tekun Mengikuti Pelatihan Komputer di PKBM Ceria Bandung Barat</h2>



<p>Oleh : Arif Rahman S. A.</p>



<p>Lembang, 10 Agustus 2024 — Sabtu pagi itu, di tengah hawa sejuk Lembang, ada pemandangan yang menginspirasi di PKBM Ceria Bandung Barat. Bukan hanya tentang pelatihan komputer sebagai bagian dari Mata Pelajaran Prakarya yang diadakan hari itu, tetapi juga tentang seorang siswa yang menunjukkan semangat belajar luar biasa—Pak Uun Sutisna.</p>



<p>Pak Uun, yang sehari-harinya bekerja sebagai buruh tani di salah satu pedesaan sekitar PKBM, telah menjadi inspirasi bagi banyak orang. Meski usianya tidak lagi muda, dan meski pekerjaan sehari-harinya cukup melelahkan, Pak Uun tak pernah absen untuk mengikuti kegiatan belajar-mengajar di PKBM setiap Sabtu dan Ahad.</p>



<p>Dipandu oleh Pak Saepuddin, yang juga menjadi PIC PKBM Ceria Ngamprah, pelatihan komputer ini bertujuan untuk melatih kemampuan siswa di bidang Teknologi Informasi dan Komunikasi (TIK). Bagi Pak Uun, pelatihan ini adalah kesempatan untuk belajar hal baru dan menambah keterampilan yang mungkin tak pernah ia bayangkan bisa dikuasainya di masa lalu.</p>



<p>Ketika tangan-tangan mudanya begitu lincah mempelajari perangkat komputer, Pak Uun dengan penuh kesabaran dan tekad mengikuti setiap langkah yang diajarkan. Tak ada raut lelah di wajahnya, hanya ada semangat yang seolah tak pernah padam. Kehadirannya menjadi bukti bahwa usia dan latar belakang bukanlah penghalang untuk terus menuntut ilmu.</p>



<p>Pelatihan yang diadakan di PKBM Ceria ini bukan sekadar untuk melengkapi kurikulum, tetapi juga menjadi sarana bagi semua siswa, tanpa memandang usia dan profesi, untuk terus berkembang dan beradaptasi dengan kemajuan teknologi. “Semangat Pak Uun adalah teladan bagi kami semua,” ujar Pak Saepuddin. “Beliau menunjukkan bahwa belajar adalah hak dan kesempatan bagi semua orang, dan kita semua harus menghargai setiap momen yang ada untuk terus maju.”</p>



<p>Kisah Pak Uun Sutisna bukan hanya sekadar cerita tentang seorang buruh tani yang belajar komputer, tetapi juga tentang semangat yang tidak pernah padam, tentang keinginan untuk terus berkembang, dan tentang pentingnya pendidikan yang inklusif bagi semua lapisan masyarakat.<br><br>#AnakCeriaFoundation #PKBMCeria #PKBM #PusatKegiatanBelajarMasyarakat</p>', 'Terbit'),
('ART-2901', 'Upacara Peringatan HUT Ke-79 RI di SD Juara Persa Medan Berlangsung Khidmat', 'upacara-peringatan-hut-ke-79-ri-di-sd-juara-persa-medan-berlangsung-khidmat', 'kabar-sekolah-juara', 'Artikel Sekolah Juara', 'acforid', '19 Agu 2024', 'https://acf.or.id/wp-content/uploads/2024/08/Foto-Artikel-Agustus-06.jpg', 'Oleh : Eni Marianti Sabtu (17/8/2024), bertempat di lapangan upacara Komplek SDS Persa “Sekolah Juara Medan” Uparaca Peringatan HUT Ke-79 RI berlangsung khidmat. Tim Paskibras dan ...', '<p>Oleh : Eni Marianti</p>



<p>Sabtu (17/8/2024), bertempat di lapangan upacara Komplek SDS Persa “Sekolah Juara Medan” Uparaca Peringatan HUT Ke-79 RI berlangsung khidmat. Tim Paskibras dan Petugas Upacara seluruhnya berasal dari kelas VI. Selama sepekan lebih tim paskibras berlatih tidak peduli oleh teriknya matahari atau rintik hujan, mereka sangat bersemangat untuk menjadi petugas pembawa bendera.</p>



<figure class="wp-block-image size-full"><img loading="lazy" decoding="async" width="640" height="400" src="https://acf.or.id/wp-content/uploads/2024/08/Foto-Artikel-Agustus-07.jpg" alt="" class="wp-image-2902" srcset="https://acf.or.id/wp-content/uploads/2024/08/Foto-Artikel-Agustus-07.jpg 640w, https://acf.or.id/wp-content/uploads/2024/08/Foto-Artikel-Agustus-07-480x300.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 640px, 100vw" /></figure>



<p>Di bawah komando Ananda Muhammad Yusuf Al Faruq Nasution sebagai memimpin upacara, tim pengibar bendera sekolah dan petugas upacara sukses mengemban tugasnya melaksanakan pengibaran bendera. Suasana hujan deras sebelum upacara tidak menyurutkan langkah siswa untuk hadir ke sekolah mengikuti upacara bendera. Karena perjuangan kami belum ada apa-apanya dibandingkan dengan pengorbanan para pahlawan yang memperjuangkan kemerdekaan Negara Republik Indonesia.</p>



<p>Ibu Eni Marianti sebagai Pembina Upacara yang mewakili Kepala Sekolah membacakan Kata Sambutan Menteri Pendidikan, Kebudayaan, Riset dan Teknologi. Dalam kata sambutannya Bapak Nadiem Anwar Makarim mengajak kita untuk terus mengisi Kemerdekaan Indonesia dan melanjutkan perjuangan untuk memajukan Pendidikan dan kebudayaan Indonesia.</p>



<p>Semoga Pendidikan Indonesia semakin maju menyongsong Indonesia Emas 2045. Dirgahayu Republik Indonesia ke-79. Merdeka…!</p>



<figure class="wp-block-image size-full"><img loading="lazy" decoding="async" width="640" height="400" src="https://acf.or.id/wp-content/uploads/2024/08/Foto-Artikel-Agustus-08.jpg" alt="" class="wp-image-2903" srcset="https://acf.or.id/wp-content/uploads/2024/08/Foto-Artikel-Agustus-08.jpg 640w, https://acf.or.id/wp-content/uploads/2024/08/Foto-Artikel-Agustus-08-480x300.jpg 480w" sizes="(min-width: 0px) and (max-width: 480px) 480px, (min-width: 481px) 640px, 100vw" /></figure>



<p></p>



<p>#SekolahJuara #SDJuaraMedan #SDSPersaMedan</p>', 'Terbit'),
('ART-2889', 'Filosofi Pesta Rakyat Saat Perayaan Kemerdekaan Republik Indonesia', 'filosofi-pesta-rakyat-saat-perayaan-kemerdekaan-republik-indonesia', 'artikel', 'Artikel', 'acforid', '15 Agu 2024', 'https://acf.or.id/wp-content/uploads/2024/08/Foto-Artikel-Agustus-05.jpg', 'Setiap tahun, pada tanggal 17 Agustus, masyarakat Indonesia merayakan Hari Kemerdekaan dengan semangat dan sukacita yang meluas ke seluruh pelosok negeri. Salah satu bentuk perayaa...', '<p>Setiap tahun, pada tanggal 17 Agustus, masyarakat Indonesia merayakan Hari Kemerdekaan dengan semangat dan sukacita yang meluas ke seluruh pelosok negeri. Salah satu bentuk perayaan yang paling mencolok dan dinantikan adalah <strong>pesta rakyat</strong>, sebuah acara yang mencerminkan semangat kebersamaan, gotong royong, dan kebanggaan nasional. Di balik gemerlap acara, keriuhan lomba-lomba, dan keramaian bazar, terdapat filosofi mendalam yang mencerminkan nilai-nilai luhur bangsa Indonesia.</p>



<h3 class="wp-block-heading">1. Semangat Gotong Royong yang Kental</h3>



<p>Pesta rakyat adalah manifestasi nyata dari budaya <strong>gotong royong</strong> yang telah mengakar dalam kehidupan masyarakat Indonesia. Dalam pesta ini, semua lapisan masyarakat turut serta, baik sebagai penyelenggara, peserta, maupun penonton. Setiap orang, tanpa memandang status sosial, berkontribusi sesuai kemampuan mereka. Ada yang membantu mempersiapkan panggung, ada yang memasak makanan untuk dijual di bazar, dan ada juga yang menjadi sukarelawan untuk menyukseskan berbagai kegiatan. Semangat gotong royong ini tidak hanya memperkuat rasa kebersamaan, tetapi juga mengajarkan pentingnya kerja sama dalam mencapai tujuan bersama.</p>



<h3 class="wp-block-heading">2. Merayakan Keberagaman Budaya</h3>



<p>Indonesia dikenal dengan kekayaan budayanya yang luar biasa. Dari Sabang hingga Merauke, setiap daerah memiliki tradisi, adat istiadat, dan budaya yang unik. Pesta rakyat menjadi panggung di mana keberagaman ini dirayakan secara meriah. Berbagai pertunjukan seni tradisional, makanan khas, dan permainan rakyat dari berbagai daerah ditampilkan, menunjukkan betapa kayanya warisan budaya bangsa ini. Melalui pesta rakyat, masyarakat diajak untuk saling mengenal, menghargai, dan merayakan perbedaan yang ada sebagai bagian dari identitas nasional.</p>



<h3 class="wp-block-heading">3. Mengenang Sejarah dan Perjuangan Bangsa</h3>



<p>Kemerdekaan Indonesia tidak diraih dengan mudah. Butuh perjuangan panjang dan pengorbanan besar dari para pahlawan untuk merebut kemerdekaan dari penjajah. Pesta rakyat tidak hanya sekadar perayaan, tetapi juga momen untuk mengenang kembali sejarah dan perjuangan tersebut. Melalui berbagai kegiatan seperti drama kolosal yang mengisahkan perjuangan para pahlawan, atau pidato-pidato yang mengingatkan kita pada semangat juang, pesta rakyat menjadi alat edukasi bagi generasi muda untuk memahami dan menghargai sejarah bangsa.</p>



<h3 class="wp-block-heading">4. Ekspresi Kebanggaan Nasional</h3>



<p>Dalam pesta rakyat, setiap individu memiliki kesempatan untuk mengekspresikan kebanggaannya sebagai warga negara Indonesia. Berbagai simbol kebangsaan, seperti bendera Merah Putih, lagu-lagu nasional, hingga pakaian adat dari berbagai daerah, menjadi elemen yang memperkuat rasa cinta tanah air. Lomba-lomba yang diadakan, seperti panjat pinang, balap karung, dan tarik tambang, bukan hanya sekadar permainan, tetapi juga sarana untuk menunjukkan semangat kompetitif yang sehat dan rasa bangga sebagai bagian dari bangsa Indonesia.</p>



<h3 class="wp-block-heading">5. Momen Syukur dan Kebahagiaan</h3>



<p>Di balik kemeriahan pesta rakyat, terdapat filosofi rasa syukur yang mendalam atas kemerdekaan yang telah diraih. Kemerdekaan adalah anugerah yang harus disyukuri, dan pesta rakyat adalah cara untuk mengekspresikan rasa syukur tersebut dalam bentuk kebahagiaan bersama. Suasana gembira yang tercipta dalam pesta rakyat memberikan energi positif dan optimisme, yang sangat diperlukan untuk menghadapi tantangan masa depan.</p>



<h3 class="wp-block-heading">Kesimpulan</h3>



<p>Pesta rakyat saat perayaan kemerdekaan Republik Indonesia bukan hanya sekadar ajang hiburan, tetapi juga sebuah manifestasi dari nilai-nilai kebangsaan yang harus terus dijaga dan dilestarikan. Melalui pesta rakyat, kita diajak untuk merayakan kebersamaan, menghargai keberagaman, mengenang sejarah, mengekspresikan kebanggaan nasional, dan mensyukuri anugerah kemerdekaan. Filosofi yang terkandung di dalamnya menjadi pengingat bagi kita semua bahwa kemerdekaan bukan hanya milik generasi terdahulu, tetapi juga tanggung jawab kita untuk meneruskan dan memaknainya dalam kehidupan sehari-hari.</p>', 'Terbit'),
('ART-2867', 'Pentingnya Pramuka dalam Pendidikan di Indonesia', 'pentingnya-pramuka-dalam-pendidikan-di-indonesia', 'artikel', 'Artikel', 'acforid', '14 Agu 2024', 'https://acf.or.id/wp-content/uploads/2024/08/photo_2023-08-15_15-09-44.jpg', 'Pramuka, singkatan dari Praja Muda Karana, adalah gerakan kepanduan yang bertujuan membentuk karakter, keterampilan, dan kemandirian anak muda di Indonesia. Sejak didirikan, Pramuk...', '<p>Pramuka, singkatan dari Praja Muda Karana, adalah gerakan kepanduan yang bertujuan membentuk karakter, keterampilan, dan kemandirian anak muda di Indonesia. Sejak didirikan, Pramuka telah menjadi bagian integral dari sistem pendidikan di Indonesia, memainkan peran penting dalam membentuk generasi muda yang berkarakter, disiplin, dan berjiwa sosial. Berikut adalah beberapa alasan mengapa Pramuka sangat penting dalam pendidikan di Indonesia:</p>



<h3 class="wp-block-heading">1. <strong>Pengembangan Karakter</strong></h3>



<p>Pramuka berfokus pada pembentukan karakter yang kuat dan positif. Melalui berbagai kegiatan seperti perkemahan, latihan baris-berbaris, dan permainan kelompok, peserta didik diajarkan nilai-nilai seperti kejujuran, tanggung jawab, kerja sama, dan kepedulian terhadap sesama. Dalam lingkungan Pramuka, anak-anak belajar untuk menjadi individu yang disiplin dan memiliki integritas yang tinggi, nilai-nilai yang sangat penting dalam kehidupan sehari-hari.</p>



<h3 class="wp-block-heading">2. <strong>Peningkatan Keterampilan Hidup</strong></h3>



<p>Selain karakter, Pramuka juga memberikan keterampilan hidup praktis yang berguna dalam kehidupan sehari-hari. Keterampilan seperti memasak, pertolongan pertama, navigasi, dan bertahan hidup di alam terbuka diajarkan secara praktis. Keterampilan ini tidak hanya berguna dalam situasi darurat tetapi juga membangun rasa percaya diri dan kemandirian yang penting bagi perkembangan pribadi seorang anak.</p>



<h3 class="wp-block-heading">3. <strong>Pembentukan Jiwa Kepemimpinan</strong></h3>



<p>Pramuka menyediakan lingkungan yang ideal untuk mengembangkan keterampilan kepemimpinan. Anak-anak diajak untuk mengambil peran sebagai pemimpin dalam kelompok, mengorganisasi kegiatan, dan mengambil keputusan. Melalui pengalaman ini, mereka belajar bagaimana memimpin dengan empati, membuat keputusan yang adil, dan memotivasi orang lain. Keterampilan kepemimpinan ini sangat penting bagi mereka saat dewasa dan terlibat dalam masyarakat yang lebih luas.</p>



<h3 class="wp-block-heading">4. <strong>Penguatan Rasa Kebangsaan</strong></h3>



<p>Pramuka menanamkan rasa cinta tanah air dan kebangsaan pada peserta didiknya. Dalam berbagai kegiatan Pramuka, anak-anak diajarkan untuk mencintai dan menghormati negara mereka, memahami sejarah dan budaya bangsa, serta memiliki rasa tanggung jawab terhadap masa depan Indonesia. Dengan cara ini, Pramuka berkontribusi dalam membentuk generasi yang nasionalis dan siap berkontribusi untuk kemajuan bangsa.</p>



<h3 class="wp-block-heading">5. <strong>Pengembangan Sosial dan Emosional</strong></h3>



<p>Pramuka juga berperan dalam mengembangkan keterampilan sosial dan emosional anak-anak. Kegiatan-kegiatan yang dilakukan dalam kelompok mengajarkan pentingnya kerjasama, menghargai perbedaan, dan bagaimana berkomunikasi secara efektif. Selain itu, anak-anak belajar untuk mengelola emosi mereka, baik dalam situasi yang menantang maupun saat bekerja sama dengan orang lain.</p>



<h3 class="wp-block-heading">6. <strong>Kontribusi dalam Pendidikan Non-Formal</strong></h3>



<p>Pramuka berfungsi sebagai pendidikan non-formal yang melengkapi pendidikan formal di sekolah. Kegiatan Pramuka yang beragam menawarkan pengalaman belajar yang tidak selalu tersedia di kelas, seperti belajar melalui pengalaman langsung, yang sangat efektif dalam membangun pemahaman yang mendalam dan keterampilan praktis.</p>



<h3 class="wp-block-heading">7. <strong>Membangun Kepedulian terhadap Lingkungan</strong></h3>



<p>Pramuka sering terlibat dalam kegiatan yang berkaitan dengan pelestarian lingkungan, seperti penanaman pohon, pembersihan lingkungan, dan kampanye peduli lingkungan. Melalui kegiatan ini, anak-anak diajarkan untuk peduli terhadap lingkungan sekitar dan bertanggung jawab dalam menjaga kelestariannya. Sikap ini sangat penting dalam menghadapi tantangan lingkungan global saat ini.</p>



<h3 class="wp-block-heading">Kesimpulan</h3>



<p>Pramuka tidak hanya sekadar kegiatan ekstrakurikuler, tetapi juga merupakan bagian penting dari pendidikan karakter dan keterampilan hidup di Indonesia. Dengan berbagai manfaat yang ditawarkannya, Pramuka membantu mempersiapkan generasi muda Indonesia untuk menjadi individu yang berkarakter, mandiri, dan siap memimpin. Oleh karena itu, penting bagi sekolah-sekolah di Indonesia untuk terus mendukung dan mengintegrasikan kegiatan Pramuka dalam kurikulum pendidikan mereka, demi masa depan bangsa yang lebih baik.</p>', 'Terbit'),
('ART-2859', 'Talenta Reyvan Bersinar di Kompetisi Mewarnai', 'talenta-reyvan-bersinar-di-kompetisi-mewarnai', 'kabar-sekolah-juara', 'Artikel Sekolah Juara', 'acforid', '12 Agu 2024', 'https://acf.or.id/wp-content/uploads/2024/08/Foto-Artikel-Agustus-04.jpg', 'Reyvan Hafizh Alfarizi, Siswa SD Juara Jakarta Utara, telah menunjukkan kemampuan luar biasa dalam bidang seni mewarnai. Dalam beberapa bulan terakhir, Reyvan berhasil meraih dua p...', '<p>Reyvan Hafizh Alfarizi, Siswa SD Juara Jakarta Utara, telah menunjukkan kemampuan luar biasa dalam bidang seni mewarnai. Dalam beberapa bulan terakhir, Reyvan berhasil meraih dua prestasi gemilang di berbagai kompetisi mewarnai, menunjukkan dedikasi dan kemampuannya yang luar biasa.</p>



<p>Pada hari Sabtu, 20 Juli 2024, Reyvan mengikuti lomba mewarnai yang diadakan di Lotte Grosir Bekasi. Meskipun lokasi lomba cukup jauh dari rumahnya, hal ini tidak menghalangi semangat Reyvan. Dengan tekad dan kerja kerasnya, Reyvan mampu menyelesaikan gambar dengan cepat dalam waktu 1 jam. Hasil karyanya yang penuh warna dan kreatif berhasil memikat hati para juri, sehingga Reyvan dinobatkan sebagai Juara 3. Ini adalah pencapaian yang luar biasa, mengingat kompetisi ini diikuti oleh banyak peserta berbakat lainnya.</p>



<p>Tidak berhenti di situ, Reyvan kembali menunjukkan bakatnya dalam lomba mewarnai lainnya yang diadakan di Indomaret. Dalam lomba ini, Reyvan berhasil meraih Juara 1, sebuah prestasi yang sangat membanggakan. Reyvan merasa senang bisa berpartisipasi dalam acara tersebut, apalagi karena bisa bertemu dengan maskot #Indomaret, Si Domar, yang membuat pengalaman lomba semakin berkesan. Setelah lomba, Reyvan pun merayakan kemenangannya dengan menikmati es krim favoritnya.</p>



<p>Sebagai siswa SD Juara Jakarta Utara, prestasi-prestasi yang diraih oleh Reyvan Hafizh Alfarizi tentu tidak lepas dari dukungan penuh orang tuanya, Arista Mulyana, yang selalu mendampingi dan memberi semangat. Dengan dua penghargaan yang diraihnya, Reyvan membuktikan bahwa dengan kerja keras, dedikasi, dan dukungan keluarga, prestasi gemilang dapat diraih. Semoga ke depannya Reyvan terus mengembangkan bakatnya dan meraih lebih banyak prestasi dalam bidang seni mewarnai maupun bidang lainnya. #welldone</p>



<p>#SekolahJuara #SDJuaraJakartaUtara #Prestasi</p>', 'Terbit'),
('ART-2846', 'Good School', 'good-school', 'artikel-pendidikan', 'Artikel Pendidikan', 'acforid', '8 Agu 2024', 'https://acf.or.id/wp-content/uploads/2024/08/Foto-Artikel-Agustus-03.jpg', 'Oleh : Silka Shafanisa, S.Psi Ini tahun ke delapan saya bekerja di lembaga pendidikan. Surprisingly, saya bisa enjoy di dunia ini meski sangat bersebrangan dengan minat saya ketika...', '<p>Oleh : <strong>Silka Shafanisa, S.Psi</strong></p>



<p></p>



<p>Ini tahun ke delapan saya bekerja di lembaga pendidikan. <em>Surprisingly</em>, saya bisa enjoy di dunia ini meski sangat bersebrangan dengan minat saya ketika saya di kampus. Bahkan salah satu matkul Psikologi Pendidikan harus saya ulang karena nilai yang kurang memuaskan. Buat saya bekerja di ranah pendidikan adalah suatu langkah keluar dari zona nyaman.</p>



<p>Bekerja di dunia ini sedikit banyak membuat pikiran saya terbuka tentang bagaimana rumitnya sistem pendidikan di Indonesia. Saya paham betul bahwa <em>challenge</em> terbesar negara ini adalah SDM Guru yang berkualitas.</p>



<p>Berkaca pada pengalaman saya dulu saat SMA, saya pernah merasakan bagaimana belajar didampingi guru berkualitas adalah anugerah terbaik yang pernah saya rasakan. <em>Thankyou Mom and Dad</em> <em>for your efforts</em>. Orangtua saya rela berinvestasi untuk saya semata-mata agar saya merasakan dunia belajar yang tidak pernah saya rasakan sebelumnya. Saat itu, saya sekolah di sebuah Sekolah Negeri dengan kondisi menengah dari segi peringkat di Kota Bandung. Namun, orang tua saya mengirimkan saya belajar di sebuah pusat bimbel di Kota Bandung yang harganya lumayan pricey saat itu. Dan disanalah saya membuka cakrawala, bahwa pendidikan itu memang harus mahal.</p>



<p>Sebuah tempat bimbel terkenal di Kota Bandung yang terletak di dekat Taman Lalu Lintas menjadi saksi bagaimana saya terkaget-kaget seperti masuk ke dalam dunia baru. Disana saya bertemu Bapak / Ibu Guru pengajar yang skill mengajarnya sangat berbeda dengan Guru di sekolah saya. Mereka adalah guru-guru terpilih dari sekolah favorit di kota saya. Suatu hari, salah satu guru bimbel berkata pada saya <em>&#8220;Silka, karena kamu sangat tidak menyukai matematika, saya akan titipkan kamu ke kelas platinum yah, supaya kamu lihat bahwa kamu akan merasa rugi jika masih memiliki mindset itu.&#8221;</em> Kelas Platinum merupakan salah satu kelas VIP di tempat bimbel ini. Siswanya hanya 10 orang dan diisi dari sekolah-sekolah favorit. <em>Long-short story</em>, aku bergabung di kelas Platinum untuk pertama kali. WOW~ kok bisa sebeda ini kataku dalam hati. Norak!</p>



<p>Saat itu, saya bersama teman saya hanya diam menganga melihat perilaku teman-teman di kelas Platinum. Bagaimana bisa mereka se-<em>enjoy</em> ini dalam belajar di kelas. Padahal itu pelajaran matematika. Ketika guru mengumpan soal, mereka berlomba-lomba ke depan untuk menjawab soal. Saya berusaha SKSD dengan salah satu anak Platinum yang background pendidikannya dari sekolah kristen yang sangat populer di Kota Bandung.</p>



<p>&#8220;Hey, kok kamu ga maju?&#8221; tanyaku SKSD padanya</p>



<p>terus dia menjawab, &#8220;ngga apa-apa, aku kasih kesempatan buat temen-temen yang lain.. aku udah bisa ngerjain soal ini.&#8221;</p>



<p>Saya bingung, maksudnya apa? Bukannya kalau bisa menjawab itu maju.</p>



<p>Ternyata budaya di kelas Platinum ini, mau dia bisa mau dia tidak bisa, mereka akan tetap maju. Ketika di depan dan salah, itu adalah cara mereka belajar.</p>



<p>Saya terkaget-kaget, ada ya budaya seperti ini? karena yang saya rasakan di sekolah saya, jika ditanya saya akan menunduk paling nunduk supaya tidak ditunjuk, dan saya akan ditertawakan jika saya maju dan salah menjawab.</p>



<p><em>(Another) Surprisingly thing is the way the teachers teach. They are really humble, really patient, and know about our obstacles very well. </em>Tidak menjudge, tidak memaksa, dan bisa memberikan opsi-opsi yang berbeda antara satu siswa dengan siswa lainnya.</p>



<p>Sekembalinya dari kelas platinum saya Kembali ke kelas saya di 3IPA-S20 (kelas 3 IPA- Silver &#8211; Ruang 20) teman-teman bertanya pada saya bagaimana <em>experience</em> belajar di kelas VIP? stress? dan harus saya katakan <em>&#8220;aku culture shock wkwkwk&#8221;</em></p>



<p>Diatas langit, ada langit. Saya tak pernah menyangka bahkan di gedung yang sama kita bisa mendapatkan fasilitas yang berbeda hanya karena kita berbeda strata sosial haha..</p>



<p><em>Simply speaking</em>, jika kita bicara tentang pendidikan yang berkualitas, tidak ada ruginya mengejar sesuatu yang <em>beyond</em>. Jangan pernah puas dengan apa yang sudah dimiliki saat ini.</p>



<p><em>Last, i wanna sharing about what i read</em>. Sebuah buku berjudul <strong>100 Good Schools</strong> (Jack Framier, dkk).</p>



<p><em>Within the category of curriculum or programs, the largest subcategory of criteria had to do with providing for students needs. Typical criteria were : meets the needs of all students; has an individualized approach; and recognizes individual differences.</em></p>



<p>Apakah saat ini guru-guru di Indonesia kurang bisa memperhatikan semua siswanya? Jawabnya bisa ya, bisa tidak.</p>



<p>Apakah saat ini guru-guru di Indonesia <em>lack of skill</em>? bisa ya, bisa tidak.</p>



<p>Satu hal jawaban yang pasti, kerangka pikir menjadi guru di Indonesia tidak bergengsi seperti di luar negeri, yang memang diposisikan seperti seorang dokter dan ahli hukum. Di Indonesia menjadi guru bukanlah suatu kebanggaan alias biasa saja. Padahal menjadi guru adalah <em>title</em> paling terhormat. Karena ilmu dari guru tidak akan pernah kadaluarsa.</p>



<p>Indonesia butuh sistem untuk meningkatkan kualitas SDM rakyatnya dengan meningkatkan gizi. Ini sudah mengakar. Teman-teman saya di kelas platinum, memiliki bekal yang sangat mumpuni digunakan untuk berfikir. Disana kotak bekal mereka diisi, karbo yang cukup, protein yang banyak, serat yang seimbang, dan vitamin dari buah.</p>



<p><em>(nb : saya menuliskan tulisan ini sebelum ada kampanye Makan Siang Gratis yah haha tapi begitulah kenyataannya, Indonesia kurang gizi dan kurang literasi. banyak sekali ya PR nya haha)</em></p>



<p>Anak-anak dengan gizi yang mumpunilah yang harusnya bisa menjadi guru. Menjadi sosok yang ideal, yang <em>basic needs</em>nya sudah terpenuhi. Sebaik apapun kurikulum di Indonesia, jika SDM tidak bisa menurunkan ke ranah teknis, dan sulit diimplementasikan oleh orangtua, semua akan sia-sia. Mental block dan merasa cukup puas dengan apa yg sudah didapatkan. Semoga saja Indonesia terus meningkatkan kualitas kehidupan agar calon-calon guru dapat mendapatkan kesejahteraan yang layak. Bekerja menjadi guru adalah panggilan hati maka hanya jiwa-jiwa yang penuh dengan keikhlasan yang pada akhirnya dapat melahirkan generasi-generasi penerus bangsa.</p>



<p>Wallahu’alam bissawab.</p>



<p></p>



<p>#artikel #pendidikan</p>', 'Terbit'),
('ART-2788', 'Drajat Sang Juara', 'drajat-sang-juara', 'kabar-sekolah-juara', 'Artikel Sekolah Juara', 'acforid', '6 Agu 2024', 'https://acf.or.id/wp-content/uploads/2024/08/Foto-Artikel-Agustus-01.jpg', 'Tangerang, Senin 29 Juli 2024 Oleh : Muhammad Fadli R, S.Pd. Alhamdulillah Sang Juara Muhammad Drajat Mahmudi salah satu siswa kelas 3, yang sangat memiliki bakat yang baik dalam c...', '[et_pb_section fb_built=&#8221;1&#8243; _builder_version=&#8221;4.25.2&#8243; _module_preset=&#8221;default&#8221; global_colors_info=&#8221;{}&#8221;][et_pb_row _builder_version=&#8221;4.25.2&#8243; _module_preset=&#8221;default&#8221; global_colors_info=&#8221;{}&#8221;][et_pb_column type=&#8221;4_4&#8243; _builder_version=&#8221;4.25.2&#8243; _module_preset=&#8221;default&#8221; global_colors_info=&#8221;{}&#8221;][et_pb_text _builder_version=&#8221;4.25.2&#8243; _module_preset=&#8221;default&#8221; global_colors_info=&#8221;{}&#8221;]<p>Tangerang, Senin 29 Juli 2024</p>
<p>Oleh : Muhammad Fadli R, S.Pd.</p>
<p>Alhamdulillah Sang Juara Muhammad Drajat Mahmudi salah satu siswa kelas 3, yang sangat memiliki bakat yang baik dalam cabor Taekwondo.</p>
<p>Drajat adalah seorang anak yatim yang di besarkan oleh ibunya yang sangat semangat dalam membimbing Drajat. Drajat memiliki hobi cabor Taekwondo dia sangat menekuni hobi itu. <br />Walaupun Drajat sering mengeluh karena sering sakit-sakitan badanya ketika selesai berlatih, tapi semua itu tidak menjadi halangan buat Drajat untuk meraih cita-citanya menjadi pemain Taekwondo internasional. <br />Bahkan berkat usahanya yang sangat luar biasa Drajat sudah meraih: <br />5 Medali Emas <br />3 medali perak</p>
<p>Dan alhamdulillah sabtu 27 Juli 2024 Drajat mendapat beasiswa untuk berpartisipasi dalam perlombaan &#8221; Golden Eagle Taekwondo Championship 2 Grade C Nasional&#8221;</p>
<p>Derajat sangat tangguh di penyisihan hingga akhirnya harus kalah di final dan alhamdulillah drajad mendapatkan Juara 2 KYORUGI PUTRA. <br />Sehingga menambah Medali perak Drajat yang ke 4.<br />Semoga dengan medali ini drajad lebih semangat dan termotivasi untuk menjadi pemain Internasional.</p>
<p>#Prestasi #PrestasiSDJuaraTangerang</p>[/et_pb_text][et_pb_image src=&#8221;https://acf.or.id/wp-content/uploads/2024/08/Foto-Artikel-Agustus-02.jpg&#8221; title_text=&#8221;Foto Artikel Agustus-02&#8243; _builder_version=&#8221;4.25.2&#8243; _module_preset=&#8221;default&#8221; global_colors_info=&#8221;{}&#8221;][/et_pb_image][/et_pb_column][/et_pb_row][/et_pb_section]', 'Terbit'),
('ART-2433', 'Market Day Siswa-siswi kelas 1 SD Juara Batam', 'market-day-siswa-siswi-kelas-1-sd-juara-batam', 'kabar-sekolah-juara', 'Artikel Sekolah Juara', 'acforid', '1 Jul 2024', 'https://acf.or.id/wp-content/uploads/2024/07/photo_2024-06-22_07-33-31.jpg', 'Batam, 22 Juni 2024Oleh : Pandhu Alfajri Hai Sobat Ceria! Salah satu program rutin setiap pekan di SD Juara Batam adalah progran Market Day. Pada Juma’t kali ini siswa-siswi kelas ...', '<p><div class="et_pb_section et_pb_section_0 et_section_regular" >
				
				
				
				
				
				
				<div class="et_pb_row et_pb_row_0">
				<div class="et_pb_column et_pb_column_4_4 et_pb_column_0  et_pb_css_mix_blend_mode_passthrough et-last-child">
				
				
				
				
				<div class="et_pb_module et_pb_text et_pb_text_0  et_pb_text_align_left et_pb_bg_layout_light">
				
				
				
				
				<div class="et_pb_text_inner"><p>Batam, 22 Juni 2024<br />Oleh : Pandhu Alfajri</p>
<p>Hai Sobat Ceria! <br />Salah satu program rutin setiap pekan di SD Juara Batam adalah progran Market Day. Pada Juma&#8217;t kali ini siswa-siswi kelas 1 mendapat kesempatan mengikuti program market day.</p>
<p>Nah, sobat ceria&#8230; <br />Market Day adalah salah satu dari program unggulan yang ada di SD Juara Batam. Market Day memberikan pembelajaran langsung kepada setiap individu peserta didik mengenai ilmu enterpreneur.</p>
<p>Siswa-siswi diajarkan cara membuat aneka jajanan pasar bersama orang tuanya seperti kue dan lain-lain, kemudian Bapak dan ibu guru mendampingi mereka untuk menjual kepada teman-teman nya.</p>
<p>Secara langsung siswa-siswi belajar ilmu ekonomi dan matematika praktis. Sehingga program ini juga melatih mental berwirausaha para siswa-siswi sejak usia dini.</p>
<p>Alhamdulillah, kegiatan Market Day berjalan dengan baik. Menambah semangat para wirausahawan cilik kelas 1 SD Juara Batam karena antusiasnya kakak dan abang kelas yang membeli jualan mereka.</p>
<p>#SDJuaraBatam<br />#BeritaSDJuaraBatam</p></div>
			</div>
			</div>
				
				
				
				
			</div>
				
				
			</div></p>', 'Terbit')
ON DUPLICATE KEY UPDATE `title` = VALUES(`title`), `cover_image` = VALUES(`cover_image`), `content` = VALUES(`content`), `excerpt` = VALUES(`excerpt`);


-- ------------------------------------------------------------------------------
-- 4. TABEL: mitra (Form Data Kemitraan Program)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `mitra` (
  `id` VARCHAR(50) NOT NULL PRIMARY KEY,
  `nama_instansi` VARCHAR(150) NOT NULL,
  `jenis_instansi` VARCHAR(100) NOT NULL,
  `kota_instansi` VARCHAR(100) NOT NULL,
  `nama_pic` VARCHAR(100) NOT NULL,
  `jabatan_pic` VARCHAR(100) NOT NULL,
  `email` VARCHAR(100) NOT NULL,
  `no_wa` VARCHAR(30) NOT NULL,
  `fokus_program` TEXT NULL,
  `jenis_kemitraan` VARCHAR(255) NULL,
  `estimasi_waktu` VARCHAR(255) NULL,
  `pesan` TEXT NULL,
  `status` ENUM('Menunggu', 'Dihubungi', 'Diproses', 'Selesai', 'Ditolak') DEFAULT 'Menunggu',
  `catatan_admin` TEXT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_mitra_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 5. TABEL: relawan (Form Pendaftaran Sahabat Eduhub / Relawan)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `relawan` (
  `id` VARCHAR(50) NOT NULL PRIMARY KEY,
  `nama_lengkap` VARCHAR(150) NOT NULL,
  `email` VARCHAR(100) NOT NULL,
  `no_wa` VARCHAR(30) NOT NULL,
  `domisili` VARCHAR(100) NOT NULL,
  `profesi` VARCHAR(100) NOT NULL,
  `peran_relawan` TEXT NULL,
  `komitmen_waktu` VARCHAR(255) NULL,
  `keahlian_utama` TEXT NULL,
  `motivasi` TEXT NULL,
  `status` ENUM('Menunggu', 'Dihubungi', 'Diproses', 'Diterima', 'Ditolak') DEFAULT 'Menunggu',
  `catatan_admin` TEXT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_relawan_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 6. TABEL: donations_prayers (Doa & Harapan dari Halaman Donasi)
-- Catatan: Tabel dibiarkan bersih (kosong) dan akan terisi saat ada donasi/doa masuk
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `donations_prayers` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `donator_name` VARCHAR(150) NOT NULL DEFAULT 'Hamba Allah',
  `is_anonymous` TINYINT(1) DEFAULT 0,
  `prayer_text` TEXT NOT NULL,
  `program_target` VARCHAR(100) DEFAULT 'Umum',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 7. TABEL: programs (Program Layanan Edukasi & Sosial ACF)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `programs` (
  `id` VARCHAR(50) NOT NULL PRIMARY KEY,
  `category_id` VARCHAR(50) NOT NULL DEFAULT 'kategori-1',
  `category_num` INT NOT NULL DEFAULT 1,
  `category_title` VARCHAR(150) NOT NULL DEFAULT 'Keberlanjutan Unit Pendidikan',
  `category_desc` TEXT NULL,
  `divisi` VARCHAR(150) NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `cover` TEXT NULL,
  `quote` TEXT NOT NULL,
  `bukti_kapasitas` TEXT NULL,
  `kebutuhan_dukungan` TEXT NULL,
  `metric` VARCHAR(255) NOT NULL,
  `action_link` VARCHAR(255) NOT NULL DEFAULT 'jadi-mitra-program.html',
  `action_text` VARCHAR(100) NOT NULL DEFAULT 'Jadi Mitra Program',
  `status` ENUM('Terbit', 'Draf') DEFAULT 'Terbit',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_program_category` (`category_id`),
  INDEX `idx_program_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `programs` (`id`, `category_id`, `category_num`, `category_title`, `category_desc`, `divisi`, `title`, `cover`, `quote`, `bukti_kapasitas`, `kebutuhan_dukungan`, `metric`, `action_link`, `action_text`, `status`, `created_at`) VALUES
('PRG-01', 'kategori-1', 1, 'Keberlanjutan Unit Pendidikan', 'Penguatan kelembagaan dan pendanaan mandiri untuk memastikan sekolah-sekolah di wilayah prasejahtera dapat beroperasi secara berkelanjutan dengan kualitas prima.', 'Sekolah Juara', 'Program Beasiswa & Keberlanjutan Sekolah Juara', '../assets/unit-pendidikan/Sekolah Juara.jpg', 'Mendukung kuota beasiswa dan kebutuhan operasional Sekolah Juara agar akses pendidikan berkualitas tetap terjangkau bagi anak dari keluarga kurang mampu, di tengah proses menuju kemandirian finansial sekolah.', 'Saat ini menopang 518 siswa penerima beasiswa dari total 1.662 siswa di 10 Sekolah Juara — bagian dari model cross-subsidy yang berjalan sejak ACF mengelola langsung jaringan ini pada 2023.', 'Dana penuh/sebagian (per kursi beasiswa), In-kind', '10 Sekolah Juara di Indonesia', 'jadi-mitra-program.html', 'Jadi Mitra Program', 'Terbit', '2026-01-01 00:00:00'),
('PRG-02', 'kategori-1', 1, 'Keberlanjutan Unit Pendidikan', 'Penguatan kelembagaan dan pendanaan mandiri untuk memastikan sekolah-sekolah di wilayah prasejahtera dapat beroperasi secara berkelanjutan dengan kualitas prima.', 'Sekolah Daya Setara', 'Kesejahteraan Guru & Operasional Sekolah Daya Setara', '../assets/unit-pendidikan/Sekolah Daya Setara (1).JPG', 'Mendukung kesejahteraan tutor/guru dan kebutuhan operasional PKBM Sekolah Daya Setara — seluruh 150 warga belajar yang dilayani saat ini adalah penerima beasiswa penuh, menjadikan dukungan mitra krusial bagi keberlangsungan layanan yang ada.', 'Melayani 150 warga belajar (100% beasiswa, tanpa siswa reguler berbayar) di beberapa titik PKBM (Lembang, Ngamprah, Pangandaran, Sukabumi, Indramayu, Jayapura).', 'Dana sebagian, In-kind', '150 Warga Belajar (100% Beasiswa)', 'jadi-mitra-program.html', 'Jadi Mitra Program', 'Terbit', '2026-01-02 00:00:00'),
('PRG-03', 'kategori-2', 2, 'Tanggap Bencana & Pemulihan', 'Respons cepat terintegrasi mencakup dukungan psikososial anak, pelatihan psikososial guru terdampak, hingga bantuan dasar pangan, sandang, dan hunian darurat.', 'Guruverse.ID & ACF Educare (lintas-divisi)', 'Layanan Pascabencana', '../assets/layanan-program/IMG_6436.jpg', 'Respons pascabencana yang terintegrasi — mencakup dukungan psikososial untuk anak-anak korban, pelatihan psikososial untuk guru di lokasi terdampak, serta penyaluran bantuan dasar berupa pangan, sandang, dan papan/hunian sementara.', '100 guru terlatih di Aceh Tamiang; respons darurat dan sekolah darurat sedang berjalan di Flores NTT pascagempa Agustus 2026, berkolaborasi dengan Sharing Happiness.', 'Dana penuh, In-kind (pangan, sandang, papan)', '100 Guru Terlatih & Respons Flores NTT', 'jadi-mitra-program.html', 'Jadi Mitra Program', 'Terbit', '2026-01-03 00:00:00'),
('PRG-04', 'kategori-3', 3, 'Kesejahteraan Ekosistem Sekolah', 'Dukungan terpadu berkelanjutan bagi guru honorer, tenaga penunjang, dan keluarga prasejahtera di sekitar lingkungan sekolah sepanjang tahun.', 'ACF Educare (Donasi Pendidikan)', 'Kesejahteraan Ekosistem Sekolah', '../assets/donasi/Kado Lebaran Penjaga Sekolah.jpg', 'Dukungan berkelanjutan bagi tenaga yang menopang ekosistem sekolah — guru honorer, penjaga sekolah, dan keluarga prasejahtera di lingkungan sekolah. Ramadhan menjadi salah satu momentum kampanye, bukan satu-satunya waktu penyaluran.', 'Ramadhan 2026 — 345 paket tersalur di 21 wilayah untuk guru honorer, penjaga sekolah, dan keluarga dhuafa.', 'Dana penuh, In-kind', '345 Paket Tersalur (21 Wilayah)', 'jadi-mitra-program.html', 'Jadi Mitra Program', 'Terbit', '2026-01-04 00:00:00'),
('PRG-05', 'kategori-4', 4, 'Kemanusiaan Internasional', 'Penyaluran bantuan kemanusiaan dan kebutuhan dasar bagi anak-anak di wilayah krisis serta konflik global.', 'ACF Educare (Donasi Pendidikan)', 'Bantuan Kemanusiaan Internasional', '../assets/layanan-program/photo_2026-11-17_16-09-25.jpg', 'Penyaluran bantuan dasar bagi anak-anak di wilayah konflik, dihimpun dari keluarga besar ACF Eduhub dan donatur publik.', 'Tahap 1 (1 September 2026) — makanan hangat untuk 260 anak di 2 shelter pengungsian Gaza, bekerja sama dengan Baitul Mal Muamalat.', 'Dana penuh', 'Makanan Hangat 260 Anak (Gaza)', 'jadi-mitra-program.html', 'Jadi Mitra Program', 'Terbit', '2026-01-05 00:00:00'),
('PRG-06', 'kategori-5', 5, 'Forum & Advokasi Pendidikan', 'Membangun ruang diskursus kebijakan, publikasi riset implementasi di lapangan, dan advokasi arah tren pendidikan nasional.', 'Guruverse.ID', 'Education Outlook — Forum Tahunan Pendidikan', '../assets/layanan-program/Web Banner Education Maret 2026-03.jpg', 'Forum hybrid tahunan yang menghadirkan pembuat kebijakan, akademisi, dan praktisi pendidikan untuk membahas arah dan tren pendidikan nasional.', 'Edisi 2026 digelar hybrid di Bandung, 6 Desember 2025, dihadiri perwakilan Kemendikdasmen, DPR RI Komisi X, dan UPI, diikuti ratusan pendidik.', 'Dana sebagian (sponsorship), In-kind (venue, media)', 'Edisi 2026 Hybrid Bandung', 'jadi-mitra-program.html', 'Jadi Mitra Program', 'Terbit', '2026-01-06 00:00:00'),
('PRG-07', 'kategori-6', 6, 'Kepemimpinan & Manajemen Sekolah', 'Layanan konsultasi dan pendampingan manajemen sekolah, strategi SPMB/PPDB, serta studi kelayakan pendirian unit pendidikan.', 'Guruverse.ID', 'Konsultasi & Pendampingan Manajemen Sekolah', '../assets/layanan-program/Workshop SPMB.jpg', 'Layanan konsultasi fleksibel bagi sekolah atau yayasan lain — mencakup manajemen sekolah, strategi PPDB/SPMB, hingga studi kelayakan (feasibility study) pendirian atau pengembangan sekolah. Tim yang menangani menyesuaikan kebutuhan spesifik klien.', 'Pernah dijalankan lewat Ceria Training Center (Bengkel Manajemen Sekolah & SPMB), didukung pengalaman langsung ACF mengelola jaringan 10 Sekolah Juara dan 7 Sekolah Daya Setara.', 'Jasa konsultasi berbayar (revenue line ACF, di bawah Guruverse.ID)', 'Pengalaman 10 Sekolah Juara & 7 Sekolah Daya Setara', 'jadi-mitra-program.html', 'Jadi Mitra Program', 'Terbit', '2026-01-07 00:00:00')
ON DUPLICATE KEY UPDATE
  `category_id` = VALUES(`category_id`),
  `category_num` = VALUES(`category_num`),
  `category_title` = VALUES(`category_title`),
  `category_desc` = VALUES(`category_desc`),
  `divisi` = VALUES(`divisi`),
  `title` = VALUES(`title`),
  `cover` = VALUES(`cover`),
  `quote` = VALUES(`quote`),
  `bukti_kapasitas` = VALUES(`bukti_kapasitas`),
  `kebutuhan_dukungan` = VALUES(`kebutuhan_dukungan`),
  `metric` = VALUES(`metric`),
  `action_link` = VALUES(`action_link`),
  `action_text` = VALUES(`action_text`),
  `status` = VALUES(`status`);

-- ------------------------------------------------------------------------------
-- 8. TABEL: flipbooks (Manajemen Dokumen 3D Flipbook Publik)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `flipbooks` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `judul` VARCHAR(255) NOT NULL,
  `deskripsi` TEXT NULL,
  `file_url` VARCHAR(500) NOT NULL,
  `file_name` VARCHAR(255) NOT NULL,
  `file_size` BIGINT NULL DEFAULT 0,
  `total_pages` INT DEFAULT 0,
  `target_halaman` VARCHAR(100) NOT NULL DEFAULT 'kisah-kami.html',
  `posisi` VARCHAR(100) NOT NULL DEFAULT 'bawah_deskripsi_sejarah',
  `button_label` VARCHAR(100) NOT NULL DEFAULT 'Profil Lembaga ACF Eduhub',
  `status` ENUM('Aktif', 'Nonaktif') DEFAULT 'Aktif',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_flipbooks_target` (`target_halaman`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `flipbooks` (`id`, `judul`, `deskripsi`, `file_url`, `file_name`, `file_size`, `total_pages`, `target_halaman`, `posisi`, `button_label`, `status`)
VALUES (1, 'Profil Lembaga ACF Eduhub', 'Dokumen Resmi Profil & Portofolio Dampak Yayasan', '../assets/tentang/Profil Lembaga - ACF Eduhub.pdf', 'Profil Lembaga - ACF Eduhub.pdf', 35036553, 31, 'kisah-kami.html', 'bawah_deskripsi_sejarah', 'Profil Lembaga ACF Eduhub', 'Aktif')
ON DUPLICATE KEY UPDATE `id` = `id`;
