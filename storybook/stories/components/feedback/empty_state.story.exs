defmodule JidokaUIStorybook.EmptyStateStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Feedback.empty_state/1
  def render_source, do: :function

  def variations do
    [
      %Variation{id: :empty, attributes: %{title: "No cases"}},
      %Variation{id: :inline, attributes: %{title: "No decisions due", variant: "inline"}},
      %Variation{
        id: :filtered,
        attributes: %{
          title: "No cases match",
          description: "Change the filters to see more cases."
        },
        slots: [
          "<:actions><Jidoka.UI.Button.button variant=\"secondary\">Clear filters</Jidoka.UI.Button.button></:actions>"
        ]
      }
    ]
  end
end
