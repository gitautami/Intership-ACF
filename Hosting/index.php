<?php
/**
 * ACF EDUHUB - Root Entrypoint
 * Memuat beranda secara langsung lewat router.php agar URL tetap bersih (/acf/ atau /).
 */
$_GET['page'] = 'index';
require __DIR__ . '/router.php';
