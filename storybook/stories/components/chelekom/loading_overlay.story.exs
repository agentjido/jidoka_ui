defmodule JidokaUIStorybook.Chelekom.LoadingOverlayStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.LoadingOverlay, as: Example

  def doc, do: "Show a local busy state while a check runs."

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, :busy, false)}
  @impl Phoenix.LiveView
  def handle_event("toggle", _, socket), do: {:noreply, update(socket, :busy, &(!&1))}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <button type="button" class="jidoka-button" phx-click="toggle">{if @busy,
        do: "Cancel check",
        else: "Run check"}</button>
      <section
        style="position: relative; min-block-size: 5rem; margin-block-start: 0.5rem;"
        aria-busy={to_string(@busy)}
      >
        <p>Last check completed at 10:42.</p>
        <Example.loading_overlay visible={@busy}>Checking status…</Example.loading_overlay>
      </section>
    </div>
    """
  end
end
