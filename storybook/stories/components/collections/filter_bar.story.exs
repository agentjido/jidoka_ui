defmodule JidokaUIStorybook.FilterBarStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Collection.filter_bar/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :inline_search,
        attributes: %{label: "Search cases", surface: "inline"},
        slots: [
          "<Jidoka.UI.Field.input id=\"inline-query\" name=\"query\" label=\"Search cases\" type=\"search\" />",
          "<Jidoka.UI.Field.input id=\"inline-repository\" name=\"repository\" label=\"Repository\" type=\"select\" options={[\"All repositories\"]} />"
        ]
      },
      %Variation{
        id: :search_and_status,
        attributes: %{label: "Case filters"},
        slots: [
          "<Jidoka.UI.Field.input id=\"filter-query\" name=\"query\" label=\"Search cases\" type=\"search\" />",
          "<Jidoka.UI.Field.input id=\"filter-status\" name=\"state\" label=\"Evidence status\" type=\"select\" options={[{\"All statuses\", \"\"}, {\"Current\", \"current\"}]} />",
          "<:actions><Jidoka.UI.Button.button variant=\"quiet\">Clear</Jidoka.UI.Button.button></:actions>"
        ]
      }
    ]
  end
end
