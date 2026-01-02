#!/bin/bash

clear
echo "====================================="
echo "        Powered By Shadow"
echo "====================================="
sleep 1


if [[ $EUID -ne 0 ]]; then
   echo "Please run as root"
   exit 1
fi

echo "Enter Main Domain (example.com): "
read domain

echo "Enter Subdomain (panel, node, etc): "
read sub

echo "Enter Website Path (/var/www/site): "
read path

full="$sub.$domain"

apt update -y
apt install nginx certbot python3-certbot-nginx -y

mkdir -p $path

cat <<EOF > /etc/nginx/sites-available/$full.conf
server {
    listen 80;
    server_name $full;

    root $path;
    index index.php index.html;

    location / {
        try_files \$uri \$uri/ /index.php;
    }

    location ~ \.php$ {
        include fastcgi_params;
        fastcgi_pass unix:/run/php/php8.2-fpm.sock;
        fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
    }
}
EOF

ln -s /etc/nginx/sites-available/$full.conf /etc/nginx/sites-enabled/
nginx -t && systemctl restart nginx

certbot --nginx -d $full --agree-tos -m admin@$domain --redirect --non-interactive

echo
echo "====================================="
echo " Subdomain Created: $full"
echo " Powered By Shadow"
echo "====================================="
