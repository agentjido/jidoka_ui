defmodule JidokaUIStorybook.ProofBandStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Marketing

  def doc,
    do: "Use verified measures to support a product claim. This band shows one sample release."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <Marketing.stats title="A release review at a glance">
      <:metric label="Required checks" value="3" />
      <:metric label="Approval step" value="1" />
      <:metric label="Decision record" value="1" />
    </Marketing.stats>
    """
  end
end
