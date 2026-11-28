defmodule JidokaUIStorybook.Marketing.PricingStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Plan cards with a visible selected recommendation."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.pricing title="Choose a plan">
        <:plan name="Developer" price="Free">
          <p>One workspace.</p>
        </:plan>
        <:plan name="Team" price="$29" interval="/ month" highlight>
          <p>Shared workspaces.</p>
        </:plan>
      </UI.Marketing.pricing>
    </div>
    """
  end
end
