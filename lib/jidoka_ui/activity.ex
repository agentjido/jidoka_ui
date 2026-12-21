defmodule Jidoka.UI.Activity do
  @moduledoc "Run progress and activity history for host-owned work."
  use Phoenix.Component

  alias Jidoka.UI.{Button, Content, Data, Feedback, Layout}
  alias Jidoka.UI.Chelekom.Highlight

  @doc """
  Displays the most recent supplied log rows. Supply them in oldest-first
  order with a unique `id`, a DateTime `at`, and escaped `text`. The viewer
  filters up to `max_rows` rows and highlights the query in matching text.
  The follow control sends `following` as a string, `"true"` or `"false"`.
  The host owns retrieval, retention, and the state of the search form.
  """
  attr(:id, :string, required: true)
  attr(:title, :string, default: "Run log")
  attr(:rows, :list, required: true)
  attr(:max_rows, :integer, default: 100)
  attr(:query, :string, default: "")
  attr(:state, :string, values: ~w(ready loading error), default: "ready")
  attr(:message, :string, default: nil)
  attr(:following, :boolean, default: true)

  attr(:on_follow_change, :string,
    required: true,
    doc: "Requests a change to automatic scrolling. Sends the next `following` value as text."
  )

  attr(:target, :any, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:search)
  slot(:recovery)

  @spec log_viewer(map()) :: Phoenix.LiveView.Rendered.t()
  def log_viewer(assigns) do
    query = String.trim(assigns.query)
    normalized = String.downcase(query)

    rows =
      assigns.rows
      |> Enum.take(-max(assigns.max_rows, 1))
      |> Enum.filter(&String.contains?(String.downcase(&1.text), normalized))

    copy_text =
      Enum.map_join(rows, "\n", fn row -> "#{DateTime.to_iso8601(row.at)} #{row.text}" end)

    assigns =
      assign(assigns,
        rows: rows,
        query: query,
        copy_text: copy_text,
        display_state:
          if(assigns.state == "ready" && rows == [], do: "empty", else: assigns.state)
      )

    ~H"""
    <Layout.panel id={@id} title={@title} class={["jidoka-inspector", @class]} {@rest}>
      <Layout.toolbar :if={@state == "ready"} class="jidoka-actions">
        {render_slot(@search)}
        <Button.button
          id={@id <> "-follow"}
          variant="secondary"
          phx-click={@on_follow_change}
          phx-target={@target}
          phx-value-following={to_string(!@following)}
        >
          {if @following, do: "Pause following", else: "Resume following"}
        </Button.button>
        <Content.copy_button
          :if={@rows != []}
          id={@id <> "-copy"}
          text={@copy_text}
          label="Copy visible lines"
        />
      </Layout.toolbar>
      <Feedback.workspace_state
        id={@id <> "-state"}
        state={@display_state}
        title={log_state_title(@display_state, @query)}
        description={@message}
      >
        <:actions :if={@recovery != []}>{render_slot(@recovery)}</:actions>
        <div
          id={@id <> "-viewport"}
          class="jidoka-log-viewport"
          phx-hook="JidokaLogViewport"
          data-following={to_string(@following)}
          role="region"
          aria-label={@title <> " lines"}
          tabindex="0"
        >
          <ol role="list">
            <li :for={row <- @rows} id={@id <> "-line-" <> to_string(row.id)}>
              <Content.local_time
                id={@id <> "-time-" <> to_string(row.id)}
                value={row.at}
                format="time"
                show_zone
              />
              <code><Highlight.highlight text={row.text} highlight={@query} /></code>
            </li>
          </ol>
        </div>
      </Feedback.workspace_state>
    </Layout.panel>
    """
  end

  defp log_state_title("loading", _), do: "Loading run log"
  defp log_state_title("error", _), do: "Run log unavailable"
  defp log_state_title("empty", ""), do: "No log lines yet"
  defp log_state_title("empty", _), do: "No matching log lines"
  defp log_state_title("ready", _), do: nil

  @doc "Lists activity events in the order the caller supplies."
  attr(:label, :string, default: "Activity")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec timeline(map()) :: Phoenix.LiveView.Rendered.t()
  def timeline(assigns) do
    ~H"""
    <ol aria-label={@label} class={["jidoka-timeline", @class]} {@rest}>
      {render_slot(@inner_block)}
    </ol>
    """
  end

  @doc """
  Describes one event and its time. Use it inside a timeline.

  Set `kind` to show who or what acted with a badge on the timeline rail:
  `agent`, `evidence`, `artifact`, `decision`, or `retry`. Set `condensed`
  for low-signal events, such as retries, so that decisions stand out.
  """
  attr(:title, :string, required: true)
  attr(:time, :string, required: true)
  attr(:datetime, :string, default: nil)
  attr(:actor, :string, default: nil)

  attr(:kind, :string,
    values: [nil | ~w(agent evidence artifact decision retry)],
    default: nil
  )

  attr(:condensed, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:status)
  slot(:inner_block)

  @spec audit_event(map()) :: Phoenix.LiveView.Rendered.t()
  def audit_event(assigns) do
    ~H"""
    <li
      class={["jidoka-audit-event", @class]}
      data-kind={@kind}
      data-condensed={@condensed}
      {@rest}
    >
      <span :if={@kind} class="jidoka-audit-event__badge" aria-hidden="true"></span>
      <div class="jidoka-toolbar">
        <strong>{@title}</strong>
        {render_slot(@status)}
      </div>
      <div class="jidoka-event-meta">
        <span :if={@actor}>{@actor}</span>
        <time datetime={@datetime}>{@time}</time>
      </div>
      <div :if={@inner_block != []}>{render_slot(@inner_block)}</div>
    </li>
    """
  end

  @doc "Separates timeline events by day or by another period."
  attr(:label, :string, required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec timeline_break(map()) :: Phoenix.LiveView.Rendered.t()
  def timeline_break(assigns) do
    ~H"""
    <li class={["jidoka-timeline__break", @class]} {@rest}>{@label}</li>
    """
  end

  @doc "Summarizes a run with optional progress, detail, and actions."
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)

  attr(:status, :string,
    values: ~w(ready running complete warning stale unknown incomplete failed),
    required: true
  )

  attr(:progress_label, :string, default: nil)
  attr(:value, :integer, default: nil)
  attr(:max, :integer, default: 100)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block)
  slot(:actions)

  @spec run_summary(map()) :: Phoenix.LiveView.Rendered.t()
  def run_summary(assigns) do
    ~H"""
    <Layout.panel id={@id} title={@title} class={["jidoka-run-summary", @class]} {@rest}>
      <Feedback.status_indicator state={@status} />
      <p :if={@description} class="jidoka-summary-text">{@description}</p>
      <Feedback.progress
        :if={@progress_label}
        id={@id <> "-progress"}
        label={@progress_label}
        value={@value}
        max={@max}
      />
      {render_slot(@inner_block)}
      <div :if={@actions != []} class="jidoka-actions">{render_slot(@actions)}</div>
    </Layout.panel>
    """
  end

  @doc "Lists each stage and its state. Set current only on the active stage."
  attr(:label, :string, default: "Run stages")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :stage, required: true do
    attr(:label, :string, required: true)
    attr(:state, :string, required: true)
    attr(:current, :boolean)
  end

  @spec stage_progress(map()) :: Phoenix.LiveView.Rendered.t()
  def stage_progress(assigns) do
    ~H"""
    <ol class={["jidoka-stage-progress", @class]} aria-label={@label} {@rest}>
      <li :for={stage <- @stage} aria-current={stage[:current] && "step"}>
        <strong>{stage.label}</strong>
        <Feedback.status_indicator state={stage.state} />
      </li>
    </ol>
    """
  end

  @doc "Gives an agent its own identity and an optional operational status."
  attr(:name, :string, required: true)
  attr(:initials, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:status)

  @spec agent_identity(map()) :: Phoenix.LiveView.Rendered.t()
  def agent_identity(assigns) do
    ~H"""
    <div class={["jidoka-agent-identity", @class]} data-object="agent" {@rest}>
      <Data.avatar initials={@initials} data-object="agent" />
      <div class="jidoka-agent-identity__name">
        <strong>{@name}</strong>
        <span :if={@description}>{@description}</span>
      </div>
      {render_slot(@status)}
    </div>
    """
  end

  @doc "Shows one agent's identity, current status, and host-supplied actions in a record list."
  attr(:name, :string, required: true)
  attr(:initials, :string, required: true)
  attr(:description, :string, default: nil)

  attr(:state, :string,
    values: ~w(current ready running complete warning stale unknown incomplete failed),
    required: true
  )

  attr(:status, :string, required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:actions)

  @spec agent_status_row(map()) :: Phoenix.LiveView.Rendered.t()
  def agent_status_row(assigns) do
    ~H"""
    <Data.record_row class={@class} {@rest}>
      <:title>
        <.agent_identity name={@name} initials={@initials} description={@description}>
          <:status><Feedback.status_indicator state={@state} label={@status} /></:status>
        </.agent_identity>
      </:title>
      <:actions :if={@actions != []}>{render_slot(@actions)}</:actions>
    </Data.record_row>
    """
  end
end
