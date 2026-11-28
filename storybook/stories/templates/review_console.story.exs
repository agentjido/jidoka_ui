defmodule JidokaUIStorybook.ReviewConsoleStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias JidokaUIStorybook.Demo.Approval

  def doc, do: "Review queue, evidence rail, and approval preview. This example uses sample data."

  @action %{
    id: "re-run-ci",
    revision: "42.1",
    target: "Workflow run 42, attempt 1",
    source: "Failed run on the default branch",
    permission: "Actions write",
    effect: "Re-run failed jobs"
  }

  @cases [
    %{
      id: "ci",
      title: "Review failing CI checks",
      repo: "example/tooling",
      state: "Needs review",
      tone: "warning"
    },
    %{
      id: "release",
      title: "Check the release notes",
      repo: "example/runner",
      state: "Current",
      tone: "success"
    }
  ]

  def extra_sources, do: ["../../lib/demo/approval.ex"]

  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       cases: @cases,
       action: @action,
       reviewed: nil,
       preview?: false,
       state: :ready,
       evidence_refreshes: 0
     )}
  end

  @impl Phoenix.LiveView
  def handle_event(
        "approval-open-change",
        %{"open" => true},
        %{assigns: %{state: state}} = socket
      )
      when state in [:ready, :stale],
      do: {:noreply, assign(socket, preview?: true, reviewed: socket.assigns.action)}

  def handle_event("approval-open-change", %{"open" => false}, socket),
    do: {:noreply, assign(socket, preview?: false, reviewed: nil)}

  def handle_event(
        "queue",
        params,
        %{assigns: %{preview?: true, reviewed: %{} = reviewed} = state} = socket
      ) do
    result = Approval.confirm(state.action, reviewed, params, true, :complete)
    {:noreply, assign(socket, preview?: false, reviewed: nil, state: result)}
  end

  def handle_event("refresh-evidence", _, socket) do
    {:noreply, update(socket, :evidence_refreshes, &(&1 + 1))}
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <UI.Layout.shell id="review-example" header_tone="contrast">
      <:brand><strong>Maintenance desk</strong></:brand>
      <:navigation>
        <UI.Navigation.nav label="Main navigation">
          <:item>
            <UI.Navigation.link href="#review-example" variant="nav" current>Review</UI.Navigation.link>
          </:item>
          <:item>
            <UI.Navigation.link href="/storybook/templates/cases_workbench" variant="nav">Cases</UI.Navigation.link>
          </:item>
        </UI.Navigation.nav>
      </:navigation>
      <:actions>
        <UI.Navigation.popover
          id="review-console-evidence"
          title="Portfolio evidence"
          trigger_attrs={%{id: "review-console-evidence-trigger", "data-variant": "secondary"}}
        >
          <:trigger>Evidence coverage</:trigger>
          <UI.Data.facts>
            <:item label="Coverage">Partial</:item>
            <:item label="Age">
              <span id="review-console-evidence-age">
                {if @evidence_refreshes == 0, do: "1 hour ago", else: "Just now"}
              </span>
            </:item>
          </UI.Data.facts>
          <UI.Button.button
            id="review-console-refresh-evidence"
            variant="quiet"
            phx-click="refresh-evidence"
          >
            Refresh evidence
          </UI.Button.button>
        </UI.Navigation.popover>
        <UI.Navigation.disclosure
          popup
          summary_attrs={%{"aria-label" => "Open maintainer menu", id: "review-console-user"}}
        >
          <:summary><UI.Data.avatar initials="MR" /></:summary>
          <UI.Navigation.link href="/storybook/templates/forms">Review preferences</UI.Navigation.link>
        </UI.Navigation.disclosure>
      </:actions>

      <UI.Layout.page_header title="Daily review">
        <:actions>
          <UI.Navigation.link href="/storybook/templates/cases_workbench" variant="quiet">View all cases</UI.Navigation.link>
        </:actions>
      </UI.Layout.page_header>

      <UI.Data.metric_group label="Review summary">
        <UI.Data.metric
          label="Decisions due"
          value={2}
          description="Cases to review"
          href="#decide-next"
          variant="compact"
        />
        <UI.Data.metric
          label="Changed in 24 hours"
          value={3}
          description="New, changed, or verified"
          href="#recent-changes"
          variant="compact"
        />
        <UI.Data.metric
          label="Evidence gaps"
          value={1}
          description="Across maintained repositories"
          href="#evidence-coverage"
          variant="compact"
        />
      </UI.Data.metric_group>

      <div id="ready-to-run">
        <UI.Review.approval_panel
          id="approval-preview"
          title="Ready to run"
          dialog_title="Review maintenance action"
          description="This example queues one sample CI re-run."
          action={@action}
          reviewed={@reviewed}
          open={@preview?}
          available={@state != :complete}
          on_open_change="approval-open-change"
          on_confirm="queue"
          trigger_label="Review CI re-run"
          confirm_label="Queue sample re-run"
          result={result(@state)}
        >
          <:evidence>
            <p>Three CI jobs failed in the last run. The sample re-run includes only those jobs.</p>
          </:evidence>
        </UI.Review.approval_panel>
      </div>

      <UI.Layout.split rail_label="Evidence and recent changes">
        <UI.Layout.panel id="decide-next" title="Decide next" tabindex="-1">
          <UI.Data.record_list>
            <UI.Data.record_row :for={record <- @cases} id={"sample-case-#{record.id}"}>
              <:title>
                <UI.Navigation.link href="/storybook/templates/cases_workbench">{record.title}</UI.Navigation.link>
              </:title>
              <:meta><code>{record.repo}</code></:meta>
              <:actions>
                <UI.Badge.badge tone={record.tone}>{record.state}</UI.Badge.badge>
              </:actions>
            </UI.Data.record_row>
          </UI.Data.record_list>
        </UI.Layout.panel>
        <:rail>
          <UI.Layout.panel id="recent-changes" title="Recent changes" surface="well">
            <UI.Data.record_list>
              <UI.Data.record_row>
                <:title>Release notes updated</:title>
                <:meta><time datetime="PT2H">2 hours ago</time></:meta>
                <:actions>
                  <UI.Badge.badge tone="info">Changed</UI.Badge.badge>
                </:actions>
              </UI.Data.record_row>
            </UI.Data.record_list>
          </UI.Layout.panel>
          <UI.Layout.panel id="evidence-coverage" title="Evidence coverage" surface="well">
            <UI.Data.facts>
              <:item label="Complete">12 repositories</:item>
              <:item label="Partial">1 repository</:item>
            </UI.Data.facts>
          </UI.Layout.panel>
        </:rail>
      </UI.Layout.split>

      <:footer><UI.Navigation.link href="/storybook">Component catalog</UI.Navigation.link></:footer>
    </UI.Layout.shell>
    """
  end

  defp result(:complete), do: %{tone: "success", message: "Queued one sample CI re-run."}
  defp result(state), do: Approval.result(state)
end
