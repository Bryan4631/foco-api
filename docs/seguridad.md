# Checklist de seguridad

| Punto | Evidencia |
| --- | --- |
| Sin secretos en el repositorio | Las contraseñas de prueba salen de `SEED_USER_PASSWORD` y `SEED_ADMIN_PASSWORD`; `.env` está en `.gitignore`; existe `.env.example` |
| Historial | Versiones anteriores contenían contraseñas de cuentas de prueba. Hay que rotarlas en producción (`PATCH /api/v1/me/password`). Estado: [completar] |
| Variables de entorno | `DATABASE_URL`, `SECRET_KEY_BASE` y `CORS_ORIGINS` se inyectan desde Jenkins |
| Validación de datos | Strong parameters en los controladores y validaciones en `app/models` |
| Autenticación | JWT con expiración y revocación; móvil con `expo-secure-store` |
| Autorización | `app/policies` por rol y propietario; `test/integration/autorizacion_test.rb` |
| Endpoints protegidos | `BaseController` exige token; tests de 401 |
| HTTPS | `config.force_ssl = true` y dominios `https://` |
| Dependencias | Brakeman y bundler-audit (API), `npm audit` (web) en el pipeline |
