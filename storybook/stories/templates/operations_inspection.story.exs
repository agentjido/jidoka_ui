defmodule JidokaUIStorybook.OperationsInspectionStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  @started_at ~U[2026-11-27 15:42:00Z]
  @artifact %{
    name: "upgrade-check.txt",
    type: "Plain text",
    size: "62 bytes",
    text: "upgrade_check: passed\nfrom_version: 0.1.0\nto_version: 0.1.1",
    revision: "r2",
    description: "Revision r2 records the upgrade result.",
    comparison: %{
      label: "Upgrade result change",
      text: "- upgrade_check: pending\n+ upgrade_check: passed"
    }
  }

  def doc, do: "Inspect bounded run logs and file evidence with host-supplied sample data."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    rows =
      for id <- 1..30 do
        level = if rem(id, 5) == 0, do: "Warning", else: "Info"
        row(id, "#{level}: Checked repository #{id}")
      end

    {:ok,
     assign(socket,
       rows: rows,
       next_id: 31,
       log_state: "ready",
       following: true,
       search: to_form(%{"query" => ""}, as: :log),
       artifact: @artifact,
       artifact_state: "ready",
       artifact_request: nil
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("log-follow", %{"following" => following}, socket)
      when following in ["true", "false"],
      do: {:noreply, assign(socket, :following, following == "true")}

  def handle_event("log-search", %{"log" => %{"query" => query}}, socket),
    do: {:noreply, assign(socket, :search, to_form(%{"query" => query}, as: :log))}

  def handle_event("append-log", _, socket) do
    id = socket.assigns.next_id
    rows = Enum.take(socket.assigns.rows ++ [row(id, "Info: Received check result #{id}")], -60)
    {:noreply, assign(socket, rows: rows, next_id: id + 1)}
  end

  def handle_event("log-unavailable", _, socket),
    do: {:noreply, assign(socket, :log_state, "error")}

  def handle_event("log-retry", _, socket),
    do: {:noreply, assign(socket, :log_state, "ready")}

  def handle_event("artifact-clear", _, socket),
    do: {:noreply, assign(socket, artifact: nil, artifact_state: "ready", artifact_request: nil)}

  def handle_event("artifact-unavailable", _, socket),
    do:
      {:noreply,
       assign(socket, artifact: @artifact, artifact_state: "error", artifact_request: nil)}

  def handle_event("artifact-load", _, socket) do
    request = make_ref()
    Process.send_after(self(), {:artifact_loaded, request}, 650)
    {:noreply, assign(socket, artifact_state: "loading", artifact_request: request)}
  end

  @impl Phoenix.LiveView
  def handle_info({:artifact_loaded, request}, %{assigns: %{artifact_request: request}} = socket),
    do:
      {:noreply,
       assign(socket, artifact: @artifact, artifact_state: "ready", artifact_request: nil)}

  def handle_info({:artifact_loaded, _}, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <section class="jidoka-preview jidoka-stack" id="operations-inspection">
      <UI.Layout.page_header
        title="Operations inspection"
        description="Read the run log and check the upgrade evidence."
      />
      <UI.Layout.toolbar class="jidoka-actions" role="group" aria-label="Sample controls">
        <UI.Button.button variant="secondary" phx-click="append-log">Add log line</UI.Button.button>
        <UI.Button.button variant="quiet" phx-click="log-unavailable">Simulate log failure</UI.Button.button>
        <UI.Button.button variant="quiet" phx-click="artifact-clear">Clear artifact</UI.Button.button>
        <UI.Button.button variant="quiet" phx-click="artifact-unavailable">Simulate unavailable file</UI.Button.button>
        <UI.Button.button variant="secondary" phx-click="artifact-load">Load sample artifact</UI.Button.button>
      </UI.Layout.toolbar>
      <UI.Activity.log_viewer
        id="operation-log"
        rows={@rows}
        max_rows={24}
        query={@search[:query].value}
        state={@log_state}
        message={if @log_state == "error", do: "The log source did not respond."}
        following={@following}
        on_follow_change="log-follow"
      >
        <:search>
          <.form
            for={@search}
            id="operation-log-search"
            phx-change="log-search"
            phx-submit="log-search"
          >
            <UI.Field.input field={@search[:query]} type="search" label="Filter log lines" />
          </.form>
        </:search>
        <:recovery :if={@log_state == "error"}>
          <UI.Button.button variant="secondary" phx-click="log-retry">Retry run log</UI.Button.button>
        </:recovery>
      </UI.Activity.log_viewer>
      <UI.Review.artifact_inspector
        id="operation-artifact"
        artifact={@artifact}
        state={@artifact_state}
        message={if @artifact_state == "error", do: "The sample file could not be loaded."}
      >
        <:recovery :if={@artifact_state == "error"}>
          <UI.Button.button variant="secondary" phx-click="artifact-load">Retry artifact</UI.Button.button>
        </:recovery>
      </UI.Review.artifact_inspector>
    </section>
    """
  end

  defp row(id, text), do: %{id: id, at: DateTime.add(@started_at, id, :minute), text: text}
end
