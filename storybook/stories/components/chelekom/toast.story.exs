defmodule JidokaUIStorybook.Chelekom.ToastStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Toast, as: Example

  def doc, do: "Show and dismiss a short confirmation."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.toast id="example-toast" duration={0}>
        <:trigger>Show notification</:trigger>
        <:template>Checklist saved.</:template>
      </Example.toast>
    </div>
    """
  end
end
