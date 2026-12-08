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
| GET /tareas | 316 ms | 263 ms | 221 ms | 238 ms |
| GET /tareas?estado=pendiente | 1005 ms | 267 ms | 233 ms | 285 ms |

Tamaño de respuesta, en ambas peticiones (según Postman): 119,477 KB antes y 5,434 KB después.

En `GET /tareas`, el tamaño bajó cerca de un **95 %** y el promedio de las dos rondas pasó de
289,5 ms a 229,5 ms (cerca de un **21 %** menos). El tiempo mejora menos que el tamaño porque incluye
la red y el procesamiento fijo de cada petición.

Notas:
- Antes del cambio la API ignoraba el parámetro `estado`: ambas peticiones devolvían lo mismo.
- Por eso los 1005 ms de la ronda 1 se atribuyen a variación del servidor o de la red; en la ronda 2
  la misma petición tardó 267 ms.
- Después del cambio el parámetro `estado` sí filtra, así que la comparación principal es `GET /tareas`.

Capturas: `docs/capturas/`.

![Antes](capturas/antes.png)
![Después](capturas/despues.png)

Otras rondas: [después, ronda 2](capturas/despues-ronda2.png),
[antes, pendientes](capturas/antes-pendientes.png),
[después, pendientes](capturas/despues-pendientes.png),
[después, pendientes, ronda 2](capturas/despues-pendientes-ronda2.png).
