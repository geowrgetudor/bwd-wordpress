#!/bin/sh
set -e

# Start SSH server
/usr/sbin/sshd

# Activate SQLite plugin (creates db.php drop-in)
wp plugin activate sqlite-database-integration --allow-root 2>/dev/null || true

# Install WordPress if not already installed
if ! wp core is-installed --allow-root 2>/dev/null; then
    wp core install \
        --allow-root \
        --url="${WP_HOME:-http://localhost:8080}" \
        --title="My Site" \
        --admin_user=admin \
        --admin_password=admin \
        --admin_email=admin@example.com \
        --skip-email
fi

# Flush rewrite rules
wp rewrite flush --allow-root 2>/dev/null || true

exec frankenphp run --config /app/Caddyfile
