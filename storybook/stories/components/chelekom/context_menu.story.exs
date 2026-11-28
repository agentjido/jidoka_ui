defmodule JidokaUIStorybook.Chelekom.ContextMenuStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.ContextMenu, as: Example

  def doc, do: "Open record actions with right-click or Shift+F10."

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, :message, nil)}

  @impl Phoenix.LiveView
  def handle_event("inspect", _, socket),
    do: {:noreply, assign(socket, :message, "Checklist opened.")}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.context_menu id="example-context">
        <:trigger><span tabindex="0" aria-keyshortcuts="Shift+F10">Release checklist</span></:trigger>
        <Example.context_menu_item phx-click="inspect">Inspect checklist</Example.context_menu_item>
      </Example.context_menu>
      <button type="button" class="jidoka-button" phx-click="inspect">Inspect checklist</button>
      <p role="status">{@message}</p>
    </div>
    """
  end
end
