defmodule JidokaUIStorybook.Chelekom.CarouselStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.Carousel, as: Component

  def doc, do: "Use the arrow keys or the previous and next controls to change slides."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Component.carousel id="example-carousel" label="Release steps" show_controls show_indicators>
        <:slide label="Prepare">
          <UI.Layout.panel title="Prepare" title_level="h3">
            Collect checks and release notes.
          </UI.Layout.panel>
        </:slide>
        <:slide label="Review">
          <UI.Layout.panel title="Review" title_level="h3">
            Approve the proposed revision.
          </UI.Layout.panel>
        </:slide>
        <:slide label="Publish">
          <UI.Layout.panel title="Publish" title_level="h3">Record the result.</UI.Layout.panel>
        </:slide>
      </Component.carousel>
    </div>
    """
  end
end
