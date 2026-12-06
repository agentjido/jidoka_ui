defmodule JidokaUIStorybook.Agentic.Runs.TreeViewStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Run.tree_view/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :behavior_tree,
        description: "B6. A behavior tree with the active path and a failed branch.",
        attributes: %{
          label: "Release behavior tree",
          nodes: [
            %{
              id: "root",
              label: "Publish release",
              kind: "sequence",
              state: "active",
              children: [
                %{id: "c1", label: "Checklist is current", kind: "condition", state: "success"},
                %{
                  id: "s1",
                  label: "Verify",
                  kind: "selector",
                  state: "active",
                  children: [
                    %{id: "a1", label: "Verify with key A", kind: "action", state: "failure"},
                    %{id: "a2", label: "Verify with key B", kind: "action", state: "active"}
                  ]
                },
                %{id: "a3", label: "Publish", kind: "action", state: "idle"}
              ]
            }
          ]
        }
      }
    ]
  end
end
