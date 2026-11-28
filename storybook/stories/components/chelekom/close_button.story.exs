defmodule JidokaUIStorybook.Chelekom.CloseButtonStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.CloseButton, as: Example

  def doc, do: "Dismiss a notice with a named icon button."

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, :open, true)}
  @impl Phoenix.LiveView
  def handle_event("dismiss", _, socket), do: {:noreply, assign(socket, :open, false)}
  def handle_event("show", _, socket), do: {:noreply, assign(socket, :open, true)}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <div :if={@open} class="jidoka-actions">
        <span>All checks complete.</span>
        <Example.close_button label="Dismiss notice" phx-click="dismiss" />
      </div>
      <button :if={!@open} type="button" class="jidoka-button" phx-click="show">Show notice</button>
    </div>
    """
  end
end
