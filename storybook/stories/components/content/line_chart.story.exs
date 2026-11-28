defmodule JidokaUIStorybook.LineChartStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chart.line_chart/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :series,
        attributes: %{
          title: "Repositories scanned",
          value_heading: "Repositories",
          points: [
            {"Monday", 3},
            {"Tuesday", 4},
            {"Wednesday", 5},
            {"Thursday", 4},
            {"Friday", 6}
          ]
        }
      },
      %Variation{
        id: :single_value,
        attributes: %{title: "Repositories scanned", points: [{"Friday", 6}]}
      },
      %Variation{id: :empty, attributes: %{title: "Repositories scanned", points: []}}
    ]
  end
end
