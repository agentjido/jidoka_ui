defmodule JidokaUIStorybook.Chelekom.TreeSelectStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.TreeSelect, as: Example
  alias Jidoka.UI.Chelekom.Tree

  def doc, do: "Choose a category from a hierarchy."

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, :category, nil)}

  @impl Phoenix.LiveView
  def handle_event("category", %{"values" => [value]}, socket) do
    labels = %{"release" => "Release", "checks" => "Checks"}
    {:noreply, assign(socket, :category, Map.get(labels, value))}
  end

  def handle_event("category", _, socket), do: {:noreply, assign(socket, :category, nil)}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.tree_select id="example-tree-select" label={@category} placeholder="Choose a category">
        <Tree.tree
          id="example-select-tree"
          aria_label="Categories"
          expanded={["release"]}
          nodes={[
            %{value: "release", label: "Release", children: [%{value: "checks", label: "Checks"}]}
          ]}
          on_select="category"
        />
      </Example.tree_select>
    </div>
    """
  end
end
