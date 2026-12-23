# Configuración de Supabase

La agenda ahora lee los eventos de `public.events` en Supabase. Google Sheets deja de ser la fuente activa; importa y verifica los eventos antes de usar la aplicación con datos reales.

## 1. Crear la tabla y políticas

En Supabase, abre **SQL Editor**, pega el contenido de [`supabase/schema.sql`](./supabase/schema.sql) y ejecútalo.

La configuración permite leer la agenda sin iniciar sesión, pero requiere una sesión para insertar, editar o eliminar. Todos los usuarios autenticados tienen permiso de edición. Mantén desactivado el registro público y crea/invita usuarios desde el panel de Supabase.

## 2. Configurar el cliente

En **Project Settings → API** copia la Project URL y la clave pública (`publishable` o la clave heredada `anon`) en [`supabase-config.js`](./supabase-config.js).

Estas dos propiedades son públicas por diseño. Nunca pongas una `service_role` o una clave secreta en el navegador. La seguridad de escritura depende de las políticas RLS aplicadas por `schema.sql`.

## 3. Importar los eventos existentes

Antes de cambiar a esta aplicación, prepara un CSV por mes con estos encabezados y este orden:

```text
fecha,dia,hora,notas,lugar,encargado,pago,num_musicos,trans_pago,avisos
```

- `fecha`: ISO `AAAA-MM-DD`.
- `hora`: `HH:MM` (24 horas).
- `pago` y `trans_pago`: números sin símbolo de moneda.
- `num_musicos`: entero.
- Los campos opcionales pueden quedar vacíos.

En **Table Editor → events → Import data from CSV**, importa cada archivo. No incluyas `id` ni `created_by`; la base los genera. Comprueba el total de filas y algunos eventos antes de desplegar la nueva versión. Conserva una copia de las hojas originales como respaldo.

## 4. Iniciar sesión

Crea usuarios en **Authentication → Users** o envía invitaciones. Usa el botón **Iniciar sesión** de la aplicación para entrar con correo y contraseña. El formulario de registro público no está habilitado.
