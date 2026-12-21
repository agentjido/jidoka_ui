defmodule Jidoka.UI.MixProject do
  use Mix.Project

  def project do
    [
      app: :jidoka_ui,
      version: "0.7.0-dev",
      description: "Phoenix LiveView components, themes, blocks and programmable UI for Jido.",
      package: package(),
      elixir: "~> 1.18",
      elixirc_paths: if(Mix.env() == :test, do: ["lib", "test/support"], else: ["lib"]),
      dialyzer: [plt_add_apps: [:mix]],
      test_ignore_filters: ["test/plumbline/standard.exs"],
      deps: deps()
    ]
  end

  defp package do
    [
      licenses: ["Apache-2.0"],
      links: %{"GitHub" => "https://github.com/agentjido/jidoka_ui"},
      files: ~w(
        mix.exs .formatter.exs lib/**/*.ex
        priv/tokens/source.json priv/static/jidoka_ui.css
        priv/static/jidoka_ui/*.{css,js,json} priv/static/jidoka_ui/chelekom/*.js
        priv/static/jidoka_ui/fonts/*.{woff2,txt}
        README.md CHANGELOG.md CONTRIBUTING.md CONTRIBUTORS.md THIRD_PARTY.md
        LICENSE LICENSE-CHELEKOM LICENSE-JIDO-UI
      )
    ]
  end

  # Plumbline requires Elixir 1.20. Keep the dependency in the lock on older versions.
  defp plumbline_envs do
    if Version.match?(System.version(), "~> 1.20"), do: [:dev, :test], else: []
  end

  defp deps do
    [
      {:phoenix, "~> 1.8.0"},
      {:phoenix_live_view, "~> 1.2"},
      {:easel, "~> 0.3.4", optional: true},
      {:gettext, "~> 1.0"},
      {:jido, "== 3.0.0-beta.3"},
      {:jsv, "~> 0.28"},
      {:spark, "~> 2.7"},
      {:zoi, "~> 0.19.0"},
      {:jason, "~> 1.4"},
      {:plumbline, "~> 0.7.0", only: plumbline_envs(), runtime: false},
      {:mishka_chelekom, "0.0.10", only: :dev, runtime: false},
      {:tailwind, "~> 0.5", only: [:dev, :test], runtime: false}
    ]
  end
end
