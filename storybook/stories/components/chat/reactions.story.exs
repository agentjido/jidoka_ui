defmodule JidokaUIStorybook.ChatReactionsStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.reactions/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :mixed,
        slots: [
          "<:item emoji=\"👍\" label=\"Thumbs up\" count={3} selected click={JS.dispatch(\"jidoka:preview-react\")}></:item>",
          "<:item emoji=\"🎉\" label=\"Celebrate\" count={1}></:item>"
        ]
      }
    ]
  end
end
