defmodule JidokaUIStorybook.Marketing.ComparisonStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "A comparison table with row and column headings."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.comparison caption="Compare plans" columns={["Developer", "Team"]}>
        <:row label="Workspaces" values={["1", "10"]} />
        <:row label="Release history" values={["Local", "Shared"]} />
      </UI.Marketing.comparison>
    </div>
    """
  end
end
