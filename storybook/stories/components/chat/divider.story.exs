defmodule JidokaUIStorybook.ChatDividerStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.divider/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :date,
        attributes: %{label: "Today"}
      },
      %Variation{
        id: :unread,
        attributes: %{label: "Unread messages", unread: true}
      }
    ]
  end
end
