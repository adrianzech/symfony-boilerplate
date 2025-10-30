#!/usr/bin/env sh
set -e

echo "Starting application in ${APP_ENV} environment..."

# Build DATABASE_URL and write to .env.local for Symfony
if [ -n "${DATABASE_USER}" ] && [ -n "${DATABASE_PASSWORD}" ] && [ -n "${DATABASE_NAME}" ]; then
  DB_HOST="${DB_HOST:-mariadb}"
  DB_PORT="${DB_PORT:-3306}"

  DATABASE_URL="mysql://${DATABASE_USER}:${DATABASE_PASSWORD}@${DB_HOST}:${DB_PORT}/${DATABASE_NAME}?charset=utf8mb4&serverVersion=mariadb-11.4.0"

  echo "DATABASE_URL=${DATABASE_URL}" > .env.local
  echo "Created .env.local with DATABASE_URL"
fi

# Clear and warmup cache if not already done
if [ ! -d "var/cache/${APP_ENV}" ] || [ -z "$(ls -A var/cache/"${APP_ENV}" 2>/dev/null)" ]; then
  echo "Building Symfony cache..."
  php bin/console cache:clear --no-warmup
  php bin/console cache:warmup
fi

echo "Starting FrankenPHP..."
exec frankenphp run --config="${CADDY_CONFIG}"
