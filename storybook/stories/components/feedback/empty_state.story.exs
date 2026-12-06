defmodule JidokaUIStorybook.EmptyStateStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Feedback.empty_state/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :empty,
        description: "First run: name the event that fills the list.",
        attributes: %{
          title: "No cases yet",
          description:
            "A case opens when an agent flags a release for review. Set up a watch to start."
        },
        slots: [
          "<:visual><svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.75\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M3 13h5l1.5 2.5h5L16 13h5\"/><path d=\"M5.5 5h13L21 13v6H3v-6Z\"/></svg></:visual>",
          "<:actions><Jidoka.UI.Button.button>Set up a watch</Jidoka.UI.Button.button><Jidoka.UI.Navigation.link href=\"#\">How cases work</Jidoka.UI.Navigation.link></:actions>"
        ]
      },
      %Variation{id: :inline, attributes: %{title: "No decisions due", variant: "inline"}},
      %Variation{
        id: :filtered,
        description: "Filtered: name the filters and how many items they hide.",
        attributes: %{
          title: "No cases match these filters",
          description: "Blocked, last 7 days. 12 cases are hidden by these filters."
        },
        slots: [
          "<:visual><svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.75\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M3 5h18l-7 8v6l-4-2v-4Z\"/></svg></:visual>",
          "<:actions><Jidoka.UI.Button.button variant=\"secondary\">Clear filters</Jidoka.UI.Button.button></:actions>"
        ]
      }
    ]
  end
end
