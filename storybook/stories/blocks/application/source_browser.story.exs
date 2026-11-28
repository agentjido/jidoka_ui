defmodule JidokaUIStorybook.SourceBrowserStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  @reports Enum.map(1..14, fn number ->
             %{
               id: "run-#{number}",
               label: "Build report #{number}",
               kind: "Plain text",
               path: "reports/build-#{number}.txt",
               evidence: "Build #{number} passed the package checks."
             }
           end)
  @nodes [
    %{
      value: "reports",
      label: "Build reports",
      selectable: false,
      children: Enum.map(@reports, &%{value: &1.id, label: &1.label})
    }
  ]

  def doc, do: "Browse a file tree and inspect the selected report in a pane or drawer."

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, reports: @nodes, source: hd(@reports))}

  @impl Phoenix.LiveView
  def handle_event("report", %{"values" => [id]}, socket) do
    {:noreply, assign(socket, source: Enum.find(@reports, &(&1.id == id)))}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-workbench-preview">
      <UI.Sources.browser id="report-browser" nodes={@reports} source={@source} on_select="report">
        <UI.Content.code_block :if={@source} text={@source.evidence} />
      </UI.Sources.browser>
    </div>
    """
  end
end
