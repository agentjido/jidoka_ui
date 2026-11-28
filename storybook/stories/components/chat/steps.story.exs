defmodule JidokaUIStorybook.ChatStepsStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.steps/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :in_progress,
        slots: [
          "<:step title=\"Read the release notes\" state=\"complete\" status=\"Complete\"><span>Found one item to confirm.</span></:step>",
          "<:step title=\"Check the build result\" state=\"running\" status=\"Running\"><span>Waiting for CI.</span></:step>"
        ]
      }
    ]
  end
end
