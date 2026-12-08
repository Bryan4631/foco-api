# Mejora arquitectónica: query object y service object

## 1. Problema identificado
La lógica de consulta estaba en el controlador y en el cliente:
- `TareasController#index` devolvía todas las tareas, sin filtros ni paginación. Agregarlos ahí habría
  mezclado HTTP, autorización y consultas en una sola clase.
- El panel web descargaba todas las áreas, tareas y bloques para contarlos en el navegador, y la app
  móvil habría tenido que repetir esa lógica.

## 2. Situación inicial
```ruby
def index
  tareas = ver_todos? ? Tarea.all : Tarea.joins(:area).where(areas: { user_id: current_user.id })
  render json: tareas.order(created_at: :desc), status: :ok
end
```

## 3. Solución aplicada
PR: [#27](https://github.com/Bryan4631/foco-api/pull/27)

```mermaid
flowchart LR
    C[TareasController<br/>HTTP y alcance autorizado] --> Q[TareasQuery<br/>filtros, búsqueda, paginación]
    D[DashboardController] --> M[DashboardMetrics<br/>agregaciones SQL]
    Q --> DB[(PostgreSQL)]
    M --> DB
```

- `app/queries/tareas_query.rb`: recibe el alcance ya autorizado y aplica filtros y paginación.
- `app/services/dashboard_metrics.rb`: calcula las métricas con `GROUP BY`, `COUNT` y `SUM`.

## 4. Beneficios
- Controladores cortos, con una sola responsabilidad.
- Un nuevo filtro se agrega en un solo lugar.
- Web y móvil consumen las mismas métricas; la regla vive en la API.
- La autorización no se mezcla con los filtros: el query nunca amplía el alcance que recibe.
