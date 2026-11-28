defmodule JidokaUIStorybook.Chelekom.MarqueeStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.Marquee, as: Component

  def doc, do: "Enable motion for a row of labels. The system motion setting takes precedence."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <div class="jidoka-marquee-motion">
        <label><input type="checkbox" /> Animate labels</label>
        <Component.marquee>
          <UI.Badge.badge :for={item <- ~w(LiveView Elixir Jido Phoenix ReqLLM LLMDB)}>
            {item}
          </UI.Badge.badge>
        </Component.marquee>
      </div>
    </div>
    """
  end
end
