defmodule Jidoka.UI.Button do
  @moduledoc "Shared button components."
  use Phoenix.Component

  alias Jidoka.UI.Chelekom.Button, as: Headless

  @doc "Groups related actions under an accessible label. Each button keeps its own keyboard stop."
  attr(:label, :string, required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec group(map()) :: Phoenix.LiveView.Rendered.t()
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

  attr(:stable, :boolean,
    default: false,
    doc: "Keep the button width while loading. The label stays in place and the loader covers it."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global, include: ~w(form name value))

  slot(:start_icon,
    doc: "Decorative icon before the label. The loader takes its place when busy."
  )

  slot(:end_icon, doc: "Decorative icon after the label.")
  slot(:inner_block, required: true)

  @spec button(map()) :: Phoenix.LiveView.Rendered.t()
  def button(assigns) do
    ~H"""
    <Headless.button
      type={@type}
      loading={@loading}
      disabled={@disabled}
      class={["jidoka-button", @class]}
      data-variant={@variant}
      data-stable={@stable && "true"}
      aria-busy={@loading && @stable && "true"}
      {@rest}
    >
      <:start_icon :if={@start_icon != [] and !@loading}>{render_slot(@start_icon)}</:start_icon>
      <:loader><span class="jidoka-button__spinner"></span></:loader>
      {render_slot(@inner_block)}
      <:end_icon :if={@end_icon != []}>{render_slot(@end_icon)}</:end_icon>
    </Headless.button>
    """
  end

  @doc """
  Renders an icon-only button. The visible tooltip is also the accessible name,
  so the name and the hint never differ.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true, doc: "The accessible name and the tooltip text.")
  attr(:icon, :string, required: true, doc: "A `Jidoka.UI.Icon` name.")
  attr(:variant, :string, values: ~w(primary secondary quiet danger), default: "quiet")
  attr(:size, :string, values: ~w(small medium), default: "medium")
  attr(:shortcut, :string, default: nil, doc: "A shortcut hint shown in the tooltip.")
  attr(:type, :string, values: ~w(button submit reset), default: "button")
  attr(:disabled, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global, include: ~w(form name value))

  @spec icon_button(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_button(assigns) do
    ~H"""
    <span class="jidoka-icon-button-wrap">
      <button
        id={@id}
        type={@type}
        disabled={@disabled}
        class={["jidoka-button jidoka-icon-button", @class]}
        data-variant={@variant}
        data-size={@size}
        aria-labelledby={@id <> "-tip"}
        aria-keyshortcuts={@shortcut}
        {@rest}
      >
        <Jidoka.UI.Icon.icon name={@icon} />
      </button>
      <span id={@id <> "-tip"} role="tooltip" class="jidoka-tooltip">
        {@label}<kbd :if={@shortcut} class="jidoka-kbd">{@shortcut}</kbd>
      </span>
    </span>
    """
  end

  @doc """
  Renders a split button: one main action and a menu of related actions.
  Each `<:item>` pushes `on_select` with its `value`.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true, doc: "The main action label.")
  attr(:menu_label, :string, default: "More options")
  attr(:variant, :string, values: ~w(primary secondary), default: "primary")
  attr(:on_click, :string, default: nil, doc: "Event for the main action.")
  attr(:on_select, :string, default: nil, doc: "Event for a menu item. Receives `value`.")
  attr(:disabled, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :item, required: true do
    attr(:value, :string, required: true)
    attr(:disabled, :boolean)
  end

  @spec split(map()) :: Phoenix.LiveView.Rendered.t()
  def split(assigns) do
    ~H"""
    <div id={@id} class={["jidoka-split-button", @class]} data-variant={@variant} {@rest}>
      <button
        type="button"
        class="jidoka-button"
        data-variant={@variant}
        disabled={@disabled}
        phx-click={@on_click}
      >
        {@label}
      </button>
      <Jidoka.UI.Chelekom.Menu.menu
        id={@id <> "-menu"}
        align="end"
        disabled={@disabled}
        trigger_class="jidoka-button jidoka-split-button__trigger"
        popup_class="jidoka-menu"
        item_class="jidoka-menu__item"
      >
        <:trigger>
          <span class="jidoka-visually-hidden">{@menu_label}</span>
          <Jidoka.UI.Icon.icon name="more" />
        </:trigger>
        <Jidoka.UI.Chelekom.Menu.menu_item
          :for={item <- @item}
          disabled={item[:disabled] || false}
          class="jidoka-menu__item"
          phx-click={@on_select}
          phx-value-value={item.value}
          {%{value: item.value}}
        >
          {render_slot(item)}
        </Jidoka.UI.Chelekom.Menu.menu_item>
      </Jidoka.UI.Chelekom.Menu.menu>
    </div>
    """
  end
end
