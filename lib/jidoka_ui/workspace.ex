defmodule Jidoka.UI.Workspace do
  @moduledoc """
  Agent workspace views: shell sessions, browser tool runs, connectors, and
  workflow graphs (W2–W5). `Jidoka.UI.Files.file_tree/1` covers W1.
  """
  use Phoenix.Component

  @doc """
  W2. Shows a shell session. Each command has its working folder, output,
  and exit code. A risky command waits for approval: `on_decide` receives
  `id` and `decision` (`allow` or `deny`).
  """
  attr(:id, :string, required: true)
  attr(:label, :string, default: "Shell session")

  attr(:commands, :list,
    required: true,
    doc:
      "Maps with `id`, `command`, `cwd`, `state` (running, complete, failed, waiting), `exit_code`, `output`, `risk`."
  )

  attr(:on_decide, :string,
    default: nil,
    doc: "Sends the command `id` and a `decision` of allow or deny."
  )

  attr(:class, :any, default: nil)

  @spec shell_session(map()) :: Phoenix.LiveView.Rendered.t()
  def shell_session(assigns) do
    ~H"""
    <section id={@id} class={["jidoka-shell-session", @class]} aria-labelledby={@id <> "-title"}>
      <h3 id={@id <> "-title"}>{@label}</h3>
      <ol role="log" aria-labelledby={@id <> "-title"} class="jidoka-shell-session__log">
        <li :for={c <- @commands} id={"#{@id}-#{c.id}"} data-state={c.state}>
          <div class="jidoka-shell-session__prompt">
            <span class="jidoka-caption"><code>{c[:cwd] || "~"}</code></span>
            <code class="jidoka-shell-session__command"><span aria-hidden="true">$ </span>{c.command}</code>
            <span class="jidoka-shell-session__exit" data-state={c.state}>{exit_label(c)}</span>
          </div>
          <div
            :if={c.state == "waiting"}
            class="jidoka-shell-session__approval"
            role="group"
            aria-label={"Approve command: #{c.command}"}
          >
            <p>
              <strong>Needs approval.</strong> {c[:risk] ||
                "This command can change files or systems."}
            </p>
            <button
              type="button"
              class="jidoka-button"
              data-variant="danger"
              phx-click={@on_decide}
              phx-value-id={c.id}
              phx-value-decision="allow"
            >
              Run command
            </button>
            <button
              type="button"
              class="jidoka-button"
              data-variant="secondary"
              phx-click={@on_decide}
              phx-value-id={c.id}
              phx-value-decision="deny"
            >
              Do not run
            </button>
          </div>
          <pre :if={c[:output]} class="jidoka-shell-session__output"><code>{c.output}</code></pre>
        </li>
      </ol>
    </section>
    """
  end

  defp exit_label(%{state: "running"}), do: "Running"
  defp exit_label(%{state: "waiting"}), do: "Waiting for approval"
  defp exit_label(%{exit_code: 0}), do: "Exit 0"
  defp exit_label(%{exit_code: code}) when is_integer(code), do: "Failed, exit #{code}"
  defp exit_label(_), do: "Not run"

  @doc """
  W3. Shows what a browser tool sees: the address, a screenshot with a text
  alternative, and the agent's actions. `on_select` receives `step`.
  """
  attr(:id, :string, required: true)
  attr(:url, :string, required: true)
  attr(:title, :string, default: nil)
  attr(:screenshot, :string, default: nil, doc: "Image URL.")
  attr(:screenshot_alt, :string, required: true, doc: "What the page shows, in words.")

  attr(:actions, :list,
    default: [],
    doc:
      "Maps with `step`, `kind` (navigate, click, type, read, wait), `target`, `value`, `time`."
  )

  attr(:current, :integer, default: nil)
  attr(:on_select, :string, default: nil, doc: "Sends the selected action number in `step`.")
  attr(:class, :any, default: nil)

  @spec browser_view(map()) :: Phoenix.LiveView.Rendered.t()
  def browser_view(assigns) do
    ~H"""
    <section id={@id} class={["jidoka-browser-view", @class]} aria-labelledby={@id <> "-title"}>
      <h3 id={@id <> "-title"} class="jidoka-visually-hidden">Browser tool: {@title || @url}</h3>
      <div class="jidoka-browser-view__frame">
        <div class="jidoka-browser-view__bar">
          <span class="jidoka-visually-hidden">Address:</span>
          <code class="jidoka-browser-view__url">{@url}</code>
        </div>
        <img
          :if={@screenshot}
          src={@screenshot}
          alt={@screenshot_alt}
          class="jidoka-browser-view__shot"
        />
        <p :if={!@screenshot} class="jidoka-browser-view__empty">{@screenshot_alt}</p>
      </div>
      <ol class="jidoka-browser-view__actions" aria-label="Browser actions">
        <li :for={a <- @actions} aria-current={a.step == @current && "step"} data-kind={a.kind}>
          <button
            :if={@on_select}
            type="button"
            class="jidoka-browser-view__step"
            phx-click={@on_select}
            phx-value-step={a.step}
          >
            <.action_text action={a} />
          </button>
          <span :if={!@on_select} class="jidoka-browser-view__step"><.action_text action={a} /></span>
        </li>
      </ol>
    </section>
    """
  end

  attr(:action, :map, required: true)

  defp action_text(assigns) do
    ~H"""
    <span class="jidoka-numeric">{@action.step}.</span>
    <strong>{action_verb(@action.kind)}</strong>
    <code :if={@action[:target]}>{@action.target}</code>
    <span :if={@action[:value]}>“{@action.value}”</span>
    <span :if={@action[:time]} class="jidoka-caption">{@action.time}</span>
    """
  end

  defp action_verb("navigate"), do: "Open"
  defp action_verb("click"), do: "Click"
  defp action_verb("type"), do: "Type in"
  defp action_verb("read"), do: "Read"
  defp action_verb("wait"), do: "Wait for"
  defp action_verb(other), do: other

  @health %{
    "ok" => "Healthy",
    "degraded" => "Degraded",
    "down" => "Down",
    "unknown" => "Not checked"
  }

  @doc """
  W4. Lists connected services and MCP servers with their scopes, tools,
  and health. `on_test` and `on_reconnect` receive `id`.
  """
  attr(:id, :string, required: true)

  attr(:connectors, :list,
    required: true,
    doc:
      "Maps with `id`, `name`, `kind` (mcp, oauth, api key), `scopes`, `tools`, `health`, `checked`."
  )

  attr(:on_test, :string, default: nil, doc: "Requests a test for the connector with this `id`.")

  attr(:on_reconnect, :string,
    default: nil,
    doc: "Requests a new connection for the connector with this `id`."
  )

  attr(:class, :any, default: nil)

  @spec connector_list(map()) :: Phoenix.LiveView.Rendered.t()
  def connector_list(assigns) do
    assigns = assign(assigns, :health, @health)

    ~H"""
    <ul id={@id} class={["jidoka-connectors", @class]} aria-label="Connectors">
      <li :for={c <- @connectors} data-health={c.health} aria-labelledby={"#{@id}-#{c.id}"}>
        <div class="jidoka-connectors__head">
          <Jidoka.UI.Icon.icon name="connector" />
          <strong id={"#{@id}-#{c.id}"}>{c.name}</strong>
          <span class="jidoka-badge" data-dot="false">{kind_label(c[:kind])}</span>
          <span class="jidoka-presence" data-state={health_shape(c.health)}>
            <span class="jidoka-presence__mark" aria-hidden="true"></span>
            <span>{@health[c.health]}<span :if={c[:checked]}>, checked {c.checked}</span></span>
          </span>
        </div>
        <p :if={c[:tools]} class="jidoka-caption">{tool_count(c.tools)}</p>
        <ul
          :if={(c[:scopes] || []) != []}
          class="jidoka-connectors__scopes"
          aria-label={"Scopes for #{c.name}"}
        >
          <li :for={scope <- c.scopes}><code>{scope}</code></li>
        </ul>
        <div class="jidoka-connectors__actions">
          <button
            :if={@on_test}
            type="button"
            class="jidoka-button"
            data-variant="secondary"
            phx-click={@on_test}
            phx-value-id={c.id}
          >
            Test <span class="jidoka-visually-hidden">{c.name}</span>
          </button>
          <button
            :if={@on_reconnect && c.health in ~w(down degraded)}
            type="button"
            class="jidoka-button"
            phx-click={@on_reconnect}
            phx-value-id={c.id}
          >
            Reconnect <span class="jidoka-visually-hidden">{c.name}</span>
          </button>
        </div>
      </li>
    </ul>
    """
  end

  defp kind_label("mcp"), do: "MCP server"
  defp kind_label("oauth"), do: "OAuth"
  defp kind_label("api key"), do: "API key"
  defp kind_label(nil), do: "Service"
  defp kind_label(other), do: other

  defp health_shape("ok"), do: "idle"
  defp health_shape("degraded"), do: "paused"
  defp health_shape("down"), do: "failed"
  defp health_shape(_), do: "stopped"

  defp tool_count(1), do: "1 tool"
  defp tool_count(n), do: "#{n} tools"

  @node_states %{
    "pending" => "Not started",
    "running" => "Running",
    "complete" => "Complete",
    "failed" => "Failed",
    "skipped" => "Skipped",
    "waiting" => "Waiting"
  }

  @doc """
  W5. Shows a workflow graph as columns of steps. Each node has `id`,
  `label`, `rank` (its column), `state`, and `next` (a list of
  `{node_id, branch_label}` tuples). The graph is a list, so a screen reader
  reads each step, its state, and where it goes next. `on_select`
  receives `id`.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:nodes, :list, required: true)
  attr(:selected, :string, default: nil)
  attr(:on_select, :string, default: nil, doc: "Sends the selected workflow node `id`.")
  attr(:class, :any, default: nil)

  @spec workflow_canvas(map()) :: Phoenix.LiveView.Rendered.t()
  def workflow_canvas(assigns) do
    by_id = Map.new(assigns.nodes, &{&1.id, &1})
    ranks = assigns.nodes |> Enum.group_by(& &1.rank) |> Enum.sort_by(&elem(&1, 0))
    assigns = assign(assigns, by_id: by_id, ranks: ranks, states: @node_states)

    ~H"""
    <section id={@id} class={["jidoka-workflow", @class]} aria-labelledby={@id <> "-title"}>
      <h3 id={@id <> "-title"}>{@label}</h3>
      <p class="jidoka-caption">{workflow_summary(@nodes, @states)}</p>
      <ol class="jidoka-workflow__ranks" style={"--jidoka-workflow-ranks: #{length(@ranks)}"}>
        <li :for={{rank, nodes} <- @ranks} class="jidoka-workflow__rank" aria-label={"Stage #{rank}"}>
          <ul>
            <li
              :for={n <- nodes}
              id={"#{@id}-#{n.id}"}
              data-state={n.state}
              aria-current={n.id == @selected && "true"}
              class="jidoka-workflow__node"
            >
              <button
                :if={@on_select}
                type="button"
                phx-click={@on_select}
                phx-value-id={n.id}
                class="jidoka-workflow__select"
              >
                {n.label}
              </button>
              <strong :if={!@on_select}>{n.label}</strong>
              <span class="jidoka-presence" data-state={node_shape(n.state)}>
                <span class="jidoka-presence__mark" aria-hidden="true"></span>
                <span>{@states[n.state]}</span>
              </span>
              <p :if={(n[:next] || []) != []} class="jidoka-workflow__next">
                <span>Next:</span>
                <span :for={{to, branch} <- normalize_next(n.next)} class="jidoka-workflow__edge">
                  <a href={"##{@id}-#{to}"}>{(@by_id[to] || %{label: to}).label}</a><span :if={branch}> ({branch})</span>
                </span>
              </p>
            </li>
          </ul>
        </li>
      </ol>
    </section>
    """
  end

  defp normalize_next(next),
    do:
      Enum.map(next, fn
        {to, branch} -> {to, branch}
        to -> {to, nil}
      end)

  defp node_shape("running"), do: "tool"
  defp node_shape("complete"), do: "idle"
  defp node_shape("failed"), do: "failed"
  defp node_shape("waiting"), do: "waiting"
  defp node_shape(_), do: "stopped"

  defp workflow_summary(nodes, states) do
    nodes
    |> Enum.frequencies_by(& &1.state)
    |> Enum.sort()
    |> Enum.map_join(", ", fn {state, n} -> "#{n} #{String.downcase(states[state])}" end)
    |> then(&"#{length(nodes)} steps: #{&1}.")
  end
end
