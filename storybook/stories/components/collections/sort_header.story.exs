defmodule JidokaUIStorybook.SortHeaderStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Table.sort_header/1
  def render_source, do: :function

  def template do
    """
    <table class="jidoka-table">
      <thead><tr><.psb-variation /></tr></thead>
      <tbody><tr><td>Review package update</td></tr></tbody>
    </table>
    """
  end

  def variations do
    [
      %Variation{
        id: :ascending,
        attributes: %{
          direction: "ascending",
          on_sort: {:eval, ~s|Phoenix.LiveView.JS.dispatch("jidoka:preview-sort")|},
          sort_key: "title"
        },
        slots: ["Case"]
      },
      %Variation{id: :plain, slots: ["Case"]}
    ]
  end
end
