import Config

config :ash, default_string_length_count: :codepoints

config :jidoka_ui_storybook, ash_domains: [JidokaUIStorybook.Demo.Releases]

config :phoenix, :json_library, Jason
config :phoenix, :filter_parameters, ["password", "secret", "token", "code"]

config :phx_icons,
  providers: %{
    "heroicons" => {PhxIcons.Providers.Heroicons, "2.2.0"},
    "lucide" => {PhxIcons.Providers.Lucide, "0.469.0"},
    "tabler" => {PhxIcons.Providers.Tabler, "3.41.1"},
    "phosphor" => {PhxIcons.Providers.Phosphor, "2.0.8"}
  }

config :jidoka_ui_storybook, JidokaUIStorybook.Endpoint,
  http: [
    ip: {127, 0, 0, 1},
    port: String.to_integer(System.get_env("JIDOKA_STORYBOOK_PORT", "4013"))
  ],
  url: [host: "localhost"],
  pubsub_server: JidokaUIStorybook.PubSub,
  adapter: Bandit.PhoenixAdapter,
  render_errors: [formats: [html: JidokaUIStorybook.ErrorHTML], layout: false],
  secret_key_base: "local-storybook-key-used-only-for-the-loopback-development-endpoint",
  live_view: [signing_salt: "jduistory"]
