defmodule JidokaUIStorybook.ToolbarStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Layout.toolbar/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :actions,
        slots: [
          "<Jidoka.UI.Button.button>Review</Jidoka.UI.Button.button>",
          "<Jidoka.UI.Button.button variant=\"secondary\">Refresh</Jidoka.UI.Button.button>",
          "<Jidoka.UI.Button.button variant=\"quiet\">Close</Jidoka.UI.Button.button>"
        ]
      }
    ]
  end
end
