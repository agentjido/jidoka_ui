defmodule JidokaUIStorybook.ActionOverlaysStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.{Button, Field, Layout, Navigation}
  alias Jidoka.UI.Chelekom.{Dialog, Drawer, Menu}

  def doc,
    do: "Use a dialog for an edit, a drawer for details, and a popover for related actions."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       dialog_open: false,
       note: nil,
       form: to_form(%{"body" => ""}, as: :note),
       notice: nil
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("edit-note-open", %{"open" => open}, socket) when is_boolean(open) do
    socket =
      if open do
        assign(socket, :form, to_form(%{"body" => socket.assigns.note || ""}, as: :note))
      else
        socket
      end

    {:noreply, assign(socket, :dialog_open, open)}
  end

  def handle_event("save-note", %{"note" => %{"body" => body}}, socket) do
    if String.trim(body) == "" do
      form =
        to_form(%{"body" => body},
          as: :note,
          errors: [body: {"Enter a note.", []}],
          action: :validate
        )

      {:noreply, assign(socket, :form, form)}
    else
      {:noreply,
       assign(socket, note: String.trim(body), dialog_open: false, notice: "Note saved.")}
    end
  end

  def handle_event("show-history", _, socket),
    do: {:noreply, assign(socket, :notice, "History opened.")}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-stack" id="sample-action-overlays">
      <Layout.panel title="Run evidence">
        <Layout.toolbar class="jidoka-actions">
          <Dialog.dialog
            id="sample-note-dialog"
            open={@dialog_open}
            on_open_change="edit-note-open"
            trigger_class="jidoka-button"
            initial_focus="#sample-note-body"
            class="jidoka-chat-panel"
            data-side="center"
          >
            <:trigger>
              <strong :if={@note}>Edit saved note</strong><span :if={!@note}>Add note</span>
            </:trigger>
            <:title>Run note</:title>
            <:description>Explain what the reviewer should check.</:description>
            <.form for={@form} id="sample-note-form" phx-submit="save-note" class="jidoka-stack">
              <Field.input
                id="sample-note-body"
                field={@form[:body]}
                type="textarea"
                label="Note"
                rows="3"
              />
              <div class="jidoka-actions">
                <Button.button variant="secondary" data-close>Cancel</Button.button>
                <Button.button type="submit">Save note</Button.button>
              </div>
            </.form>
          </Dialog.dialog>

          <Drawer.drawer id="sample-evidence-drawer" trigger_class="jidoka-button" swipe={false}>
            <:trigger>Inspect evidence</:trigger>
            <:title>Run evidence</:title>
            <:description>The release job saved the check results.</:description>
            <p>Two checks passed. The upgrade check needs review.</p>
            <:close>
              <Button.button variant="secondary" data-close>Close evidence</Button.button>
            </:close>
          </Drawer.drawer>

          <Navigation.popover id="sample-run-popover" title="Run details">
            <:trigger>Show run details</:trigger>
            <p>Run 381 is ready for manual verification.</p>
            <Menu.menu id="sample-popover-menu" trigger_class="jidoka-button">
              <:trigger>Run tools</:trigger>
              <Menu.menu_item phx-click="show-history">Show history</Menu.menu_item>
            </Menu.menu>
          </Navigation.popover>
        </Layout.toolbar>
        <p :if={@note} class="jidoka-summary-text">{@note}</p>
      </Layout.panel>
      <p role="status" class="jidoka-summary-text">{@notice}</p>
    </div>
    """
  end
end
