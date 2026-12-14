<?php
/**
 * ACF EDUHUB — AUTHENTICATION, SESSION, CSRF & RATE-LIMIT MIDDLEWARE
 * Single-role Superadmin access control for all admin REST API endpoints.
 */

/**
 * Derive server-side HMAC secret for signing session tokens.
 */
function getSessionSigningSecret() {
    $envSecret = function_exists('acfEnv') ? acfEnv('APP_SECRET', '') : getenv('APP_SECRET');
    if (!empty($envSecret)) {
        return $envSecret;
    }
    $geminiKey = function_exists('acfEnv') ? acfEnv('GEMINI_API_KEY', '') : (getenv('GEMINI_API_KEY') ?: '');
    return hash('sha256', __FILE__ . '|' . (defined('DB_NAME') ? DB_NAME : 'db_acf') . '|' . ($geminiKey ?: 'acf_eduhub_key'));
}

function createSignedSessionToken($sessionId) {
    $sig = hash_hmac('sha256', $sessionId, getSessionSigningSecret());
    return $sessionId . '.' . $sig;
}

function verifySignedSessionToken($token) {
    if (!is_string($token) || strpos($token, '.') === false) {
        return null;
    }
    list($sid, $sig) = explode('.', $token, 2);
    if (!preg_match('/^[a-zA-Z0-9,-]{16,128}$/', $sid)) {
        return null;
    }
    $expected = hash_hmac('sha256', $sid, getSessionSigningSecret());
    return hash_equals($expected, $sig) ? $sid : null;
}

function encryptCollabPassword($plain) {
    if ($plain === '' || !function_exists('openssl_encrypt')) {
        return null;
    }
    $key = hash('sha256', getSessionSigningSecret(), true);
    $iv = random_bytes(16);
    $cipher = openssl_encrypt($plain, 'aes-256-cbc', $key, OPENSSL_RAW_DATA, $iv);
    if ($cipher === false) {
        return null;
    }
    return base64_encode($iv . $cipher);
}

function decryptCollabPassword($encoded) {
    if (empty($encoded) || !function_exists('openssl_decrypt')) {
        return null;
    }
    $raw = base64_decode((string)$encoded, true);
    if ($raw === false || strlen($raw) <= 16) {
        return null;
    }
    $iv = substr($raw, 0, 16);
    $cipher = substr($raw, 16);
    $key = hash('sha256', getSessionSigningSecret(), true);
    $plain = openssl_decrypt($cipher, 'aes-256-cbc', $key, OPENSSL_RAW_DATA, $iv);
    return $plain !== false ? $plain : null;
}

function ensureCollabPasswordColumn(PDO $db) {
    static $checked = false;
    if ($checked) return;
    $checked = true;
    try {
        $col = $db->query("SHOW COLUMNS FROM admin_users LIKE 'password_hint'")->fetch();
        if (!$col) {
            $db->exec("ALTER TABLE admin_users ADD COLUMN password_hint TEXT NULL AFTER password");
        }
    } catch (Throwable $e) {
        error_log('[ACF Collab Column] ' . $e->getMessage());
    }
}

/**
 * Initialize PHP session with hardened cookie parameters.
 */
function initSecureSession() {
    if (session_status() === PHP_SESSION_ACTIVE) {
        return;
    }

    $isHttps = (
        (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ||
        (isset($_SERVER['SERVER_PORT']) && (int)$_SERVER['SERVER_PORT'] === 443) ||
        (!empty($_SERVER['HTTP_X_FORWARDED_PROTO']) && $_SERVER['HTTP_X_FORWARDED_PROTO'] === 'https')
    );

    ini_set('session.use_strict_mode', '1');
    ini_set('session.use_only_cookies', '1');

    // Fallback aman untuk dev lintas-port (mis. Live Server) jika cookie belum terkirim:
    // verifikasi Bearer session token bertanda tangan HMAC sebelum session_start()
    $cookieName = session_name();
    if (empty($_COOKIE[$cookieName])) {
        $authHeader = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
        if (stripos($authHeader, 'Bearer ') === 0) {
            $bearerToken = trim(substr($authHeader, 7));
            $verifiedSid = verifySignedSessionToken($bearerToken);
            if ($verifiedSid !== null) {
                ini_set('session.use_strict_mode', '0');
                session_id($verifiedSid);
            }
        }
    }

    session_set_cookie_params([
        'lifetime' => 0,
        'path'     => '/',
        'domain'   => '',
        'secure'   => $isHttps,
        'httponly' => true,
        'samesite' => 'Lax',
    ]);

    session_start();
}

/**
 * Check whether an authenticated superadmin session is currently active.
 * Enforces an idle timeout of 2 hours (7200 seconds).
 */
function isAdminLoggedIn() {
    initSecureSession();

    if (empty($_SESSION['acf_admin_logged_in']) || $_SESSION['acf_admin_logged_in'] !== true) {
        return false;
    }

    $role = $_SESSION['acf_admin_role'] ?? '';
    if (!in_array($role, ['superadmin', 'kolaborator'], true)) {
        return false;
    }

    $timeoutSeconds = 7200;
    if (isset($_SESSION['acf_last_activity']) && (time() - (int)$_SESSION['acf_last_activity']) > $timeoutSeconds) {
        $_SESSION = [];
        session_destroy();
        return false;
    }

    $_SESSION['acf_last_activity'] = time();
    return true;
}

function getCurrentAdminRole() {
    initSecureSession();
    return (string)($_SESSION['acf_admin_role'] ?? '');
}

/**
 * Generate or return the current session's CSRF token.
 */
function getCsrfToken() {
    initSecureSession();
    if (empty($_SESSION['acf_csrf_token'])) {
        $_SESSION['acf_csrf_token'] = bin2hex(random_bytes(32));
    }
    return $_SESSION['acf_csrf_token'];
}

/**
 * Verify X-CSRF-Token header against the session CSRF token.
 */
function verifyCsrfToken() {
    initSecureSession();
    $sessionToken = $_SESSION['acf_csrf_token'] ?? '';
    $headerToken  = $_SERVER['HTTP_X_CSRF_TOKEN'] ?? '';

    if (empty($sessionToken) || empty($headerToken) || !hash_equals($sessionToken, $headerToken)) {
        return false;
    }
    return true;
}

/**
 * Require authenticated superadmin session (and CSRF token on state-changing requests).
 * Terminates with HTTP 401/403 JSON on failure.
 */
function requireAdminAuth($checkCsrf = true) {
    if (!isAdminLoggedIn()) {
        jsonError('Akses ditolak. Silakan login sebagai administrator terlebih dahulu.', 401);
    }

    $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
    if ($checkCsrf && in_array($method, ['POST', 'PUT', 'PATCH', 'DELETE'], true)) {
        if (!verifyCsrfToken()) {
            jsonError('Token keamanan (CSRF) tidak valid atau kedaluwarsa. Silakan muat ulang halaman.', 403);
        }
    }
}

/**
 * Require authenticated superadmin role specifically (blocks kolaborator from non-article admin APIs).
 */
function requireSuperAdminAuth($checkCsrf = true) {
    requireAdminAuth($checkCsrf);
    if (getCurrentAdminRole() !== 'superadmin') {
        jsonError('Akses ditolak. Fitur ini hanya tersedia untuk Super Admin.', 403);
    }
}

/**
 * Simple file-based login rate limiter (max 5 failed attempts per 5 minutes per IP+username).
 */
function getLoginRateLimitFile($key) {
    $dir = sys_get_temp_dir() . DIRECTORY_SEPARATOR . 'acf_auth_limiter';
    if (!is_dir($dir)) {
        @mkdir($dir, 0750, true);
    }
    return $dir . DIRECTORY_SEPARATOR . hash('sha256', $key) . '.json';
}

function checkLoginRateLimit($identifier, $maxAttempts = 5, $windowSeconds = 300) {
    $ip = $_SERVER['REMOTE_ADDR'] ?? '127.0.0.1';
    $file = getLoginRateLimitFile($ip . '|' . strtolower($identifier));
    if (!file_exists($file)) {
        return ['allowed' => true, 'remaining' => $maxAttempts];
    }

    $raw = @file_get_contents($file);
    $attempts = $raw ? @json_decode($raw, true) : [];
    if (!is_array($attempts)) {
        return ['allowed' => true, 'remaining' => $maxAttempts];
    }

    $now = time();
    $recent = array_values(array_filter($attempts, static function ($ts) use ($now, $windowSeconds) {
        return ($now - (int)$ts) < $windowSeconds;
    }));

    if (count($recent) >= $maxAttempts) {
        $oldest = (int)min($recent);
        $retryAfter = max(1, $windowSeconds - ($now - $oldest));
        return ['allowed' => false, 'retry_after' => $retryAfter];
    }

    return ['allowed' => true, 'remaining' => $maxAttempts - count($recent)];
}

function recordLoginAttempt($identifier, $success) {
    $ip = $_SERVER['REMOTE_ADDR'] ?? '127.0.0.1';
    $file = getLoginRateLimitFile($ip . '|' . strtolower($identifier));

    if ($success) {
        if (file_exists($file)) {
            @unlink($file);
        }
        return;
    }

    $now = time();
    $attempts = [];
    if (file_exists($file)) {
        $raw = @file_get_contents($file);
        $decoded = $raw ? @json_decode($raw, true) : [];
        if (is_array($decoded)) {
            foreach ($decoded as $ts) {
                if (($now - (int)$ts) < 300) {
                    $attempts[] = (int)$ts;
                }
            }
        }
    }
    $attempts[] = $now;
    @file_put_contents($file, json_encode($attempts));
}

/**
 * Bootstrap default superadmin account ONLY when admin_users table has no accounts yet.
 * Uses bcrypt hashing (no plain-text password stored or checked).
 */
function ensureDefaultAdminExists(PDO $db) {
    try {
        $count = (int)$db->query("SELECT COUNT(*) FROM admin_users")->fetchColumn();
        if ($count === 0) {
            $defaultPassword = (function_exists('acfEnv') ? acfEnv('DEFAULT_ADMIN_PASSWORD') : getenv('DEFAULT_ADMIN_PASSWORD')) ?: 'CERIA2627';
            $hash = password_hash($defaultPassword, PASSWORD_BCRYPT);
            $stmt = $db->prepare(
                "INSERT INTO admin_users (username, password, full_name, email, role)
                 VALUES (:u, :p, :f, :e, :r)"
            );
            $stmt->execute([
                ':u' => 'SuperAdminACF',
                ':p' => $hash,
                ':f' => 'Admin Utama ACF Eduhub',
                ':e' => 'admin@acf.or.id',
                ':r' => 'superadmin',
            ]);
        }

        // Pastikan akun kolaborator default AdminKabar tersedia
        ensureCollabPasswordColumn($db);
        $collabCheck = $db->prepare("SELECT id, email, password, password_hint FROM admin_users WHERE username = 'AdminKabar' LIMIT 1");
        $collabCheck->execute();
        $collabRow = $collabCheck->fetch();
        if (!$collabRow) {
            $collabPassword = (function_exists('acfEnv') ? acfEnv('DEFAULT_COLLAB_PASSWORD') : getenv('DEFAULT_COLLAB_PASSWORD')) ?: 'superkabar26';
            $collabHash = password_hash($collabPassword, PASSWORD_BCRYPT);
            $collabHint = encryptCollabPassword($collabPassword);
            $insCollab = $db->prepare(
                "INSERT INTO admin_users (username, password, password_hint, full_name, email, role)
                 VALUES (:u, :p, :ph, :f, :e, :r)"
            );
            $insCollab->execute([
                ':u'  => 'AdminKabar',
                ':p'  => $collabHash,
                ':ph' => $collabHint,
                ':f'  => 'Admin Kabar ACF Eduhub',
                ':e'  => null,
                ':r'  => 'kolaborator',
            ]);
        } else {
            if (($collabRow['email'] ?? '') === 'kabar@acf.or.id') {
                $clr = $db->prepare("UPDATE admin_users SET email = NULL WHERE id = :id");
                $clr->execute([':id' => $collabRow['id']]);
            }
            if (empty($collabRow['password_hint']) && password_verify('superkabar26', (string)$collabRow['password'])) {
                $hint = encryptCollabPassword('superkabar26');
                $updHint = $db->prepare("UPDATE admin_users SET password_hint = :ph WHERE id = :id");
                $updHint->execute([':ph' => $hint, ':id' => $collabRow['id']]);
            }
        }
    } catch (Throwable $e) {
        error_log('[ACF Auth Bootstrap] ' . $e->getMessage());
    }
}
