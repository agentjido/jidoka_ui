defmodule JidokaUIStorybook.Marketing.TestimonialStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "A quote with an explicit attribution."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.testimonial name="Release operator" role="Example workflow">
        “I can see which revision I approved.”
      </UI.Marketing.testimonial>
    </div>
    """
  end
end
