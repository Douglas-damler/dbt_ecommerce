sudo mkdir -p /var/www/dbt.spenotech.com
sudo cp /home/spenotech/learning/dbt_ecommerce/target/index.html /var/www/dbt.spenotech.com/
sudo cp /home/spenotech/learning/dbt_ecommerce/target/manifest.json /var/www/dbt.spenotech.com/
sudo cp /home/spenotech/learning/dbt_ecommerce/target/catalog.json /var/www/dbt.spenotech.com/

sudo nano /etc/nginx/sites-available/dbt.spenotech.com


server {
    listen 80;
    server_name dbt.spenotech.com;

    root /var/www/dbt.spenotech.com;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}


sudo ln -s /etc/nginx/sites-available/dbt.spenotech.com /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx

sudo certbot --nginx -d dbt.spenotech.com

