defmodule JidokaUIStorybook.ChatRoomStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.room/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :conversation,
        attributes: %{label: "Release review"},
        slots: [
          "<:header><Jidoka.UI.Chat.room_header title=\"Release review\" description=\"2 participants\" /></:header>",
          "<p>One check remains before the release.</p>",
          "<:composer><Jidoka.UI.Button.button variant=\"secondary\">Reply</Jidoka.UI.Button.button></:composer>"
        ]
      }
    ]
  end
end
