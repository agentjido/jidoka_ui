defmodule JidokaUIStorybook.Foundations.DataVisualizationStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc,
    do:
      "F10. Categorical, sequential, and diverging colors. Adjacent categories stay distinct with protanopia, deuteranopia, and tritanopia."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-component-preview">
      <UI.Chart.distribution_chart title="Tokens by agent">
        <:segment label="Planner" value={42} series={1} />
        <:segment label="Researcher" value={31} series={2} />
        <:segment label="Writer" value={18} series={3} />
        <:segment label="Reviewer" value={9} series={4} />
      </UI.Chart.distribution_chart>
      <UI.Chart.line_chart
        title="Cost per day"
        series={2}
        points={[{"Mon", 4}, {"Tue", 7}, {"Wed", 5}, {"Thu", 9}]}
      />
      <ul class="jidoka-token-scale">
        <li :for={
          {label, prefix, count} <- [
            {"Categorical", "cat", 8},
            {"Sequential", "seq", 5},
            {"Diverging", "div", 5}
          ]
        }>
          <span class="jidoka-caption">{label}</span>
          <span
            :for={n <- 1..count}
            class="jidoka-token-swatch"
            style={"background: var(--jidoka-data-#{prefix}-#{n})"}
            aria-hidden="true"
          ></span>
        </li>
      </ul>
    </div>
    """
  end
end
