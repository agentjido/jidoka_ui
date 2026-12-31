defmodule Jidoka.UI.MixProject do
  use Mix.Project

  def project do
    [
      app: :jidoka_ui,
      version: "0.7.0",
      description: "Phoenix LiveView components, themes, blocks and programmable UI for Jido.",
      package: package(),
      elixir: "~> 1.18",
      elixirc_paths: if(Mix.env() == :test, do: ["lib", "test/support"], else: ["lib"]),
      dialyzer: [plt_add_apps: [:mix]],
      docs: docs(),
      deps: deps()
    ]
  end

  defp docs do
    [
      groups_for_modules: [
        "Programmable UI": [
          Jidoka.UI,
          Jidoka.UI.Agent.Projector,
          Jidoka.UI.Authoring,
          Jidoka.UI.Authoring.Codec,
          Jidoka.UI.Binding,
          Jidoka.UI.Child,
          Jidoka.UI.Definition,
          Jidoka.UI.Error,
          Jidoka.UI.Intent,
          Jidoka.UI.Interaction,
          Jidoka.UI.Node,
          Jidoka.UI.Projection,
          Jidoka.UI.Projection.Flow,
          Jidoka.UI.Region,
          Jidoka.UI.Region.Action,
          Jidoka.UI.Snapshot,
          Jidoka.UI.Snapshot.Route,
          Jidoka.UI.Surface
        ],
        "Catalogs and Rendering": [
          Jidoka.UI.BlockSet,
          Jidoka.UI.Blocks,
          Jidoka.UI.Catalog,
          Jidoka.UI.ComponentSet,
          ~r/^Jidoka\.UI\.LiveView/,
          ~r/^Jidoka\.UI\.Renderer/,
          ~r/^Jidoka\.UI\.SurfaceCatalog/
        ],
        Recipes: [Jidoka.UI.Recipe, ~r/^Jidoka\.UI\.Recipes/],
        Builders: [~r/^Jidoka\.UI\.Builder/, ~r/^Jidoka\.UI\.FlowBuilder/],
        Persistence: [~r/^Jidoka\.UI\.Persistence/],
        "Themes and Tokens": [Jidoka.UI.Theme, ~r/^Jidoka\.UI\.Tokens\./],
        Components: [
          Jidoka.UI.Activity,
          Jidoka.UI.Agent,
          Jidoka.UI.Auth,
          Jidoka.UI.Badge,
          Jidoka.UI.Billing,
          Jidoka.UI.Button,
          Jidoka.UI.Chart,
          Jidoka.UI.Chat,
          Jidoka.UI.Collection,
          Jidoka.UI.Command,
          Jidoka.UI.Content,
          Jidoka.UI.Controls,
          Jidoka.UI.Data,
          Jidoka.UI.DatePicker,
          Jidoka.UI.Directory,
          Jidoka.UI.Discussion,
          Jidoka.UI.Evidence,
          Jidoka.UI.Feedback,
          Jidoka.UI.Field,
          Jidoka.UI.Files,
          Jidoka.UI.Icon,
          Jidoka.UI.Inference,
          Jidoka.UI.Layout,
          Jidoka.UI.Marketing,
          Jidoka.UI.Navigation,
          Jidoka.UI.Operations,
          Jidoka.UI.Overlay,
          Jidoka.UI.Oversight,
          Jidoka.UI.RecordDetail,
          Jidoka.UI.RecordEditor,
          Jidoka.UI.Release,
          Jidoka.UI.Review,
          Jidoka.UI.Run,
          Jidoka.UI.Sources,
          Jidoka.UI.Table,
          Jidoka.UI.Upload,
          Jidoka.UI.Workspace,
          Jidoka.UIWeb.Components.Icon
        ],
        "Chelekom Components": [~r/^Jidoka\.UI\.Chelekom\./],
        "Mix Tasks": [~r/^Mix\.Tasks\.JidokaUi/]
      ]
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
        README.md CHANGELOG.md CONTRIBUTING.md CONTRIBUTORS.md THIRD_PARTY.md usage-rules.md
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
      {:zoi, "0.20.1", override: true},
      {:jason, "~> 1.4"},
      {:plumbline, "1.0.0-rc.1", only: plumbline_envs(), runtime: false},
      {:mishka_chelekom, "0.0.10", only: :dev, runtime: false},
      {:tailwind, "~> 0.5", only: [:dev, :test], runtime: false}
    ]
  end
end
