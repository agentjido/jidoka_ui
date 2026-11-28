defmodule JidokaUIStorybook.BulkActionBarStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Collection.bulk_action_bar/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :no_selection,
        attributes: %{count: 0},
        slots: ["<Jidoka.UI.Button.button disabled>Review selected</Jidoka.UI.Button.button>"]
      },
      %Variation{
        id: :active_selection,
        attributes: %{count: 3, visible: 2},
        slots: [
          "<Jidoka.UI.Button.button variant=\"quiet\">Clear selection</Jidoka.UI.Button.button>",
          "<Jidoka.UI.Button.button>Review selected</Jidoka.UI.Button.button>"
        ]
      }
    ]
  end
end
