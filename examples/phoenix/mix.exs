defmodule UISpike.MixProject do
  use Mix.Project

  def project do
    [
      app: :ui_spike,
      version: "0.1.0",
      elixir: "~> 1.20",
      listeners: [Phoenix.CodeReloader],
      deps: [
        {:jidoka_ui, path: System.get_env("JIDOKA_UI_PATH", "../..")},
        {:phoenix, "~> 1.8.0"},
        {:phoenix_live_view, "~> 1.2"},
        {:phoenix_live_reload, "~> 1.5", only: :dev},
        {:bandit, "~> 1.0"},
        {:jason, "~> 1.4"}
      ]
    ]
  end

  def application do
    [mod: {UISpike.Application, []}]
  end
end
