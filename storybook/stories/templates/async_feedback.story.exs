defmodule JidokaUIStorybook.AsyncFeedbackStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.{Countdown, LoadingOverlay, Toast}
  alias Phoenix.LiveView.JS

  @loads [
    {"First use", "first"},
    {"No match", "empty"},
    {"Slow work", "slow"},
    {"Paused work", "paused"},
    {"Failed load", "failed"},
    {"Results", "ready"}
  ]
  @connections [
    {"Disconnected", "disconnected"},
    {"Degraded", "degraded"},
    {"Recovered", "recovered"}
  ]
  @diagnostics %{
    "disconnected" =>
      {"failed", "Disconnected", "The host could not reach the review service.", "FEED_OFFLINE"},
    "degraded" => {"warning", "Degraded", "New updates can take longer.", "FEED_DELAY"},
    "waiting" =>
      {"running", "Retry scheduled", "The host will check the connection in three seconds.",
       "FEED_WAIT"},
    "checking" =>
      {"running", "Checking connection", "The host is checking access to the review feed.",
       "FEED_CHECK"},
    "recovered" =>
      {"complete", "Recovered", "The workspace can receive updates again.", "FEED_OK"}
  }
  @notices [
    {"Short", "short"},
    {"With record details", "item"},
    {"With repository link", "repository"}
  ]

  def doc, do: "Show task state, notices, and recovery for a sample workspace."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       load: "first",
       load_ticket: nil,
       diagnostic: "disconnected",
       retry_ticket: nil,
       notice: nil,
       notices: []
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("set-load", %{"state" => state}, socket)
      when state in ~w(first empty slow paused failed ready),
      do: {:noreply, assign(socket, load: state, load_ticket: nil)}

  def handle_event("retry-load", _, %{assigns: %{load_ticket: nil}} = socket) do
    ticket = make_ref()
    Process.send_after(self(), {:finish_load, ticket}, 1000)
    {:noreply, assign(socket, load: "blocking", load_ticket: ticket)}
  end

  def handle_event("pause-load", _, %{assigns: %{load: "slow"}} = socket),
    do: {:noreply, assign(socket, :load, "paused")}

  def handle_event("resume-load", _, %{assigns: %{load: "paused"}} = socket),
    do: {:noreply, assign(socket, :load, "slow")}

  def handle_event("set-connection", %{"state" => state}, socket)
      when state in ~w(disconnected degraded recovered),
      do: {:noreply, assign(socket, diagnostic: state, retry_ticket: nil)}

  def handle_event("retry-now", _, %{assigns: %{diagnostic: state}} = socket)
      when state in ~w(disconnected degraded waiting recovered),
      do: {:noreply, start_check(socket)}

  def handle_event("schedule-retry", _, %{assigns: %{diagnostic: state}} = socket)
      when state in ~w(disconnected degraded) do
    ticket = System.unique_integer([:positive])
    Process.send_after(self(), {:scheduled_retry, ticket}, 3000)
    {:noreply, assign(socket, diagnostic: "waiting", retry_ticket: ticket)}
  end

  def handle_event("show-flash", _, socket),
    do: {:noreply, put_flash(socket, :info, "Review preferences saved.")}

  def handle_event("clear-async-flash", _, socket), do: {:noreply, clear_flash(socket, :info)}

  def handle_event("show-notice", %{"variant" => variant}, socket)
      when variant in ~w(short item repository) do
    notices = [variant | List.delete(socket.assigns.notices, variant)]
    {:noreply, assign(socket, notice: variant, notices: notices)}
  end

  def handle_event("dismiss-notice", _, socket), do: {:noreply, assign(socket, :notice, nil)}
  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def handle_info({:finish_load, ticket}, %{assigns: %{load_ticket: ticket}} = socket),
    do: {:noreply, assign(socket, load: "ready", load_ticket: nil)}

  def handle_info({:scheduled_retry, ticket}, %{assigns: %{retry_ticket: ticket}} = socket),
    do: {:noreply, start_check(socket)}

  def handle_info({:recover, ticket}, %{assigns: %{retry_ticket: ticket}} = socket),
    do: {:noreply, assign(socket, diagnostic: "recovered", retry_ticket: nil)}

  def handle_info(_, socket), do: {:noreply, socket}

  defp start_check(socket) do
    ticket = System.unique_integer([:positive])
    Process.send_after(self(), {:recover, ticket}, 1150)
    assign(socket, diagnostic: "checking", retry_ticket: ticket)
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    {state, status, explanation, code} = Map.fetch!(@diagnostics, assigns.diagnostic)

    assigns =
      assign(assigns,
        load_options: @loads,
        connection_options: @connections,
        notice_options: @notices,
        state: state,
        status: status,
        explanation: explanation,
        code: code,
        flash_message: Phoenix.Flash.get(assigns.flash, :info)
      )

    ~H"""
    <section id="async-feedback-example" class="jidoka-preview jidoka-stack">
      <UI.Layout.page_header title="Feedback and diagnostics" />
      <UI.Layout.panel title="Load the review list">
        <div class="jidoka-stack">
          <form id="sample-load-state" phx-change="set-load">
            <UI.Field.input
              id="load-state"
              name="state"
              label="Sample load state"
              type="select"
              options={@load_options}
              value={@load}
              disabled={@load == "blocking"}
            />
          </form>
          <div class="jidoka-stack jidoka-async-work">
            <div id="sample-work" class="jidoka-stack" inert={@load == "blocking"}>
              <UI.Feedback.empty_state
                :if={@load == "first"}
                title="Start a review"
                description="Load the workspace records to find work ready for review."
              />
              <UI.Feedback.workspace_state
                :if={@load == "empty"}
                id="async-workspace-empty"
                state="empty"
                title="No matching reviews"
                description="Clear the sample filter to see the full list."
              >
                <:actions>
                  <UI.Button.button phx-click="set-load" phx-value-state="ready">Clear filter</UI.Button.button>
                </:actions>
              </UI.Feedback.workspace_state>
              <div
                :if={@load == "slow"}
                class="jidoka-stack"
                aria-busy="true"
                aria-label="Review list"
              >
                <UI.Feedback.inline_loading label="Loading reviews…" />
                <UI.Feedback.skeleton shape="block" />
                <UI.Feedback.skeleton style="--jidoka-skeleton-width: 70%" />
              </div>
              <UI.Feedback.progress
                :if={@load in ["slow", "paused"]}
                id="async-load-progress"
                label={if @load == "paused", do: "Review load paused", else: "Loading reviews"}
                value={2}
                max={5}
                value_text="2 of 5 records"
              />
              <UI.Feedback.workspace_state
                :if={@load == "failed"}
                id="async-workspace-error"
                state="error"
                title="Could not load reviews"
                description="Retry to request a fresh list from the host."
              />
              <UI.Data.record_list
                :if={@load in ["ready", "blocking"]}
                id="async-results"
                aria-label="Reviews"
              >
                <UI.Data.record_row>
                  <:title>Release check</:title>
                  <:meta>review-tools · RUN-81</:meta>
                </UI.Data.record_row>
              </UI.Data.record_list>
            </div>
            <LoadingOverlay.loading_overlay
              id="async-loading-overlay"
              visible={@load == "blocking"}
              label="Loading review list"
            >
              <span>Loading review list…</span>
            </LoadingOverlay.loading_overlay>
          </div>
          <div class="jidoka-actions">
            <UI.Button.button
              id="async-retry-work"
              phx-click="retry-load"
              aria-disabled={to_string(@load == "blocking")}
            >
              {case @load do
                "blocking" -> "Loading reviews…"
                "failed" -> "Retry load"
                _ -> "Load reviews"
              end}
            </UI.Button.button>
            <UI.Button.button
              :if={@load in ["slow", "paused"]}
              id="async-pause-load"
              variant="secondary"
              phx-click={if @load == "slow", do: "pause-load", else: "resume-load"}
            >{if @load == "slow", do: "Pause load", else: "Resume load"}</UI.Button.button>
          </div>
          <span role="status" aria-atomic="true" class="jidoka-visually-hidden">
            {if @load == "ready", do: "Reviews loaded."}
          </span>
        </div>
      </UI.Layout.panel>

      <UI.Layout.panel title="Notices">
        <div class="jidoka-stack">
          <span
            id="async-notice-announcement"
            role="status"
            aria-atomic="true"
            class="jidoka-visually-hidden"
          >
            <.message :if={@notice} variant={@notice} />
          </span>
          <span
            id="async-flash-announcement"
            role="status"
            aria-atomic="true"
            class="jidoka-visually-hidden"
          >
            {@flash_message}
          </span>
          <div class="jidoka-actions">
            <UI.Button.button variant="secondary" phx-click="show-flash">Save review preferences</UI.Button.button>
            <UI.Button.button
              :for={{label, variant} <- @notice_options}
              variant="secondary"
              phx-click="show-notice"
              phx-value-variant={variant}
            >{label}</UI.Button.button>
          </div>
          <UI.Feedback.alert
            :if={@flash_message}
            id="async-host-flash"
            tone="success"
            dismissible
            on_dismiss="clear-async-flash"
          >
            {@flash_message}
          </UI.Feedback.alert>
          <Toast.toast
            id="async-toast"
            duration={0}
            trigger_class="jidoka-button"
            data-variant="secondary"
          >
            <:trigger>Show toast</:trigger>
            <:template>Review list refreshed.</:template>
          </Toast.toast>
          <UI.Feedback.alert
            :if={@notice}
            id="async-success-notice"
            tone="success"
            dismissible
            on_dismiss="dismiss-notice"
          >
            <.message variant={@notice} />
            <:actions :if={@notice == "repository"}>
              <UI.Navigation.link href="/storybook/templates/record_details" variant="secondary">Open review records</UI.Navigation.link>
            </:actions>
          </UI.Feedback.alert>
          <ul :if={@notices != []} aria-label="Recent notices">
            <li :for={notice <- @notices}><.message variant={notice} /></li>
          </ul>
        </div>
      </UI.Layout.panel>

      <form id="sample-connection-state" phx-change="set-connection">
        <UI.Field.input
          id="connection-state"
          name="state"
          label="Sample connection state"
          type="select"
          options={@connection_options}
          value={@diagnostic}
        />
      </form>
      <UI.Feedback.diagnostic_card
        id="connection-diagnostic"
        title="Review service"
        state={@state}
        status={@status}
        description={@explanation}
      >
        <:details>
          <div id="async-retry-timing">
            <Countdown.countdown
              :if={@diagnostic == "waiting"}
              id={"async-retry-countdown-#{@retry_ticket}"}
              seconds={3}
              units={["seconds"]}
              show_labels
            />
            <span
              :if={@diagnostic == "waiting"}
              id="async-focus-retry-now"
              phx-mounted={JS.focus(to: "#async-retry-connection")}
              hidden
            ></span>
          </div>
          <details id="connection-details" phx-mounted={JS.ignore_attributes("open")}>
            <summary>Connection details</summary>
            <UI.Data.facts>
              <:item label="Scope">Review feed</:item>
              <:item label="Code">{@code}</:item>
            </UI.Data.facts>
          </details>
        </:details>
        <:actions>
          <UI.Button.button
            id="async-retry-connection"
            phx-click="retry-now"
            aria-disabled={to_string(@diagnostic == "checking")}
          >Retry now</UI.Button.button>
          <UI.Button.button
            id="async-schedule-retry"
            variant="secondary"
            phx-click="schedule-retry"
            aria-disabled={to_string(@diagnostic not in ["disconnected", "degraded"])}
          >Schedule retry</UI.Button.button>
        </:actions>
      </UI.Feedback.diagnostic_card>
    </section>
    """
  end

  attr :variant, :string, required: true

  defp message(%{variant: "short"} = assigns), do: ~H"Review saved."
  defp message(%{variant: "item"} = assigns), do: ~H"Release check (RUN-81) is ready for review."

  defp message(%{variant: "repository"} = assigns),
    do: ~H"Review saved for the review-tools repository."
end
