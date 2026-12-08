# Índice para el listado paginado: filtra por área y ordena por fecha de creación.
class AddListadoIndexToTareas < ActiveRecord::Migration[8.1]
  def change
    add_index :tareas, [ :area_id, :created_at ]
  end
end
