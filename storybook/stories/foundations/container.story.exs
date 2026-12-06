defmodule JidokaUIStorybook.Foundations.ContainerStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc,
    do:
      "F7. The same block in a 24rem chat panel and a 48rem page. The container sets the layout, not the viewport."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-component-preview jidoka-container-demo">
      <UI.Layout.container :for={width <- ["24rem", "48rem"]} style={"inline-size: #{width}"}>
        <UI.Data.facts>
          <:item label="Agent">Release checker</:item>
          <:item label="Model">Sonnet</:item>
          <:item label="Last run">09:42</:item>
        </UI.Data.facts>
        <p data-jidoka-narrow="only" class="jidoka-caption">Narrow layout: {width}</p>
        <p data-jidoka-narrow="hide" class="jidoka-caption">Wide layout: {width}</p>
      </UI.Layout.container>
    </div>
    """
  end
end
