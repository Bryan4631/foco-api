# Checklist de seguridad

| Punto | Evidencia |
| --- | --- |
| Sin secretos en el repositorio | Las contraseñas de prueba salen de `SEED_USER_PASSWORD` y `SEED_ADMIN_PASSWORD`; `.env` está en `.gitignore`; existe `.env.example` |
| Historial | Versiones anteriores contenían contraseñas de cuentas de prueba. Se rotan en producción con `PATCH /api/v1/me/password`. Estado al 8-dic-2026: `demo@foco.cl` rotada; cuenta de carga rotada ([evidencia](capturas/rotacion-contrasena-carga.png)); `admin@foco.cl` no permite iniciar sesión y se pidió restablecerla. El historial de Git no se ha reescrito |
| Variables de entorno | `DATABASE_URL`, `SECRET_KEY_BASE` y `CORS_ORIGINS` se inyectan desde Jenkins |
| Validación de datos | Strong parameters en los controladores y validaciones en `app/models` |
| Autenticación | JWT con expiración y revocación; móvil con `expo-secure-store` |
| Autorización | `app/policies` por rol y propietario; `test/integration/autorizacion_test.rb` |
| Endpoints protegidos | `BaseController` exige token; tests de 401 |
| HTTPS | `config.force_ssl = true` y dominios `https://` |
| Dependencias | Brakeman y bundler-audit (API), `npm audit` (web) en el pipeline |
