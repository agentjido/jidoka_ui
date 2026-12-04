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
      }
    ]
  end
end
