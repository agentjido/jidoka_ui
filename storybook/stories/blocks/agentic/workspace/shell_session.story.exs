defmodule JidokaUIStorybook.Agentic.Workspace.ShellSessionStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Workspace.shell_session/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :default,
        description:
          "W2. Commands, output, and exit codes. A risky command waits for approval. `on_decide` receives `id` and `decision`.",
        attributes: %{
          id: "shell",
          on_decide: "decide_command",
          commands: [
            %{
              id: "c1",
              command: "mix test",
              cwd: "~/release",
              state: "complete",
              exit_code: 0,
              output: "96 tests, 0 failures"
            },
            %{
              id: "c2",
              command: "mix format --check-formatted",
              cwd: "~/release",
              state: "failed",
              exit_code: 1,
              output: "lib/release.ex is not formatted"
            },
            %{
              id: "c3",
              command: "git push origin main",
              cwd: "~/release",
              state: "waiting",
              risk: "This pushes 3 commits to the shared main branch."
            }
          ]
        }
      }
    ]
  end
end
