defmodule JidokaUIStorybook.Content.BarChartStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Compare positive and negative values against the same zero."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Chart.bar_chart
        title="Net changes by source"
        values={[{"SDK", 12}, {"Docs", 7}, {"Templates", -4}]}
      />
    </div>
    """
  end
end
