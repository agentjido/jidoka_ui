defmodule JidokaUIStorybook.AgentOperationsStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  alias Jidoka.UI.Chelekom.{
    Meter,
    NumberFormatter,
    RollingNumber,
    SemiCircleProgress,
    Sparkline,
    Stepper
  }

  @agents [
    %{
      id: "ledger",
      name: "Ledger",
      initials: "LG",
      job: "Release reviewer",
      state: "ready",
      status: "Available",
      access: "Active",
      scope: "Review records"
    },
    %{
      id: "intake",
      name: "Intake",
      initials: "IN",
      job: "Source importer",
      state: "failed",
      status: "Blocked",
      access: "Expired",
      scope: "Source upload"
    },
    %{
      id: "relay",
      name: "Relay",
      initials: "RL",
      job: "Queue coordinator",
      state: "unknown",
      status: "Unknown",
      access: "Check pending",
      scope: "Job queue"
    }
  ]
  @services [
    {"Review service", "ready", "Available", "Reads cases and reviews"},
    {"Source importer", "failed", "Blocked", "Requires refreshed access"},
    {"Queue monitor", "unknown", "Unknown", "The host has no recent result"}
  ]
  @capabilities [
    {"Read reviews", [{"ready", "Available"}, {"failed", "Blocked"}, {"unknown", "Unknown"}]},
    {"Attach source evidence",
     [{"ready", "Available"}, {"failed", "Blocked"}, {"ready", "Available"}]},
    {"Apply review decisions",
     [{"ready", "Available"}, {"failed", "Blocked"}, {"failed", "Blocked"}]}
  ]
  @handoff_steps ["Collect evidence", "Assign reviewer", "Confirm decision"]
  @periods %{
    "week" => %{
      calls: 1942,
      cost: 32.8,
      series: [{"Mon", 290}, {"Tue", 310}, {"Wed", 332}, {"Thu", 450}, {"Fri", 560}],
      split: [1462, 381, 99],
      capacity: 72
    },
    "month" => %{
      calls: 8213,
      cost: 118.6,
      series: [{"Week 1", 2034}, {"Week 2", 1841}, {"Week 3", 2116}, {"Week 4", 2222}],
      split: [6250, 1580, 383],
      capacity: 88
    }
  }

  def doc, do: "Inspect an agent fleet, review a handoff, and compare recent usage."

  @impl Phoenix.LiveView
  def mount(_, _, socket),
    do: {:ok, assign(socket, agent: hd(@agents), period: "week", quota: "near", stage: 1)}

  @impl Phoenix.LiveView
  def handle_event("inspect-agent", %{"id" => id}, socket) do
    if agent = Enum.find(@agents, &(&1.id == id)),
      do: {:noreply, assign(socket, :agent, agent)},
      else: {:noreply, socket}
  end

  def handle_event("period", %{"period" => period}, socket) when period in ~w(week month),
    do: {:noreply, assign(socket, :period, period)}

  def handle_event("quota", %{"quota" => quota}, socket)
      when quota in ~w(near within full unknown),
      do: {:noreply, assign(socket, :quota, quota)}

  def handle_event("advance", _, %{assigns: %{stage: stage}} = socket) when stage < 2,
    do: {:noreply, assign(socket, :stage, stage + 1)}

  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    {quota_usage, quota_state, quota_label} =
      case assigns.quota do
        "near" -> {46, "warning", "Near the limit"}
        "within" -> {31, "ready", "Within the limit"}
        "full" -> {50, "failed", "Limit reached"}
        "unknown" -> {nil, "unknown", "Usage unavailable"}
      end

    assigns =
      assign(assigns,
        agents: @agents,
        services: @services,
        capabilities: @capabilities,
        handoff_steps: @handoff_steps,
        data: Map.fetch!(@periods, assigns.period),
        quota_usage: quota_usage,
        quota_state: quota_state,
        quota_label: quota_label
      )

    ~H"""
    <section id="agent-operations-example" class="jidoka-preview jidoka-stack">
      <UI.Layout.page_header title="Agent operations and metrics" />
      <UI.Navigation.nav label="Operations areas">
        <:item><UI.Navigation.link href="#fleet">Fleet</UI.Navigation.link></:item>
        <:item><UI.Navigation.link href="#handoff">Handoff</UI.Navigation.link></:item>
        <:item><UI.Navigation.link href="#usage">Usage</UI.Navigation.link></:item>
      </UI.Navigation.nav>

      <UI.Layout.panel id="fleet" title="Agent fleet">
        <div class="jidoka-stack">
          <UI.Data.avatar_group label="Agents on duty">
            <:member :for={agent <- @agents} name={agent.name} initials={agent.initials} />
          </UI.Data.avatar_group>
          <UI.Data.record_list aria-label="Agents">
            <UI.Activity.agent_status_row
              :for={agent <- @agents}
              name={agent.name}
              initials={agent.initials}
              description={agent.job}
              state={agent.state}
              status={agent.status}
            >
              <:actions>
                <UI.Button.button
                  variant="quiet"
                  aria-label={"Inspect " <> agent.name}
                  aria-pressed={to_string(@agent.id == agent.id)}
                  phx-click="inspect-agent"
                  phx-value-id={agent.id}
                >Inspect</UI.Button.button>
              </:actions>
            </UI.Activity.agent_status_row>
          </UI.Data.record_list>
          <UI.Review.evidence_panel id="fleet-credential" title="Credential status">
            <UI.Data.facts>
              <:item label="Agent">{@agent.name}</:item>
              <:item label="Scope">{@agent.scope}</:item>
              <:item label="Credential">
                <UI.Feedback.status_indicator state={@agent.state} label={@agent.access} />
              </:item>
            </UI.Data.facts>
          </UI.Review.evidence_panel>
          <UI.Table.table label="Agent capabilities">
            <thead>
              <tr>
                <th scope="col">Capability</th>
                <th :for={agent <- @agents} scope="col">{agent.name}</th>
              </tr>
            </thead>
            <tbody>
              <tr :for={{capability, states} <- @capabilities}>
                <th scope="row">{capability}</th>
                <td :for={{state, status} <- states}>
                  <UI.Feedback.status_indicator state={state} label={status} />
                </td>
              </tr>
            </tbody>
          </UI.Table.table>
          <UI.Table.table label="Service status">
            <thead>
              <tr>
                <th scope="col">Service</th><th scope="col">State</th><th scope="col">Detail</th>
              </tr>
            </thead>
            <tbody>
              <tr :for={{name, state, status, detail} <- @services}>
                <th scope="row">{name}</th>
                <td><UI.Feedback.status_indicator state={state} label={status} /></td>
                <td>{detail}</td>
              </tr>
            </tbody>
          </UI.Table.table>
        </div>
      </UI.Layout.panel>

      <UI.Layout.panel id="handoff" title="Handoff and delegation">
        <div class="jidoka-stack">
          <UI.RecordDetail.details
            title="Review release check"
            title_level="h3"
            status="Awaiting decision"
            tone="info"
          >
            <:fact label="Reference">RUN-81</:fact>
            <:fact label="From">Intake</:fact>
            <:fact label="To">Ledger</:fact>
            <:fact label="Next action">Verify the evidence from the release run.</:fact>
            <:actions>
              <UI.Navigation.link href="/storybook/templates/agent_run_review" variant="secondary">Open run review</UI.Navigation.link>
              <UI.Navigation.link
                href="/storybook/templates/operations_inspection"
                variant="secondary"
              >Open run evidence</UI.Navigation.link>
            </:actions>
          </UI.RecordDetail.details>
          <UI.Activity.run_summary
            id="delegation-summary"
            title="Delegation progress"
            description="Ledger is responsible for the review decision."
            status={if @stage == 2, do: "ready", else: "running"}
            progress_label="Delegation stages"
            value={@stage}
            max={3}
          >
            <Stepper.stepper id="delegation-stepper" label="Review stages" active={@stage}>
              <:step :for={step <- @handoff_steps} label={step} />
            </Stepper.stepper>
            <UI.Data.record_list aria-label="Delegated tasks">
              <UI.Data.record_row>
                <:title>Validate report</:title>
                <:meta>Intake</:meta>
                <:actions>
                  <UI.Feedback.status_indicator state="complete" label="Evidence ready" />
                </:actions>
              </UI.Data.record_row>
              <UI.Data.record_row>
                <:title>Review release check</:title>
                <:meta>Ledger</:meta>
                <:actions>
                  <UI.Feedback.status_indicator
                    state={if @stage == 2, do: "ready", else: "running"}
                    label={if @stage == 2, do: "Ready for decision", else: "In review"}
                  />
                </:actions>
              </UI.Data.record_row>
            </UI.Data.record_list>
            <:actions>
              <UI.Button.button phx-click="advance" aria-disabled={to_string(@stage == 2)}>Advance sample run</UI.Button.button>
            </:actions>
          </UI.Activity.run_summary>
          <form id="sample-quota-form" phx-change="quota" class="jidoka-stack">
            <UI.Field.input
              id="sample-quota"
              name="quota"
              label="Sample quota"
              type="select"
              value={@quota}
              options={[
                {"Near limit", "near"},
                {"Within limit", "within"},
                {"Limit reached", "full"},
                {"Unknown", "unknown"}
              ]}
            />
            <UI.Feedback.status_indicator state={@quota_state} label={@quota_label} />
            <Meter.meter
              :if={@quota_usage != nil}
              id="handoff-quota"
              label="Daily delegation quota"
              value={@quota_usage}
              max={50}
              value_text={"#{@quota_usage} of 50 handoffs used"}
              show_value
            />
            <p :if={@quota_usage == nil}>The host has no quota reading for this period.</p>
          </form>
          <UI.Activity.timeline label="Handoff audit trail">
            <UI.Activity.audit_event
              title="Evidence collected"
              actor="Intake"
              time="10:15 UTC"
              datetime="2026-12-04T10:15:00Z"
            >
              <:status><UI.Feedback.status_indicator state="complete" label="Complete" /></:status>
              <UI.Navigation.link href="/storybook/templates/operations_inspection">Inspect evidence</UI.Navigation.link>
            </UI.Activity.audit_event>
            <UI.Activity.audit_event
              title="Reviewer assigned"
              actor="Review Desk"
              time="10:18 UTC"
              datetime="2026-12-04T10:18:00Z"
            >
              <:status><UI.Feedback.status_indicator state="current" label="Assigned" /></:status>
              <UI.Navigation.link href="/storybook/templates/agent_run_review">Inspect RUN-81</UI.Navigation.link>
            </UI.Activity.audit_event>
          </UI.Activity.timeline>
        </div>
      </UI.Layout.panel>

      <UI.Layout.panel id="usage" title="Usage metrics">
        <div class="jidoka-stack">
          <form id="usage-period-form" phx-change="period">
            <UI.Field.input
              id="usage-period"
              name="period"
              label="Period"
              type="select"
              value={@period}
              options={[{"Last five days", "week"}, {"Last four weeks", "month"}]}
            />
          </form>
          <UI.Data.metric_group label="Usage totals">
            <UI.Data.metric
              label="Requests"
              value={@data.calls}
              description="Requests in this period"
              variant="compact"
            />
            <UI.Data.metric
              label="Capacity used"
              value={"#{@data.capacity}%"}
              description="Share of fleet capacity"
              variant="compact"
            />
          </UI.Data.metric_group>
          <div class="jidoka-actions">
            <span>Request count
            <RollingNumber.rolling_number id="ops-request-counter" value={@data.calls} locale="en-US" /></span>
            <span>Sample cost
            <NumberFormatter.number_formatter value={@data.cost} prefix="$" decimal_scale={2} /></span>
          </div>
          <UI.Chart.line_chart
            id="request-trend"
            title="Requests over time"
            points={@data.series}
            value_heading="Requests"
          />
          <UI.Chart.bar_chart
            id="request-comparison"
            title="Compare periods"
            values={@data.series}
            format_value={&"#{&1} requests"}
          />
          <UI.Chart.distribution_chart title="Request outcome">
            <:segment label="Complete" value={Enum.at(@data.split, 0)} tone="success" />
            <:segment label="Retried" value={Enum.at(@data.split, 1)} tone="warning" />
            <:segment label="Failed" value={Enum.at(@data.split, 2)} tone="danger" />
          </UI.Chart.distribution_chart>
          <div class="jidoka-toolbar">
            <Sparkline.sparkline
              values={Enum.map(@data.series, &elem(&1, 1))}
              aria_label="Recent request trend"
              last_point
            />
            <SemiCircleProgress.semi_circle_progress
              id="fleet-capacity"
              value={@data.capacity}
              label="Fleet capacity used"
              aria-valuetext={"#{@data.capacity}% used"}
            >
              {@data.capacity}% used
            </SemiCircleProgress.semi_circle_progress>
          </div>
        </div>
      </UI.Layout.panel>
    </section>
    """
  end
end
