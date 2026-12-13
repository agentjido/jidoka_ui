defmodule JidokaUIStorybook.Application.RecordPageStory do
  use PhoenixStorybook.Story, :component
  def function, do: &Jidoka.UI.Collection.record_page/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    page = %{
      "label" => "Decisions",
      "previous" => false,
      "next" => true,
      "rows" => [%{"id" => "first", "title" => "Select a supplier", "detail" => "Open"}]
    }

    [
      %Variation{
        id: :browse,
        attributes: %{
          id: "record-page",
          page: page,
          on_edit: "edit",
          on_previous: "previous",
          on_next: "next"
        }
      },
      %Variation{
        id: :empty,
        attributes: %{id: "empty-page", page: %{page | "rows" => [], "next" => false}}
      }
    ]
  end
end
