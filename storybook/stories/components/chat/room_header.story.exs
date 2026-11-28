defmodule JidokaUIStorybook.ChatRoomHeaderStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.room_header/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :with_actions,
        attributes: %{title: "Release review", description: "2 participants"},
        slots: [
          "<:identity><Jidoka.UI.Data.avatar initials=\"RR\" /></:identity>",
          "<:actions><Jidoka.UI.Button.button variant=\"quiet\">Room settings</Jidoka.UI.Button.button></:actions>"
        ]
      }
    ]
  end
end
