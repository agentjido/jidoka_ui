defmodule JidokaUIStorybook.Actions.CommandPaletteStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Command

  def doc, do: "Open a searchable list of actions with Control+K or Command+K."

  @commands %{
    "releases" => "Release queue opened.",
    "settings" => "Settings opened.",
    "validate" => "Validation queued."
  }

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, :result, nil)}

  @impl Phoenix.LiveView
  def handle_event("run-command", %{"value" => value}, socket) do
    {:noreply, assign(socket, :result, Map.get(@commands, value))}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Command.palette id="example-command" on_select="run-command" shortcut>
        <:action value="releases" label="Go to release queue" group="Navigation" />
        <:action value="settings" label="Open settings" group="Navigation" />
        <:action value="validate" label="Validate release" group="Actions" />
        <:action value="publish" label="Publish release" group="Actions" disabled />
      </Command.palette>
      <p role="status">{@result}</p>
    </div>
    """
  end
end
