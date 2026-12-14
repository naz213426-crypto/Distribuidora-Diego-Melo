#!/usr/bin/env bash
# Uso: bash instalar.sh /ruta/a/tu/proyecto-laravel-11
set -e
DEST="${1:?Indica la ruta de tu proyecto Laravel 11 (creado con: composer create-project laravel/laravel distribuidora-diego-melo)}"
AQUI="$(cd "$(dirname "$0")" && pwd)"

cp -r "$AQUI/app" "$AQUI/database" "$AQUI/resources" "$AQUI/routes" "$AQUI/tests" "$DEST/"
cp "$AQUI/README.md" "$DEST/README.md"
mkdir -p "$DEST/postman" && cp "$AQUI/postman/"*.json "$DEST/postman/"

cd "$DEST"
grep -q "API_COLOMBIA_URL" .env || cat "$AQUI/ENV_AGREGAR.txt" >> .env
grep -q "API_COLOMBIA_URL" .env.example || cat "$AQUI/ENV_AGREGAR.txt" >> .env.example
sed -i 's/^APP_NAME=.*/APP_NAME="Distribuidora Diego Melo"/' .env .env.example || true

echo
echo "Falta un paso manual: pega el contenido de SERVICES_AGREGAR.txt en config/services.php"
echo "Luego ejecuta:"
echo "  php artisan install:api        # (acepta correr migraciones si pregunta)"
echo "  php artisan migrate:fresh --seed"
echo "  php artisan test"
echo "  php artisan serve"
