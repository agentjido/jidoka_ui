import Config

# Chelekom reads this setting before generation. Jidoka UI ships plain CSS.
if config_env() in [:dev, :test] do
  config :tailwind, version: "4.1.18"
end
