defmodule Jidoka.UI.Billing do
  @moduledoc "Account and billing summaries for host-owned records."
  use Phoenix.Component

  alias Jidoka.UI.{Data, Feedback, Layout}

  @doc "Shows one account, invoice, or credit. Pass amounts and masked references as display text."
  attr(:title, :string, required: true)
  attr(:label, :string, required: true)
  attr(:reference, :string, required: true)
  attr(:amount, :string, default: nil)
  attr(:state, :string, default: "ready")
  attr(:state_label, :string, required: true)
  attr(:surface, :string, values: ~w(work-plane well floating), default: "work-plane")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:details)
  slot(:actions)

  @spec summary(map()) :: Phoenix.LiveView.Rendered.t()
  def summary(assigns) do
    ~H"""
    <Layout.panel title={@title} surface={@surface} class={@class} {@rest}>
      <div class="jidoka-stack">
        <Data.facts>
          <:item label={@label}><span class="jidoka-operator-meta">{@reference}</span></:item>
          <:item :if={@amount} label="Total"><strong>{@amount}</strong></:item>
          <:item label="Status">
            <Feedback.status_indicator state={@state} label={@state_label} />
          </:item>
        </Data.facts>
        {render_slot(@details)}
        <div :if={@actions != []} class="jidoka-actions">{render_slot(@actions)}</div>
      </div>
    </Layout.panel>
    """
  end
end
