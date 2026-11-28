defmodule JidokaUIStorybook.Application.IngestionRunStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Upload.ingestion_run/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{id: :queued, attributes: %{state: "queued", processed: 0, total: 3}},
      %Variation{id: :processing, attributes: %{state: "processing", processed: 1, total: 3}},
      %Variation{
        id: :partial,
        attributes: %{
          state: "partial",
          processed: 3,
          total: 3,
          failed: ["review-owners.csv"],
          source_href: "/storybook/templates/source_ingestion#ingested-sources"
        }
      },
      %Variation{id: :complete, attributes: %{state: "complete", processed: 3, total: 3}}
    ]
  end
end
