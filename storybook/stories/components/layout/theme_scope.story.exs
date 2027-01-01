defmodule JidokaUIStorybook.ThemeScopeStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Theme.scope/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :system,
        attributes: %{mode: "system"},
        slots: [
          "<p>Use the device appearance.</p><Jidoka.UI.Button.button>Review</Jidoka.UI.Button.button>"
        ]
      },
      %Variation{
        id: :ocean_light,
        attributes: %{mode: "light", palette: "ocean"},
        slots: [
          "<p>Ocean in light mode.</p><Jidoka.UI.Button.button>Review</Jidoka.UI.Button.button>"
        ]
      },
      %Variation{
        id: :slate_graphite_dark,
        description: "Slate Graphite with compact text and default spacing.",
        attributes: %{mode: "dark", palette: "slate-graphite", typography: "compact"},
        slots: [
          "<Jidoka.UI.Layout.panel title=\"Review queue\"><p>Three checks are ready.</p><Jidoka.UI.Button.button>Review checks</Jidoka.UI.Button.button></Jidoka.UI.Layout.panel>"
        ]
      },
      %Variation{
        id: :rosewood_dark_compact,
        attributes: %{mode: "dark", palette: "rosewood", density: "compact"},
        slots: [
          "<p>Rosewood in dark mode with compact spacing.</p><Jidoka.UI.Button.button>Review</Jidoka.UI.Button.button>"
        ]
      },
      %Variation{
        id: :plum_dark,
        attributes: %{mode: "dark", palette: "plum"},
        slots: [
          "<p>Plum in dark mode.</p><Jidoka.UI.Button.button>Review</Jidoka.UI.Button.button>"
        ]
      },
      %Variation{
        id: :high_contrast_dark,
        description: "AAA text, 3:1 edges, and 3px focus rings.",
        attributes: %{mode: "dark", palette: "high-contrast"},
        slots: [
          "<p>High contrast in dark mode.</p><Jidoka.UI.Button.button>Review</Jidoka.UI.Button.button> <Jidoka.UI.Badge.badge tone=\"danger\">Blocked</Jidoka.UI.Badge.badge>"
        ]
      },
      %Variation{
        id: :colorblind_light,
        description: "Success is blue and danger is orange. Status shapes stay.",
        attributes: %{mode: "light", palette: "colorblind"},
        slots: [
          "<p><Jidoka.UI.Feedback.status_indicator state=\"current\" /> <Jidoka.UI.Feedback.status_indicator state=\"failed\" label=\"Scan failed\" /></p><Jidoka.UI.Button.button variant=\"danger\">Delete</Jidoka.UI.Button.button>"
        ]
      }
    ]
  end
end
