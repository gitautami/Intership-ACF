<?php
/**
 * ACF EDUHUB — DATABASE CONFIGURATION & PDO CONNECTOR
 * Multi-environment connection handler (XAMPP / Laragon / Production)
 */

error_reporting(E_ALL);
ini_set('display_errors', 0);

date_default_timezone_set('Asia/Jakarta');

/**
 * Load environment variables from project .env file if available.
 */
function loadDatabaseEnv() {
    static $loaded = false;
    if ($loaded) {
        return;
    }
    $loaded = true;

    $possiblePaths = [
        __DIR__ . '/../../.env',
        __DIR__ . '/../.env',
        __DIR__ . '/.env',
    ];

    foreach ($possiblePaths as $envPath) {
        if (file_exists($envPath)) {
            $lines = @file($envPath, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
            if ($lines === false) {
                continue;
            }
            foreach ($lines as $line) {
                $line = trim($line);
                if ($line === '' || strpos($line, '#') === 0) {
                    continue;
                }
                if (strpos($line, '=') !== false) {
                    list($name, $value) = explode('=', $line, 2);
                    $name  = trim($name);
                    $value = trim($value, "\"' \t\n\r\0\x0B");
                    if ($name !== '' && getenv($name) === false) {
                        putenv("{$name}={$value}");
                        $_ENV[$name]    = $value;
                        $_SERVER[$name] = $value;
                    }
                }
            }
            break;
        }
    }
}

loadDatabaseEnv();

define('DB_HOST', getenv('DB_HOST') ?: 'localhost');
define('DB_USER', getenv('DB_USER') ?: 'root');
define('DB_PASS', getenv('DB_PASS') !== false ? getenv('DB_PASS') : '');
define('DB_NAME', getenv('DB_NAME') ?: 'db_acf');
define('DB_PORT', (int)(getenv('DB_PORT') ?: 3306));
define('DB_CHARSET', 'utf8mb4');

/**
 * Check if an HTTP Origin is in the strict allowlist (Production + Local Dev).
 */
function isAllowedCorsOrigin($origin) {
    if (empty($origin)) {
        return false;
    }
    $allowedExact = [
        'https://acf.or.id',
        'https://www.acf.or.id',
    ];
    if (in_array($origin, $allowedExact, true)) {
        return true;
    }
    // Izinkan lingkungan pengembangan lokal (localhost / 127.0.0.1 / *.test / *.local)
    if (preg_match('#^https?://(localhost|127\.0\.0\.1|[a-z0-9\-]+\.(test|local))(:\d+)?$#i', $origin)) {
        return true;
    }
    return false;
}

/**
 * Handle CORS Headers for REST API communication with strict origin whitelist.
 */
function setCorsHeaders() {
    $origin = $_SERVER['HTTP_ORIGIN'] ?? '';

    if (isAllowedCorsOrigin($origin)) {
        header("Access-Control-Allow-Origin: {$origin}");
        header("Vary: Origin");
        header("Access-Control-Allow-Credentials: true");
    }

    header("Access-Control-Max-Age: 86400");
    header("Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS");
    header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With, X-CSRF-Token, Accept, Origin");
    header("Content-Type: application/json; charset=UTF-8");
    header("X-Content-Type-Options: nosniff");

    if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
        if (!empty($origin) && !isAllowedCorsOrigin($origin)) {
            http_response_code(403);
            exit();
        }
        http_response_code(200);
        exit();
    }
}

setCorsHeaders();

/**
 * Mendapatkan koneksi PDO ke database MySQL.
 * @return PDO
 */
function getDbConnection() {
    static $pdo = null;

    if ($pdo === null) {
        $dsn = "mysql:host=" . DB_HOST . ";port=" . DB_PORT . ";dbname=" . DB_NAME . ";charset=" . DB_CHARSET;
        $options = [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES   => false,
        ];

        try {
            $pdo = new PDO($dsn, DB_USER, DB_PASS, $options);
        } catch (PDOException $e) {
            error_log('[ACF DB Error] ' . $e->getMessage());
            http_response_code(500);
            echo json_encode([
                'success' => false,
                'message' => 'Koneksi database gagal. Silakan hubungi administrator sistem.'
            ]);
            exit();
        }
    }

    return $pdo;
}

/**
 * Helper JSON Response Sukses
 */
function jsonSuccess($data = null, $message = 'Berhasil', $statusCode = 200) {
    http_response_code($statusCode);
    echo json_encode([
        'success' => true,
        'message' => $message,
        'data'    => $data
    ], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit();
}

/**
 * Helper JSON Response Error
 */
function jsonError($message = 'Terjadi kesalahan', $statusCode = 400, $errors = null) {
    http_response_code($statusCode);
    $res = [
        'success' => false,
        'message' => $message
    ];
    if ($errors !== null) {
        $res['errors'] = $errors;
    }
    echo json_encode($res, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit();
}

/**
 * Mengambil JSON Payload dari Request Body
 */
function getJsonInput() {
    $raw = file_get_contents('php://input');
    if (empty($raw)) {
        return $_POST;
    }
    $decoded = json_decode($raw, true);
    return is_array($decoded) ? array_merge($_POST, $decoded) : $_POST;
}
