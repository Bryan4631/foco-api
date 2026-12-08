# Query object: concentra la búsqueda, el filtrado y la paginación de tareas.
# Recibe el alcance ya autorizado (las tareas que el usuario puede ver) y los parámetros.
class TareasQuery
  DEFAULT_PER_PAGE = 20
  MAX_PER_PAGE = 100

  def initialize(scope, params = {})
    @scope = scope
    @params = params
  end

  # Tareas de la página pedida, de la más nueva a la más antigua
  def call
    filtered.order(created_at: :desc, id: :desc).limit(per_page).offset((page - 1) * per_page)
  end

  def total
    @total ||= filtered.count
  end

  def total_pages
    (total.to_f / per_page).ceil
  end

  def page
    [ @params[:page].to_i, 1 ].max
  end

  def per_page
    requested = @params[:per_page].to_i
    requested.positive? ? [ requested, MAX_PER_PAGE ].min : DEFAULT_PER_PAGE
  end

  private

  def filtered
    scope = @scope
    scope = scope.where(estado: @params[:estado]) if @params[:estado].present?
    scope = scope.where(prioridad: @params[:prioridad]) if @params[:prioridad].present?
    scope = scope.where(area_id: @params[:area_id]) if @params[:area_id].present?
    scope = scope.vencidas if @params[:vencidas] == "true"
    scope = search(scope) if @params[:q].present?
    scope
  end

  # Búsqueda sin distinguir mayúsculas. El texto va como parámetro (sin inyección SQL).
  def search(scope)
    term = "%#{ActiveRecord::Base.sanitize_sql_like(@params[:q].to_s.strip)}%"
    scope.where("tareas.titulo ILIKE :term OR tareas.descripcion ILIKE :term", term: term)
  end
end
