defmodule JidokaUIStorybook.TableStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Table.table/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :regular,
        attributes: %{label: "Release checks"},
        slots: [
          "<thead><tr><th scope=\"col\">Check</th><th scope=\"col\">Result</th></tr></thead>",
          "<tbody><tr><th scope=\"row\">Dependencies</th><td>Current</td></tr><tr><th scope=\"row\">Release notes</th><td>Needs review</td></tr></tbody>"
        ]
      },
      %Variation{
        id: :empty,
        attributes: %{label: "Release checks"},
        slots: [
          "<thead><tr><th scope=\"col\">Check</th><th scope=\"col\">Result</th></tr></thead>",
          "<tbody><tr><td colspan=\"2\">No checks match.</td></tr></tbody>"
        ]
      }
    ]
  end
end
