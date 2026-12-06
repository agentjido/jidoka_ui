defmodule JidokaUIStorybook.Agentic.Operations.HealthTreeStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Operations.health_tree/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :default,
        description:
          "O3. Agent server processes under their supervisors, with restarts and the last crash. `on_restart` receives `id`.",
        attributes: %{
          id: "health",
          on_restart: "restart_process",
          processes: [
            %{
              id: "sup",
              name: "Jido.AgentSupervisor",
              state: "running",
              restarts: 0,
              children: [
                %{id: "p1", name: "ReleaseAgent", state: "running", restarts: 1, since: "09:12"},
                %{
                  id: "p2",
                  name: "Researcher",
                  state: "crashed",
                  restarts: 3,
                  last_error: "** (Mint.TransportError) timeout"
                },
                %{id: "p3", name: "Writer", state: "restarting", restarts: 1}
              ]
            }
          ]
        }
      }
    ]
  end
end
