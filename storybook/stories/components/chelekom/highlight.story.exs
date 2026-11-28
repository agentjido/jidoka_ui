defmodule JidokaUIStorybook.Chelekom.HighlightStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Highlight, as: Example

  def doc, do: "Mark matching text when an operator searches a log."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <p>
        <Example.highlight text="Release sync timed out after 30 seconds." highlight={["timed out"]} />
      </p>
    </div>
    """
  end
end
