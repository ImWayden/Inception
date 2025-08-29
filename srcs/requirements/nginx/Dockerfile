# select the base img FROM wich the container will get constructed idk which is the prelast released version
FROM debian:bullseye

# RUN commands inside the container first we update the installed package (those comming from the img selected in the precedent step)
# then we install nginx as required for HTTPS/TLS and openssl for self signed certificat
# then we clean the cache to remove the useless .deb wich are basicaly the instal package
# --no-install-recommends could also be used to reduce  even more the size of the img
RUN apt-get update && apt-get install -y nginx openssl && rm -rf /var/lib/apt/lists/* 

# run command to create directories to store the ssl certificates
RUN mkdir -p /etc/nginx/ssl

# Using openssl isntaled precedently to generate self-signed SSL certificate
# -nodes 
RUN openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout /etc/nginx/ssl/nginx.key -out /etc/nginx/ssl/nginx.crt -subj "/C=FR/ST=IDF/L=Paris/O=42/OU=Student/CN=therodri.42.fr"

# Copy nginx configuration
COPY conf/nginx.conf /etc/nginx/nginx.conf

# Copy setup script and give it the required permission to be executed
COPY tools/setup.sh /setup.sh
RUN chmod +x /setup.sh

# set permissions
RUN chown -R www-data:www-data /var/www/html \
    && chown -R www-data:www-data /var/log/nginx

# Expose port 443 idk if i need to expose the port 80 too??
EXPOSE 443

# Start nginx
CMD ["/setup.sh"]

	