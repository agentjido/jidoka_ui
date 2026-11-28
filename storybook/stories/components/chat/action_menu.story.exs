defmodule JidokaUIStorybook.ChatActionMenuStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.action_menu/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :message_actions,
        attributes: %{label: "Message actions"},
        slots: [
          "<:item label=\"Copy link\" click={JS.dispatch(\"jidoka:preview-copy\")}></:item>",
          "<:item label=\"Delete\" click={JS.dispatch(\"jidoka:preview-delete\")} danger></:item>"
        ]
      },
      %Variation{
        id: :disabled,
        attributes: %{label: "Message actions", disabled: true}
      }
    ]
  end
end
