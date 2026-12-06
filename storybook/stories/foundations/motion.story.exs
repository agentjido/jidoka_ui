defmodule JidokaUIStorybook.Foundations.MotionStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc,
    do: "F3. Duration and easing tokens. With reduced motion, every duration is 0 ms."

  @impl Phoenix.LiveView
  def mount(_params, _session, socket), do: {:ok, assign(socket, moved: false)}

  @impl Phoenix.LiveView
  def handle_event("toggle", _params, socket), do: {:noreply, update(socket, :moved, &(!&1))}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-component-preview">
      <UI.Button.button phx-click="toggle" variant="secondary">Move the samples</UI.Button.button>
      <ul class="jidoka-token-scale">
        <li :for={
          {duration, ease} <- [{"instant", "standard"}, {"fast", "enter"}, {"medium", "exit"}]
        }>
          <code class="jidoka-id">--jidoka-duration-{duration}, --jidoka-ease-{ease}</code>
          <span
            class="jidoka-motion-sample"
            data-moved={@moved}
            style={"transition-duration: var(--jidoka-duration-#{duration}); transition-timing-function: var(--jidoka-ease-#{ease})"}
            aria-hidden="true"
          ></span>
        </li>
      </ul>
    </div>
    """
  end
end
