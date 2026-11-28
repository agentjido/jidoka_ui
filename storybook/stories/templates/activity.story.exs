defmodule JidokaUIStorybook.ActivityStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Review a run, its progress, audit history, and a failed state with retry."

  @impl Phoenix.LiveView
  def mount(_params, _session, socket), do: {:ok, assign(socket, :load_state, "error")}

  @impl Phoenix.LiveView
  def handle_event("retry", _params, socket), do: {:noreply, assign(socket, :load_state, "ready")}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <section class="jidoka-preview queue-preview jidoka-stack">
      <UI.Layout.page_header title="Activity" description="Package audit and maintenance history." />
      <UI.Layout.split rail_label="Audit history">
        <UI.Activity.run_summary
          id="sample-audit"
          title="Package audit"
          status="running"
          description="Two of four repositories have been scanned."
          progress_label="Repositories scanned"
          value={2}
          max={4}
        >
          <UI.Activity.stage_progress>
            <:stage label="Collect package metadata" state="complete" />
            <:stage label="Scan dependencies" state="running" current />
            <:stage label="Compare findings" state="unknown" />
          </UI.Activity.stage_progress>
        </UI.Activity.run_summary>
        <UI.Feedback.workspace_state
          id="sample-run-log"
          state={@load_state}
          title="Could not load the run log"
          description="The log source returned an error."
        >
          <:actions>
            <UI.Button.button variant="secondary" phx-click="retry">Retry</UI.Button.button>
          </:actions>
          <UI.Content.code_block text="[09:12] Found 4 repositories\n[09:13] Scan in progress" />
        </UI.Feedback.workspace_state>
        <:rail>
          <UI.Layout.panel title="History" surface="well">
            <UI.Activity.timeline>
              <UI.Activity.audit_event
                title="Started package audit"
                actor="Release agent"
                time="09:12"
                datetime="09:12"
              >
                <:status><UI.Feedback.status_indicator state="running" /></:status>
              </UI.Activity.audit_event>
              <UI.Activity.audit_event
                title="Saved package inventory"
                actor="Maintainability job"
                time="08:53"
                datetime="08:53"
              >
                <:status><UI.Feedback.status_indicator state="complete" /></:status>
                Inventory contains 4 repositories.
              </UI.Activity.audit_event>
              <UI.Activity.audit_event title="Repository scan timed out" time="08:27" datetime="08:27">
                <:status><UI.Feedback.status_indicator state="incomplete" /></:status>
                Last known results remain available.
              </UI.Activity.audit_event>
            </UI.Activity.timeline>
          </UI.Layout.panel>
        </:rail>
      </UI.Layout.split>
    </section>
    """
  end
end
