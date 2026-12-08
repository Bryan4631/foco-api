# Service object: calcula las métricas del panel con consultas agregadas en PostgreSQL,
# sin cargar todas las tareas en memoria.
class DashboardMetrics
  def initialize(areas:, tareas:, bloques:)
    @areas = areas
    @tareas = tareas
    @bloques = bloques
  end

  def call
    por_estado = @tareas.group(:estado).count
    total = por_estado.values.sum
    hechas = por_estado.fetch("hecha", 0)

    {
      total_areas: @areas.count,
      total_bloques: @bloques.count,
      total_tareas: total,
      por_estado: Tarea::ESTADOS.index_with { |estado| por_estado.fetch(estado, 0) },
      pendientes_por_prioridad: pendientes_por_prioridad,
      por_area: por_area,
      vencidas: @tareas.vencidas.count,
      minutos_pendientes: abiertas.sum(:estimado_minutos),
      porcentaje_completado: total.zero? ? 0 : (hechas * 100.0 / total).round,
      proximas: proximas
    }
  end

  private

  def abiertas
    @tareas.where.not(estado: "hecha")
  end

  def pendientes_por_prioridad
    conteo = abiertas.group(:prioridad).count
    Tarea::PRIORIDADES.index_with { |prioridad| conteo.fetch(prioridad, 0) }
  end

  def por_area
    @tareas.group("areas.id", "areas.nombre", "areas.color").count.map do |(id, nombre, color), total|
      { id: id, nombre: nombre, color: color, total: total }
    end
  end

  def proximas
    abiertas.where("fecha_limite >= ?", Date.current)
            .order(:fecha_limite)
            .limit(5)
            .as_json(only: %i[id titulo fecha_limite prioridad area_id])
  end
end
