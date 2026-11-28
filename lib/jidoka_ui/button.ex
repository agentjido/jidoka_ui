defmodule Jidoka.UI.Button do
  @moduledoc "Shared button components."
  use Phoenix.Component

  alias Jidoka.UI.Chelekom.Button, as: Headless

  @doc "Groups related actions under an accessible label. Each button keeps its own keyboard stop."
  attr(:label, :string, required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def group(assigns) do
    ~H"""
    <div role="group" aria-label={@label} class={["jidoka-button-group", @class]} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  @doc "Renders a native action button. Use the filter variant with aria-pressed for filter controls."
  attr(:variant, :string,
    values: ~w(primary secondary quiet danger danger-outline filter),
    default: "primary"
  )

  attr(:type, :string, values: ~w(button submit reset), default: "button")
  attr(:disabled, :boolean, default: false)
  attr(:loading, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global, include: ~w(form name value))

  slot(:start_icon,
    doc: "Decorative icon before the label. The loader takes its place when busy."
  )

  slot(:end_icon, doc: "Decorative icon after the label.")
  slot(:inner_block, required: true)

  def button(assigns) do
    ~H"""
    <Headless.button
      type={@type}
      loading={@loading}
      disabled={@disabled}
      class={["jidoka-button", @class]}
      data-variant={@variant}
      {@rest}
    >
      <:start_icon :if={@start_icon != [] and !@loading}>{render_slot(@start_icon)}</:start_icon>
      <:loader><span class="jidoka-button__spinner"></span></:loader>
      {render_slot(@inner_block)}
      <:end_icon :if={@end_icon != []}>{render_slot(@end_icon)}</:end_icon>
    </Headless.button>
    """
  end
end
