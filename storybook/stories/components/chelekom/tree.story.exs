defmodule JidokaUIStorybook.Chelekom.TreeStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Tree, as: Example

  def doc, do: "Expand and select items with the keyboard."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.tree
        id="example-tree"
        aria_label="Source files"
        nodes={[
          %{
            value: "release",
            label: "Release",
            children: [
              %{value: "checks", label: "Checks"},
              %{value: "notes", label: "Notes"}
            ]
          },
          %{value: "operations", label: "Operations"}
        ]}
        expanded={["release"]}
        selected={["checks"]}
      />
    </div>
    """
  end
end
