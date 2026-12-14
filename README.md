# Distribuidora Diego Melo — Backend de pedidos e inventario

Sistema para **Distribuidora Diego Melo**, que vende productos de aseo y cafetería a tiendas de barrio.
Tiene dos partes:

1. **Panel web (Laravel + Blade):** catálogo con precios en COP y USD (TRM) y registro de clientes con departamento y ciudad.
2. **API REST protegida con Sanctum:** para que la app móvil de los vendedores consulte el catálogo y registre pedidos.

**Stack:** PHP 8.x · Laravel 11 · MySQL · Sanctum · Postman

## Integraciones

| Integración | Tipo | Para qué sirve | Historia |
|---|---|---|---|
| API Colombia (departamentos y ciudades) | Consumo (`ColombiaService`) | Selectores de dirección del cliente | HU-02 |
| TRM – datos.gov.co | Consumo (`TrmService`) | Precio en USD en el catálogo | HU-04 |
| API REST propia | Exposición | Que la app móvil use el sistema | HU-01, HU-03 |
| Sanctum | Seguridad | Login del vendedor y rutas protegidas | HU-05 |

Las URLs externas están en `.env` y `config/services.php`; ningún servicio se llama sin `timeout()` ni sin revisar `failed()`.

## Instalación

Requisitos: PHP 8.2+, Composer, MySQL y Git.

```bash
git clone https://github.com/TU_USUARIO/distribuidora-diego-melo.git
cd distribuidora-diego-melo
composer install
cp .env.example .env          # en Windows PowerShell: copy .env.example .env
php artisan key:generate
# crea la base distribuidora_diego_melo en MySQL y revisa DB_* en .env
php artisan migrate:fresh --seed
php artisan serve
```

Usuario de prueba (seeder): `vendedor@diegomelo.co` / `password123`

Panel web: `http://127.0.0.1:8000/catalogo` y `http://127.0.0.1:8000/clientes/crear`

### Panel web: registro e inicio de sesión

- Registro: `http://127.0.0.1:8000/registro`
- Inicio de sesión: `http://127.0.0.1:8000/iniciar-sesion`
- El registro de clientes requiere una sesión activa.
- El usuario de prueba puede usar `vendedor@diegomelo.co` / `password123`.

### MySQL y phpMyAdmin

Con XAMPP o Laragon:

1. Inicia Apache y MySQL.
2. Crea la base `distribuidora_diego_melo` desde phpMyAdmin.
3. Configura `DB_DATABASE`, `DB_USERNAME` y `DB_PASSWORD` en `.env`.
4. Ejecuta `php artisan migrate:fresh --seed`.
5. Abre phpMyAdmin: XAMPP `http://localhost/phpmyadmin` o Laragon `http://localhost/phpmyadmin`.

Recomendación: usa phpMyAdmin para inspeccionar las tablas `productos`, `clientes`, `pedidos`, `detalle_pedidos`, `users` y `personal_access_tokens`; no cambies datos directamente mientras el servidor está ejecutando una prueba.

Pruebas automáticas: `php artisan test`

## Endpoints de la API

Todas las peticiones llevan `Accept: application/json`. Las protegidas llevan además `Authorization: Bearer TU_TOKEN`.
Límite: 60 peticiones por minuto (429 si se excede).

| Método | Ruta | Qué hace | Protegida |
|---|---|---|---|
| GET | `/api/estado` | Estado de la API (`{"ok": true, "fecha": ...}`) | No |
| POST | `/api/login` | Entrega el token al vendedor | No |
| POST | `/api/logout` | Revoca el token actual | Sí |
| GET | `/api/productos` | Lista productos con paginación; filtros `?buscar=`, `?precio_max=`, `?solo_con_stock=1` | Sí |
| GET | `/api/productos/{id}` | Detalle de un producto | Sí |
| POST | `/api/productos` | Crea un producto (201 / 422) | Sí |
| PUT/PATCH | `/api/productos/{id}` | Actualiza un producto | Sí |
| DELETE | `/api/productos/{id}` | Elimina un producto (204) | Sí |
| GET | `/api/clientes` | Lista clientes con paginación | Sí |
| POST | `/api/clientes` | Registra un cliente | Sí |
| GET | `/api/pedidos` | Lista los pedidos del vendedor (filtro `?estado=`) | Sí |
| POST | `/api/pedidos` | Crea un pedido con sus detalles y descuenta stock (transacción) | Sí |
| PATCH | `/api/pedidos/{id}/estado` | Cambia el estado; al cancelar devuelve el stock | Sí |

Estados del pedido: `pendiente`, `confirmado`, `despachado`, `cancelado`.

### Ejemplo: crear un pedido

```json
POST /api/pedidos
{
  "cliente_id": 1,
  "items": [
    { "producto_id": 1, "cantidad": 3 },
    { "producto_id": 6, "cantidad": 2 }
  ]
}
```

## Códigos de estado

200 OK · 201 creado · 204 eliminado · 401 sin token o token inválido · 404 no existe · 422 validación o stock insuficiente · 429 demasiadas peticiones · 500 error del servidor

## Postman

Importa `postman/Distribuidora_Diego_Melo.postman_collection.json`. La petición **Login** guarda el token automáticamente en la variable `token`.

## Seguridad

- `.env` está en `.gitignore` y no se sube al repositorio.
- Las URLs y llaves viven en `.env` + `config/services.php`.
- `$fillable` en todos los modelos y `$request->validated()` en los controladores.
- El stock se descuenta dentro de `DB::transaction` con `lockForUpdate()`.
