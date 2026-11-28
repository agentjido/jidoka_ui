defmodule JidokaUIStorybook.ChatThreadLinkStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.thread_link/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :one_reply,
        attributes: %{count: 1, click: {:eval, ~s|JS.dispatch("jidoka:preview-thread")|}}
      },
      %Variation{
        id: :several_replies,
        attributes: %{
          count: 4,
          description: "Latest reply at 09:14",
          click: {:eval, ~s|JS.dispatch("jidoka:preview-thread")|}
        }
      }
    ]
  end
end
