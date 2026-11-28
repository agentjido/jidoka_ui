defmodule Jidoka.UI.Badge do
  @moduledoc "Shared badge components."
  use Phoenix.Component

  alias Jidoka.UI.Chelekom.Badge, as: Headless

  @doc "Displays a short status or category label."
  attr(:tone, :string, values: ~w(neutral info success warning danger), default: "neutral")
  attr(:dot, :boolean, default: true, doc: "Show the decorative status dot.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def badge(assigns) do
    ~H"""
    <Headless.badge
      variant="transparent"
      size="extra_small"
      rounded="extra_small"
      class={["jidoka-badge", @class]}
      data-tone={@tone}
      data-dot={if @dot, do: nil, else: "false"}
      {@rest}
    >
      {render_slot(@inner_block)}
    </Headless.badge>
    """
  end
end
