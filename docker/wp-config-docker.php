<?php
/**
 * WordPress configuration for Docker
 */

// Database settings
define('DB_HOST', getenv('WORDPRESS_DB_HOST') ?: 'localhost');
define('DB_USER', getenv('WORDPRESS_DB_USER') ?: 'wordpress');
define('DB_PASSWORD', getenv('WORDPRESS_DB_PASSWORD') ?: 'password');
define('DB_NAME', getenv('WORDPRESS_DB_NAME') ?: 'wordpress');
define('DB_CHARSET', 'utf8mb4');
define('DB_COLLATE', '');

// WordPress settings
define('WP_DEBUG', filter_var(getenv('WORDPRESS_DEBUG') ?: '0', FILTER_VALIDATE_BOOLEAN));
define('WP_DEBUG_LOG', WP_DEBUG);
define('WP_DEBUG_DISPLAY', false);

// Memory limits
define('WP_MEMORY_LIMIT', getenv('WP_MEMORY_LIMIT') ?: '256M');
define('WP_MAX_MEMORY_LIMIT', '512M');

// Security
define('DISALLOW_FILE_EDIT', true);
define('DISALLOW_FILE_MODS', false);

// Performance
define('WP_CACHE', true);
define('AUTOSAVE_INTERVAL', 300);
define('WP_POST_REVISIONS', 5);

// Table prefix
$table_prefix = getenv('WORDPRESS_TABLE_PREFIX') ?: 'wp_';

// Salts and keys (should be in environment variables)
define('AUTH_KEY', getenv('AUTH_KEY') ?: '');
define('SECURE_AUTH_KEY', getenv('SECURE_AUTH_KEY') ?: '');
define('LOGGED_IN_KEY', getenv('LOGGED_IN_KEY') ?: '');
define('NONCE_KEY', getenv('NONCE_KEY') ?: '');
define('AUTH_SALT', getenv('AUTH_SALT') ?: '');
define('SECURE_AUTH_SALT', getenv('SECURE_AUTH_SALT') ?: '');
define('LOGGED_IN_SALT', getenv('LOGGED_IN_SALT') ?: '');
define('NONCE_SALT', getenv('NONCE_SALT') ?: '');

// Absolute path
if (!defined('ABSPATH')) {
    define('ABSPATH', __DIR__ . '/');
}

require_once ABSPATH . 'wp-settings.php';

