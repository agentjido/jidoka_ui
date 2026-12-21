defmodule Jidoka.UI.Agent do
  @moduledoc """
  Agent identity, presence, capabilities, configuration, and handoff (A1–A5).

  Every state has a text label and a shape, so color is never the only cue.
  """
  use Phoenix.Component

  alias Jidoka.UI.{Icon, Table}

  @states %{
    "idle" => "Idle",
    "thinking" => "Thinking",
    "tool" => "Running a tool",
    "waiting" => "Waiting for input",
    "paused" => "Paused",
    "failed" => "Failed",
    "stopped" => "Stopped"
  }

  @doc "Returns the presence states and their labels."
  @spec states() :: %{String.t() => String.t()}
  def states, do: @states

  @doc """
  A2. Shows what an agent does now. `detail` adds the tool name or the
  question. Set `live` on one presence per agent to announce changes.
  """
  attr(:state, :string, values: Map.keys(@states), required: true)
  attr(:detail, :string, default: nil)
  attr(:live, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec presence(map()) :: Phoenix.LiveView.Rendered.t()
  def presence(assigns) do
    assigns = assign(assigns, :text, @states[assigns.state])

    ~H"""
    <span
      class={["jidoka-presence", @class]}
      data-state={@state}
      role={@live && "status"}
      aria-live={@live && "polite"}
      {@rest}
    >
      <span class="jidoka-presence__mark" aria-hidden="true"></span>
      <span>{@text}<span :if={@detail}>: {@detail}</span></span>
    </span>
    """
  end

  @doc """
  A1. Summarizes an agent: name, role, model, tools, state, owner, and last
  run. Give `href` or `navigate` to make the name a link.
  """
  attr(:id, :string, required: true)
  attr(:name, :string, required: true)
  attr(:role, :string, default: nil)
  attr(:model, :string, default: nil)
  attr(:owner, :string, default: nil)
  attr(:last_run, :string, default: nil, doc: ~s|Such as "Run 42, 3 minutes ago".|)
  attr(:state, :string, default: "idle")
  attr(:state_detail, :string, default: nil)
  attr(:tools, :list, default: [])
  attr(:href, :string, default: nil)
  attr(:navigate, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:actions)

  @spec card(map()) :: Phoenix.LiveView.Rendered.t()
  def card(assigns) do
    ~H"""
    <article id={@id} class={["jidoka-agent-card", @class]} aria-labelledby={@id <> "-name"} {@rest}>
      <header class="jidoka-agent-card__header">
        <Icon.icon name="agent" size="24" />
        <div>
          <h3 id={@id <> "-name"} class="jidoka-agent-card__name">
            <.link :if={@href || @navigate} href={@href} navigate={@navigate}>{@name}</.link>
            <span :if={!(@href || @navigate)}>{@name}</span>
          </h3>
          <p :if={@role} class="jidoka-agent-card__role">{@role}</p>
        </div>
        <.presence state={@state} detail={@state_detail} />
      </header>
      <dl class="jidoka-agent-card__facts">
        <div :if={@model}>
          <dt>Model</dt><dd>{@model}</dd>
        </div>
        <div :if={@owner}>
          <dt>Owner</dt><dd>{@owner}</dd>
        </div>
        <div :if={@last_run}>
          <dt>Last run</dt><dd>{@last_run}</dd>
        </div>
        <div :if={@tools != []}>
          <dt>Tools</dt>
          <dd>
            <ul class="jidoka-agent-card__tools">
              <li :for={tool <- @tools}><code>{tool}</code></li>
            </ul>
          </dd>
        </div>
      </dl>
      <footer :if={@actions != []} class="jidoka-agent-card__actions">{render_slot(@actions)}</footer>
    </article>
    """
  end

  @doc """
  A3. Lists what an agent may do: each tool with its scope and access, the
  budget, and other limits. Write access and admin access have a text mark.
  """
  attr(:id, :string, required: true)
  attr(:agent, :string, required: true)

  attr(:tools, :list,
    required: true,
    doc: "Maps with `name`, `scope`, and `access` (read, write, admin)."
  )

  attr(:budget, :map,
    default: nil,
    doc: "`%{used: 12.4, limit: 20, unit: \"USD\", period: \"day\"}`"
  )

  attr(:limits, :list, default: [], doc: "`{label, value}` tuples.")
  attr(:on_edit, :string, default: nil, doc: "Requests an edit with the sheet `id`.")
  attr(:class, :any, default: nil)

  @spec capability_sheet(map()) :: Phoenix.LiveView.Rendered.t()
  def capability_sheet(assigns) do
    ~H"""
    <section id={@id} class={["jidoka-capability-sheet", @class]} aria-labelledby={@id <> "-title"}>
      <header class="jidoka-capability-sheet__header">
        <h3 id={@id <> "-title"}>What {@agent} may do</h3>
        <button
          :if={@on_edit}
          type="button"
          class="jidoka-button"
          data-variant="secondary"
          phx-click={@on_edit}
          phx-value-id={@id}
        >
          Edit permissions
        </button>
      </header>
      <Table.table label={"Tools for #{@agent}"} surface="inline">
        <thead>
          <tr>
            <th scope="col">Tool</th><th scope="col">Scope</th><th scope="col">Access</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={tool <- @tools} data-access={tool.access}>
            <th scope="row"><code>{tool.name}</code></th>
            <td>{tool[:scope] || "All"}</td>
            <td>
              <span class="jidoka-access" data-access={tool.access}>{access_label(tool.access)}</span>
            </td>
          </tr>
        </tbody>
      </Table.table>
      <dl :if={@budget || @limits != []} class="jidoka-capability-sheet__limits">
        <div :if={@budget}>
          <dt>Budget</dt>
          <dd class="jidoka-numeric">
            {@budget.used} of {@budget.limit} {@budget[:unit]} each {@budget[:period] || "day"}
          </dd>
        </div>
        <div :for={{label, value} <- @limits}>
          <dt>{label}</dt><dd>{value}</dd>
        </div>
      </dl>
    </section>
    """
  end

  defp access_label("read"), do: "Read"
  defp access_label("write"), do: "Write"
  defp access_label("admin"), do: "Admin"
  defp access_label(other), do: other

  @doc """
  A4. Edits an agent definition: instructions, model, tools, and memory.
  `changes` lists `{field, before, after}` against the saved `version`.
  The form sends `on_change` and `on_submit` with `agent[...]` params.
  """
  attr(:id, :string, required: true)
  attr(:version, :integer, required: true)
  attr(:instructions, :string, default: "")
  attr(:model, :string, default: nil)
  attr(:models, :list, default: [], doc: "`{label, value}` tuples.")
  attr(:tools, :list, default: [], doc: "`{label, value, enabled}` tuples.")
  attr(:memory, :boolean, default: false)
  attr(:changes, :list, default: [])

  attr(:on_change, :string,
    default: nil,
    doc: "Sends the current `agent` fields and version on change."
  )

  attr(:on_submit, :string,
    required: true,
    doc: "Submits the `agent` fields and version for the host to check and save."
  )

  attr(:class, :any, default: nil)

  @spec config_editor(map()) :: Phoenix.LiveView.Rendered.t()
  def config_editor(assigns) do
    ~H"""
    <form
      id={@id}
      class={["jidoka-agent-config", @class]}
      phx-change={@on_change}
      phx-submit={@on_submit}
    >
      <input type="hidden" name="agent[version]" value={@version} />
      <div class="jidoka-field">
        <label for={@id <> "-instructions"}>Instructions</label>
        <textarea id={@id <> "-instructions"} name="agent[instructions]" class="jidoka-input" rows="6">{@instructions}</textarea>
      </div>
      <div class="jidoka-field">
        <label for={@id <> "-model"}>Model</label>
        <select id={@id <> "-model"} name="agent[model]" class="jidoka-input">
          <option :for={{label, value} <- @models} value={value} selected={value == @model}>
            {label}
          </option>
        </select>
      </div>
      <fieldset class="jidoka-fieldset">
        <legend>Tools</legend>
        <input type="hidden" name="agent[tools][]" value="" />
        <label :for={{label, value, enabled} <- @tools} class="jidoka-field__choice">
          <input type="checkbox" name="agent[tools][]" value={value} checked={enabled} />
          <code>{label}</code>
        </label>
      </fieldset>
      <label class="jidoka-field__choice">
        <input type="hidden" name="agent[memory]" value="false" />
        <input type="checkbox" name="agent[memory]" value="true" checked={@memory} />
        Keep memory between runs
      </label>
      <section class="jidoka-agent-config__diff" aria-labelledby={@id <> "-diff"}>
        <h4 id={@id <> "-diff"}>{diff_title(@changes, @version)}</h4>
        <Table.table :if={@changes != []} label={diff_title(@changes, @version)} surface="inline">
          <thead>
            <tr>
              <th scope="col">Field</th><th scope="col">Version {@version}</th><th scope="col">
                Draft
              </th>
            </tr>
          </thead>
          <tbody>
            <tr :for={{field, before, after_value} <- @changes}>
              <th scope="row">{field}</th>
              <td data-change="removed">
                <span class="jidoka-visually-hidden">Before: </span>{before}
              </td>
              <td data-change="added">
                <span class="jidoka-visually-hidden">After: </span>{after_value}
              </td>
            </tr>
          </tbody>
        </Table.table>
      </section>
      <div class="jidoka-agent-config__actions">
        <button type="submit" class="jidoka-button" disabled={@changes == []}>
          Save as version {@version + 1}
        </button>
      </div>
    </form>
    """
  end

  defp diff_title([], version), do: "No changes from version #{version}"
  defp diff_title([_], version), do: "1 change from version #{version}"
  defp diff_title(changes, version), do: "#{length(changes)} changes from version #{version}"

  @doc """
  A5. Shows which agents and people work on a task and who owns it now. A
  `handoff` map (`from`, `to`, `reason`, `summary`, `open_items`) shows the
  brief that moves ownership. `on_accept` receives `item_id`.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, default: "Participants")

  attr(:participants, :list,
    required: true,
    doc: "Maps with `id`, `name`, `kind` (agent or person), `state`, `owner`."
  )

  attr(:handoff, :map, default: nil)

  attr(:on_accept, :string,
    default: nil,
    doc: "Sends the roster ID as `item_id` when the user accepts."
  )

  attr(:class, :any, default: nil)

  @spec roster(map()) :: Phoenix.LiveView.Rendered.t()
  def roster(assigns) do
    ~H"""
    <section id={@id} class={["jidoka-roster", @class]} aria-labelledby={@id <> "-title"}>
      <h3 id={@id <> "-title"}>{@label}</h3>
      <ul class="jidoka-roster__list">
        <li
          :for={p <- @participants}
          aria-current={p[:owner] && "true"}
          data-kind={p[:kind] || "agent"}
        >
          <Icon.icon name={if p[:kind] == "person", do: "approval", else: "agent"} />
          <span class="jidoka-roster__name">{p.name}</span>
          <span :if={p[:owner]} class="jidoka-badge" data-tone="info">Owns the task</span>
          <.presence :if={p[:state]} state={p.state} />
        </li>
      </ul>
      <article :if={@handoff} class="jidoka-handoff" aria-labelledby={@id <> "-handoff"}>
        <h4 id={@id <> "-handoff"}>Handoff from {@handoff.from} to {@handoff.to}</h4>
        <p :if={@handoff[:reason]}><strong>Reason:</strong> {@handoff.reason}</p>
        <p>{@handoff.summary}</p>
        <div :if={(@handoff[:open_items] || []) != []}>
          <strong>Open items</strong>
          <ul>
            <li :for={item <- @handoff.open_items}>{item}</li>
          </ul>
        </div>
        <button
          :if={@on_accept}
          type="button"
          class="jidoka-button"
          phx-click={@on_accept}
          phx-value-item_id={@id}
        >
          Accept handoff
        </button>
      </article>
    </section>
    """
  end
end
