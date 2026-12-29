# De un sandbox a una API de producción

La versión entregada solo usa MobileLab. Para incorporar un servicio remoto, acuerda primero un contrato con el equipo de backend.

1. Implementa `SampleRepository` en un nuevo adaptador en `lib/features/contrast/data`. Conserva las firmas `list()`, `save(Sample)` y `remove(String)`. Recibe un cliente autenticado y una URL HTTPS desde la composición de dependencias de `lib/main.dart`.
2. Define equivalencias para los campos del dominio. Persiste exclusivamente `id`, `name`, `ink`, `paper`, `goal` y `large`. Acepta HEX RGB opaco normalizado. Recalcula el contraste al leer. Valida datos antes de reemplazar el estado visible.
3. Especifica identidad del propietario en el servidor, autorización por objeto y límites de tamaño. Usa un flujo móvil con PKCE y almacenamiento seguro de sesión. El cliente de Flutter no debe contener credenciales administrativas.
4. Decide paginación y control de versión mediante ETag. Ante 409 o 412 conserva el borrador y ofrece revisar el conflicto. Ante 401 renueva una sola vez o solicita iniciar sesión. Trata 403 como denegación. Reintenta solo operaciones idempotentes con límites y espera incremental.
5. Añade pruebas de contrato, expiración de sesión y acceso entre cuentas. Inyecta el nuevo adaptador por entorno. Mantén MobileLab como opción de desarrollo y excluye excepciones de tráfico HTTP en producción.

Sin un backend implementado, estas decisiones son una guía de migración. No hay usuarios, tokens ni sincronización remota en esta entrega.
