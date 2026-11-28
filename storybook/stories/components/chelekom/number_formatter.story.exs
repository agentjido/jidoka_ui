defmodule JidokaUIStorybook.Chelekom.NumberFormatterStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.NumberFormatter, as: Component

  def doc, do: "Group large values and set the number of decimal places."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <p><Component.number_formatter value={12345.67} prefix="$" decimal_scale={2} /></p>
    </div>
    """
  end
end
