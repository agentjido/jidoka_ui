defmodule JidokaUIStorybook.SelectionSummaryStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Collection.selection_summary/1
  def render_source, do: :function

  def variations do
    [
      %Variation{id: :empty, attributes: %{count: 0}},
      %Variation{id: :one_page, attributes: %{count: 2, visible: 2}},
      %Variation{id: :across_pages, attributes: %{count: 8, visible: 2}}
    ]
  end
end
