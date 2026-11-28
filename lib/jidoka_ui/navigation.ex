defmodule Jidoka.UI.Navigation do
  @moduledoc "Links, navigation groups, disclosures, and popovers."
  use Phoenix.Component

  alias Jidoka.UI.Chelekom.{Anchor, Pagination, Popover}

  @doc "Renders grouped sidebar links. Provide items in display order and group related items together."
  attr(:label, :string, required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:header)
  slot(:footer)

  slot :item, required: true do
    attr(:label, :string, required: true)
    attr(:group, :string)
    attr(:href, :string)
    attr(:navigate, :string)
    attr(:patch, :string)
    attr(:action, :any, doc: "Optional LiveView command on the link.")
    attr(:current, :boolean)
    attr(:icon, :string, doc: "Optional decorative symbol.")
  end

  def sidebar(assigns) do
    assigns = assign(assigns, :groups, Enum.chunk_by(assigns.item, & &1[:group]))

    ~H"""
    <aside class={["jidoka-sidebar", @class]} {@rest}>
      <div :if={@header != []} class="jidoka-sidebar__edge">{render_slot(@header)}</div>
      <nav aria-label={@label}>
        <div :for={group <- @groups} class="jidoka-sidebar__group">
          <p :if={hd(group)[:group]}>{hd(group)[:group]}</p>
          <ul>
            <li :for={item <- group}>
              <Jidoka.UI.Navigation.link
                href={item[:href]}
                navigate={item[:navigate]}
                patch={item[:patch]}
                phx-click={item[:action]}
                current={item[:current] || false}
                variant="nav"
              >
                <span :if={item[:icon]} aria-hidden="true">{item.icon}</span>
                <span>{item.label}</span>
                {if item[:inner_block], do: render_slot(item)}
              </Jidoka.UI.Navigation.link>
            </li>
          </ul>
        </div>
      </nav>
      <div :if={@footer != []} class="jidoka-sidebar__edge">{render_slot(@footer)}</div>
    </aside>
    """
  end

  @doc "Links to sections on the same page. The hook marks the current section as the reader scrolls."
  attr(:id, :string, required: true)
  attr(:label, :string, default: "On this page")

  attr(:offset, :integer,
    default: 96,
    doc: "Distance from the top of the viewport to check for headings."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :item, required: true do
    attr(:label, :string, required: true)
    attr(:section, :string, required: true, doc: "ID of the section, in page order.")
  end

  def section_nav(assigns) do
    ~H"""
    <nav
      id={@id}
      aria-label={@label}
      class={["jidoka-section-nav", @class]}
      phx-hook="JidokaSectionNav"
      data-offset={@offset}
      {@rest}
    >
      <ul>
        <li :for={item <- @item}>
          <a href={"##{item.section}"} data-section={item.section}>{item.label}</a>
        </li>
      </ul>
    </nav>
    """
  end

  @doc "Renders a navigation link with an optional button appearance."
  attr(:href, :string, default: nil)
  attr(:navigate, :string, default: nil)
  attr(:patch, :string, default: nil)
  attr(:variant, :string, values: ~w(text nav primary secondary quiet), default: "text")
  attr(:current, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global, include: ~w(download hreflang referrerpolicy rel target))
  slot(:inner_block, required: true)

  def link(assigns) do
    ~H"""
    <Anchor.anchor
      href={@href}
      navigate={@navigate}
      patch={@patch}
      class={[
        "jidoka-link",
        @variant in ["primary", "secondary", "quiet"] && "jidoka-button",
        @class
      ]}
      data-variant={@variant}
      aria-current={@current && "page"}
      {@rest}
    >
      {render_slot(@inner_block)}
    </Anchor.anchor>
    """
  end

  @doc "Names a navigation group. Use a distinct label for each group on a page."
  attr(:label, :string, required: true)
  attr(:variant, :string, values: ~w(links tabs breadcrumbs pagination), default: "links")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:item, required: true)

  def nav(assigns) do
    ~H"""
    <nav aria-label={@label} class={["jidoka-nav", @class]} data-variant={@variant} {@rest}>
      <ul>
        <li :for={item <- @item}>{render_slot(item)}</li>
      </ul>
    </nav>
    """
  end

  @doc "Shows more information or actions with a native keyboard-operable summary."
  attr(:open, :boolean, default: false)
  attr(:popup, :boolean, default: false)
  attr(:variant, :string, values: ~w(default section), default: "default")
  attr(:class, :any, default: nil)
  attr(:summary_attrs, :map, default: %{}, doc: "Attributes on the focusable summary.")
  attr(:body_class, :any, default: nil, doc: "Extra classes on the disclosure body.")
  attr(:rest, :global, include: ~w(name))
  slot(:summary, required: true)
  slot(:inner_block, required: true)

  def disclosure(assigns) do
    ~H"""
    <details
      open={@open}
      class={["jidoka-disclosure", @class]}
      data-popup={@popup}
      data-variant={@variant}
      {@rest}
    >
      <summary {@summary_attrs}>{render_slot(@summary)}</summary>
      <div class={["jidoka-disclosure__body", @body_class]}>{render_slot(@inner_block)}</div>
    </details>
    """
  end

  @doc "Opens a named, anchored panel. The browser keeps it open during LiveView updates."
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)
  attr(:align, :string, values: ~w(start center end), default: "end")
  attr(:trigger_attrs, :map, default: %{}, doc: "ID and HTML attributes for the trigger button.")
  attr(:trigger_class, :any, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:trigger, required: true)
  slot(:inner_block, required: true)

  def popover(assigns) do
    ~H"""
    <Popover.popover
      id={@id}
      align={@align}
      class={["jidoka-popover", @class]}
      trigger_attrs={@trigger_attrs}
      trigger_class={["jidoka-button", @trigger_class]}
      data-jidoka-popover
      {@rest}
    >
      <:trigger>{render_slot(@trigger)}</:trigger>
      <:title>{@title}</:title>
      {render_slot(@inner_block)}
    </Popover.popover>
    """
  end

  @doc "Paginates a host collection using links or a LiveView event with a page number."
  attr(:id, :string, default: nil)
  attr(:label, :string, default: "Pagination")
  attr(:page, :integer, required: true)
  attr(:total, :integer, required: true)
  attr(:on_select, :string, default: nil)
  attr(:href, :any, default: nil)
  attr(:edges, :boolean, default: false)
  attr(:disabled, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  def pagination(assigns) do
    ~H"""
    <Pagination.pagination
      :if={@total > 1}
      id={@id}
      label={@label}
      page={@page}
      total={@total}
      on_select={@on_select}
      href={@href}
      disabled={@disabled}
      show_edges={@edges}
      previous_label="Previous"
      next_label="Next"
      first_label="First"
      last_label="Last"
      class={["jidoka-pagination", @class]}
      control_class="jidoka-button"
      {@rest}
    />
    """
  end
end
