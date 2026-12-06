defmodule JidokaUIStorybook.Agentic.Workspace.WorkflowCanvasStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Workspace.workflow_canvas/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :default,
        description:
          "W5. Steps in columns with live state. Each step names where it goes next, with branch labels, so the graph reads as a list.",
        attributes: %{
          id: "flow",
          label: "Release workflow",
          selected: "review",
          on_select: "select_step",
          nodes: [
            %{id: "fetch", label: "Fetch changes", rank: 1, state: "complete", next: ["draft"]},
            %{
              id: "draft",
              label: "Draft notes",
              rank: 2,
              state: "complete",
              next: ["review", "lint"]
            },
            %{
              id: "lint",
              label: "Lint notes",
              rank: 3,
              state: "failed",
              next: [{"draft", "retry"}]
            },
            %{
              id: "review",
              label: "Human review",
              rank: 3,
              state: "waiting",
              next: [{"publish", "approved"}, {"draft", "changes"}]
            },
            %{id: "publish", label: "Publish", rank: 4, state: "pending"}
          ]
        }
      }
    ]
  end
end
