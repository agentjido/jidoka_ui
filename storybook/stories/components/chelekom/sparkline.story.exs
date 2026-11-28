defmodule JidokaUIStorybook.Chelekom.SparklineStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Sparkline, as: Example

  def doc, do: "Show a compact trend with a text summary."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <figure>
        <figcaption>Runs completed this week</figcaption>
        <Example.sparkline
          values={[2, 4, 3, 6, 5, 7, 9]}
          color="currentColor"
          aria_label="Runs increased from 2 to 9 this week"
        />
      </figure>
    </div>
    """
  end
end
