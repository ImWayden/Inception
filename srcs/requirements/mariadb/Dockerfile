FROM debian:bullseye

# Install MariaDB
RUN apt-get update && apt-get install -y mariadb-server mariadb-client && rm -rf /var/lib/apt/lists/*

# Copy MariaDB configuration
COPY conf/mariadb.conf /etc/mysql/mariadb.conf.d/mariadb.cnf

# Copy setup script
COPY tools/setup.sh /setup.sh
RUN chmod +x /setup.sh

# Create necessary directories and set permissions
RUN mkdir -p /var/run/mysqld && chown -R mysql:mysql /var/run/mysqld && chmod 755 /var/run/mysqld

# im not really certain if it's usefull since ima not gonna try to connect from the exterior of the docker network
EXPOSE 3306

# Switch to mysql user
USER mysql

# Start MariaDB
CMD ["/setup.sh"]