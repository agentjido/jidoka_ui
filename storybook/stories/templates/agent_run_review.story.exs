defmodule JidokaUIStorybook.AgentRunReviewStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.{Meter, Sparkline, Stepper}
  alias JidokaUIStorybook.Demo.Approval

  @started ~U[2026-11-27 14:32:00Z]
  @action %{
    id: "publish-checklist",
    revision: 1,
    target: "Release checklist",
    source: "Release desk",
    permission: "release.publish",
    effect: "Publish the checklist to the release desk."
  }

  def doc,
    do: "Review the exact action scope and handle revision, permission, or execution changes."

  def extra_sources, do: ["../../lib/demo/approval.ex"]

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       action: @action,
       started_at: @started,
       open: false,
       reviewed: nil,
       allowed?: true,
       fail_next: false,
       state: :ready
     )}
  end

  @impl Phoenix.LiveView
  def handle_event(
        "dialog",
        %{"open" => true},
        %{assigns: %{allowed?: true, state: state}} = socket
      )
      when state in [:ready, :stale, :retry] do
    {:noreply, assign(socket, open: true, reviewed: socket.assigns.action)}
  end

  def handle_event("dialog", %{"open" => false}, socket) do
    state = if socket.assigns.allowed?, do: socket.assigns.state, else: :forbidden
    {:noreply, assign(socket, open: false, reviewed: nil, state: state)}
  end

  def handle_event("new-revision", _, %{assigns: %{open: true}} = socket) do
    {:noreply,
     update(socket, :action, &Map.update!(&1, :revision, fn revision -> revision + 1 end))}
  end

  def handle_event("revoke-permission", _, %{assigns: %{open: true}} = socket),
    do: {:noreply, assign(socket, allowed?: false)}

  def handle_event("restore-permission", _, %{assigns: %{state: :forbidden}} = socket),
    do: {:noreply, assign(socket, allowed?: true, state: :retry)}

  def handle_event(
        "approve",
        params,
        %{assigns: %{open: true, reviewed: %{} = reviewed} = state} = socket
      ) do
    outcome = if state.fail_next, do: :failed, else: :complete
    result = Approval.confirm(state.action, reviewed, params, state.allowed?, outcome)

    {:noreply,
     assign(socket,
       open: false,
       reviewed: nil,
       state: result,
       fail_next: state.fail_next && result != :failed
     )}
  end

  def handle_event("simulate-failure", _, socket), do: {:noreply, assign(socket, fail_next: true)}

  def handle_event("retry", _, %{assigns: %{state: :failed}} = socket),
    do: {:noreply, assign(socket, state: :retry)}

  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview queue-preview jidoka-stack">
      <UI.Layout.page_header
        title="Agent run review"
        description="Approve a revision of the release checklist."
      />
      <UI.Layout.split rail_label="Run evidence">
        <UI.Review.approval_panel
          id="publish-checklist"
          title="Release approval"
          dialog_title="Publish checklist?"
          action={@action}
          reviewed={@reviewed}
          open={@open}
          available={@allowed? && @state not in [:complete, :failed]}
          result={result(@state, @fail_next)}
          on_open_change="dialog"
          on_confirm="approve"
        >
          <:evidence>
            <UI.Review.revision_summary
              id="release-revision"
              revision={@action.revision}
              description="The checklist records approved artifacts for the release."
              comparison={comparison(@action.revision)}
            />
          </:evidence>
          <:actions>
            <UI.Button.button
              :if={@state in [:ready, :stale, :retry] && !@fail_next}
              variant="secondary"
              phx-click="simulate-failure"
            >
              Simulate run failure
            </UI.Button.button>
          </:actions>
          <:dialog_actions>
            <UI.Button.button variant="secondary" phx-click="new-revision">Simulate new revision</UI.Button.button>
            <UI.Button.button variant="secondary" phx-click="revoke-permission" disabled={!@allowed?}>
              Simulate permission change
            </UI.Button.button>
          </:dialog_actions>
          <:recovery>
            <UI.Button.button :if={@state == :failed} phx-click="retry" variant="secondary">Retry</UI.Button.button>
            <UI.Button.button
              :if={@state == :forbidden}
              phx-click="restore-permission"
              variant="secondary"
            >
              Restore permission
            </UI.Button.button>
          </:recovery>
        </UI.Review.approval_panel>
        <:rail>
          <UI.Review.run_summary
            id="release-run-summary"
            title="Publish checklist"
            run_id="release-42"
            state={run_status(@state)}
            started_at={@started_at}
            surface="well"
          >
            <Stepper.stepper
              id="release-stages"
              label="Run stages"
              active={if @state == :complete, do: 2, else: 1}
            >
              <:step label="Gather" description="Evidence collected" />
              <:step label="Review" description="Review the action scope" />
              <:step
                label="Publish"
                description={
                  if @state == :complete, do: "Checklist published", else: "Awaiting decision"
                }
              />
            </Stepper.stepper>
          </UI.Review.run_summary>
          <UI.Review.evidence_panel title="Release check" class="jidoka-stack">
            <p>Two checks passed for revision {@action.revision}.</p>
            <UI.Data.record_list aria-label="Tool calls">
              <UI.Review.tool_call_row
                id="read-artifacts"
                tool="list_artifacts"
                at={@started_at}
                duration="84 ms"
                state="complete"
              />
              <UI.Review.tool_call_row
                id="verify-checklist"
                tool="verify_checklist"
                at={DateTime.add(@started_at, 2)}
                duration="160 ms"
                state="complete"
              />
            </UI.Data.record_list>
            <Meter.meter
              id="review-quota"
              label="Daily quota"
              value={68}
              max={100}
              value_text="68 of 100 requests"
              show_value
            />
            <figure>
              <figcaption>Runs completed this week</figcaption>
              <Sparkline.sparkline
                values={[2, 4, 3, 6, 5, 7, 9]}
                aria_label="Runs increased from 2 to 9 this week"
                color="currentColor"
              />
            </figure>
          </UI.Review.evidence_panel>
        </:rail>
      </UI.Layout.split>
    </div>
    """
  end

  defp comparison(revision) do
    %{
      label: "Compare checklist revisions #{revision - 1} and #{revision}",
      text:
        "@@ release/checklist.txt @@\n- checklist revision #{revision - 1}\n+ checklist revision #{revision}"
    }
  end

  defp result(:complete, _),
    do: %{tone: "success", message: "Approval recorded. Checklist published."}

  defp result(state, true) when state in [:ready, :retry],
    do: %{tone: "info", message: "The next approval will simulate a failure."}

  defp result(state, _), do: Approval.result(state)

  defp run_status(:complete), do: "complete"
  defp run_status(:failed), do: "failed"
  defp run_status(state) when state in [:stale, :forbidden], do: "warning"
  defp run_status(_), do: "ready"
end
