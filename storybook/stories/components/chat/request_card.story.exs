defmodule JidokaUIStorybook.ChatRequestCardStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.request_card/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :permission,
        attributes: %{
          title: "Publish release notes?",
          kind: "permission",
          status: "Needs approval",
          tone: "warning"
        },
        slots: [
          "<p>Review the notes before sending them to subscribers.</p>",
          "<:actions><Jidoka.UI.Button.button>Approve</Jidoka.UI.Button.button><Jidoka.UI.Button.button variant=\"secondary\">Decline</Jidoka.UI.Button.button></:actions>"
        ]
      },
      %Variation{
        id: :result,
        attributes: %{title: "Release checks complete", status: "Passed", tone: "success"},
        slots: ["<p>All required checks passed.</p>"]
      }
    ]
  end
end
