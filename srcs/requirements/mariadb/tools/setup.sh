#!/bin/bash

# Start MariaDB service
mysqld_safe --datadir='/var/lib/mysql' &

# Wait for MariaDB to be ready
until mysqladmin ping >/dev/null 2>&1; do
  echo "Waiting for MariaDB to be ready..."
  sleep 1
done

# Check if database already exists
if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then
    echo "Setting up MariaDB..."
    
    # Set root password
    mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';"
    
    # Create database
    mysql -u root -p"${MYSQL_ROOT_PASSWORD}" -e "CREATE DATABASE IF NOT EXISTS ${MYSQL_DATABASE};"
    
    # Create user and grant privileges
    mysql -u root -p"${MYSQL_ROOT_PASSWORD}" -e "CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';"
    mysql -u root -p"${MYSQL_ROOT_PASSWORD}" -e "GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${MYSQL_USER}'@'%';"
    mysql -u root -p"${MYSQL_ROOT_PASSWORD}" -e "FLUSH PRIVILEGES;"
    
    echo "MariaDB setup completed!"
else
    echo "MariaDB already configured, skipping setup..."
fi

# Keep the container running
wait