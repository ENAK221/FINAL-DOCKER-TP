#!/bin/sh
set -eu

if [ "${RUN_APP_SETUP:-0}" = "1" ]; then
    composer install --no-interaction --prefer-dist
    npm ci
    npm run build

    if ! grep -q '^APP_KEY=base64:.' .env; then
        php artisan key:generate --force
    fi

    if php artisan migrate:status --no-ansi 2>/dev/null | grep -q ' Ran'; then
        php artisan migrate --force
    else
        php artisan migrate:fresh --seed --force
    fi

    mkdir -p storage/framework/cache storage/framework/sessions storage/framework/views bootstrap/cache
    chown -R www-data:www-data storage bootstrap/cache
fi

exec "$@"
