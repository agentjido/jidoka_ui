defmodule JidokaUIStorybook.ChatReceiptStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.receipt/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :sending,
        attributes: %{state: "sending"}
      },
      %Variation{
        id: :sent,
        attributes: %{state: "sent"}
      },
      %Variation{
        id: :delivered,
        attributes: %{state: "delivered"}
      },
      %Variation{
        id: :read,
        attributes: %{state: "read"}
      },
      %Variation{
        id: :failed,
        attributes: %{state: "failed"}
      }
    ]
  end
end
