defmodule JidokaUIStorybook.Foundations.SizesStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "F4. Icon and avatar sizes: 12, 16, 20, 24, and 32 px."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-component-preview">
      <ul class="jidoka-token-scale">
        <li :for={size <- ~w(12 16 20 24 32)}>
          <code class="jidoka-id">--jidoka-size-{size}</code>
          <UI.Icon.icon name="agent" size={size} />
          <UI.Feedback.status_indicator state="running" />
        </li>
      </ul>
    </div>
    """
  end
end
