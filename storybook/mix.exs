defmodule JidokaUIStorybook.MixProject do
  use Mix.Project

  def project do
    [
      app: :jidoka_ui_storybook,
      version: "0.1.0-dev",
      elixir: "~> 1.20",
      elixirc_paths: ["lib", Path.expand("../examples/blocks", __DIR__)],
      deps: [
        {:jidoka_ui, path: ".."},
        {:easel, "~> 0.3.4"},
        {:phoenix, "~> 1.8.0"},
        {:phoenix_storybook, "~> 1.5.0"},
        {:phx_icons, "~> 0.3.0"},
        {:bandit, "~> 1.0"},
        {:ash, "~> 3.37"},
        {:mishka_gervaz, "0.0.13"},
        {:jason, "~> 1.4"}
      ]
    ]
  end

  def application do
    [mod: {JidokaUIStorybook.Application, []}]
  end
end
