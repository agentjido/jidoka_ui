defmodule JidokaUIStorybook.StageProgressStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Activity.stage_progress/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :in_progress,
        slots: [
          "<:stage label=\"Collect metadata\" state=\"complete\" />",
          "<:stage label=\"Scan dependencies\" state=\"running\" current />",
          "<:stage label=\"Compare findings\" state=\"unknown\" />"
        ]
      }
    ]
  end
end
