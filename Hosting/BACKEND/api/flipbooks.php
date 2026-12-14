<?php
/**
 * ACF EDUHUB — FLIPBOOK MANAGEMENT & UPLOAD REST API
 * Mengelola upload dokumen PDF, konfigurasi target halaman, posisi, dan status flipbook.
 */

require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../config/auth_middleware.php';

$db = getDbConnection();
$method = $_SERVER['REQUEST_METHOD'];

// Handle _method override for PUT/PATCH/DELETE from multipart forms
if ($method === 'POST' && isset($_POST['_method'])) {
    $method = strtoupper($_POST['_method']);
}

// Semua aksi mutasi flipbook wajib login superadmin + CSRF
if (in_array($method, ['POST', 'PUT', 'PATCH', 'DELETE'], true)) {
    requireSuperAdminAuth(true);
}

// Ensure table exists & seed default if empty
ensureFlipbookTableExists($db);

// -----------------------------------------------------------------------------
// 1. GET: Ambil Flipbook
// -----------------------------------------------------------------------------
if ($method === 'GET') {
    $id = $_GET['id'] ?? null;
    $targetPage = $_GET['page'] ?? null;
    $status = $_GET['status'] ?? null;

    // A. Single by ID (Admin)
    if (!empty($id)) {
        requireSuperAdminAuth(false);
        $stmt = $db->prepare("SELECT * FROM flipbooks WHERE id = :id LIMIT 1");
        $stmt->execute([':id' => $id]);
        $data = $stmt->fetch();
        if ($data) {
            jsonSuccess($data);
        } else {
            jsonError('Dokumen Flipbook tidak ditemukan.', 404);
        }
    }

    // B. Public Page Consumer (Mengambil flipbook aktif untuk halaman tertentu secara cerdas & fleksibel)
    if (!empty($targetPage)) {
        $cleanPage = strtolower(trim(basename($targetPage)));
        if ($cleanPage === '' || $cleanPage === '/') {
            $cleanPage = 'index.html';
        }
        if (!str_contains($cleanPage, '.')) {
            $cleanPage .= '.html';
        }

        $baseName = pathinfo($cleanPage, PATHINFO_FILENAME);

        // Buat daftar kata kunci pencocokan cerdas untuk halaman terkait
        $keywords = [$cleanPage, $baseName];
        if (strpos($cleanPage, 'kabar') !== false) {
            $keywords[] = 'berita';
            $keywords[] = 'artikel';
        } elseif (strpos($cleanPage, 'kisah') !== false || strpos($cleanPage, 'cerita') !== false) {
            $keywords[] = 'sejarah';
            $keywords[] = 'cerita';
            $keywords[] = 'kisah';
        } elseif (strpos($cleanPage, 'donasi') !== false) {
            $keywords[] = 'infaq';
            $keywords[] = 'sedekah';
        } elseif (strpos($cleanPage, 'relawan') !== false) {
            $keywords[] = 'volunteer';
            $keywords[] = 'sahabat';
        } elseif (strpos($cleanPage, 'mitra') !== false) {
            $keywords[] = 'kerjasama';
            $keywords[] = 'partner';
        } elseif (strpos($cleanPage, 'index') !== false) {
            $keywords[] = 'beranda';
            $keywords[] = 'home';
            $keywords[] = 'utama';
        }

        $conditions = ["LOWER(target_halaman) = :exactPage", "LOWER(target_halaman) = :exactBase"];
        $params = [
            ':exactPage' => $cleanPage,
            ':exactBase' => $baseName
        ];

        foreach ($keywords as $idx => $kw) {
            $paramKey = ":kw_{$idx}";
            $conditions[] = "LOWER(target_halaman) LIKE {$paramKey}";
            $params[$paramKey] = "%{$kw}%";
        }

        $whereClause = "(" . implode(" OR ", $conditions) . ")";
        $stmt = $db->prepare("SELECT * FROM flipbooks WHERE {$whereClause} AND status = 'Aktif' ORDER BY updated_at DESC, id DESC LIMIT 1");
        $stmt->execute($params);
        $activeDoc = $stmt->fetch();
        if ($activeDoc) {
            $activeDoc['position'] = $activeDoc['posisi'];
            $activeDoc['target_page'] = $activeDoc['target_halaman'];
            $activeDoc['title'] = $activeDoc['judul'];
            $activeDoc['description'] = $activeDoc['deskripsi'];
        }
        jsonSuccess($activeDoc ?: null, $activeDoc ? 'Flipbook aktif ditemukan' : 'Tidak ada flipbook aktif untuk halaman ini');
    }

    // C. List Flipbooks (Publik boleh mengambil list yang statusnya 'Aktif' untuk halaman Publikasi)
    $isPublicActiveList = !empty($status) && strcasecmp($status, 'Aktif') === 0;
    if (!$isPublicActiveList) {
        requireSuperAdminAuth(false);
    }
    $where = [];
    $params = [];

    if (!empty($status) && $status !== 'all') {
        $where[] = "status = :status";
        $params[':status'] = $status;
    }

    $whereSql = !empty($where) ? "WHERE " . implode(" AND ", $where) : "";
    $stmt = $db->prepare("SELECT * FROM flipbooks {$whereSql} ORDER BY updated_at DESC, id DESC");
    $stmt->execute($params);
    $items = $stmt->fetchAll();

    foreach ($items as &$it) {
        $it['position'] = $it['posisi'];
        $it['target_page'] = $it['target_halaman'];
        $it['title'] = $it['judul'];
        $it['description'] = $it['deskripsi'];
        $it['category'] = $it['kategori'] ?? 'buku-modul';
        $it['tahun_terbit'] = $it['tahun_terbit'] ?? '';
        $it['penulis'] = $it['penulis'] ?? '';
        $it['cover_url'] = $it['cover_url'] ?? '';

        if (!empty($it['file_url']) && strpos($it['file_url'], '../assets/') === 0) {
            $localPdfPath = __DIR__ . '/../../FRONTEND/' . ltrim(str_replace('../', '', $it['file_url']), '/');
            if (is_file($localPdfPath)) {
                $actualSize = @filesize($localPdfPath);
                if ($actualSize !== false && $actualSize > 0) {
                    $it['file_size'] = $actualSize;
                }
            }
        }
    }

    jsonSuccess([
        'total' => count($items),
        'items' => $items
    ]);
}

// -----------------------------------------------------------------------------
// 2. POST: Upload Dokumen PDF Baru & Buat Flipbook
// -----------------------------------------------------------------------------
if ($method === 'POST') {
    try {
        $isMultipart = !empty($_FILES);

        $judul = trim($_POST['judul'] ?? ($_POST['title'] ?? ''));
        $kategori = trim($_POST['kategori'] ?? ($_POST['category'] ?? 'buku-modul'));
        $tahunTerbit = trim($_POST['tahun_terbit'] ?? ($_POST['year'] ?? ''));
        $penulis = trim($_POST['penulis'] ?? ($_POST['penyusun'] ?? ($_POST['author'] ?? '')));
        $deskripsi = trim($_POST['deskripsi'] ?? ($_POST['description'] ?? ''));
        $targetHalaman = trim($_POST['target_halaman'] ?? ($_POST['target_page'] ?? 'publikasi.html'));
        $posisi = trim($_POST['posisi'] ?? ($_POST['position'] ?? 'bawah_deskripsi_sejarah'));
        $buttonLabel = trim($_POST['button_label'] ?? ($_POST['buttonLabel'] ?? 'Profil Lembaga ACF Eduhub'));
        $rawStatus = trim($_POST['status'] ?? 'Aktif');
        $status = (strcasecmp($rawStatus, 'nonaktif') === 0) ? 'Nonaktif' : 'Aktif';

        if (!$isMultipart) {
            $input = getJsonInput();
            $judul = trim($input['judul'] ?? ($input['title'] ?? ''));
            $kategori = trim($input['kategori'] ?? ($input['category'] ?? 'buku-modul'));
            $tahunTerbit = trim($input['tahun_terbit'] ?? ($input['year'] ?? ''));
            $penulis = trim($input['penulis'] ?? ($input['penyusun'] ?? ($input['author'] ?? '')));
            $deskripsi = trim($input['deskripsi'] ?? ($input['description'] ?? ''));
            $targetHalaman = trim($input['target_halaman'] ?? ($input['target_page'] ?? 'publikasi.html'));
            $posisi = trim($input['posisi'] ?? ($input['position'] ?? 'bawah_deskripsi_sejarah'));
            $buttonLabel = trim($input['button_label'] ?? ($input['buttonLabel'] ?? 'Profil Lembaga ACF Eduhub'));
            $rawStatus = trim($input['status'] ?? 'Aktif');
            $status = (strcasecmp($rawStatus, 'nonaktif') === 0) ? 'Nonaktif' : 'Aktif';
        }

        if (mb_strlen($tahunTerbit) > 20) {
            $tahunTerbit = mb_substr($tahunTerbit, 0, 20);
        }
        if (mb_strlen($penulis) > 250) {
            $penulis = mb_substr($penulis, 0, 250);
        }

        if (mb_strlen($kategori) > 150) {
            $kategori = mb_substr($kategori, 0, 150);
        }

        if (empty($judul)) {
            jsonError('Judul dokumen wajib diisi.', 400);
        }

        // Amankan panjang string agar tidak melebihi kapasitas kolom MySQL (max 255 karakter)
        if (mb_strlen($targetHalaman) > 250) {
            $targetHalaman = mb_substr($targetHalaman, 0, 250);
        }
        if (mb_strlen($posisi) > 250) {
            $posisi = mb_substr($posisi, 0, 250);
        }
        if (mb_strlen($buttonLabel) > 250) {
            $buttonLabel = mb_substr($buttonLabel, 0, 250);
        }

        $fileUrl = '';
        $fileName = '';
        $fileSize = 0;
        $totalPages = 0;

        // Handle Upload File PDF
        if ($isMultipart && (isset($_FILES['pdf']) || isset($_FILES['file']))) {
            $file = $_FILES['pdf'] ?? $_FILES['file'];

            if ($file['error'] !== UPLOAD_ERR_OK) {
                jsonError('Gagal mengunggah file PDF. Kode error: ' . $file['error'], 400);
            }

            // Batas maksimal 60MB
            $maxSize = 60 * 1024 * 1024;
            if ($file['size'] > $maxSize) {
                jsonError('Ukuran file PDF terlalu besar. Maksimal 60MB.', 400);
            }

            $origName = $file['name'];
            $ext = strtolower(pathinfo($origName, PATHINFO_EXTENSION));

            if ($ext !== 'pdf') {
                jsonError('Format file tidak didukung. Harap unggah file dokumen PDF (.pdf).', 400);
            }

            // Validasi MIME type asli dan magic bytes %PDF-
            $finfo = finfo_open(FILEINFO_MIME_TYPE);
            $mimeType = finfo_file($finfo, $file['tmp_name']);
            finfo_close($finfo);
            $headerHandle = @fopen($file['tmp_name'], 'rb');
            $magicBytes = $headerHandle ? fread($headerHandle, 5) : '';
            if ($headerHandle) fclose($headerHandle);

            if (!in_array($mimeType, ['application/pdf', 'application/x-pdf'], true) || $magicBytes !== '%PDF-') {
                jsonError('File yang diunggah bukan dokumen PDF yang valid.', 400);
            }

            // Target direktori upload
            $uploadDir = __DIR__ . '/../../FRONTEND/assets/uploads/flipbook/';
            if (!is_dir($uploadDir)) {
                mkdir($uploadDir, 0755, true);
            }

            $safeBase = preg_replace('/[^a-zA-Z0-9_\-\.]/', '_', pathinfo($origName, PATHINFO_FILENAME));
            $newFileName = 'flip_' . date('Ymd_His') . '_' . substr($safeBase, 0, 30) . '.' . $ext;
            $targetPath = $uploadDir . $newFileName;

            if (!move_uploaded_file($file['tmp_name'], $targetPath)) {
                jsonError('Gagal menyimpan file PDF ke server.', 500);
            }

            $fileUrl = '../assets/uploads/flipbook/' . $newFileName;
            $fileName = $origName;
            $fileSize = $file['size'];

            // Coba hitung jumlah halaman PDF secara otomatis
            $totalPages = countPdfPages($targetPath);
        } else {
            // Jika menggunakan URL file yang sudah ada
            $fileUrl = trim($_POST['file_url'] ?? ($input['file_url'] ?? ''));
            $fileName = trim($_POST['file_name'] ?? ($input['file_name'] ?? basename($fileUrl)));
            $fileSize = intval($_POST['file_size'] ?? ($input['file_size'] ?? 0));
            $totalPages = intval($_POST['total_pages'] ?? ($input['total_pages'] ?? 0));

            if (empty($fileUrl)) {
                jsonError('File PDF dokumen wajib diunggah.', 400);
            }
        }

        $existingId = intval($_POST['id'] ?? ($input['id'] ?? 0));

        // Handle Upload Cover Image (opsional) atau hapus cover
        $removeCover = !empty($_POST['remove_cover']) || !empty($input['remove_cover']);
        $coverUrl = $removeCover ? '' : trim($_POST['cover_url'] ?? ($input['cover_url'] ?? ''));
        if ($isMultipart && isset($_FILES['cover']) && $_FILES['cover']['error'] === UPLOAD_ERR_OK) {
            $coverFile = $_FILES['cover'];
            if ($coverFile['size'] > 5 * 1024 * 1024) {
                jsonError('Ukuran gambar sampul terlalu besar. Maksimal 5MB.', 400);
            }
            $coverExt = strtolower(pathinfo($coverFile['name'], PATHINFO_EXTENSION));
            if (!in_array($coverExt, ['jpg', 'jpeg', 'png', 'webp'], true)) {
                jsonError('Format gambar sampul harus JPG, PNG, atau WEBP.', 400);
            }
            if (@getimagesize($coverFile['tmp_name']) === false) {
                jsonError('File gambar sampul tidak valid.', 400);
            }
            $coverDir = __DIR__ . '/../../FRONTEND/assets/uploads/flipbook/covers/';
            if (!is_dir($coverDir)) {
                mkdir($coverDir, 0755, true);
            }
            $safeCoverBase = preg_replace('/[^a-zA-Z0-9_\-]/', '_', pathinfo($coverFile['name'], PATHINFO_FILENAME));
            $newCoverName = 'cover_' . date('Ymd_His') . '_' . substr($safeCoverBase, 0, 25) . '.' . $coverExt;
            $coverTargetPath = $coverDir . $newCoverName;
            $coverOptimized = optimizeUploadedCoverImage($coverFile['tmp_name'], $coverTargetPath, $coverExt, 1200);
            if ($coverOptimized || move_uploaded_file($coverFile['tmp_name'], $coverTargetPath)) {
                $coverUrl = '../assets/uploads/flipbook/covers/' . $newCoverName;
            }
        }

        // Jika diset sebagai Aktif, nonaktifkan flipbook lain pada target_halaman tunggal (kecuali direktori publikasi.html)
        if ($status === 'Aktif' && strtolower($targetHalaman) !== 'publikasi.html') {
            $deactivateStmt = $db->prepare("UPDATE flipbooks SET status = 'Nonaktif' WHERE target_halaman = :target" . ($existingId > 0 ? " AND id != :exId" : ""));
            $params = [':target' => $targetHalaman];
            if ($existingId > 0) $params[':exId'] = $existingId;
            $deactivateStmt->execute($params);
        }

        if ($existingId > 0) {
            $stmt = $db->prepare("UPDATE flipbooks 
                                  SET judul = :judul, 
                                      kategori = :kategori,
                                      tahun_terbit = :tahun_terbit,
                                      penulis = :penulis,
                                      cover_url = " . ($removeCover ? "NULL" : "COALESCE(NULLIF(:cover_url, ''), cover_url)") . ",
                                      deskripsi = :deskripsi, 
                                      file_url = :file_url, 
                                      file_name = :file_name, 
                                      file_size = :file_size, 
                                      total_pages = :total_pages, 
                                      target_halaman = :target_halaman, 
                                      posisi = :posisi, 
                                      button_label = :button_label, 
                                      status = :status,
                                      updated_at = CURRENT_TIMESTAMP
                                  WHERE id = :id");
            $updateParams = [
                ':judul'          => $judul,
                ':kategori'       => $kategori ?: 'buku-modul',
                ':tahun_terbit'   => $tahunTerbit ?: null,
                ':penulis'        => $penulis ?: null,
                ':deskripsi'      => $deskripsi ?: null,
                ':file_url'       => $fileUrl,
                ':file_name'      => $fileName ?: basename($fileUrl),
                ':file_size'      => $fileSize,
                ':total_pages'    => $totalPages,
                ':target_halaman' => $targetHalaman,
                ':posisi'         => $posisi,
                ':button_label'   => $buttonLabel ?: 'Profil Lembaga ACF Eduhub',
                ':status'         => $status === 'Aktif' ? 'Aktif' : 'Nonaktif',
                ':id'             => $existingId
            ];
            if (!$removeCover) {
                $updateParams[':cover_url'] = $coverUrl;
            }
            $stmt->execute($updateParams);

            jsonSuccess([
                'id'             => $existingId,
                'judul'          => $judul,
                'title'          => $judul,
                'kategori'       => $kategori ?: 'buku-modul',
                'category'       => $kategori ?: 'buku-modul',
                'tahun_terbit'   => $tahunTerbit,
                'penulis'        => $penulis,
                'cover_url'      => $coverUrl,
                'deskripsi'      => $deskripsi,
                'description'    => $deskripsi,
                'file_url'       => $fileUrl,
                'file_name'      => $fileName ?: basename($fileUrl),
                'file_size'      => $fileSize,
                'total_pages'    => $totalPages,
                'target_halaman' => $targetHalaman,
                'target_page'    => $targetHalaman,
                'posisi'         => $posisi,
                'position'       => $posisi,
                'button_label'   => $buttonLabel ?: 'Profil Lembaga ACF Eduhub',
                'status'         => $status
            ], 'Dokumen Flipbook berhasil diperbarui.');
        } else {
            $stmt = $db->prepare("INSERT INTO flipbooks (judul, kategori, tahun_terbit, penulis, cover_url, deskripsi, file_url, file_name, file_size, total_pages, target_halaman, posisi, button_label, status)
                                  VALUES (:judul, :kategori, :tahun_terbit, :penulis, :cover_url, :deskripsi, :file_url, :file_name, :file_size, :total_pages, :target_halaman, :posisi, :button_label, :status)");

            $stmt->execute([
                ':judul'          => $judul,
                ':kategori'       => $kategori ?: 'buku-modul',
                ':tahun_terbit'   => $tahunTerbit ?: null,
                ':penulis'        => $penulis ?: null,
                ':cover_url'      => $coverUrl ?: null,
                ':deskripsi'      => $deskripsi ?: null,
                ':file_url'       => $fileUrl,
                ':file_name'      => $fileName ?: basename($fileUrl),
                ':file_size'      => $fileSize,
                ':total_pages'    => $totalPages,
                ':target_halaman' => $targetHalaman,
                ':posisi'         => $posisi,
                ':button_label'   => $buttonLabel ?: 'Profil Lembaga ACF Eduhub',
                ':status'         => $status === 'Aktif' ? 'Aktif' : 'Nonaktif'
            ]);

            $newId = (int) $db->lastInsertId();

            jsonSuccess([
                'id'             => $newId,
                'judul'          => $judul,
                'title'          => $judul,
                'kategori'       => $kategori ?: 'buku-modul',
                'category'       => $kategori ?: 'buku-modul',
                'tahun_terbit'   => $tahunTerbit,
                'penulis'        => $penulis,
                'cover_url'      => $coverUrl,
                'deskripsi'      => $deskripsi,
                'description'    => $deskripsi,
                'file_url'       => $fileUrl,
                'file_name'      => $fileName ?: basename($fileUrl),
                'file_size'      => $fileSize,
                'total_pages'    => $totalPages,
                'target_halaman' => $targetHalaman,
                'target_page'    => $targetHalaman,
                'posisi'         => $posisi,
                'position'       => $posisi,
                'button_label'   => $buttonLabel ?: 'Profil Lembaga ACF Eduhub',
                'status'         => $status
            ], 'Dokumen Flipbook berhasil diunggah dan dikonfigurasi.', 201);
        }
    } catch (PDOException $e) {
        error_log("[Flipbook API PDOException] " . $e->getMessage());
        jsonError('Gagal menyimpan dokumen flipbook ke database: ' . $e->getMessage(), 500);
    } catch (Throwable $e) {
        error_log("[Flipbook API Error] " . $e->getMessage());
        jsonError('Terjadi kesalahan saat memproses flipbook: ' . $e->getMessage(), 500);
    }
}

// -----------------------------------------------------------------------------
// 3. PUT / PATCH: Update Metadata & Status Flipbook
// -----------------------------------------------------------------------------
if ($method === 'PUT' || $method === 'PATCH') {
    $input = getJsonInput();

    // Jika parameter bersarang di dalam key 'id'
    if (isset($input['id']) && is_array($input['id'])) {
        $nested = $input['id'];
        unset($input['id']);
        $input = array_merge($nested, $input);
    }

    $rawId = $_GET['id'] ?? ($input['id'] ?? ($_POST['id'] ?? 0));
    $id = is_numeric($rawId) ? intval($rawId) : intval($input['id'] ?? 0);

    if ($id <= 0) {
        jsonError('ID flipbook tidak valid.', 400);
    }

    $stmtCheck = $db->prepare("SELECT * FROM flipbooks WHERE id = :id LIMIT 1");
    $stmtCheck->execute([':id' => $id]);
    $current = $stmtCheck->fetch();

    if (!$current) {
        jsonError('Dokumen Flipbook tidak ditemukan.', 404);
    }

    $judul         = isset($input['judul']) ? trim($input['judul']) : (isset($input['title']) ? trim($input['title']) : $current['judul']);
    $kategori      = isset($input['kategori']) ? trim($input['kategori']) : (isset($input['category']) ? trim($input['category']) : ($current['kategori'] ?? 'buku-modul'));
    $tahunTerbit   = isset($input['tahun_terbit']) ? trim($input['tahun_terbit']) : (isset($input['year']) ? trim($input['year']) : ($current['tahun_terbit'] ?? ''));
    $penulis       = isset($input['penulis']) ? trim($input['penulis']) : (isset($input['penyusun']) ? trim($input['penyusun']) : (isset($input['author']) ? trim($input['author']) : ($current['penulis'] ?? '')));
    $removeCover   = !empty($input['remove_cover']);
    $coverUrl      = $removeCover ? '' : (isset($input['cover_url']) ? trim($input['cover_url']) : ($current['cover_url'] ?? ''));
    $deskripsi     = isset($input['deskripsi']) ? trim($input['deskripsi']) : (isset($input['description']) ? trim($input['description']) : $current['deskripsi']);
    $targetHalaman = isset($input['target_halaman']) ? trim($input['target_halaman']) : (isset($input['target_page']) ? trim($input['target_page']) : $current['target_halaman']);
    $posisi        = isset($input['posisi']) ? trim($input['posisi']) : (isset($input['position']) ? trim($input['position']) : $current['posisi']);
    $buttonLabel   = isset($input['button_label']) ? trim($input['button_label']) : (isset($input['buttonLabel']) ? trim($input['buttonLabel']) : $current['button_label']);
    
    if (isset($input['status'])) {
        $status = (strcasecmp(trim($input['status']), 'nonaktif') === 0) ? 'Nonaktif' : 'Aktif';
    } else {
        $status = $current['status'];
    }

    // Jika mengaktifkan ini, nonaktifkan flipbook lain pada target_halaman tunggal (kecuali direktori publikasi.html)
    if ($status === 'Aktif' && strtolower($targetHalaman) !== 'publikasi.html') {
        $deactivateStmt = $db->prepare("UPDATE flipbooks SET status = 'Nonaktif' WHERE target_halaman = :target AND id != :id");
        $deactivateStmt->execute([':target' => $targetHalaman, ':id' => $id]);
    }

    $updateSql = "UPDATE flipbooks 
                  SET judul = :judul, 
                      kategori = :kategori,
                      tahun_terbit = :tahun_terbit,
                      penulis = :penulis,
                      cover_url = :cover_url,
                      deskripsi = :deskripsi, 
                      target_halaman = :target_halaman, 
                      posisi = :posisi, 
                      button_label = :button_label, 
                      status = :status,
                      updated_at = CURRENT_TIMESTAMP
                  WHERE id = :id";

    $stmtUpdate = $db->prepare($updateSql);
    $stmtUpdate->execute([
        ':judul'          => $judul,
        ':kategori'       => $kategori ?: 'buku-modul',
        ':tahun_terbit'   => $tahunTerbit ?: null,
        ':penulis'        => $penulis ?: null,
        ':cover_url'      => $coverUrl ?: null,
        ':deskripsi'      => $deskripsi,
        ':target_halaman' => $targetHalaman,
        ':posisi'         => $posisi,
        ':button_label'   => $buttonLabel,
        ':status'         => $status,
        ':id'             => $id
    ]);

    jsonSuccess([
        'id'             => $id,
        'judul'          => $judul,
        'title'          => $judul,
        'kategori'       => $kategori ?: 'buku-modul',
        'category'       => $kategori ?: 'buku-modul',
        'tahun_terbit'   => $tahunTerbit,
        'penulis'        => $penulis,
        'cover_url'      => $coverUrl,
        'deskripsi'      => $deskripsi,
        'description'    => $deskripsi,
        'file_url'       => $current['file_url'],
        'file_name'      => $current['file_name'],
        'file_size'      => $current['file_size'],
        'total_pages'    => $current['total_pages'],
        'target_halaman' => $targetHalaman,
        'target_page'    => $targetHalaman,
        'posisi'         => $posisi,
        'position'       => $posisi,
        'button_label'   => $buttonLabel,
        'status'         => $status
    ], 'Data flipbook berhasil diperbarui.');
}

// -----------------------------------------------------------------------------
// 4. DELETE: Hapus Dokumen Flipbook
// -----------------------------------------------------------------------------
if ($method === 'DELETE') {
    $input = getJsonInput();
    $id = intval($input['id'] ?? ($_GET['id'] ?? ($_POST['id'] ?? 0)));

    if ($id <= 0) {
        jsonError('ID flipbook tidak valid.', 400);
    }

    $stmt = $db->prepare("SELECT * FROM flipbooks WHERE id = :id LIMIT 1");
    $stmt->execute([':id' => $id]);
    $item = $stmt->fetch();

    if (!$item) {
        jsonError('Flipbook tidak ditemukan.', 404);
    }

    // Hapus record dari database
    $delStmt = $db->prepare("DELETE FROM flipbooks WHERE id = :id");
    $delStmt->execute([':id' => $id]);

    // Hapus file fisik jika tersimpan di folder uploads/flipbook/
    $fileUrl = $item['file_url'];
    if (strpos($fileUrl, 'uploads/flipbook/') !== false) {
        $fullPath = __DIR__ . '/../../FRONTEND/' . ltrim(str_replace('../', '', $fileUrl), '/');
        if (file_exists($fullPath)) {
            @unlink($fullPath);
        }
    }

    jsonSuccess(null, 'Dokumen Flipbook berhasil dihapus.');
}

// Method not allowed
jsonError('Metode HTTP tidak diizinkan.', 405);

// =============================================================================
// Helper Functions
// =============================================================================

function ensureFlipbookTableExists($db) {
    try {
        $db->exec("CREATE TABLE IF NOT EXISTS `flipbooks` (
            `id` INT AUTO_INCREMENT PRIMARY KEY,
            `judul` VARCHAR(255) NOT NULL,
            `kategori` VARCHAR(150) NULL DEFAULT 'buku-modul',
            `tahun_terbit` VARCHAR(20) NULL DEFAULT NULL,
            `penulis` VARCHAR(255) NULL DEFAULT NULL,
            `cover_url` VARCHAR(500) NULL DEFAULT NULL,
            `deskripsi` TEXT NULL,
            `file_url` VARCHAR(500) NOT NULL,
            `file_name` VARCHAR(255) NOT NULL,
            `file_size` BIGINT NULL DEFAULT 0,
            `total_pages` INT DEFAULT 0,
            `target_halaman` VARCHAR(255) NOT NULL DEFAULT 'kisah-kami.html',
            `posisi` VARCHAR(255) NOT NULL DEFAULT 'bawah_deskripsi_sejarah',
            `button_label` VARCHAR(255) NOT NULL DEFAULT 'Profil Lembaga ACF Eduhub',
            `status` ENUM('Aktif', 'Nonaktif') DEFAULT 'Aktif',
            `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            INDEX `idx_flipbooks_target` (`target_halaman`(191), `status`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;");

        // Tambahkan kolom baru secara otomatis jika tabel flipbooks sudah ada sebelumnya
        $colCheck = $db->query("SHOW COLUMNS FROM `flipbooks` LIKE 'kategori'")->fetch();
        if (!$colCheck) {
            @$db->exec("ALTER TABLE `flipbooks` ADD COLUMN `kategori` VARCHAR(150) NULL DEFAULT 'buku-modul' AFTER `judul`");
        }
        $colTahun = $db->query("SHOW COLUMNS FROM `flipbooks` LIKE 'tahun_terbit'")->fetch();
        if (!$colTahun) {
            @$db->exec("ALTER TABLE `flipbooks` ADD COLUMN `tahun_terbit` VARCHAR(20) NULL DEFAULT NULL AFTER `kategori`");
        }
        $colPenulis = $db->query("SHOW COLUMNS FROM `flipbooks` LIKE 'penulis'")->fetch();
        if (!$colPenulis) {
            @$db->exec("ALTER TABLE `flipbooks` ADD COLUMN `penulis` VARCHAR(255) NULL DEFAULT NULL AFTER `tahun_terbit`");
        }
        $colCover = $db->query("SHOW COLUMNS FROM `flipbooks` LIKE 'cover_url'")->fetch();
        if (!$colCover) {
            @$db->exec("ALTER TABLE `flipbooks` ADD COLUMN `cover_url` VARCHAR(500) NULL DEFAULT NULL AFTER `penulis`");
        }

        // Pastikan kolom dapat menampung teks panjang (hingga 255 karakter)
        @$db->exec("ALTER TABLE `flipbooks` 
            MODIFY COLUMN `target_halaman` VARCHAR(255) NOT NULL DEFAULT 'kisah-kami.html',
            MODIFY COLUMN `posisi` VARCHAR(255) NOT NULL DEFAULT 'bawah_deskripsi_sejarah',
            MODIFY COLUMN `button_label` VARCHAR(255) NOT NULL DEFAULT 'Profil Lembaga ACF Eduhub'");

        // Cek jika kosong, lakukan seeding profil default
        $count = $db->query("SELECT COUNT(*) FROM flipbooks")->fetchColumn();
        if ($count == 0) {
            $db->exec("INSERT INTO `flipbooks` (`id`, `judul`, `deskripsi`, `file_url`, `file_name`, `file_size`, `total_pages`, `target_halaman`, `posisi`, `button_label`, `status`)
                       VALUES (1, 'Profil Lembaga ACF Eduhub', 'Dokumen Resmi Profil & Portofolio Dampak Yayasan', '../assets/tentang/Profil Lembaga - ACF Eduhub.pdf', 'Profil Lembaga - ACF Eduhub.pdf', 8461965, 31, 'kisah-kami.html', 'bawah_deskripsi_sejarah', 'Profil Lembaga ACF Eduhub', 'Aktif');");
        }
    } catch (Exception $e) {
        // Table might already exist or DB error
    }
}

function optimizeUploadedCoverImage($tmpPath, $targetPath, $ext, $maxDim = 1200) {
    if (!extension_loaded('gd') || !in_array($ext, ['jpg', 'jpeg', 'png', 'webp'], true)) {
        return false;
    }
    try {
        $info = @getimagesize($tmpPath);
        if (!$info) return false;

        $src = null;
        switch ($info[2]) {
            case IMAGETYPE_JPEG:
                $src = @imagecreatefromjpeg($tmpPath);
                if ($src && function_exists('exif_read_data')) {
                    $exif = @exif_read_data($tmpPath);
                    if (!empty($exif['Orientation'])) {
                        switch ((int)$exif['Orientation']) {
                            case 3: $src = imagerotate($src, 180, 0); break;
                            case 6: $src = imagerotate($src, -90, 0); break;
                            case 8: $src = imagerotate($src, 90, 0); break;
                        }
                    }
                }
                break;
            case IMAGETYPE_PNG:
                $src = @imagecreatefrompng($tmpPath);
                break;
            case IMAGETYPE_WEBP:
                if (function_exists('imagecreatefromwebp')) {
                    $src = @imagecreatefromwebp($tmpPath);
                }
                break;
        }
        if (!$src) return false;

        $origW = imagesx($src);
        $origH = imagesy($src);
        $newW = $origW;
        $newH = $origH;
        if ($origW > $maxDim || $origH > $maxDim) {
            $ratio = min($maxDim / $origW, $maxDim / $origH);
            $newW = max(1, (int)round($origW * $ratio));
            $newH = max(1, (int)round($origH * $ratio));
        }

        $dst = imagecreatetruecolor($newW, $newH);
        if ($info[2] === IMAGETYPE_PNG || $info[2] === IMAGETYPE_WEBP) {
            imagealphablending($dst, false);
            imagesavealpha($dst, true);
            $transparent = imagecolorallocatealpha($dst, 255, 255, 255, 127);
            imagefilledrectangle($dst, 0, 0, $newW, $newH, $transparent);
        }

        imagecopyresampled($dst, $src, 0, 0, 0, 0, $newW, $newH, $origW, $origH);

        $saved = false;
        if ($ext === 'png') {
            $saved = @imagepng($dst, $targetPath, 9);
        } elseif ($ext === 'webp' && function_exists('imagewebp')) {
            $saved = @imagewebp($dst, $targetPath, 82);
        } else {
            imageinterlace($dst, true);
            $saved = @imagejpeg($dst, $targetPath, 82);
        }

        imagedestroy($dst);
        imagedestroy($src);
        return $saved && is_file($targetPath) && filesize($targetPath) > 0;
    } catch (\Throwable $e) {
        return false;
    }
}

function countPdfPages($filePath) {
    if (!file_exists($filePath)) return 0;
    $fp = @fopen($filePath, 'rb');
    if (!$fp) return 0;

    $maxLines = 10000;
    $count = 0;
    while (!feof($fp) && $maxLines-- > 0) {
        $line = fgets($fp, 2048);
        if (preg_match('/\/Type\s*\/Page\b/', $line)) {
            $count++;
        }
    }
    fclose($fp);
    return $count > 0 ? $count : 0;
}
