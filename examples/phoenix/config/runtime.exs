import Config

config :ui_spike, UISpike.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: String.to_integer(System.get_env("PORT", "4014"))],
  secret_key_base: Base.encode64(:crypto.strong_rand_bytes(48))
