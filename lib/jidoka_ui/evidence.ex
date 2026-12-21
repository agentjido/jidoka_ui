defmodule Jidoka.UI.Evidence do
  @moduledoc """
  Evidence, memory, and artifact views: source panels, fact freshness and
  confidence, the memory inspector, artifact versions, the context window
  meter, and context chips for the composer.
  """
  use Phoenix.Component

  alias Jidoka.UI.{Button, Icon}

  # ---------------------------------------------------------------- E1

  @doc """
  Lists numbered sources with excerpts. Each source has the ID
  `"<id>-<index>"`, so a `Content.citation` with `href="#<id>-<index>"`
  moves to it.
  """
  attr(:id, :string, required: true)
  attr(:title, :string, default: "Sources")

  attr(:sources, :list,
    required: true,
    doc:
      "Maps with `:index`, `:title`, and optional `:href`, `:excerpt`, `:origin`, and `:freshness`."
  )

  attr(:selected, :integer, default: nil, doc: "The index of the source to mark as current.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec source_panel(map()) :: Phoenix.LiveView.Rendered.t()
  def source_panel(assigns) do
    ~H"""
    <section
      id={@id}
      class={["jidoka-source-panel", @class]}
      aria-labelledby={@id <> "-title"}
      {@rest}
    >
      <h3 id={@id <> "-title"}>{@title}</h3>
      <ol>
        <li
          :for={source <- @sources}
          id={"#{@id}-#{source.index}"}
          tabindex="-1"
          aria-current={@selected == source.index && "true"}
        >
          <span class="jidoka-source-panel__index jidoka-numeric" aria-hidden="true">{source.index}</span>
          <div>
            <a :if={source[:href]} href={source.href} class="jidoka-link">{source.title}</a>
            <strong :if={!source[:href]}>{source.title}</strong>
            <span class="jidoka-visually-hidden">Source {source.index}.</span>
            <span :if={source[:origin]} class="jidoka-caption">{source.origin}</span>
            <blockquote :if={source[:excerpt]}>{source.excerpt}</blockquote>
            <.freshness :if={source[:freshness]} state={source.freshness} />
          </div>
        </li>
      </ol>
    </section>
    """
  end

  # ---------------------------------------------------------------- E2

  @doc """
  Shows how fresh a fact is: verified, stale, unknown, or incomplete. Each
  state has its own shape and word.
  """
  attr(:state, :string, values: ~w(verified stale unknown incomplete), required: true)
  attr(:as_of, :string, default: nil, doc: "When the fact was last checked, as text.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec freshness(map()) :: Phoenix.LiveView.Rendered.t()
  def freshness(assigns) do
    ~H"""
    <span class={["jidoka-freshness", @class]} data-state={@state} {@rest}>
      <span class="jidoka-freshness__shape" aria-hidden="true"></span>
      {freshness_label(@state)}<span :if={@as_of}>, {@as_of}</span>
    </span>
    """
  end

  defp freshness_label("verified"), do: "Verified"
  defp freshness_label("stale"), do: "Stale"
  defp freshness_label("unknown"), do: "Not checked"
  defp freshness_label("incomplete"), do: "Partly checked"

  @doc """
  Shows one fact with its freshness, its confidence, and the source that
  supports it.
  """
  attr(:label, :string, required: true)
  attr(:freshness, :string, values: ~w(verified stale unknown incomplete), required: true)
  attr(:confidence, :string, values: [nil, "high", "medium", "low"], default: nil)
  attr(:as_of, :string, default: nil)
  attr(:source_href, :string, default: nil)
  attr(:source_index, :integer, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true, doc: "The value of the fact.")

  @spec fact(map()) :: Phoenix.LiveView.Rendered.t()
  def fact(assigns) do
    ~H"""
    <div class={["jidoka-fact", @class]} data-freshness={@freshness} {@rest}>
      <dt>{@label}</dt>
      <dd>
        <span class="jidoka-fact__value">{render_slot(@inner_block)}</span>
        <a :if={@source_href} href={@source_href} class="jidoka-citation" data-index={@source_index}>
          <span class="jidoka-visually-hidden">Source</span>{@source_index}
        </a>
        <span class="jidoka-fact__meta">
          <.freshness state={@freshness} as_of={@as_of} />
          <span :if={@confidence} class="jidoka-fact__confidence" data-confidence={@confidence}>
            {String.capitalize(@confidence)} confidence
          </span>
        </span>
      </dd>
    </div>
    """
  end

  # ---------------------------------------------------------------- E3

  @doc """
  Shows what an agent remembers, where each memory came from, and controls
  to edit or forget it.
  """
  attr(:id, :string, required: true)
  attr(:agent, :string, required: true)

  attr(:memories, :list,
    required: true,
    doc: "Maps with `:id`, `:text`, `:origin`, and optional `:created` and `:kind`."
  )

  attr(:on_edit, :any, default: nil, doc: "Event for Edit. Sent with `%{\"id\" => memory_id}`.")

  attr(:on_forget, :any,
    default: nil,
    doc: "Event for Forget. Sent with `%{\"id\" => memory_id}`."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec memory_inspector(map()) :: Phoenix.LiveView.Rendered.t()
  def memory_inspector(assigns) do
    ~H"""
    <section id={@id} class={["jidoka-memory", @class]} aria-labelledby={@id <> "-title"} {@rest}>
      <h3 id={@id <> "-title"}>What {@agent} remembers</h3>
      <p :if={@memories == []} class="jidoka-caption">{@agent} has no saved memories.</p>
      <ul :if={@memories != []}>
        <li :for={memory <- @memories} id={@id <> "-" <> memory.id}>
          <Icon.icon name="memory" />
          <div>
            <p>{memory.text}</p>
            <span class="jidoka-caption">{memory_meta(memory)}</span>
          </div>
          <div class="jidoka-actions">
            <Button.button
              :if={@on_edit}
              variant="quiet"
              phx-click={@on_edit}
              phx-value-id={memory.id}
              aria-label={"Edit memory: " <> memory.text}
            >
              Edit
            </Button.button>
            <Button.button
              :if={@on_forget}
              variant="quiet"
              phx-click={@on_forget}
              phx-value-id={memory.id}
              aria-label={"Forget memory: " <> memory.text}
            >
              Forget
            </Button.button>
          </div>
        </li>
      </ul>
    </section>
    """
  end

  defp memory_meta(memory) do
    [memory[:kind], "From " <> memory.origin, memory[:created]]
    |> Enum.reject(&is_nil/1)
    |> Enum.join(" · ")
  end

  # ---------------------------------------------------------------- E4

  @doc """
  Lists the versions of an artifact with the run that made each one, and
  shows a line diff between two versions. Added and removed lines say so
  in text.
  """
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)

  attr(:versions, :list,
    required: true,
    doc: "Maps with `:id`, `:label`, `:run`, and optional `:author` and `:created`."
  )

  attr(:selected, :string, required: true, doc: "The version ID to show.")
  attr(:compare_to, :string, default: nil)

  attr(:diff, :list,
    default: [],
    doc: "Line tuples: `{:same | :added | :removed, text}`."
  )

  attr(:on_select, :any,
    default: nil,
    doc: "Event for a version. Sent with `%{\"id\" => version_id}`."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec artifact_versions(map()) :: Phoenix.LiveView.Rendered.t()
  def artifact_versions(assigns) do
    ~H"""
    <section
      id={@id}
      class={["jidoka-artifact-versions", @class]}
      aria-labelledby={@id <> "-title"}
      {@rest}
    >
      <h3 id={@id <> "-title"}><Icon.icon name="artifact" /> {@title}</h3>
      <ol class="jidoka-artifact-versions__list" aria-label="Versions">
        <li :for={version <- @versions} aria-current={version.id == @selected && "true"}>
          <button
            :if={@on_select}
            type="button"
            phx-click={@on_select}
            phx-value-id={version.id}
            aria-pressed={to_string(version.id == @selected)}
          >
            <strong>{version.label}</strong>
          </button>
          <strong :if={!@on_select}>{version.label}</strong>
          <span class="jidoka-caption">
            Made by run <code class="jidoka-id">{version.run}</code>{version_meta(version)}
          </span>
        </li>
      </ol>
      <figure :if={@diff != []} class="jidoka-line-diff">
        <figcaption>
          Changes from {label_for(@versions, @compare_to)} to {label_for(@versions, @selected)}
        </figcaption>
        <pre><code><span :for={{kind, text} <- @diff} class="jidoka-line-diff__line" data-kind={kind}><span class="jidoka-visually-hidden">{diff_word(kind)}</span><span aria-hidden="true">{diff_mark(kind)}</span>{text}
    </span></code></pre>
      </figure>
    </section>
    """
  end

  defp version_meta(version) do
    [version[:author], version[:created]]
    |> Enum.reject(&is_nil/1)
    |> Enum.map_join(&(" · " <> &1))
  end

  defp label_for(versions, id), do: Enum.find_value(versions, id, &(&1.id == id && &1.label))
  defp diff_word(:added), do: "Added: "
  defp diff_word(:removed), do: "Removed: "
  defp diff_word(:same), do: ""
  defp diff_mark(:added), do: "+ "
  defp diff_mark(:removed), do: "− "
  defp diff_mark(:same), do: "  "

  # ---------------------------------------------------------------- E5

  @doc """
  Shows how the context window is used: system, history, tools, and files.
  At 80 percent it warns. The numbers are also in text.
  """
  attr(:id, :string, required: true)
  attr(:limit, :integer, required: true)

  attr(:parts, :list,
    required: true,
    doc: "`{label, tokens}` tuples, for example `[{\"System\", 1200}, {\"History\", 52000}]`."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec context_meter(map()) :: Phoenix.LiveView.Rendered.t()
  def context_meter(assigns) do
    used = assigns.parts |> Enum.map(&elem(&1, 1)) |> Enum.sum()
    percent = if assigns.limit > 0, do: round(100 * used / assigns.limit), else: 0
    assigns = assign(assigns, used: used, percent: percent, warn: percent >= 80)

    ~H"""
    <div id={@id} class={["jidoka-context-meter", @class]} data-warn={@warn} {@rest}>
      <div class="jidoka-context-meter__head">
        <span>Context window</span>
        <span class="jidoka-numeric">{format(@used)} of {format(@limit)} tokens ({@percent}%)</span>
      </div>
      <div
        class="jidoka-context-meter__bar"
        role="meter"
        aria-label="Context window used"
        aria-valuemin="0"
        aria-valuemax={@limit}
        aria-valuenow={@used}
        aria-valuetext={"#{@percent} percent used"}
      >
        <span
          :for={{{label, tokens}, n} <- Enum.with_index(@parts, 1)}
          data-series={n}
          title={label}
          style={"inline-size: #{if @limit > 0, do: min(100 * tokens / @limit, 100), else: 0}%"}
        ></span>
      </div>
      <ul class="jidoka-context-meter__legend">
        <li :for={{{label, tokens}, n} <- Enum.with_index(@parts, 1)}>
          <span data-series={n} aria-hidden="true"></span>{label}
          <span class="jidoka-numeric">{format(tokens)}</span>
        </li>
      </ul>
      <p :if={@warn} class="jidoka-context-meter__warning" role="status">
        The context window is {@percent}% full. Older history may be summarized or dropped.
      </p>
    </div>
    """
  end

  defp format(n) when n >= 1000, do: "#{Float.round(n / 1000, 1)}k"
  defp format(n), do: to_string(n)

  # ---------------------------------------------------------------- E6

  @doc """
  Shows attachments and context in the composer as chips. Each chip has a
  scope: this turn only, or the whole thread. The person can change the
  scope or remove the chip.
  """
  attr(:id, :string, required: true)

  attr(:items, :list,
    required: true,
    doc: "Maps with `:id`, `:label`, `:kind` (an icon name), and `:scope` (`turn` or `thread`)."
  )

  attr(:on_scope, :any,
    default: nil,
    doc:
      "Event for the scope control. Sent with `%{\"id\" => item_id, \"scope\" => \"turn\" | \"thread\"}`."
  )

  attr(:on_remove, :any, default: nil, doc: "Event for Remove. Sent with `%{\"id\" => item_id}`.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec context_chips(map()) :: Phoenix.LiveView.Rendered.t()
  def context_chips(assigns) do
    ~H"""
    <ul
      id={@id}
      class={["jidoka-context-chips", @class]}
      aria-label="Context for the next message"
      {@rest}
    >
      <li :for={item <- @items} data-scope={item.scope}>
        <Icon.icon name={item[:kind] || "file"} />
        <span class="jidoka-context-chips__label">{item.label}</span>
        <button
          :if={@on_scope}
          type="button"
          class="jidoka-context-chips__scope"
          phx-click={@on_scope}
          phx-value-id={item.id}
          phx-value-scope={if item.scope == "turn", do: "thread", else: "turn"}
          aria-label={"Scope for #{item.label}: #{scope_label(item.scope)}. Change to #{scope_label(if item.scope == "turn", do: "thread", else: "turn")}."}
        >
          {scope_label(item.scope)}
        </button>
        <span :if={!@on_scope} class="jidoka-caption">{scope_label(item.scope)}</span>
        <button
          :if={@on_remove}
          type="button"
          class="jidoka-context-chips__remove"
          phx-click={@on_remove}
          phx-value-id={item.id}
          aria-label={"Remove " <> item.label}
        >
          <Icon.icon name="close" size="12" />
        </button>
      </li>
    </ul>
    """
  end

  defp scope_label("turn"), do: "This turn"
  defp scope_label("thread"), do: "This thread"
end
