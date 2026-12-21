defmodule Jidoka.UI.RecordDetail do
  @moduledoc "Read-only record details and related actions."
  use Phoenix.Component

  alias Jidoka.UI.{Badge, Data, Layout}

  @doc """
  Presents one record in a page, drawer, or dialog. Pass display values
  and supply actions through the slot. The host owns access and effects.
  """
  attr(:title, :string, required: true)
  attr(:title_level, :string, values: ~w(h2 h3 h4), default: "h2")
  attr(:description, :string, default: nil)
  attr(:initials, :string, default: nil)
  attr(:status, :string, default: nil)
  attr(:tone, :string, values: ~w(neutral info success warning danger), default: "neutral")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :fact do
    attr(:label, :string, required: true)
  end

  slot(:media)
  slot(:actions)

  @spec details(map()) :: Phoenix.LiveView.Rendered.t()
  def details(assigns) do
    ~H"""
    <Layout.panel title={@title} title_level={@title_level} class={@class} {@rest}>
      <div class="jidoka-stack">
        <div :if={@initials || @status} class="jidoka-toolbar">
          <Data.avatar :if={@initials} initials={@initials} />
          <Badge.badge :if={@status} tone={@tone}>{@status}</Badge.badge>
        </div>
        <p :if={@description}>{@description}</p>
        {render_slot(@media)}
        <Data.facts :if={@fact != []}>
          <:item :for={fact <- @fact} label={fact.label}>{render_slot(fact)}</:item>
        </Data.facts>
        <div :if={@actions != []} class="jidoka-actions">{render_slot(@actions)}</div>
      </div>
    </Layout.panel>
    """
  end
end
