defmodule Jidoka.UI.Data do
  @moduledoc "Metrics, record lists, and evidence facts."
  use Phoenix.Component

  alias Jidoka.UI.Chelekom.Anchor

  @doc "Groups metrics in one surface with thin dividers and responsive columns."
  attr(:label, :string, required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec metric_group(map()) :: Phoenix.LiveView.Rendered.t()
  def metric_group(assigns) do
    ~H"""
    <div class={["jidoka-metric-group", @class]} role="group" aria-label={@label} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  @doc """
  Displays a summary metric, optionally linked to its source view.
  Global attributes apply to the anchor when the metric is linked.
  Use the compact presentation to put the value beside its label.
  """
  attr(:label, :string, required: true)
  attr(:value, :any, required: true)
  attr(:description, :string, default: nil)
  attr(:variant, :string, values: ~w(default compact), default: "default")
  attr(:href, :string, default: nil)
  attr(:navigate, :string, default: nil)
  attr(:patch, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec metric(map()) :: Phoenix.LiveView.Rendered.t()
  def metric(assigns) do
    ~H"""
    <%= if @href || @navigate || @patch do %>
      <Anchor.anchor
        href={@href}
        navigate={@navigate}
        patch={@patch}
        class={["jidoka-metric", "jidoka-metric__link", @class]}
        data-variant={@variant}
        {@rest}
      >
        <.metric_content {assigns} />
      </Anchor.anchor>
    <% else %>
      <div class={["jidoka-metric", @class]} data-variant={@variant} {@rest}>
        <.metric_content {assigns} />
      </div>
    <% end %>
    """
  end

  defp metric_content(assigns) do
    ~H"""
    <span class="jidoka-metric__label">{@label}</span>
    <strong class="jidoka-metric__value">{@value}</strong>
    <span :if={@description} class="jidoka-metric__description">{@description}</span>
    """
  end

  @doc "Groups record rows. Put the stream ID and update attribute on this wrapper."
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec record_list(map()) :: Phoenix.LiveView.Rendered.t()
  def record_list(assigns) do
    ~H"""
    <ul class={["jidoka-record-list", @class]} {@rest}>{render_slot(@inner_block)}</ul>
    """
  end

  @doc "Displays a record title, metadata, and actions."
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:title, required: true)
  slot(:meta)
  slot(:inner_block)
  slot(:actions)

  @spec record_row(map()) :: Phoenix.LiveView.Rendered.t()
  def record_row(assigns) do
    ~H"""
    <li class={["jidoka-record-row", @class]} {@rest}>
      <.record_identity>
        <:title>{render_slot(@title)}</:title>
        <:meta :if={@meta != []}>{render_slot(@meta)}</:meta>
        {render_slot(@inner_block)}
      </.record_identity>
      <div :if={@actions != []} class="jidoka-actions">{render_slot(@actions)}</div>
    </li>
    """
  end

  @doc "Displays a record title, metadata, and optional trailing controls inside a row or table cell."
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:title, required: true)
  slot(:meta)
  slot(:actions)
  slot(:inner_block)

  @spec record_identity(map()) :: Phoenix.LiveView.Rendered.t()
  def record_identity(assigns) do
    ~H"""
    <div
      class={[
        "jidoka-record-identity",
        @actions != [] && "jidoka-record-identity--with-actions",
        @class
      ]}
      {@rest}
    >
      <div class="jidoka-record-row__title">{render_slot(@title)}</div>
      <div :if={@meta != []} class="jidoka-record-row__meta">{render_slot(@meta)}</div>
      <div :if={@actions != []} class="jidoka-actions jidoka-record-identity__actions">
        {render_slot(@actions)}
      </div>
      <%= if @actions == [] do %>
        {render_slot(@inner_block)}
      <% else %>
        <div :if={@inner_block != []} class="jidoka-record-identity__content">
          {render_slot(@inner_block)}
        </div>
      <% end %>
    </div>
    """
  end

  @doc "Renders named values as a definition list."
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :item, required: true do
    attr(:label, :string, required: true)
  end

  @spec facts(map()) :: Phoenix.LiveView.Rendered.t()
  def facts(assigns) do
    ~H"""
    <dl class={["jidoka-facts", @class]} {@rest}>
      <div :for={item <- @item}>
        <dt>{item.label}</dt>
        <dd>{render_slot(item)}</dd>
      </div>
    </dl>
    """
  end

  @doc "Displays initials. Set a label when adjacent text does not name the user."
  attr(:initials, :string, required: true)
  attr(:label, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec avatar(map()) :: Phoenix.LiveView.Rendered.t()
  def avatar(assigns) do
    ~H"""
    <span
      class={["jidoka-avatar", @class]}
      role={@label && "img"}
      aria-label={@label}
      aria-hidden={is_nil(@label) && "true"}
      {@rest}
    >{@initials}</span>
    """
  end

  @doc "Lists the people or agents represented by a group of avatars."
  attr(:label, :string, required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :member, required: true do
    attr(:name, :string, required: true)
    attr(:initials, :string, required: true)
  end

  @spec avatar_group(map()) :: Phoenix.LiveView.Rendered.t()
  def avatar_group(assigns) do
    ~H"""
    <ul role="list" aria-label={@label} class={["jidoka-avatar-group", @class]} {@rest}>
      <li :for={member <- @member}>
        <.avatar initials={member.initials} label={member.name} />
      </li>
    </ul>
    """
  end
end
