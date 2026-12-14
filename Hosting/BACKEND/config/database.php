<?php
/**
 * ACF EDUHUB — DATABASE CONFIGURATION & PDO CONNECTOR
 * Multi-environment connection handler (XAMPP / Laragon / Production)
 */

error_reporting(E_ALL);
ini_set('display_errors', 0);

date_default_timezone_set('Asia/Jakarta');

/**
 * In-memory env store agar tidak bergantung pada putenv() yang sering diblokir di shared hosting.
 */
$GLOBALS['ACF_ENV_STORE'] = $GLOBALS['ACF_ENV_STORE'] ?? [];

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
        if (is_file($envPath)) {
            $lines = @file($envPath, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
            if ($lines === false) {
                continue;
            }
            foreach ($lines as $idx => $line) {
                if ($idx === 0) {
                    // Hapus UTF-8 BOM jika file .env disimpan dari editor Windows
                    $line = preg_replace('/^\xEF\xBB\xBF/', '', $line);
                }
                $line = trim($line);
                if ($line === '' || strpos($line, '#') === 0) {
                    continue;
                }
                if (strpos($line, '=') !== false) {
                    list($name, $value) = explode('=', $line, 2);
                    $name  = trim($name);
                    $value = trim($value);
                    // Hanya lepaskan sepasang tanda kutip luar jika cocok (jaga karakter spesial password)
                    $len = strlen($value);
                    if ($len >= 2 && (
                        ($value[0] === '"' && $value[$len - 1] === '"') ||
                        ($value[0] === "'" && $value[$len - 1] === "'")
                    )) {
                        $value = substr($value, 1, -1);
                    }
                    if ($name !== '') {
                        $GLOBALS['ACF_ENV_STORE'][$name] = $value;
                        $_ENV[$name]    = $value;
                        $_SERVER[$name] = $value;
                        if (function_exists('putenv')) {
                            @putenv("{$name}={$value}");
                        }
                    }
                }
            }
            break;
        }
    }
}

/**
 * Ambil nilai environment variable secara aman meski putenv()/getenv() dibatasi di shared hosting.
 */
function acfEnv($key, $default = null) {
    loadDatabaseEnv();
    if (isset($GLOBALS['ACF_ENV_STORE']) && array_key_exists($key, $GLOBALS['ACF_ENV_STORE'])) {
        return $GLOBALS['ACF_ENV_STORE'][$key];
    }
    if (array_key_exists($key, $_ENV)) {
        return $_ENV[$key];
    }
    if (array_key_exists($key, $_SERVER) && is_scalar($_SERVER[$key])) {
        return (string)$_SERVER[$key];
    }
    if (function_exists('getenv')) {
        $val = @getenv($key);
        if ($val !== false) {
            return $val;
        }
    }
    return $default;
}

loadDatabaseEnv();

define('DB_HOST', acfEnv('DB_HOST') ?: 'localhost');
define('DB_USER', acfEnv('DB_USER') ?: 'root');
define('DB_PASS', acfEnv('DB_PASS', ''));
define('DB_NAME', acfEnv('DB_NAME') ?: 'db_acf');
define('DB_PORT', (int)(acfEnv('DB_PORT') ?: 3306));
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
        'https://registermember.xyz',
        'https://www.registermember.xyz',
        'http://registermember.xyz',
        'http://www.registermember.xyz',
    ];

    // Tambahan origin dari .env (CORS_ALLOWED_ORIGINS=https://domain1.com,https://domain2.com)
    $envOrigins = acfEnv('CORS_ALLOWED_ORIGINS', '');
    if (!empty($envOrigins)) {
        foreach (explode(',', $envOrigins) as $item) {
            $trimmed = rtrim(trim($item), '/');
            if ($trimmed !== '') {
                $allowedExact[] = $trimmed;
            }
        }
    }

    $normalizedOrigin = rtrim($origin, '/');
    if (in_array($normalizedOrigin, $allowedExact, true)) {
        return true;
    }

    // Izinkan same-origin dinamis sesuai HTTP_HOST server saat ini
    $serverHost = strtolower(preg_replace('/:\d+$/', '', $_SERVER['HTTP_HOST'] ?? ''));
    $originHost = strtolower((string)(parse_url($normalizedOrigin, PHP_URL_HOST) ?? ''));
    if ($serverHost !== '' && $originHost !== '' && $originHost === $serverHost) {
        return true;
    }

    // Izinkan lingkungan pengembangan lokal (localhost / 127.0.0.1 / *.test / *.local)
    if (preg_match('#^https?://(localhost|127\.0\.0\.1|[a-z0-9\-]+\.(test|local))(:\d+)?$#i', $normalizedOrigin)) {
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
        $options = [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES   => false,
        ];

        $hostsToTry = [DB_HOST];
        if (strtolower(DB_HOST) === 'localhost') {
            $hostsToTry[] = '127.0.0.1';
        }

        $lastException = null;
        foreach ($hostsToTry as $host) {
            $dsn = "mysql:host={$host};port=" . DB_PORT . ";dbname=" . DB_NAME . ";charset=" . DB_CHARSET;
            try {
                $pdo = new PDO($dsn, DB_USER, DB_PASS, $options);
                $lastException = null;
                break;
            } catch (PDOException $e) {
                $lastException = $e;
            }
        }

        if ($pdo === null) {
            $errMsg = $lastException ? $lastException->getMessage() : 'Unknown PDO error';
            error_log('[ACF DB Error] host=' . DB_HOST . ' db=' . DB_NAME . ' user=' . DB_USER . ' err=' . $errMsg);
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
