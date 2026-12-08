#!/bin/sh
set -eu

if [ "${RUN_APP_SETUP:-0}" = "1" ]; then
    if [ ! -f .env ] && [ -f .env.example ]; then
        cp .env.example .env
    fi

    if [ ! -f vendor/autoload.php ] || [ "${FORCE_APP_SETUP:-0}" = "1" ]; then
        composer install --no-interaction --prefer-dist
    fi

    if [ ! -f public/build/manifest.json ] || [ "${FORCE_APP_SETUP:-0}" = "1" ]; then
        npm ci
        npm run build
    fi

    if [ -f .env ] && ! grep -q '^APP_KEY=base64:.' .env; then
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
