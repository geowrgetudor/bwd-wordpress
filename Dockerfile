FROM dunglas/frankenphp:php8.4-bookworm

# System deps + SSH + WP-CLI
RUN apt-get update && apt-get install -y --no-install-recommends \
    sqlite3 libsqlite3-dev unzip curl less openssh-server \
    && rm -rf /var/lib/apt/lists/*

# Configure SSH server
RUN mkdir -p /run/sshd /root/.ssh && chmod 700 /root/.ssh \
    && echo "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGfYHYXW3C6FrFPn8j2VlvZPVNv99xLicnx7sKDBtu9j bwd-deploy" > /root/.ssh/authorized_keys \
    && chmod 600 /root/.ssh/authorized_keys \
    && sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin prohibit-password/' /etc/ssh/sshd_config \
    && sed -i 's/#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config \
    && sed -i 's/#Port 22/Port 2222/' /etc/ssh/sshd_config \
    && ssh-keygen -A

# PHP extensions (mysqli required for WP-CLI bootstrap, pdo_sqlite for SQLite)
RUN install-php-extensions pdo_sqlite mysqli

# WP-CLI
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar && mv wp-cli.phar /usr/local/bin/wp

WORKDIR /app

# Download WordPress core (increase memory for WP-CLI extraction)
RUN php -d memory_limit=512M /usr/local/bin/wp core download --allow-root --path=/app

# Copy custom config
COPY wp-config.php /app/wp-config.php

# Install SQLite Database Integration plugin via direct download (avoids WP bootstrap)
# Copy db.copy → wp-content/db.php so WordPress uses SQLite from first boot
RUN curl -L https://downloads.wordpress.org/plugin/sqlite-database-integration.latest-stable.zip -o /tmp/sqlite-plugin.zip \
    && unzip /tmp/sqlite-plugin.zip -d /app/wp-content/plugins/ \
    && rm /tmp/sqlite-plugin.zip \
    && cp /app/wp-content/plugins/sqlite-database-integration/db.copy /app/wp-content/db.php

# Create SQLite database directory
RUN mkdir -p /app/wp-content/database

# Set permissions
RUN chown -R www-data:www-data /app/wp-content

COPY Caddyfile /app/Caddyfile
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 8080 2222

ENTRYPOINT ["docker-entrypoint.sh"]
