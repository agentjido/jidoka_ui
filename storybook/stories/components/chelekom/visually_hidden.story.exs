defmodule JidokaUIStorybook.Chelekom.VisuallyHiddenStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.VisuallyHidden, as: Component

  def doc, do: "Supply an accessible label for a symbol-only action."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Button.button variant="secondary">
        <span aria-hidden="true">+</span>
        <Component.visually_hidden>Add a release</Component.visually_hidden>
      </UI.Button.button>
    </div>
    """
  end
end
