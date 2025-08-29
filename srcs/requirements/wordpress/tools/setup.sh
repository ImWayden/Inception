#!/bin/bash

# Create log directory
mkdir -p /var/log
touch /var/log/php-fpm-access.log

# Start PHP-FPM in background
php-fpm7.4 --daemonize

# Wait for MariaDB to be ready
until mysqladmin ping -h"$DB_HOST" -P"3306" >/dev/null 2>&1; do
  echo "Waiting for MariaDB..."
  sleep 2
done

# Check if WordPress is already installed
if [ ! -f "/var/www/html/wp-config.php" ]; then
    echo "Installing WordPress..."
    
    # Download WordPress
    cd /var/www/html
    wget https://wordpress.org/latest.tar.gz
    tar -xzf latest.tar.gz --strip-components=1
    rm latest.tar.gz
    
    # Download WP-CLI
    wget https://raw.githubusercontent.com/wp-cli/wp-cli/master/wp-cli.phar
    chmod +x wp-cli.phar
    mv wp-cli.phar /usr/local/bin/wp
    
    # Create wp-config.php
    wp config create \
        --dbname="$DB_NAME" \
        --dbuser="$DB_USER" \
        --dbpass="$DB_PASSWORD" \
        --dbhost="$DB_HOST" \
        --allow-root
    
    # Install WordPress
    wp core install \
        --url="$WP_URL" \
        --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASSWORD" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --allow-root
    
    # Create additional user
    wp user create \
        "$WP_USER" \
        "$WP_USER_EMAIL" \
        --user_pass="$WP_USER_PASSWORD" \
        --role=author \
        --allow-root
    
    # Set correct permissions
    chown -R www-data:www-data /var/www/html
    chmod -R 755 /var/www/html
    
    echo "WordPress installation completed!"
else
    echo "WordPress already installed, skipping setup..."
fi

# Keep PHP-FPM running in foreground
exec php-fpm7.4 --nodaemonize
