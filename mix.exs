defmodule Jidoka.UI.MixProject do
  use Mix.Project

  def project do
    [
      app: :jidoka_ui,
      version: "0.6.0",
      elixir: "~> 1.18",
      elixirc_paths: if(Mix.env() == :test, do: ["lib", "test/support"], else: ["lib"]),
      deps: deps()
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
