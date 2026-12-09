#!/bin/sh
set -e

# Render memberi port lewat $PORT; Apache default 80.
sed -i "s/Listen 80$/Listen ${PORT:-80}/" /etc/apache2/ports.conf
sed -i "s/:80>/:${PORT:-80}>/" /etc/apache2/sites-available/000-default.conf

# Hanya migrate (tanpa seed): aman dijalankan tiap deploy, data tidak dihapus.
php artisan migrate --force
php artisan config:cache
php artisan route:cache

# Cron Siswa -> Alumni (routes/console.php) berjalan di proses latar.
su -s /bin/sh www-data -c "php artisan schedule:work" &

exec apache2-foreground
