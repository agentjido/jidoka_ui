defmodule JidokaUIStorybook.FlowBuilderStory do
  use PhoenixStorybook.Story, :example

  import Jidoka.UI.Icon, only: [icon: 1]
  alias Jidoka.UI.Button
  alias Jidoka.UI.FlowBuilder.Graph

  def doc,
    do:
      "Edit a release review on an Easel canvas. Load the jury example to try the deliberation flow. Changes stay in this session."

  defp example do
    Graph.new!("flow-builder", [
      %{id: "changes", kind: "step", label: "Read changes", x: 24, y: 120},
      %{id: "review", kind: "map", label: "Review code", x: 254, y: 40, data: "changes"},
      %{id: "checks", kind: "parallel", label: "Run checks", x: 254, y: 200, data: "changes"},
      %{
        id: "decide",
        kind: "choice",
        label: "Release gate",
        x: 484,
        y: 120,
        data: "review",
        needs: ["checks"]
      }
    ])
  end

  defp jury do
    Graph.new!("flow-builder", [
      %{id: "discussion", kind: "reduce", label: "Discussion", x: 24, y: 40},
      %{id: "beliefs", kind: "map", label: "Update beliefs", x: 254, y: 40, data: "discussion"},
      %{id: "votes", kind: "map", label: "Cast votes", x: 254, y: 200, data: "beliefs"},
      %{id: "consensus", kind: "step", label: "Consensus", x: 484, y: 200, data: "votes"}
    ])
  end

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    graph = example()
    {:ok, assign(socket, graph: %{graph | selected: "decide"}, undo: [], error: nil)}
  end

  @impl Phoenix.LiveView
  def handle_event("edit", event, socket) do
    case Graph.change(socket.assigns.graph, event) do
      {:ok, graph} -> store(socket, graph)
      {:error, error} -> {:noreply, assign(socket, :error, error)}
    end
  end

  def handle_event("reset", _, socket) do
    store(socket, %{example() | selected: "decide", revision: socket.assigns.graph.revision + 1})
  end

  def handle_event("jury", _, socket) do
    store(socket, %{jury() | selected: "beliefs", revision: socket.assigns.graph.revision + 1})
  end

  def handle_event("new", _, socket) do
    store(socket, %{Graph.new!("flow-builder", []) | revision: socket.assigns.graph.revision + 1})
  end

  def handle_event("undo", _, %{assigns: %{undo: [prev | rest]}} = socket) do
    graph = %{prev | revision: socket.assigns.graph.revision + 1, pending: nil}
    {:noreply, assign(socket, graph: graph, undo: rest, error: nil)}
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  defp store(socket, graph) do
    %{graph: prev, undo: undo} = socket.assigns

    history =
      if prev.nodes == graph.nodes and prev.layout == graph.layout,
        do: undo,
        else: [prev | Enum.take(undo, 29)]

    {:noreply, assign(socket, graph: graph, undo: history, error: nil)}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview">
      <Jidoka.UI.FlowBuilder.board graph={@graph} label="Flow builder" on_change="edit" error={@error}>
        <:actions>
          <Button.button variant="quiet" phx-click="undo" disabled={@undo == []}>
            <:start_icon><.icon name="undo" /></:start_icon>
            Undo
          </Button.button>
          <Button.button variant="quiet" phx-click="reset">Reset</Button.button>
          <Button.button variant="secondary" phx-click="jury">Load jury</Button.button>
          <Button.button variant="secondary" phx-click="new">New flow</Button.button>
        </:actions>
      </Jidoka.UI.FlowBuilder.board>
    </div>
    """
  end
end
