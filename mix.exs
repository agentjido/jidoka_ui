defmodule Jidoka.UI.MixProject do
  use Mix.Project

  def project do
    [
      app: :jidoka_ui,
      version: "0.6.0",
      elixir: "~> 1.18",
      deps: deps()
    ]
  end

  defp deps do
    [
      {:phoenix, "~> 1.8.0"},
      {:phoenix_live_view, "~> 1.2"},
      {:gettext, "~> 1.0"},
      {:jason, "~> 1.4"},
      {:mishka_chelekom, "0.0.10", only: :dev, runtime: false},
      {:tailwind, "~> 0.5", only: [:dev, :test], runtime: false}
    ]
  end
end
