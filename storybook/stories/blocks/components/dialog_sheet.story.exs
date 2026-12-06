defmodule JidokaUIStorybook.Components.DialogSheetStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Overlay

  def doc,
    do:
      "C10. Four dialog sizes, a full-height side sheet for inspectors, and a destructive confirm that needs the exact target name."

  @impl Phoenix.LiveView
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-ui" style="display: flex; gap: 0.5rem; padding: 1rem;">
      <Overlay.dialog id="rename-dialog" size="small">
        <:trigger>Rename</:trigger>
        <:title>Rename agent</:title>
        <p>Short dialogs hold one task.</p>
        <:footer>
          <button type="button" class="jidoka-button" data-variant="secondary" data-close>Cancel</button>
        </:footer>
      </Overlay.dialog>
      <Overlay.sheet id="run-inspector">
        <:trigger>Inspect run</:trigger>
        <:title>Run 42</:title>
        <p>Inputs, outputs, and the trace go here.</p>
      </Overlay.sheet>
      <Overlay.confirm_dialog
        id="delete-agent"
        target="release-bot"
        action="Delete agent"
        effect="This deletes the agent, its memory, and its schedules. You cannot undo this."
        on_confirm="delete_agent"
      >
        <:trigger>Delete agent</:trigger>
      </Overlay.confirm_dialog>
    </div>
    """
  end
end
