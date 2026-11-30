<?php
/**
 * ACF EDUHUB — AUTHENTICATION REST API ENDPOINT
 * Hardened session-based authentication (bcrypt, rate limit, CSRF, single superadmin role)
 */

require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../config/auth_middleware.php';

initSecureSession();

$db     = getDbConnection();
$method = $_SERVER['REQUEST_METHOD'];
$action = $_GET['action'] ?? '';

// Pastikan akun default superadmin tersedia & aman (bcrypt) jika DB baru / masih memakai password lama
ensureDefaultAdminExists($db);
try {
    $legacyCheck = $db->prepare("SELECT id, password FROM admin_users WHERE username = 'adminacf' LIMIT 1");
    $legacyCheck->execute();
    $legacyRow = $legacyCheck->fetch();
    if ($legacyRow) {
        $storedPass = (string)$legacyRow['password'];
        $isLegacyPlaintext = strpos($storedPass, '$2') !== 0;
        $isLegacyOldPass   = password_verify('ACFCERIA26', $storedPass);

        if ($isLegacyPlaintext || $isLegacyOldPass) {
            $defaultPass = getenv('DEFAULT_ADMIN_PASSWORD') ?: 'CERIA2627';
            $upgradedHash = password_hash($defaultPass, PASSWORD_BCRYPT);
            $upStmt = $db->prepare("UPDATE admin_users SET password = :p, role = 'superadmin' WHERE id = :id");
            $upStmt->execute([':p' => $upgradedHash, ':id' => $legacyRow['id']]);
        }
    }
} catch (Throwable $e) {
    error_log('[ACF Auth Upgrade] ' . $e->getMessage());
}

// 1. LOGIN
if ($method === 'POST' && ($action === 'login' || empty($action))) {
    $input    = getJsonInput();
    $username = trim($input['username'] ?? '');
    $password = (string)($input['password'] ?? '');

    if ($username === '' || $password === '') {
        jsonError('Username dan password wajib diisi.', 422);
    }

    // Rate limiting anti brute-force
    $rateCheck = checkLoginRateLimit($username, 5, 300);
    if (!$rateCheck['allowed']) {
        $minutes = (int)ceil($rateCheck['retry_after'] / 60);
        jsonError("Terlalu banyak percobaan login gagal. Silakan coba lagi dalam {$minutes} menit.", 429);
    }

    $stmt = $db->prepare("SELECT id, username, password, full_name, email, role FROM admin_users WHERE username = :u LIMIT 1");
    $stmt->execute([':u' => $username]);
    $user = $stmt->fetch();

    $isValid = false;
    if ($user && password_verify($password, $user['password'])) {
        $isValid = true;
        if (password_needs_rehash($user['password'], PASSWORD_BCRYPT)) {
            $newHash = password_hash($password, PASSWORD_BCRYPT);
            $updateStmt = $db->prepare("UPDATE admin_users SET password = :p WHERE id = :id");
            $updateStmt->execute([':p' => $newHash, ':id' => $user['id']]);
        }
    }

    recordLoginAttempt($username, $isValid);

    if ($isValid) {
        // Cegah Session Fixation
        session_regenerate_id(true);

        $upd = $db->prepare("UPDATE admin_users SET last_login = NOW() WHERE id = :id");
        $upd->execute([':id' => $user['id']]);

        $_SESSION['acf_admin_logged_in'] = true;
        $_SESSION['acf_admin_user_id']   = (int)$user['id'];
        $_SESSION['acf_admin_username']  = $user['username'];
        $_SESSION['acf_admin_name']      = $user['full_name'];
        $_SESSION['acf_admin_role']      = 'superadmin';
        $_SESSION['acf_last_activity']   = time();
        $_SESSION['acf_csrf_token']      = bin2hex(random_bytes(32));

        jsonSuccess([
            'authenticated' => true,
            'user' => [
                'id'        => (int)$user['id'],
                'username'  => $user['username'],
                'full_name' => $user['full_name'],
                'email'     => $user['email'],
                'role'      => 'superadmin'
            ],
            'csrf_token' => $_SESSION['acf_csrf_token'],
            'session_token' => createSignedSessionToken(session_id())
        ], 'Login berhasil. Selamat datang di Admin Portal ACF Eduhub!');
    }

    jsonError('Username atau password tidak sesuai.', 401);
}

// 2. CHECK LOGIN STATUS
if ($method === 'GET' && $action === 'check') {
    if (isAdminLoggedIn()) {
        jsonSuccess([
            'authenticated' => true,
            'user' => [
                'id'        => $_SESSION['acf_admin_user_id'],
                'username'  => $_SESSION['acf_admin_username'],
                'full_name' => $_SESSION['acf_admin_name'],
                'role'      => $_SESSION['acf_admin_role']
            ],
            'csrf_token' => getCsrfToken(),
            'session_token' => createSignedSessionToken(session_id())
        ], 'Sesi aktif');
    }

    jsonSuccess([
        'authenticated' => false
    ], 'Tidak ada sesi aktif');
}

// 3. LOGOUT
if ($method === 'POST' && $action === 'logout') {
    if (isAdminLoggedIn() && !verifyCsrfToken()) {
        jsonError('Token keamanan (CSRF) tidak valid.', 403);
    }

    $_SESSION = [];
    if (ini_get('session.use_cookies')) {
        $params = session_get_cookie_params();
        setcookie(
            session_name(),
            '',
            time() - 42000,
            $params['path'],
            $params['domain'],
            $params['secure'],
            $params['httponly']
        );
    }
    session_destroy();
    jsonSuccess(null, 'Logout berhasil.');
}

// 4. CHANGE PASSWORD (WAJIB LOGIN & CSRF)
if ($method === 'POST' && $action === 'change_password') {
    requireAdminAuth(true);

    $input   = getJsonInput();
    $oldPass = (string)($input['old_password'] ?? '');
    $newPass = (string)($input['new_password'] ?? '');

    if ($oldPass === '' || $newPass === '') {
        jsonError('Password lama dan password baru wajib diisi.', 422);
    }
    if (strlen($newPass) < 8 || !preg_match('/[A-Za-z]/', $newPass) || !preg_match('/[0-9]/', $newPass)) {
        jsonError('Password baru minimal 8 karakter dan harus mengandung kombinasi huruf serta angka.', 422);
    }

    $userId = (int)$_SESSION['acf_admin_user_id'];
    $stmt = $db->prepare("SELECT id, password FROM admin_users WHERE id = :id LIMIT 1");
    $stmt->execute([':id' => $userId]);
    $user = $stmt->fetch();

    if (!$user || !password_verify($oldPass, $user['password'])) {
        jsonError('Password lama salah.', 401);
    }

    $newHash = password_hash($newPass, PASSWORD_BCRYPT);
    $upd = $db->prepare("UPDATE admin_users SET password = :p WHERE id = :id");
    $upd->execute([':p' => $newHash, ':id' => $userId]);

    session_regenerate_id(true);
    $_SESSION['acf_csrf_token'] = bin2hex(random_bytes(32));

    jsonSuccess([
        'csrf_token' => $_SESSION['acf_csrf_token'],
        'session_token' => createSignedSessionToken(session_id())
    ], 'Password admin berhasil diperbarui.');
}

jsonError('Endpoint autentikasi tidak valid.', 404);
