<?php

// Trust Fly.io's reverse proxy TLS termination
if (isset($_SERVER['HTTP_X_FORWARDED_PROTO']) && $_SERVER['HTTP_X_FORWARDED_PROTO'] === 'https') {
    $_SERVER['HTTPS'] = 'on';
}

define('DB_DIR', '/app/wp-content/database/');
define('DB_FILE', '.ht.sqlite');

define('WP_HOME', getenv('WP_HOME') ?: 'http://localhost:8080');
define('WP_SITEURL', getenv('WP_SITEURL') ?: WP_HOME);

define('AUTH_KEY', getenv('WP_AUTH_KEY') ?: 'put-your-unique-phrase-here');
define('SECURE_AUTH_KEY', getenv('WP_SECURE_AUTH_KEY') ?: 'put-your-unique-phrase-here');
define('LOGGED_IN_KEY', getenv('WP_LOGGED_IN_KEY') ?: 'put-your-unique-phrase-here');
define('NONCE_KEY', getenv('WP_NONCE_KEY') ?: 'put-your-unique-phrase-here');
define('AUTH_SALT', getenv('WP_AUTH_SALT') ?: 'put-your-unique-phrase-here');
define('SECURE_AUTH_SALT', getenv('WP_SECURE_AUTH_SALT') ?: 'put-your-unique-phrase-here');
define('LOGGED_IN_SALT', getenv('WP_LOGGED_IN_SALT') ?: 'put-your-unique-phrase-here');
define('NONCE_SALT', getenv('WP_NONCE_SALT') ?: 'put-your-unique-phrase-here');

$table_prefix = 'wp_';

define('WP_DEBUG', false);
define('WP_DEBUG_LOG', true);
define('DISALLOW_FILE_EDIT', true);

if (!defined('ABSPATH')) {
    define('ABSPATH', __DIR__ . '/');
}

require_once ABSPATH . 'wp-settings.php';
