require "test_helper"

class TareasYDashboardTest < ActionDispatch::IntegrationTest
  setup do
    @ana = crear_usuario(nombre: "Ana")
    @beto = crear_usuario(nombre: "Beto")
    @area = crear_area(@ana)
    @area.tareas.create!(titulo: "Estudiar Rails", prioridad: "alta")
    @area.tareas.create!(titulo: "Comprar pan", estado: "hecha")
    crear_area(@beto).tareas.create!(titulo: "Estudiar React")
  end

  test "busca por texto solo entre las tareas propias" do
    get "/api/v1/tareas", params: { q: "estudiar" }, headers: auth_headers(@ana)
    assert_response :ok
    assert_equal [ "Estudiar Rails" ], response.parsed_body.map { |t| t["titulo"] }
  end

  test "filtra por estado" do
    get "/api/v1/tareas", params: { estado: "hecha" }, headers: auth_headers(@ana)
    assert_equal [ "Comprar pan" ], response.parsed_body.map { |t| t["titulo"] }
  end

  test "pagina y entrega el total en las cabeceras" do
    get "/api/v1/tareas", params: { per_page: 1, page: 2 }, headers: auth_headers(@ana)
    assert_equal 1, response.parsed_body.size
    assert_equal "2", response.headers["X-Total-Count"]
    assert_equal "2", response.headers["X-Total-Pages"]
  end

  test "el dashboard resume solo los datos propios" do
    get "/api/v1/dashboard", headers: auth_headers(@ana)
    assert_response :ok
    assert_equal 2, response.parsed_body["total_tareas"]
    assert_equal 50, response.parsed_body["porcentaje_completado"]
  end

  test "el dashboard exige token" do
    get "/api/v1/dashboard"
    assert_response :unauthorized
  end

  test "no cambia la contraseña si la actual es incorrecta" do
    patch "/api/v1/me/password",
          params: { password_actual: "incorrecta", password_nueva: "otraClave123" },
          headers: auth_headers(@ana), as: :json
    assert_response 422
  end
end
