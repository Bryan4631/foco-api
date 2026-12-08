# Performance: listado de tareas

## Problema
`GET /api/v1/tareas` devolvía **todas** las tareas del usuario en cada petición. El tiempo y el tamaño
de la respuesta crecían con la cantidad de datos.

## Análisis
Falta de paginación: se consultaban, instanciaban y serializaban todas las filas aunque la pantalla
solo muestra unas pocas. Datos de la prueba: cuenta de carga con cerca de 500 tareas.

## Solución
- Paginación (20 por página, máximo 100) en `TareasQuery`; totales en las cabeceras `X-Total-*`.
- Índice compuesto `(area_id, created_at)` para el filtro y el orden del listado.

## Resultado
Collection Runner, 30 iteraciones por petición y por ronda, sin errores, contra producción.
Cada petición se ejecutó por separado. Colección: `docs/postman/`.

| Petición | Antes, ronda 1 | Antes, ronda 2 | Después, ronda 1 | Después, ronda 2 |
| --- | --- | --- | --- | --- |
| GET /tareas | 316 ms | 263 ms | [completar] | [completar] |
| GET /tareas?estado=pendiente | 1005 ms | 267 ms | [completar] | [completar] |

Tamaño de respuesta antes del cambio, en ambas peticiones: 119,477 KB (según Postman).

Notas:
- Antes del cambio la API ignoraba el parámetro `estado`: ambas peticiones devolvían lo mismo.
- Por eso los 1005 ms de la ronda 1 se atribuyen a variación del servidor o de la red; en la ronda 2
  la misma petición tardó 267 ms.
- Después del cambio el parámetro `estado` sí filtra, así que la comparación principal es `GET /tareas`.

Capturas: `docs/capturas/`.

![Antes](capturas/antes.png)
![Después](capturas/despues.png)
