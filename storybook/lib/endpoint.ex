defmodule JidokaUIStorybook.Endpoint do
  @moduledoc false
  use Phoenix.Endpoint, otp_app: :jidoka_ui_storybook

  @session_options [store: :cookie, key: "_jidoka_ui_storybook", signing_salt: "jduisess"]

  socket "/live", Phoenix.LiveView.Socket, websocket: [connect_info: [session: @session_options]]

  plug Plug.Static, at: "/ui", from: :jidoka_ui, only: ~w(jidoka_ui.css jidoka_ui)

  plug Plug.Static, at: "/", from: :jidoka_ui_storybook, only: ~w(preview)

  plug Plug.RequestId
  plug Plug.Session, @session_options
  plug :redirect_legacy_theme
  plug :redirect_query_to_design_system
  plug JidokaUIStorybook.Router

  defp redirect_query_to_design_system(
         %{path_info: ["storybook"], method: method, query_string: query} = conn,
         _opts
       )
       when method in ["GET", "HEAD"] and query != "" do
    conn
    |> JidokaUIStorybook.StoryRedirect.call("/storybook/component_review")
    |> halt()
  end

  defp redirect_query_to_design_system(conn, _opts), do: conn

  defp redirect_legacy_theme(%{path_info: ["storybook" | _], method: method} = conn, _opts)
       when method in ["GET", "HEAD"] do
    conn = fetch_query_params(conn)

    case conn.query_params["theme"] do
      mode when mode in ["light", "dark", "system"] ->
        query = Map.put(conn.query_params, "theme", "standard")

        query =
          case conn.path_info do
            ["storybook", "iframe" | _] when mode in ["light", "dark"] ->
              Map.put_new(query, "color_mode", mode)

            _ ->
              query
          end

        conn
        |> Phoenix.Controller.redirect(
          to: conn.request_path <> "?" <> Plug.Conn.Query.encode(query)
        )
        |> halt()

      _ ->
        conn
    end
  end

  defp redirect_legacy_theme(conn, _opts), do: conn
end
