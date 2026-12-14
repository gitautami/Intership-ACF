<?php
/**
 * ACF EDUHUB — GEMINI AI CONFIGURATION
 * Konfigurasi API Google Gemini (Free Tier) untuk Chatbot "Cherry"
 */

if (!function_exists('acfEnv')) {
    require_once __DIR__ . '/database.php';
}

// 1. Ambil kunci API dari .env lokal project (aman meski putenv diblokir)
$gemini_api_key = acfEnv('GEMINI_API_KEY', '');

// Abaikan jika masih berupa teks template bawaan
if ($gemini_api_key === 'MASUKKAN_API_KEY_GEMINI_ANDA_DI_SINI') {
    $gemini_api_key = '';
}

// 2. Cek file alternatif gemini_key.txt jika ada
if (!$gemini_api_key) {
    $key_file = __DIR__ . '/gemini_key.txt';
    if (file_exists($key_file)) {
        $gemini_api_key = trim(file_get_contents($key_file));
    }
}

// 3. Model Gemini (default gemini-3.1-flash-lite sesuai Google AI Studio)
$gemini_model = acfEnv('GEMINI_MODEL') ?: 'gemini-3.1-flash-lite';
if ($gemini_model === 'gemini-1.5-flash') {
    $gemini_model = 'gemini-3.1-flash-lite';
}

define('GEMINI_API_KEY', $gemini_api_key ?: '');
define('GEMINI_MODEL', $gemini_model);
define('GEMINI_API_URL', 'https://generativelanguage.googleapis.com/v1beta/models/' . GEMINI_MODEL . ':generateContent');
