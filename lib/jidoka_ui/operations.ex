defmodule Jidoka.UI.Operations do
  @moduledoc """
  Usage, budgets, health, schedules, evaluations, and model fallback (O1–O6).
  """
  use Phoenix.Component

  alias Jidoka.UI.{Chart, Data, Table}

  @doc """
  O1. Shows tokens, cost, latency, and errors for each agent or model. Totals
  sit above the table. `group` names the row kind, such as "Agent" or "Model".
  """
  attr(:id, :string, required: true)
  attr(:period, :string, required: true, doc: ~s|Such as "Last 7 days".|)
  attr(:group, :string, default: "Agent")

  attr(:rows, :list,
    required: true,
    doc: "Maps with `name`, `tokens`, `cost`, `p50_ms`, `p95_ms`, `errors`, `runs`."
  )

  attr(:currency, :string, default: "USD")
  attr(:class, :any, default: nil)

  @spec usage_summary(map()) :: Phoenix.LiveView.Rendered.t()
  def usage_summary(assigns) do
    assigns =
      assign(assigns,
        tokens: Enum.sum(Enum.map(assigns.rows, & &1.tokens)),
        cost: Enum.sum(Enum.map(assigns.rows, & &1.cost)),
        errors: Enum.sum(Enum.map(assigns.rows, & &1.errors)),
        runs: Enum.sum(Enum.map(assigns.rows, &(&1[:runs] || 0)))
      )

    ~H"""
    <section id={@id} class={["jidoka-usage", @class]} aria-labelledby={@id <> "-title"}>
      <h3 id={@id <> "-title"}>Usage, {@period}</h3>
      <Data.metric_group label={"Totals, #{@period}"}>
        <Data.metric label="Tokens" value={number(@tokens)} />
        <Data.metric label={"Cost (#{@currency})"} value={money(@cost)} />
        <Data.metric label="Runs" value={number(@runs)} />
        <Data.metric label="Error rate" value={percent(@errors, @runs)} />
      </Data.metric_group>
      <Chart.bar_chart
        title={"Cost by #{String.downcase(@group)} (#{@currency})"}
        values={Enum.map(@rows, &{&1.name, &1.cost})}
        format_value={&money/1}
      />
      <div
        class="jidoka-table-scroll"
        role="region"
        tabindex="0"
        aria-label={"Usage by #{String.downcase(@group)}"}
      >
        <table class="jidoka-table">
          <thead>
            <tr>
              <th scope="col">{@group}</th>
              <th scope="col" data-type="number">Tokens</th>
              <th scope="col" data-type="number">Cost</th>
              <th scope="col" data-type="number">Latency p50</th>
              <th scope="col" data-type="number">Latency p95</th>
              <th scope="col" data-type="number">Errors</th>
            </tr>
          </thead>
          <tbody>
            <tr :for={row <- @rows}>
              <th scope="row">{row.name}</th>
              <td data-type="number">{number(row.tokens)}</td>
              <td data-type="number">{money(row.cost)}</td>
              <td data-type="number">{row.p50_ms} ms</td>
              <td data-type="number">{row.p95_ms} ms</td>
              <td data-type="number" data-warn={row.errors > 0 && "true"}>{row.errors}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </section>
    """
  end

  @doc false
  @spec number(String.Chars.t()) :: String.t()
  def number(n) when is_integer(n),
    do: n |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+(?!\d))/, ",")

  def number(n), do: to_string(n)

  @doc false
  @spec money(number()) :: String.t()
  def money(n), do: :erlang.float_to_binary(n / 1, decimals: 2)

  defp percent(_part, 0), do: "0%"
  defp percent(part, total), do: "#{Float.round(part * 100 / total, 1)}%"

  @doc """
  O2. Shows progress to a budget or rate limit. It warns at `warn_at`
  (a fraction) and states what happens at the limit.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:used, :any, required: true)
  attr(:limit, :any, required: true)
  attr(:unit, :string, default: "")
  attr(:warn_at, :float, default: 0.8)
  attr(:effect, :string, default: "The agent stops at the limit.")
  attr(:resets, :string, default: nil, doc: ~s|Such as "at 00:00 UTC".|)

  attr(:on_raise, :string,
    default: nil,
    doc: "Requests a limit increase with the meter ID in `item_id`."
  )

  attr(:class, :any, default: nil)

  @spec budget_meter(map()) :: Phoenix.LiveView.Rendered.t()
  def budget_meter(assigns) do
    ratio = if assigns.limit > 0, do: assigns.used / assigns.limit, else: 0

    level =
      cond do
        ratio >= 1 -> "stopped"
        ratio >= assigns.warn_at -> "warning"
        true -> "ok"
      end

    assigns = assign(assigns, ratio: min(ratio, 1.0) / 1, pct: round(ratio * 100), level: level)

    ~H"""
    <div id={@id} class={["jidoka-budget", @class]} data-level={@level}>
      <div class="jidoka-budget__label">
        <span id={@id <> "-label"}>{@label}</span>
        <span class="jidoka-numeric">{@used} of {@limit} {@unit}</span>
      </div>
      <div
        role="meter"
        aria-labelledby={@id <> "-label"}
        aria-valuemin="0"
        aria-valuemax={@limit}
        aria-valuenow={min(@used, @limit)}
        aria-valuetext={"#{@pct}% used"}
        class="jidoka-budget__bar"
        style={"--jidoka-budget-fill: #{Float.round(@ratio * 100, 1)}%"}
      >
      </div>
      <p :if={@level != "ok"} class="jidoka-budget__notice" role="status">
        <strong>{if @level == "stopped", do: "Limit reached.", else: "#{@pct}% used."}</strong>
        {@effect}
        <span :if={@resets}>The limit resets {@resets}.</span>
        <button
          :if={@on_raise}
          type="button"
          class="jidoka-button"
          data-variant="secondary"
          phx-click={@on_raise}
          phx-value-item_id={@id}
        >
          Raise limit
        </button>
      </p>
    </div>
    """
  end

  @process_states %{
    "running" => "Running",
    "restarting" => "Restarting",
    "crashed" => "Crashed",
    "stopped" => "Stopped"
  }

  @doc """
  O3. Shows agent server processes under their supervisors, with restarts
  and the last crash. Each process map has `id`, `name`, `state`
  (running, restarting, crashed, stopped), `restarts`, and optional
  `children`, `last_error`, and `since`.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, default: "Supervision tree")
  attr(:processes, :list, required: true)

  attr(:on_restart, :string,
    default: nil,
    doc: "Requests a restart for the process with this `id`."
  )

  attr(:class, :any, default: nil)

  @spec health_tree(map()) :: Phoenix.LiveView.Rendered.t()
  def health_tree(assigns) do
    assigns = assign(assigns, :states, @process_states)

    ~H"""
    <section id={@id} class={["jidoka-health", @class]} aria-labelledby={@id <> "-title"}>
      <h3 id={@id <> "-title"}>{@label}</h3>
      <p class="jidoka-caption">{health_summary(@processes)}</p>
      <ul role="tree" aria-labelledby={@id <> "-title"} class="jidoka-health__tree">
        <.health_node
          :for={p <- @processes}
          process={p}
          states={@states}
          on_restart={@on_restart}
          level={1}
        />
      </ul>
    </section>
    """
  end

  attr(:process, :map, required: true)
  attr(:states, :map, required: true)
  attr(:on_restart, :string, default: nil)
  attr(:level, :integer, required: true)

  defp health_node(assigns) do
    ~H"""
    <li
      role="treeitem"
      aria-level={@level}
      aria-expanded={(@process[:children] || []) != [] && "true"}
      data-state={@process.state}
    >
      <div class="jidoka-health__row">
        <span class="jidoka-presence" data-state={process_shape(@process.state)}>
          <span class="jidoka-presence__mark" aria-hidden="true"></span>
          <span>{@states[@process.state]}</span>
        </span>
        <code>{@process.name}</code>
        <span class="jidoka-caption jidoka-numeric">
          {restart_text(@process[:restarts] || 0)}<span :if={@process[:since]}>, since {@process.since}</span>
        </span>
        <button
          :if={@on_restart && @process.state in ~w(crashed stopped)}
          type="button"
          class="jidoka-button"
          data-variant="secondary"
          phx-click={@on_restart}
          phx-value-id={@process.id}
        >
          Restart <span class="jidoka-visually-hidden">{@process.name}</span>
        </button>
      </div>
      <p :if={@process[:last_error]} class="jidoka-health__error">
        <strong>Last crash:</strong> {@process.last_error}
      </p>
      <ul :if={(@process[:children] || []) != []} role="group">
        <.health_node
          :for={c <- @process.children}
          process={c}
          states={@states}
          on_restart={@on_restart}
          level={@level + 1}
        />
      </ul>
    </li>
    """
  end

  defp process_shape("running"), do: "idle"
  defp process_shape("restarting"), do: "paused"
  defp process_shape("crashed"), do: "failed"
  defp process_shape("stopped"), do: "stopped"

  defp restart_text(1), do: "1 restart"
  defp restart_text(n), do: "#{n} restarts"

  defp health_summary(processes) do
    all = flatten(processes)
    bad = Enum.count(all, &(&1.state in ~w(crashed restarting)))
    "#{length(all)} processes. #{bad} need attention."
  end

  defp flatten(processes), do: Enum.flat_map(processes, &[&1 | flatten(&1[:children] || [])])

  @doc """
  O4. Lists scheduled and background work. The pause switch sends
  `on_pause` with `id` and `paused`. `on_run` starts a job now.
  """
  attr(:id, :string, required: true)

  attr(:jobs, :list,
    required: true,
    doc:
      "Maps with `id`, `name`, `schedule`, `next_run`, `last_result` (complete, failed, none), `last_run`, `paused`."
  )

  attr(:on_pause, :string,
    default: nil,
    doc: "Sends the job `id` and the next `paused` value as text."
  )

  attr(:on_run, :string, default: nil, doc: "Requests a run for the job with this `id`.")
  attr(:class, :any, default: nil)

  @spec schedule_list(map()) :: Phoenix.LiveView.Rendered.t()
  def schedule_list(assigns) do
    ~H"""
    <div
      class={["jidoka-table-scroll", @class]}
      role="region"
      tabindex="0"
      aria-label="Scheduled work"
    >
      <table id={@id} class="jidoka-table jidoka-schedule">
        <thead>
          <tr>
            <th scope="col">Job</th>
            <th scope="col">Schedule</th>
            <th scope="col">Next run</th>
            <th scope="col">Last result</th>
            <th scope="col">Active</th>
            <th :if={@on_run} scope="col"><span class="jidoka-visually-hidden">Run now</span></th>
          </tr>
        </thead>
        <tbody>
          <tr :for={job <- @jobs} data-paused={job[:paused] && "true"}>
            <th scope="row">{job.name}</th>
            <td><code>{job.schedule}</code></td>
            <td>{if job[:paused], do: "Paused", else: job.next_run}</td>
            <td>
              <span class="jidoka-presence" data-state={result_shape(job[:last_result])}>
                <span class="jidoka-presence__mark" aria-hidden="true"></span>
                <span>{result_label(job[:last_result])}<span :if={job[:last_run]}>, {job.last_run}</span></span>
              </span>
            </td>
            <td>
              <button
                type="button"
                role="switch"
                class="jidoka-switch-button"
                aria-checked={to_string(!job[:paused])}
                aria-label={"#{job.name} active"}
                phx-click={@on_pause}
                phx-value-id={job.id}
                phx-value-paused={to_string(!job[:paused])}
              >
                <span aria-hidden="true"></span>
              </button>
            </td>
            <td :if={@on_run}>
              <button
                type="button"
                class="jidoka-button"
                data-variant="secondary"
                phx-click={@on_run}
                phx-value-id={job.id}
              >
                Run now <span class="jidoka-visually-hidden">{job.name}</span>
              </button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end

  defp result_shape("complete"), do: "idle"
  defp result_shape("failed"), do: "failed"
  defp result_shape(_), do: "stopped"
  defp result_label("complete"), do: "Complete"
  defp result_label("failed"), do: "Failed"
  defp result_label(_), do: "Not run yet"

  @case_states %{
    "pass" => "Pass",
    "fail" => "Fail",
    "regressed" => "Regressed",
    "flaky" => "Flaky"
  }

  @doc """
  O5. Shows evaluation results: the pass rate, the change from the baseline,
  regressions, and a link to the trace of each failed case.
  """
  attr(:id, :string, required: true)
  attr(:suite, :string, required: true)
  attr(:baseline_rate, :float, default: nil, doc: "The pass rate of the baseline run, 0 to 1.")

  attr(:cases, :list,
    required: true,
    doc: "Maps with `id`, `name`, `state` (pass, fail, regressed, flaky), `score`, `trace_href`."
  )

  attr(:show, :string, values: ~w(all failing), default: "all")
  attr(:on_show, :string, default: nil, doc: "Sends the selected result filter in `show`.")
  attr(:class, :any, default: nil)

  @spec eval_results(map()) :: Phoenix.LiveView.Rendered.t()
  def eval_results(assigns) do
    passed = Enum.count(assigns.cases, &(&1.state == "pass"))
    total = length(assigns.cases)
    rate = if total > 0, do: passed / total, else: 0.0
    regressed = Enum.count(assigns.cases, &(&1.state == "regressed"))

    shown =
      if assigns.show == "failing",
        do: Enum.reject(assigns.cases, &(&1.state == "pass")),
        else: assigns.cases

    assigns =
      assign(assigns,
        passed: passed,
        total: total,
        rate: rate,
        regressed: regressed,
        shown: shown,
        states: @case_states
      )

    ~H"""
    <section id={@id} class={["jidoka-eval", @class]} aria-labelledby={@id <> "-title"}>
      <h3 id={@id <> "-title"}>{@suite}</h3>
      <Data.metric_group label="Evaluation summary">
        <Data.metric
          label="Pass rate"
          value={"#{round(@rate * 100)}%"}
          description={rate_change(@rate, @baseline_rate)}
        />
        <Data.metric label="Passed" value={"#{@passed} of #{@total}"} />
        <Data.metric label="Regressions" value={@regressed} />
      </Data.metric_group>
      <Chart.bar_chart
        title="Cases by result"
        values={
          Enum.map(
            ~w(pass fail regressed flaky),
            &{@states[&1], Enum.count(@cases, fn c -> c.state == &1 end)}
          )
        }
      />
      <div :if={@on_show} role="group" aria-label="Show cases" class="jidoka-eval__filter">
        <button
          :for={{label, value} <- [{"All cases", "all"}, {"Failing only", "failing"}]}
          type="button"
          class="jidoka-button"
          data-variant="filter"
          aria-pressed={to_string(@show == value)}
          phx-click={@on_show}
          phx-value-show={value}
        >
          {label}
        </button>
      </div>
      <Table.table label={"Cases in #{@suite}"} surface="inline">
        <thead>
          <tr>
            <th scope="col">Case</th><th scope="col">Result</th><th scope="col" data-type="number">
              Score
            </th><th scope="col">Trace</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={c <- @shown} data-state={c.state}>
            <th scope="row">{c.name}</th>
            <td>
              <span class="jidoka-presence" data-state={case_shape(c.state)}>
                <span class="jidoka-presence__mark" aria-hidden="true"></span>
                <span>{@states[c.state]}</span>
              </span>
            </td>
            <td data-type="number">{c[:score]}</td>
            <td>
              <a :if={c[:trace_href] && c.state != "pass"} href={c.trace_href} class="jidoka-link">
                Open trace <span class="jidoka-visually-hidden">for {c.name}</span>
              </a>
            </td>
          </tr>
        </tbody>
      </Table.table>
    </section>
    """
  end

  defp case_shape("pass"), do: "idle"
  defp case_shape("flaky"), do: "paused"
  defp case_shape(_), do: "failed"

  defp rate_change(_rate, nil), do: nil

  defp rate_change(rate, base) do
    diff = round((rate - base) * 100)

    cond do
      diff > 0 -> "Up #{diff} points from the baseline"
      diff < 0 -> "Down #{-diff} points from the baseline"
      true -> "Same as the baseline"
    end
  end

  @source_states %{
    "ok" => "Ready",
    "failed" => "Test failed",
    "untested" => "Not tested",
    "testing" => "Testing"
  }

  @doc """
  O6. Orders model and inference sources as a fallback chain. Each source
  has Test and keyboard Move up and Move down controls. `on_move` receives
  `id` and `direction`. `on_test` receives `id`. `on_scan` finds local
  sources.
  """
  attr(:id, :string, required: true)

  attr(:sources, :list,
    required: true,
    doc:
      "Maps with `id`, `name`, `model`, `kind` (cloud or local), `state` (ok, failed, untested, testing), `latency`."
  )

  attr(:on_move, :string,
    default: nil,
    doc: "Sends the source `id` and a `direction` of up or down."
  )

  attr(:on_test, :string, default: nil, doc: "Requests a test for the source with this `id`.")
  attr(:on_scan, :string, default: nil, doc: "Requests a new source scan. Sends no source ID.")
  attr(:class, :any, default: nil)

  @spec model_fallback(map()) :: Phoenix.LiveView.Rendered.t()
  def model_fallback(assigns) do
    assigns = assign(assigns, states: @source_states, count: length(assigns.sources))

    ~H"""
    <section id={@id} class={["jidoka-fallback", @class]} aria-labelledby={@id <> "-title"}>
      <header class="jidoka-fallback__header">
        <h3 id={@id <> "-title"}>Model order</h3>
        <button
          :if={@on_scan}
          type="button"
          class="jidoka-button"
          data-variant="secondary"
          phx-click={@on_scan}
        >
          Scan for local models
        </button>
      </header>
      <p class="jidoka-caption">
        The agent uses the first ready source. If it fails, the agent tries the next one.
      </p>
      <ol class="jidoka-fallback__list">
        <li :for={{s, i} <- Enum.with_index(@sources, 1)} data-state={s.state}>
          <span class="jidoka-fallback__rank jidoka-numeric" aria-hidden="true">{i}</span>
          <div class="jidoka-fallback__name">
            <strong>{s.name}</strong>
            <span class="jidoka-caption"><code>{s.model}</code>, {if s[:kind] == "local",
              do: "Local",
              else: "Cloud"}</span>
          </div>
          <span class="jidoka-presence" data-state={source_shape(s.state)}>
            <span class="jidoka-presence__mark" aria-hidden="true"></span>
            <span>{@states[s.state]}<span :if={s[:latency]}>, {s.latency}</span></span>
          </span>
          <div role="group" aria-label={"#{s.name} controls"} class="jidoka-fallback__controls">
            <button
              :if={@on_test}
              type="button"
              class="jidoka-button"
              data-variant="secondary"
              phx-click={@on_test}
              phx-value-id={s.id}
              disabled={s.state == "testing"}
            >
              Test <span class="jidoka-visually-hidden">{s.name}</span>
            </button>
            <button
              :if={@on_move}
              type="button"
              class="jidoka-button"
              data-variant="quiet"
              phx-click={@on_move}
              phx-value-id={s.id}
              phx-value-direction="up"
              disabled={i == 1}
              aria-label={"Move #{s.name} up"}
            >
              Up
            </button>
            <button
              :if={@on_move}
              type="button"
              class="jidoka-button"
              data-variant="quiet"
              phx-click={@on_move}
              phx-value-id={s.id}
              phx-value-direction="down"
              disabled={i == @count}
              aria-label={"Move #{s.name} down"}
            >
              Down
            </button>
          </div>
        </li>
      </ol>
    </section>
    """
  end

  defp source_shape("ok"), do: "idle"
  defp source_shape("failed"), do: "failed"
  defp source_shape("testing"), do: "thinking"
  defp source_shape(_), do: "stopped"
end
