module Api
  module V1
    class DashboardController < BaseController
      # GET /api/v1/dashboard   (el admin puede usar ?todos=true)
      def show
        metrics = DashboardMetrics.new(areas: areas, tareas: tareas, bloques: bloques)
        render json: metrics.call, status: :ok
      end

      private

      def areas
        ver_todos? ? Area.all : current_user.areas
      end

      def tareas
        scope = Tarea.joins(:area)
        ver_todos? ? scope : scope.where(areas: { user_id: current_user.id })
      end

      def bloques
        ver_todos? ? Bloque.all : Bloque.joins(:area).where(areas: { user_id: current_user.id })
      end
    end
  end
end
