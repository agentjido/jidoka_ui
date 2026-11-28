defmodule JidokaUIStorybook.Chelekom.OverflowListStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.OverflowList, as: Example

  def doc, do: "Show the count of filters that do not fit."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.overflow_list id="example-overflow" style="inline-size: min(100%, 17rem)">
        <:item><span class="jidoka-pill">Ready</span></:item>
        <:item><span class="jidoka-pill">Requires review</span></:item>
        <:item><span class="jidoka-pill">Deployment west</span></:item>
        <:item><span class="jidoka-pill">This week</span></:item>
      </Example.overflow_list>
    </div>
    """
  end
end
