defmodule JidokaUIStorybook.ChatQueueStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.queue/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :follow_up,
        attributes: %{message: "Compare the latest build with the previous release."},
        slots: [
          "<:actions><Jidoka.UI.Button.button variant=\"quiet\">Edit</Jidoka.UI.Button.button><Jidoka.UI.Button.button variant=\"secondary\">Send now</Jidoka.UI.Button.button></:actions>"
        ]
      }
    ]
  end
end
