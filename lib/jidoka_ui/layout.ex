defmodule Jidoka.UI.Layout do
  @moduledoc "Page structure and surface roles for application layouts."
  use Phoenix.Component

  alias Jidoka.UI.Chelekom.Card

  @doc "Wraps an application page with a header and optional footer."
  attr(:header_tone, :string, values: ~w(surface contrast), default: "surface")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:brand, required: true)
  slot(:navigation)
  slot(:actions)
  slot(:footer)
  slot(:inner_block, required: true)

  @spec shell(map()) :: Phoenix.LiveView.Rendered.t()
  def shell(assigns) do
    ~H"""
    <div class={["jidoka-shell", @class]} {@rest}>
      <header class="jidoka-shell__header" data-tone={@header_tone}>
        {render_slot(@brand)}
        {render_slot(@navigation)}
        <div :if={@actions != []} class="jidoka-actions">{render_slot(@actions)}</div>
      </header>
      <main class="jidoka-shell__main">{render_slot(@inner_block)}</main>
      <footer :if={@footer != []} class="jidoka-shell__footer">{render_slot(@footer)}</footer>
    </div>
    """
  end

  @doc """
  Makes its content respond to its own width, not to the viewport.

  Children with `data-jidoka-narrow="hide"` hide when the container is
  30rem or narrower. Children with `data-jidoka-narrow="only"` show only then.
  """
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec container(map()) :: Phoenix.LiveView.Rendered.t()
  def container(assigns) do
    ~H"""
    <div class={["jidoka-container", @class]} {@rest}>{render_slot(@inner_block)}</div>
    """
  end

  @doc "Renders a page title with optional back navigation, description, metadata, and actions."
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:back, doc: "A link to the parent page or collection.")
  slot(:meta, doc: "Status, source, or other context about the page.")
  slot(:actions)

  @spec page_header(map()) :: Phoenix.LiveView.Rendered.t()
  def page_header(assigns) do
    ~H"""
    <header class={["jidoka-page-header", @class]} {@rest}>
      <div class="jidoka-page-header__title">
        <div :if={@back != []} class="jidoka-page-header__back">{render_slot(@back)}</div>
        <h1>{@title}</h1>
        <p :if={@description}>{@description}</p>
        <div :if={@meta != []} class="jidoka-page-header__meta">{render_slot(@meta)}</div>
      </div>
      <div :if={@actions != []} class="jidoka-actions">{render_slot(@actions)}</div>
    </header>
    """
  end

  @doc "Groups related content. Use the inline surface for sections separated by page spacing."
  attr(:id, :string, default: nil)

  attr(:surface, :string,
    values: ~w(work-plane well floating accent inline),
    default: "work-plane"
  )

  attr(:title, :string, default: nil)
  attr(:title_level, :string, values: ~w(h2 h3 h4), default: "h2")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec panel(map()) :: Phoenix.LiveView.Rendered.t()
  def panel(assigns) do
    ~H"""
    <Card.card
      id={@id}
      title_level={@title_level}
      class={["jidoka-panel", @class]}
      data-surface={@surface}
      {@rest}
    >
      <:title :if={@title}>{@title}</:title>
      {render_slot(@inner_block)}
    </Card.card>
    """
  end

  @doc "Places a secondary rail next to the main work area."
  attr(:rail_label, :string, required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)
  slot(:rail, required: true)

  @spec split(map()) :: Phoenix.LiveView.Rendered.t()
  def split(assigns) do
    ~H"""
    <div class={["jidoka-split", @class]} {@rest}>
      <div class="jidoka-stack">{render_slot(@inner_block)}</div>
      <aside class="jidoka-stack" aria-label={@rail_label}>{render_slot(@rail)}</aside>
    </div>
    """
  end

  @doc """
  Places navigation and an optional secondary rail around a work area.
  The navigation slot is hidden at narrow widths. Give users a second way
  to reach the same routes, such as a drawer in the shell header.
  """
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:navigation)
  slot(:rail)
  slot(:inner_block, required: true)

  @spec workspace(map()) :: Phoenix.LiveView.Rendered.t()
  def workspace(assigns) do
    ~H"""
    <div
      class={["jidoka-workspace", @class]}
      data-navigation={@navigation != []}
      data-rail={@rail != []}
      {@rest}
    >
      <div :if={@navigation != []} class="jidoka-workspace__navigation">
        {render_slot(@navigation)}
      </div>
      <div class="jidoka-stack">{render_slot(@inner_block)}</div>
      <div :if={@rail != []} class="jidoka-workspace__rail">{render_slot(@rail)}</div>
    </div>
    """
  end

  @doc "Groups related filters or actions and lets them wrap."
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec toolbar(map()) :: Phoenix.LiveView.Rendered.t()
  def toolbar(assigns) do
    ~H"""
    <div class={["jidoka-toolbar", @class]} {@rest}>{render_slot(@inner_block)}</div>
    """
  end
end
