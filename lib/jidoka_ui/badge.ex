defmodule Jidoka.UI.Badge do
  @moduledoc "Shared badge components."
  use Phoenix.Component

  alias Jidoka.UI.Chelekom.Badge, as: Headless

  @doc "Displays a short status or category label."
  attr(:tone, :string, values: ~w(neutral info success warning danger), default: "neutral")
  attr(:dot, :boolean, default: true, doc: "Show the decorative status dot.")

  attr(:weight, :string,
    values: ~w(subtle outline solid),
    default: "subtle",
    doc: "Visual weight. Use solid for one urgent item in an area."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec badge(map()) :: Phoenix.LiveView.Rendered.t()
  def badge(assigns) do
    ~H"""
    <Headless.badge
      variant="transparent"
      size="extra_small"
      rounded="extra_small"
      class={["jidoka-badge", @class]}
      data-tone={@tone}
      data-dot={if @dot, do: nil, else: "false"}
      data-weight={if @weight == "subtle", do: nil, else: @weight}
      {@rest}
    >
      {render_slot(@inner_block)}
    </Headless.badge>
    """
  end

  @doc """
  Shows a count next to a label, such as open approvals on a tab.
  The text alternative states the full meaning.
  """
  attr(:count, :integer, required: true)
  attr(:max, :integer, default: 99, doc: "Show `max+` above this value.")
  attr(:label, :string, required: true, doc: ~s|The counted noun, such as "waiting approvals".|)
  attr(:tone, :string, values: ~w(neutral info warning danger), default: "neutral")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec counter(map()) :: Phoenix.LiveView.Rendered.t()
  def counter(assigns) do
    ~H"""
    <span class={["jidoka-counter", @class]} data-tone={@tone} {@rest}>
      <span aria-hidden="true">{if @count > @max, do: "#{@max}+", else: @count}</span>
      <span class="jidoka-visually-hidden">{@count} {@label}</span>
    </span>
    """
  end

  @doc "Shows a label that the user can remove. `on_remove` receives `value`."
  attr(:value, :string, required: true)

  attr(:on_remove, :string,
    default: nil,
    doc: "Requests removal of the label with the supplied `value`."
  )

  attr(:remove_label, :string, default: nil, doc: ~s|Defaults to "Remove <label text>".|)
  attr(:text, :string, required: true)
  attr(:tone, :string, values: ~w(neutral info success warning danger), default: "neutral")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec label(map()) :: Phoenix.LiveView.Rendered.t()
  def label(assigns) do
    ~H"""
    <span class={["jidoka-label", @class]} data-tone={@tone} {@rest}>
      {@text}
      <button
        :if={@on_remove}
        type="button"
        class="jidoka-label__remove"
        aria-label={@remove_label || "Remove #{@text}"}
        phx-click={@on_remove}
        phx-value-value={@value}
        value={@value}
      >
        <Jidoka.UI.Icon.icon name="close" size="12" />
      </button>
    </span>
    """
  end
end
