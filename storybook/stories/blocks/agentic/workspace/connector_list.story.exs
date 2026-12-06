defmodule JidokaUIStorybook.Agentic.Workspace.ConnectorListStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Workspace.connector_list/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :default,
        description:
          "W4. Connected services and MCP servers with scopes, tool counts, and health. `on_test` and `on_reconnect` receive `id`.",
        attributes: %{
          id: "connectors",
          on_test: "test_connector",
          on_reconnect: "reconnect",
          connectors: [
            %{
              id: "gh",
              name: "GitHub",
              kind: "oauth",
              scopes: ["repo:read", "pull_requests:write"],
              tools: 12,
              health: "ok",
              checked: "2 minutes ago"
            },
            %{
              id: "fs",
              name: "Workspace files",
              kind: "mcp",
              tools: 6,
              health: "degraded",
              checked: "just now"
            },
            %{
              id: "jira",
              name: "Jira",
              kind: "api key",
              scopes: ["issues:read"],
              tools: 4,
              health: "down",
              checked: "1 hour ago"
            }
          ]
        }
      }
    ]
  end
end
