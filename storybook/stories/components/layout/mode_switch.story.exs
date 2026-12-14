defmodule JidokaUIStorybook.Layout.ModeSwitchStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Choose a color mode. The host applies it to its theme scope."

  @impl Phoenix.LiveView
  def mount(_, session, socket),
    do:
      {:ok,
       assign(socket,
         mode: "system",
         palette: to_string(session["theme"] || UI.Theme.default_palette())
       )}

  @impl Phoenix.LiveView
  def handle_event("set-mode", %{"mode" => mode}, socket) when mode in ~w(system light dark) do
    {:noreply, assign(socket, :mode, mode)}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Theme.scope id="mode-switch-preview" mode={@mode} palette={@palette}>
        <UI.Layout.panel title="Appearance">
          <form phx-change="set-mode">
            <UI.Theme.mode_switch id="example-mode-switch" value={@mode} />
          </form>
        </UI.Layout.panel>
      </UI.Theme.scope>
    </div>
    """
  end
end
