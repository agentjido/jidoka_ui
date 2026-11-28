defmodule JidokaUIStorybook.PaginationStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Navigation.pagination/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :first_page,
        attributes: %{
          page: 1,
          total: 4,
          href: {:eval, "fn _page -> \"/storybook/templates/cases_workbench\" end"}
        }
      },
      %Variation{
        id: :many_pages,
        attributes: %{
          page: 7,
          total: 16,
          edges: true,
          href: {:eval, "fn _page -> \"/storybook/templates/cases_workbench\" end"}
        }
      },
      %Variation{id: :disabled, attributes: %{page: 2, total: 4, disabled: true}}
    ]
  end
end
