defmodule JidokaUIStorybook.Foundations.SpacingStory do
  use PhoenixStorybook.Story, :example

  def doc,
    do:
      "F2. A numeric spacing scale. The role tokens --jidoka-space and --jidoka-panel-padding use it."

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns = assign(assigns, :steps, [2, 4, 6, 8, 12, 16, 24, 32])

    ~H"""
    <div class="jidoka-preview jidoka-component-preview">
      <ul class="jidoka-token-scale">
        <li :for={step <- @steps}>
          <code class="jidoka-id">--jidoka-space-{step}</code>
          <span
            class="jidoka-token-bar"
            style={"inline-size: var(--jidoka-space-#{step})"}
            aria-hidden="true"
          ></span>
          <span class="jidoka-caption jidoka-numeric">{step} px</span>
        </li>
      </ul>
    </div>
    """
  end
end
