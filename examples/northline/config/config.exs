import Config

config :phoenix, :json_library, Jason

config :application_demo, Northline.Endpoint,
  adapter: Bandit.PhoenixAdapter,
  url: [host: "localhost"],
  render_errors: [formats: [html: Northline.ErrorHTML], layout: false],
  pubsub_server: Northline.PubSub,
  live_view: [signing_salt: "northline-demo"],
  code_reloader: config_env() == :dev,
  live_reload: [
    patterns: [
      ~r"lib/.*\.(ex|heex)$",
      ~r"priv/static/.*\.(js|css)$"
    ]
  ]
