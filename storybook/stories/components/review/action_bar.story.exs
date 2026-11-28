defmodule JidokaUIStorybook.ActionBarStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Review.action_bar/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :available,
        slots: [
          "<Jidoka.UI.Button.button variant=\"secondary\">Cancel</Jidoka.UI.Button.button>",
          "<Jidoka.UI.Button.button>Record decision</Jidoka.UI.Button.button>"
        ]
      },
      %Variation{
        id: :blocked,
        attributes: %{message: "Refresh the source before recording a decision."},
        slots: ["<Jidoka.UI.Button.button disabled>Record decision</Jidoka.UI.Button.button>"]
      }
    ]
  end
end
