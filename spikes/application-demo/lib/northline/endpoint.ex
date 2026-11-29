defmodule Northline.Endpoint do
  use Phoenix.Endpoint, otp_app: :application_demo

  @session_options [
    store: :cookie,
    key: "_application_demo",
    signing_salt: "northline-demo-session"
  ]

  socket "/live", Phoenix.LiveView.Socket, websocket: [connect_info: [session: @session_options]]

  plug Plug.Static, at: "/ui", from: :jidoka_ui, only: ~w(jidoka_ui.css jidoka_ui)
  plug Plug.Static, at: "/vendor/phoenix", from: :phoenix, only: ~w(phoenix.mjs)

  plug Plug.Static,
    at: "/vendor/live-view",
    from: :phoenix_live_view,
    only: ~w(phoenix_live_view.esm.js)

  plug Plug.Static, at: "/assets", from: :application_demo, only: ~w(app.css app.js advanced.css)

  if code_reloading? do
    socket "/phoenix/live_reload/socket", Phoenix.LiveReloader.Socket
    plug Phoenix.LiveReloader
    plug Phoenix.CodeReloader
  end

  plug Plug.RequestId
  plug Plug.Head
  plug Plug.Session, @session_options
  plug Northline.Router
end
