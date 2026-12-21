import Config

config :phoenix, :json_library, Jason

config :ui_spike, UISpike.Endpoint,
  adapter: Bandit.PhoenixAdapter,
  url: [host: "localhost"],
  render_errors: [formats: [html: UISpike.ErrorHTML], layout: false],
  pubsub_server: UISpike.PubSub,
  live_view: [signing_salt: "ui-spike"],
  code_reloader: config_env() == :dev,
  live_reload: [
    patterns: [
      ~r"lib/.*\.(ex|heex)$",
      ~r"priv/static/.*\.(js|css)$"
    ]
  ]
