defmodule JidokaUIStorybook.Agentic.Runs.DirectiveQueueStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Run.directive_queue/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :queue,
        description: "B8. Pending, running, and completed directives with Cancel and Retry.",
        attributes: %{
          id: "directives",
          on_cancel: "cancel_directive",
          on_retry: "retry_directive",
          directives: [
            %{id: "d1", kind: "Emit", target: "release.ready", state: "pending"},
            %{id: "d2", kind: "Spawn", target: "notes-writer", state: "running", time: "4 s"},
            %{id: "d3", kind: "Schedule", target: "nightly-check", state: "complete"},
            %{
              id: "d4",
              kind: "Enqueue",
              target: "release.verify",
              state: "failed",
              detail: "The key server did not answer."
            }
          ]
        }
      }
    ]
  end
end
