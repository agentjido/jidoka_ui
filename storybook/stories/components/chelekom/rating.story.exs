defmodule JidokaUIStorybook.Chelekom.RatingStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Rating, as: Component

  def doc, do: "Choose a rating with the pointer or arrow keys."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Component.rating id="example-rating" name="rating" label="Documentation rating" value={3} />
    </div>
    """
  end
end
