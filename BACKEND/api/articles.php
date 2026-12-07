<?php
/**
 * ACF EDUHUB — ARTICLES (KABAR) REST API ENDPOINT
 */

require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../config/auth_middleware.php';

$db = getDbConnection();
$method = $_SERVER['REQUEST_METHOD'];

// Semua aksi mutasi artikel wajib login superadmin + CSRF
if (in_array($method, ['POST', 'PUT', 'PATCH', 'DELETE'], true)) {
    requireAdminAuth(true);
}

// Pastikan kolom created_by_user_id tersedia pada tabel articles
function ensureArticleOwnerColumn(PDO $db) {
    static $checked = false;
    if ($checked) return;
    $checked = true;
    try {
        $col = $db->query("SHOW COLUMNS FROM articles LIKE 'created_by_user_id'")->fetch();
        if (!$col) {
            $db->exec("ALTER TABLE articles ADD COLUMN created_by_user_id INT NULL AFTER author");
        }
    } catch (Throwable $e) {
        error_log('[ACF Article Owner Column] ' . $e->getMessage());
    }
}

ensureArticleOwnerColumn($db);

// Helper function slugify
function slugifyArticle($text) {
    $text = preg_replace('~[^\pL\d]+~u', '-', $text);
    $text = iconv('utf-8', 'us-ascii//TRANSLIT', $text);
    $text = preg_replace('~[^-\w]+~', '', $text);
    $text = trim($text, '-');
    $text = preg_replace('~-+~', '-', $text);
    $text = strtolower($text);
    return empty($text) ? 'artikel-' . time() : $text;
}

// 1. GET ARTICLES (LIST / SINGLE / FILTER / SEARCH)
if ($method === 'GET') {
    $id = $_GET['id'] ?? null;
    $slug = $_GET['slug'] ?? null;

    // Single article request
    if (!empty($id) || !empty($slug)) {
        if (!empty($id)) {
            $stmt = $db->prepare("SELECT id, title, title_color, seo_title, focus_keyphrase, slug, category_slug as category, category_label as categoryLabel, author, date_display as date, cover_image as cover, excerpt, content, status, views, created_at FROM articles WHERE id = :id LIMIT 1");
            $stmt->execute([':id' => $id]);
        } else {
            $stmt = $db->prepare("SELECT id, title, title_color, seo_title, focus_keyphrase, slug, category_slug as category, category_label as categoryLabel, author, date_display as date, cover_image as cover, excerpt, content, status, views, created_at FROM articles WHERE slug = :slug LIMIT 1");
            $stmt->execute([':slug' => $slug]);
        }

        $art = $stmt->fetch();
        if ($art) {
            if (($art['status'] ?? 'Terbit') !== 'Terbit' && !isAdminLoggedIn()) {
                jsonError('Artikel tidak ditemukan.', 404);
            }
            // Increment views counter
            $upd = $db->prepare("UPDATE articles SET views = views + 1 WHERE id = :id");
            $upd->execute([':id' => $art['id']]);
            $art['views'] = (int)$art['views'] + 1;

            jsonSuccess($art, 'Detail artikel berhasil dimuat.');
        } else {
            jsonError('Artikel tidak ditemukan.', 404);
        }
    }

    // List articles request
    $status = $_GET['status'] ?? null; // 'Terbit', 'Draf', or null/all
    if (!isAdminLoggedIn()) {
        $status = 'Terbit'; // Publik hanya boleh melihat artikel yang sudah terbit
    }
    $category = $_GET['category'] ?? null;
    $search = $_GET['search'] ?? null;
    $limit = isset($_GET['limit']) ? min(100, max(1, (int)$_GET['limit'])) : null;
    $offset = isset($_GET['offset']) ? max(0, (int)$_GET['offset']) : 0;

    $where = [];
    $params = [];

    if (!empty($status) && $status !== 'all') {
        $where[] = "status = :status";
        $params[':status'] = $status;
    }

    // Jika kolaborator membuka daftar artikel di Portal Admin (status=all), tampilkan hanya artikel miliknya
    if (isAdminLoggedIn() && getCurrentAdminRole() === 'kolaborator' && ($_GET['status'] ?? '') === 'all') {
        $where[] = "created_by_user_id = :owner_id";
        $params[':owner_id'] = (int)($_SESSION['acf_admin_user_id'] ?? 0);
    }

    if (!empty($category) && $category !== 'all') {
        $where[] = "category_slug = :cat";
        $params[':cat'] = $category;
    }

    if (!empty($search)) {
        $where[] = "(title LIKE :s1 OR excerpt LIKE :s2 OR content LIKE :s3)";
        $params[':s1'] = "%{$search}%";
        $params[':s2'] = "%{$search}%";
        $params[':s3'] = "%{$search}%";
    }

    $whereSql = !empty($where) ? "WHERE " . implode(" AND ", $where) : "";
    $sql = "SELECT id, title, title_color, seo_title, focus_keyphrase, slug, category_slug as category, category_label as categoryLabel, author, created_by_user_id, date_display as date, cover_image as cover, excerpt, content, status, views, created_at FROM articles {$whereSql} ORDER BY created_at DESC, id DESC";

    if ($limit !== null && $limit > 0) {
        $sql .= " LIMIT {$limit} OFFSET {$offset}";
    }

    $stmt = $db->prepare($sql);
    $stmt->execute($params);
    $articles = $stmt->fetchAll();

    jsonSuccess($articles, 'Daftar artikel berhasil dimuat.');
}

// 2. CREATE NEW ARTICLE
if ($method === 'POST') {
    $input = getJsonInput();

    $title = trim($input['title'] ?? '');
    if (empty($title)) {
        jsonError('Judul artikel wajib diisi.', 422);
    }

    $categorySlug = trim($input['category'] ?? ($input['category_slug'] ?? 'artikel'));
    $categoryLabel = trim($input['categoryLabel'] ?? ($input['category_label'] ?? 'Artikel Pendidikan'));
    $author = trim($input['author'] ?? 'Tim Redaksi ACF');
    $status = in_array($input['status'] ?? 'Terbit', ['Terbit', 'Draf']) ? $input['status'] : 'Terbit';
    $cover = trim($input['cover'] ?? ($input['cover_image'] ?? 'assets/logo-acf/LOGO_ACF-removebg-preview.png'));
    $excerpt = trim($input['excerpt'] ?? '');
    $content = $input['content'] ?? '';

    // Auto excerpt if empty
    if (empty($excerpt) && !empty($content)) {
        $plain = strip_tags($content);
        $excerpt = mb_substr($plain, 0, 180) . (mb_strlen($plain) > 180 ? '...' : '');
    }

    // Auto ID generation if not supplied
    $id = trim($input['id'] ?? '');
    if (empty($id)) {
        $prefix = 'ART-';
        if (strpos($categorySlug, 'daya-setara') !== false) {
            $prefix = 'ART-SDS';
        } elseif (strpos($categorySlug, 'juara') !== false) {
            $prefix = 'ART-SJ';
        }
        $id = $prefix . date('ymd') . '-' . substr(str_shuffle('0123456789ABCDEF'), 0, 4);
    }

    // Auto Date Display
    $dateDisplay = trim($input['date'] ?? ($input['date_display'] ?? date('M j, Y')));
    $slug = !empty($input['slug']) ? slugifyArticle($input['slug']) : slugifyArticle($title);
    $titleColor = trim($input['title_color'] ?? ($input['titleColor'] ?? ''));
    $seoTitle = trim($input['seo_title'] ?? ($input['seoTitle'] ?? ''));
    $focusKeyphrase = trim($input['focus_keyphrase'] ?? ($input['focusKeyphrase'] ?? ''));

    // Pastikan kategori terdaftar di tabel categories
    $catCheck = $db->prepare("INSERT INTO categories (slug, label) VALUES (:slug, :label) ON DUPLICATE KEY UPDATE label = :label2");
    $catCheck->execute([':slug' => $categorySlug, ':label' => $categoryLabel, ':label2' => $categoryLabel]);

    $currentUserId = (int)($_SESSION['acf_admin_user_id'] ?? 0);
    if (getCurrentAdminRole() === 'kolaborator') {
        $ownCheck = $db->prepare("SELECT created_by_user_id FROM articles WHERE id = :id LIMIT 1");
        $ownCheck->execute([':id' => $id]);
        $ownRow = $ownCheck->fetch();
        if ($ownRow && (int)($ownRow['created_by_user_id'] ?? 0) !== $currentUserId) {
            jsonError('Anda tidak memiliki izin untuk mengubah artikel milik pengguna lain.', 403);
        }
    }

    // Insert artikel
    $stmt = $db->prepare("INSERT INTO articles (id, title, title_color, seo_title, focus_keyphrase, slug, category_slug, category_label, author, created_by_user_id, date_display, cover_image, excerpt, content, status) 
                          VALUES (:id, :title, :title_color, :seo_title, :focus_keyphrase, :slug, :cat_slug, :cat_label, :author, :owner_id, :date_d, :cover, :excerpt, :content, :status)
                          ON DUPLICATE KEY UPDATE 
                          title = VALUES(title), title_color = VALUES(title_color), seo_title = VALUES(seo_title), focus_keyphrase = VALUES(focus_keyphrase), slug = VALUES(slug), category_slug = VALUES(category_slug),
                          category_label = VALUES(category_label), author = VALUES(author), date_display = VALUES(date_display),
                          cover_image = VALUES(cover_image), excerpt = VALUES(excerpt), content = VALUES(content), status = VALUES(status)");

    $stmt->execute([
        ':id'              => $id,
        ':title'           => $title,
        ':title_color'     => $titleColor,
        ':seo_title'       => $seoTitle,
        ':focus_keyphrase' => $focusKeyphrase,
        ':slug'            => $slug,
        ':cat_slug'        => $categorySlug,
        ':cat_label'       => $categoryLabel,
        ':author'          => $author,
        ':owner_id'        => $currentUserId > 0 ? $currentUserId : null,
        ':date_d'          => $dateDisplay,
        ':cover'           => $cover,
        ':excerpt'         => $excerpt,
        ':content'         => $content,
        ':status'          => $status
    ]);

    jsonSuccess([
        'id'              => $id,
        'title'           => $title,
        'title_color'     => $titleColor,
        'seo_title'       => $seoTitle,
        'focus_keyphrase' => $focusKeyphrase,
        'slug'            => $slug,
        'category'        => $categorySlug,
        'categoryLabel'   => $categoryLabel,
        'author'          => $author,
        'date'            => $dateDisplay,
        'cover'           => $cover,
        'excerpt'         => $excerpt,
        'content'         => $content,
        'status'          => $status
    ], 'Artikel berhasil disimpan.', 201);
}

// 3. UPDATE ARTICLE (PUT / PATCH)
if ($method === 'PUT' || $method === 'PATCH') {
    $input = getJsonInput();
    $id = trim($input['id'] ?? ($_GET['id'] ?? ''));

    if (empty($id)) {
        jsonError('ID artikel yang akan diupdate wajib disertakan.', 422);
    }

    // Ambil artikel lama
    $stmt = $db->prepare("SELECT * FROM articles WHERE id = :id LIMIT 1");
    $stmt->execute([':id' => $id]);
    $existing = $stmt->fetch();

    if (!$existing) {
        jsonError('Artikel tidak ditemukan.', 404);
    }

    if (getCurrentAdminRole() === 'kolaborator' && (int)($existing['created_by_user_id'] ?? 0) !== (int)($_SESSION['acf_admin_user_id'] ?? 0)) {
        jsonError('Anda hanya dapat mengedit artikel yang Anda unggah sendiri.', 403);
    }

    $title = isset($input['title']) ? trim($input['title']) : $existing['title'];
    $titleColor = isset($input['title_color']) ? trim($input['title_color']) : (isset($input['titleColor']) ? trim($input['titleColor']) : ($existing['title_color'] ?? ''));
    $seoTitle = isset($input['seo_title']) ? trim($input['seo_title']) : (isset($input['seoTitle']) ? trim($input['seoTitle']) : ($existing['seo_title'] ?? ''));
    $focusKeyphrase = isset($input['focus_keyphrase']) ? trim($input['focus_keyphrase']) : (isset($input['focusKeyphrase']) ? trim($input['focusKeyphrase']) : ($existing['focus_keyphrase'] ?? ''));
    $slug = !empty($input['slug']) ? slugifyArticle($input['slug']) : (!empty($title) ? slugifyArticle($title) : $existing['slug']);
    $categorySlug = isset($input['category']) ? trim($input['category']) : (isset($input['category_slug']) ? trim($input['category_slug']) : $existing['category_slug']);
    $categoryLabel = isset($input['categoryLabel']) ? trim($input['categoryLabel']) : (isset($input['category_label']) ? trim($input['category_label']) : $existing['category_label']);
    $author = isset($input['author']) ? trim($input['author']) : $existing['author'];
    $dateDisplay = isset($input['date']) ? trim($input['date']) : (isset($input['date_display']) ? trim($input['date_display']) : $existing['date_display']);
    $cover = isset($input['cover']) ? trim($input['cover']) : (isset($input['cover_image']) ? trim($input['cover_image']) : $existing['cover_image']);
    $excerpt = isset($input['excerpt']) ? trim($input['excerpt']) : $existing['excerpt'];
    $content = isset($input['content']) ? $input['content'] : $existing['content'];
    $status = isset($input['status']) && in_array($input['status'], ['Terbit', 'Draf']) ? $input['status'] : $existing['status'];

    $upd = $db->prepare("UPDATE articles SET 
        title = :title,
        title_color = :title_color,
        seo_title = :seo_title,
        focus_keyphrase = :focus_keyphrase,
        slug = :slug,
        category_slug = :cat_slug,
        category_label = :cat_label,
        author = :author,
        date_display = :date_d,
        cover_image = :cover,
        excerpt = :excerpt,
        content = :content,
        status = :status
        WHERE id = :id");

    $upd->execute([
        ':title'           => $title,
        ':title_color'     => $titleColor,
        ':seo_title'       => $seoTitle,
        ':focus_keyphrase' => $focusKeyphrase,
        ':slug'            => $slug,
        ':cat_slug'        => $categorySlug,
        ':cat_label'       => $categoryLabel,
        ':author'          => $author,
        ':date_d'          => $dateDisplay,
        ':cover'           => $cover,
        ':excerpt'         => $excerpt,
        ':content'         => $content,
        ':status'          => $status,
        ':id'              => $id
    ]);

    jsonSuccess([
        'id'              => $id,
        'title'           => $title,
        'title_color'     => $titleColor,
        'seo_title'       => $seoTitle,
        'focus_keyphrase' => $focusKeyphrase,
        'slug'            => $slug,
        'category'        => $categorySlug,
        'categoryLabel'   => $categoryLabel,
        'author'          => $author,
        'date'            => $dateDisplay,
        'cover'           => $cover,
        'excerpt'         => $excerpt,
        'content'         => $content,
        'status'          => $status
    ], 'Artikel berhasil diperbarui.');
}

// 4. DELETE ARTICLE
if ($method === 'DELETE') {
    $input = getJsonInput();
    $id = trim($input['id'] ?? ($_GET['id'] ?? ''));

    if (empty($id)) {
        jsonError('ID artikel yang akan dihapus wajib disertakan.', 422);
    }

    if (getCurrentAdminRole() === 'kolaborator') {
        $chk = $db->prepare("SELECT created_by_user_id FROM articles WHERE id = :id LIMIT 1");
        $chk->execute([':id' => $id]);
        $row = $chk->fetch();
        if (!$row) {
            jsonError('Artikel tidak ditemukan.', 404);
        }
        if ((int)($row['created_by_user_id'] ?? 0) !== (int)($_SESSION['acf_admin_user_id'] ?? 0)) {
            jsonError('Anda hanya dapat menghapus artikel yang Anda unggah sendiri.', 403);
        }
    }

    $stmt = $db->prepare("DELETE FROM articles WHERE id = :id");
    $stmt->execute([':id' => $id]);

    jsonSuccess(['id' => $id], 'Artikel berhasil dihapus.');
}

jsonError('Metode HTTP tidak didukung pada endpoint artikel.', 405);
