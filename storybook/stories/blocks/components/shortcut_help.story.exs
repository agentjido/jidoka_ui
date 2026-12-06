defmodule JidokaUIStorybook.Components.ShortcutHelpStory do
  use PhoenixStorybook.Story, :example

  def doc,
    do:
      "C15. Press ? outside a text field to open the shortcut list. The trigger states the shortcut with `aria-keyshortcuts`."

  @impl Phoenix.LiveView
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-ui" style="padding: 1rem;">
      <Jidoka.UI.Overlay.shortcut_help id="shortcuts">
        <:shortcut keys={["Ctrl", "K"]}>Open the command palette</:shortcut>
        <:shortcut keys={["?"]}>Show shortcuts</:shortcut>
        <:shortcut keys={["J"]} group="Runs">Next run</:shortcut>
        <:shortcut keys={["K"]} group="Runs">Previous run</:shortcut>
        <:shortcut keys={["A"]} group="Approvals">Allow once</:shortcut>
      </Jidoka.UI.Overlay.shortcut_help>
    </div>
    """
  end
end
