defmodule JidokaUIStorybook.Chelekom.CountdownStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Countdown, as: Component

  def doc, do: "Shows time remaining. By default, the timer does not announce each tick."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <p>Review slot ends in</p>
      <Component.countdown
        id="example-countdown"
        seconds={367}
        units={~w(minutes seconds)}
        show_labels
      />
    </div>
    """
  end
end
