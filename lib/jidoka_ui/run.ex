defmodule Jidoka.UI.Run do
  @moduledoc """
  Views of agent runs: tool calls, streaming output, plans, step timelines,
  traces, behavior trees, signals, directives, comparisons, and replay.

  The host owns the run data and handles every event. These components only
  render state and send events.
  """
  use Phoenix.Component

  alias Jidoka.UI.{Button, Content, Feedback, Icon}

  @states ~w(current ready running complete warning stale unknown incomplete failed)

  # ---------------------------------------------------------------- B3

  @doc """
  Shows one tool call: name, arguments, result or error, attempt, and
  elapsed time. It is collapsed by default. A failed call can offer Retry.
  """
  attr(:id, :string, required: true)
  attr(:name, :string, required: true, doc: "The action or tool name.")
  attr(:state, :string, values: @states, required: true)

  attr(:status, :string,
    default: nil,
    doc: "Optional status text. The state name is the default."
  )

  attr(:duration, :string, default: nil)
  attr(:arguments, :string, default: nil, doc: "Arguments as text, for example JSON.")
  attr(:result, :string, default: nil)
  attr(:error, :string, default: nil)
  attr(:attempt, :integer, default: nil)
  attr(:open, :boolean, default: false)

  attr(:on_retry, :any,
    default: nil,
    doc: "Event for Retry. Sent with `%{\"id\" => id}`. Shown only when the state is `failed`."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec tool_call(map()) :: Phoenix.LiveView.Rendered.t()
  def tool_call(assigns) do
    ~H"""
    <details id={@id} class={["jidoka-tool-call", @class]} data-state={@state} open={@open} {@rest}>
      <summary>
        <Icon.icon name="tool" />
        <code class="jidoka-tool-call__name">{@name}</code>
        <span :if={@attempt && @attempt > 1} class="jidoka-caption">Attempt {@attempt}</span>
        <Feedback.status_indicator state={@state} label={@status} />
        <span :if={@duration} class="jidoka-caption jidoka-numeric">{@duration}</span>
      </summary>
      <div class="jidoka-tool-call__body">
        <section :if={@arguments} aria-label="Arguments">
          <h4 class="jidoka-caption">Arguments</h4>
          <Content.code_block text={@arguments} />
        </section>
        <section :if={@result} aria-label="Result">
          <h4 class="jidoka-caption">Result</h4>
          <Content.code_block text={@result} />
        </section>
        <section :if={@error} aria-label="Error" class="jidoka-tool-call__error">
          <h4 class="jidoka-caption">Error</h4>
          <Content.code_block text={@error} />
        </section>
        <Button.button
          :if={@state == "failed" && @on_retry}
          variant="secondary"
          phx-click={@on_retry}
          phx-value-id={@id}
        >
          <:start_icon><Icon.icon name="retry" /></:start_icon>
          Retry {@name}
        </Button.button>
      </div>
    </details>
    """
  end

  # ---------------------------------------------------------------- B4

  @doc """
  Controls for streaming output: a Stop control while the agent writes, and
  Continue after a stop. A polite live region announces changes of state,
  not each token. Put `data-streaming` on the message text to show a caret.
  """
  attr(:id, :string, required: true)
  attr(:state, :string, values: ~w(streaming stopped complete failed), required: true)
  attr(:tokens, :integer, default: nil, doc: "Tokens written so far.")
  attr(:on_stop, :any, default: nil, doc: "Event for Stop. Sent with `%{\"id\" => id}`.")
  attr(:on_continue, :any, default: nil, doc: "Event for Continue. Sent with `%{\"id\" => id}`.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec stream_controls(map()) :: Phoenix.LiveView.Rendered.t()
  def stream_controls(assigns) do
    ~H"""
    <div id={@id} class={["jidoka-stream-controls", @class]} data-state={@state} {@rest}>
      <span role="status" aria-live="polite">
        {stream_message(@state)}
        <span :if={@tokens} class="jidoka-caption jidoka-numeric">{@tokens} tokens</span>
      </span>
      <Button.button
        :if={@state == "streaming" && @on_stop}
        variant="secondary"
        phx-click={@on_stop}
        phx-value-id={@id}
      >
        <:start_icon><Icon.icon name="stop" /></:start_icon>
        Stop
      </Button.button>
      <Button.button
        :if={@state in ~w(stopped failed) && @on_continue}
        variant="secondary"
        phx-click={@on_continue}
        phx-value-id={@id}
      >
        <:start_icon><Icon.icon name="play" /></:start_icon>
        Continue
      </Button.button>
    </div>
    """
  end

  defp stream_message("streaming"), do: "Writing."
  defp stream_message("stopped"), do: "Stopped. The partial result is kept."
  defp stream_message("complete"), do: "Complete."

  defp stream_message("failed"),
    do: "The response stopped with an error. The partial result is kept."

  # ---------------------------------------------------------------- B5

  @doc """
  Shows the agent's plan, the current step, and changes to the plan. A
  changed step shows "Added", "Removed", or "Revised" in text.
  """
  attr(:title, :string, default: "Plan")
  attr(:revision, :string, default: nil, doc: "For example \"Revision 3, changed at 09:42\".")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :step, required: true do
    attr(:title, :string, required: true)
    attr(:state, :string, doc: "pending, current, complete, skipped, or failed")
    attr(:change, :string, doc: "added, removed, or revised")
    attr(:note, :string)
  end

  @spec plan(map()) :: Phoenix.LiveView.Rendered.t()
  def plan(assigns) do
    ~H"""
    <section class={["jidoka-plan", @class]} {@rest}>
      <header>
        <h3>{@title}</h3>
        <span :if={@revision} class="jidoka-caption">{@revision}</span>
      </header>
      <ol>
        <li
          :for={step <- @step}
          data-state={step[:state] || "pending"}
          data-change={step[:change]}
          aria-current={step[:state] == "current" && "step"}
        >
          <span class="jidoka-plan__marker" aria-hidden="true"></span>
          <span class="jidoka-plan__title">{step.title}</span>
          <span :if={step[:change]} class="jidoka-plan__change">{String.capitalize(step.change)}</span>
          <span :if={step[:state] in ["current", "failed", "skipped"]} class="jidoka-caption">
            {plan_state(step.state)}
          </span>
          <small :if={step[:note]}>{step.note}</small>
        </li>
      </ol>
    </section>
    """
  end

  defp plan_state("current"), do: "In progress"
  defp plan_state("failed"), do: "Failed"
  defp plan_state("skipped"), do: "Skipped"

  # ---------------------------------------------------------------- B1

  @doc """
  Shows a run as ordered steps. Each step has its action, status, start
  time, duration, and an input and output disclosure.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, default: "Run steps")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :step, required: true do
    attr(:title, :string, required: true)
    attr(:action, :string)
    attr(:state, :string)
    attr(:started, :string)
    attr(:duration, :string)
    attr(:input, :string)
    attr(:output, :string)
  end

  @spec run_timeline(map()) :: Phoenix.LiveView.Rendered.t()
  def run_timeline(assigns) do
    ~H"""
    <ol id={@id} class={["jidoka-run-timeline", @class]} aria-label={@label} {@rest}>
      <li :for={{step, index} <- Enum.with_index(@step, 1)} data-state={step[:state]}>
        <div class="jidoka-run-timeline__head">
          <span class="jidoka-run-timeline__index jidoka-numeric" aria-hidden="true">{index}</span>
          <strong>{step.title}</strong>
          <code :if={step[:action]} class="jidoka-caption">{step.action}</code>
          <Feedback.status_indicator :if={step[:state]} state={step.state} />
          <span class="jidoka-caption jidoka-numeric">
            <span :if={step[:started]}>{step.started}</span>
            <span :if={step[:duration]}> · {step.duration}</span>
          </span>
        </div>
        <details :if={step[:input] || step[:output]} class="jidoka-run-timeline__io">
          <summary>Input and output</summary>
          <h4 :if={step[:input]} class="jidoka-caption">Input</h4>
          <Content.code_block :if={step[:input]} text={step.input} />
          <h4 :if={step[:output]} class="jidoka-caption">Output</h4>
          <Content.code_block :if={step[:output]} text={step.output} />
        </details>
        {if step[:inner_block], do: render_slot(step)}
      </li>
    </ol>
    """
  end

  # ---------------------------------------------------------------- B2

  @doc """
  Shows nested trace spans as a waterfall with time bars, token counts, and
  cost. It is a table, so screen readers read each span as a row.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, default: "Trace")

  attr(:spans, :list,
    required: true,
    doc:
      "Maps with `:id`, `:name`, `:depth`, `:start_ms`, `:duration_ms`, and optional `:tokens`, `:cost`, and `:state`."
  )

  attr(:on_select, :any,
    default: nil,
    doc: "Event for a span name. Sent with `%{\"id\" => span_id}`."
  )

  attr(:selected, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec trace_waterfall(map()) :: Phoenix.LiveView.Rendered.t()
  def trace_waterfall(assigns) do
    total =
      assigns.spans
      |> Enum.map(&(&1.start_ms + &1.duration_ms))
      |> Enum.max(fn -> 1 end)
      |> max(1)

    assigns = assign(assigns, :total, total)

    ~H"""
    <div class={["jidoka-table-scroll jidoka-trace", @class]} data-density="compact" {@rest}>
      <table id={@id} class="jidoka-table">
        <caption class="jidoka-visually-hidden">{@label}</caption>
        <thead>
          <tr>
            <th scope="col">Span</th>
            <th scope="col" class="jidoka-trace__timeline">Time, 0 to {@total} ms</th>
            <th scope="col" data-type="number">Tokens</th>
            <th scope="col" data-type="number">Cost</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={span <- @spans} data-state={span[:state]} data-selected={@selected == span.id}>
            <th scope="row" style={"--jidoka-trace-depth: #{span[:depth] || 0}"}>
              <button
                :if={@on_select}
                type="button"
                class="jidoka-trace__name"
                phx-click={@on_select}
                phx-value-id={span.id}
                aria-pressed={to_string(@selected == span.id)}
              >
                {span.name}
              </button>
              <span :if={!@on_select} class="jidoka-trace__name">{span.name}</span>
            </th>
            <td class="jidoka-trace__timeline">
              <span
                class="jidoka-trace__bar"
                style={"--jidoka-trace-start: #{100 * span.start_ms / @total}%; --jidoka-trace-width: #{max(100 * span.duration_ms / @total, 0.5)}%"}
                aria-hidden="true"
              ></span>
              <span class="jidoka-visually-hidden">Starts at {span.start_ms} ms.</span>
              <span class="jidoka-caption jidoka-numeric">{span.duration_ms} ms</span>
            </td>
            <td data-type="number">{span[:tokens]}</td>
            <td data-type="number">{span[:cost]}</td>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end

  # ---------------------------------------------------------------- B6

  @doc """
  Shows a behavior tree or a statechart as a nested outline. The active
  path, successful nodes, and failed branches each have a shape and a
  word, not only a color.
  """
  attr(:label, :string, required: true)

  attr(:nodes, :list,
    required: true,
    doc:
      "Maps with `:id`, `:label`, `:kind` (for example sequence, selector, action, condition, or state), `:state` (active, success, failure, or idle), and `:children`."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec tree_view(map()) :: Phoenix.LiveView.Rendered.t()
  def tree_view(assigns) do
    ~H"""
    <div class={["jidoka-tree-view", @class]} role="group" aria-label={@label} {@rest}>
      <.tree_nodes nodes={@nodes} />
    </div>
    """
  end

  attr(:nodes, :list, required: true)

  defp tree_nodes(assigns) do
    ~H"""
    <ul>
      <li :for={node <- @nodes} data-state={node[:state] || "idle"} data-kind={node[:kind]}>
        <span class="jidoka-tree-view__node" aria-current={node[:state] == "active" && "step"}>
          <span class="jidoka-tree-view__shape" aria-hidden="true"></span>
          <span class="jidoka-caption">{node[:kind]}</span>
          <strong>{node.label}</strong>
          <span :if={node[:state] not in [nil, "idle"]} class="jidoka-tree-view__state">
            {tree_state(node.state)}
          </span>
        </span>
        <.tree_nodes :if={node[:children] not in [nil, []]} nodes={node.children} />
      </li>
    </ul>
    """
  end

  defp tree_state("active"), do: "Active"
  defp tree_state("success"), do: "Succeeded"
  defp tree_state("failure"), do: "Failed"
  defp tree_state(other), do: other

  # ---------------------------------------------------------------- B7

  @doc """
  Shows signals with type, source, subject, time, and payload. A filter
  form and a Follow toggle send host events. The list is a `log` region, so
  screen readers announce new signals politely.
  """
  attr(:id, :string, required: true)

  attr(:signals, :list,
    required: true,
    doc: "Maps with `:id`, `:type`, `:source`, `:subject`, `:time`, and `:data`."
  )

  attr(:filter, :string, default: "")
  attr(:following, :boolean, default: true)

  attr(:on_filter, :any,
    default: nil,
    doc: "Form change event. Sent with `%{\"filter\" => text}`."
  )

  attr(:on_follow_change, :any,
    default: nil,
    doc: "Event for Follow. Sent with `%{\"following\" => \"true\" | \"false\"}`."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec signal_log(map()) :: Phoenix.LiveView.Rendered.t()
  def signal_log(assigns) do
    ~H"""
    <section id={@id} class={["jidoka-signal-log", @class]} aria-label="Signals" {@rest}>
      <div class="jidoka-toolbar">
        <form :if={@on_filter} phx-change={@on_filter} role="search" onsubmit="return false">
          <label for={@id <> "-filter"} class="jidoka-visually-hidden">Filter signals</label>
          <input
            id={@id <> "-filter"}
            class="jidoka-input"
            type="search"
            name="filter"
            value={@filter}
            placeholder="Filter by type, source, or subject"
            autocomplete="off"
          />
        </form>
        <Button.button
          :if={@on_follow_change}
          variant="filter"
          aria-pressed={to_string(@following)}
          phx-click={@on_follow_change}
          phx-value-following={to_string(!@following)}
        >
          Follow
        </Button.button>
        <span class="jidoka-caption jidoka-numeric">{length(@signals)} signals</span>
      </div>
      <ol role="log" aria-label="Signal list">
        <li :for={signal <- @signals} id={@id <> "-" <> to_string(signal.id)}>
          <details>
            <summary>
              <Icon.icon name="signal" />
              <code class="jidoka-signal-log__type">{signal.type}</code>
              <span class="jidoka-caption">{signal[:source]}</span>
              <span :if={signal[:subject]}>{signal.subject}</span>
              <time class="jidoka-caption jidoka-numeric">{signal[:time]}</time>
            </summary>
            <Content.code_block :if={signal[:data]} text={signal.data} />
          </details>
        </li>
      </ol>
    </section>
    """
  end

  # ---------------------------------------------------------------- B8

  @doc """
  Shows directives in three groups: pending, running, and completed. Pending
  and running directives can be cancelled. Failed directives can be retried.
  """
  attr(:id, :string, required: true)

  attr(:directives, :list,
    required: true,
    doc:
      "Maps with `:id`, `:kind`, `:target`, `:state` (pending, running, complete, failed, or cancelled), and optional `:detail` and `:time`."
  )

  attr(:on_cancel, :any,
    default: nil,
    doc: "Event for Cancel. Sent with `%{\"id\" => directive_id}`."
  )

  attr(:on_retry, :any,
    default: nil,
    doc: "Event for Retry. Sent with `%{\"id\" => directive_id}`."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec directive_queue(map()) :: Phoenix.LiveView.Rendered.t()
  def directive_queue(assigns) do
    groups = [
      {"Pending", Enum.filter(assigns.directives, &(&1.state == "pending"))},
      {"Running", Enum.filter(assigns.directives, &(&1.state == "running"))},
      {"Completed", Enum.filter(assigns.directives, &(&1.state in ~w(complete failed cancelled)))}
    ]

    assigns = assign(assigns, :groups, groups)

    ~H"""
    <div id={@id} class={["jidoka-directive-queue", @class]} {@rest}>
      <section :for={{title, items} <- @groups} aria-labelledby={@id <> "-" <> String.downcase(title)}>
        <h3 id={@id <> "-" <> String.downcase(title)}>
          {title}
          <span class="jidoka-badge jidoka-numeric" data-variant="counter">{length(items)}</span>
        </h3>
        <p :if={items == []} class="jidoka-caption">None.</p>
        <ul :if={items != []}>
          <li :for={d <- items} data-state={d.state}>
            <code>{d.kind}</code>
            <span>{d.target}</span>
            <Feedback.status_indicator
              state={directive_state(d.state)}
              label={String.capitalize(d.state)}
            />
            <small :if={d[:detail]}>{d.detail}</small>
            <span :if={d[:time]} class="jidoka-caption jidoka-numeric">{d.time}</span>
            <Button.button
              :if={@on_cancel && d.state in ~w(pending running)}
              variant="quiet"
              phx-click={@on_cancel}
              phx-value-id={d.id}
              aria-label={"Cancel " <> d.kind <> " for " <> d.target}
            >
              Cancel
            </Button.button>
            <Button.button
              :if={@on_retry && d.state == "failed"}
              variant="quiet"
              phx-click={@on_retry}
              phx-value-id={d.id}
              aria-label={"Retry " <> d.kind <> " for " <> d.target}
            >
              Retry
            </Button.button>
          </li>
        </ul>
      </section>
    </div>
    """
  end

  defp directive_state("pending"), do: "ready"
  defp directive_state("cancelled"), do: "incomplete"
  defp directive_state(state), do: state

  # ---------------------------------------------------------------- B9

  @doc """
  Compares two runs side by side. Steps match by `:key`. A row that differs
  in state or output says "Differs" in text.
  """
  attr(:id, :string, required: true)
  attr(:left, :map, required: true, doc: "A map with `:label` and `:steps`.")
  attr(:right, :map, required: true, doc: "A map with `:label` and `:steps`.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec run_comparison(map()) :: Phoenix.LiveView.Rendered.t()
  def run_comparison(assigns) do
    keys =
      (Enum.map(assigns.left.steps, & &1.key) ++ Enum.map(assigns.right.steps, & &1.key))
      |> Enum.uniq()

    left = Map.new(assigns.left.steps, &{&1.key, &1})
    right = Map.new(assigns.right.steps, &{&1.key, &1})

    rows =
      for key <- keys do
        l = left[key]
        r = right[key]

        same =
          l && r && l[:state] == r[:state] && l[:output] == r[:output]

        %{key: key, title: (l || r).title, left: l, right: r, differs: !same}
      end

    assigns = assign(assigns, rows: rows, diffs: Enum.count(rows, & &1.differs))

    ~H"""
    <div class={["jidoka-table-scroll jidoka-run-comparison", @class]} {@rest}>
      <table id={@id} class="jidoka-table">
        <caption>{@diffs} of {length(@rows)} steps differ</caption>
        <thead>
          <tr>
            <th scope="col">Step</th>
            <th scope="col">{@left.label}</th>
            <th scope="col">{@right.label}</th>
            <th scope="col">Result</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={row <- @rows} data-differs={row.differs}>
            <th scope="row">{row.title}</th>
            <td :for={side <- [row.left, row.right]}>
              <span :if={!side} class="jidoka-caption">Not run</span>
              <span :if={side}>
                <Feedback.status_indicator :if={side[:state]} state={side.state} />
                <span :if={side[:output]} class="jidoka-run-comparison__output">{side.output}</span>
              </span>
            </td>
            <td>
              <span :if={row.differs} class="jidoka-badge" data-tone="warning">Differs</span>
              <span :if={!row.differs} class="jidoka-caption">Same</span>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end

  # ---------------------------------------------------------------- B10

  @doc """
  Steps through a past run with a scrubber, Previous and Next controls, and
  Play or Pause. The slider says the step number and title in text.
  """
  attr(:id, :string, required: true)
  attr(:steps, :list, required: true, doc: "Maps with `:title` and optional `:time`.")
  attr(:position, :integer, default: 1, doc: "The current step, from 1.")
  attr(:playing, :boolean, default: false)

  attr(:on_seek, :any,
    default: nil,
    doc:
      "Form change event for the slider and the step buttons. Sent with `%{\"position\" => n}`."
  )

  attr(:on_play_toggle, :any, default: nil, doc: "Event for Play and Pause. Sent with no values.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, doc: "The state of the run at the current step.")

  @spec replay(map()) :: Phoenix.LiveView.Rendered.t()
  def replay(assigns) do
    count = length(assigns.steps)
    position = assigns.position |> max(1) |> min(max(count, 1))
    current = Enum.at(assigns.steps, position - 1)
    assigns = assign(assigns, count: count, position: position, current: current)

    ~H"""
    <section id={@id} class={["jidoka-replay", @class]} aria-label="Run replay" {@rest}>
      <form phx-change={@on_seek} class="jidoka-replay__controls" onsubmit="return false">
        <Button.button
          variant="quiet"
          phx-click={@on_seek}
          phx-value-position={@position - 1}
          disabled={@position <= 1}
          aria-label="Previous step"
        >
          ‹
        </Button.button>
        <Button.button
          :if={@on_play_toggle}
          variant="secondary"
          phx-click={@on_play_toggle}
          aria-pressed={to_string(@playing)}
        >
          <:start_icon><Icon.icon name={if @playing, do: "pause", else: "play"} /></:start_icon>
          {if @playing, do: "Pause", else: "Play"}
        </Button.button>
        <Button.button
          variant="quiet"
          phx-click={@on_seek}
          phx-value-position={@position + 1}
          disabled={@position >= @count}
          aria-label="Next step"
        >
          ›
        </Button.button>
        <label for={@id <> "-position"} class="jidoka-visually-hidden">Replay position</label>
        <input
          id={@id <> "-position"}
          type="range"
          name="position"
          min="1"
          max={@count}
          value={@position}
          aria-valuetext={"Step #{@position} of #{@count}: #{@current && @current.title}"}
        />
        <span class="jidoka-caption jidoka-numeric" aria-hidden="true">{@position} / {@count}</span>
      </form>
      <div class="jidoka-replay__current" aria-live="polite">
        <strong :if={@current}>{@current.title}</strong>
        <span :if={@current && @current[:time]} class="jidoka-caption jidoka-numeric">{@current.time}</span>
        {render_slot(@inner_block)}
      </div>
    </section>
    """
  end
end
