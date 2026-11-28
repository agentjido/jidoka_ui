defmodule JidokaUIStorybook.Content.DistributionChartStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Show how each category contributes to a total."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Chart.distribution_chart title="Release checks">
        <:segment label="Passed" value={17} tone="success" />
        <:segment label="Needs review" value={4} tone="warning" />
        <:segment label="Failed" value={2} tone="danger" />
      </UI.Chart.distribution_chart>
      <UI.Chart.distribution_chart title="Request share" format_value={fn value -> "#{value}%" end}>
        <:segment label="Completed" value={60} tone="success" />
        <:segment label="Queued" value={30} tone="info" />
        <:segment label="Failed" value={10} tone="danger" />
      </UI.Chart.distribution_chart>
    </div>
    """
  end
end
