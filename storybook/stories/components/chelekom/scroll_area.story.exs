defmodule JidokaUIStorybook.Chelekom.ScrollAreaStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.ScrollArea, as: Example

  def doc, do: "Scroll through a fixed-height evidence well."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.scroll_area id="example-scroll" style="height: 9rem" aria-label="Recent checks">
        <ol>
          <li :for={index <- 1..14}>Check {index} complete</li>
        </ol>
      </Example.scroll_area>
    </div>
    """
  end
end
