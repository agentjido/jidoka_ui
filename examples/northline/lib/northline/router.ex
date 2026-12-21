defmodule Northline.Router do
  use Phoenix.Router

  import Phoenix.LiveView.Router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :put_root_layout, html: {Northline.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  scope "/", Northline do
    pipe_through :browser

    live "/", AdminLive, :overview
    live "/analytics", AdminLive, :analytics
    live "/products", AdminLive, :products
    live "/orders", AdminLive, :orders
    live "/orders/:id", AdminLive, :order
    live "/team", AdminLive, :team
    live "/support", AdminLive, :support
    live "/support/:id", AdminLive, :ticket
    live "/calendar", AdminLive, :calendar
    live "/work-board", AdminLive, :work_board
    live "/invoices", AdminLive, :invoices
    live "/invoices/new", AdminLive, :invoice_new
    live "/invoices/:id", AdminLive, :invoice
    live "/runs", AdminLive, :runs
    live "/ai-chat", AdminLive, :ai_chat
    live "/runs/:id", AdminLive, :run
    live "/files", AdminLive, :files
    live "/files/:id/:filename", AdminLive, :file
    live "/sources", AdminLive, :sources
    live "/sources/:id", AdminLive, :source
    live "/activity", AdminLive, :activity
    live "/chat", AdminLive, :chat
    live "/chat/:id", AdminLive, :chat
    live "/billing", AdminLive, :billing
    live "/integrations", AdminLive, :integrations
    live "/integrations/:id", AdminLive, :integration
    live "/settings", AdminLive, :settings
    live "/settings/:section", AdminLive, :settings
    live "/status", AdminLive, :status
    live "/sign-in", AdminLive, :sign_in
    live "/recover-account", AdminLive, :recover_account
    live "/invitations/:id", AdminLive, :accept_invite

    get "/errors/404", ServiceNoticeController, :not_found
    get "/errors/500", ServiceNoticeController, :server_error
    get "/maintenance", ServiceNoticeController, :maintenance
  end
end
