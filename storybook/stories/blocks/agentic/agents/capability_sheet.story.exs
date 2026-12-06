defmodule JidokaUIStorybook.Agentic.Agents.CapabilitySheetStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Agent.capability_sheet/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :default,
        description:
          "A3. Tools with scope and access, the budget, and limits. Write and admin access have a text mark and a symbol.",
        attributes: %{
          id: "caps",
          agent: "Release agent",
          on_edit: "edit_permissions",
          tools: [
            %{name: "fs.read", scope: "workspace/", access: "read"},
            %{name: "release.publish", scope: "rc-*", access: "write"},
            %{name: "secrets.rotate", access: "admin"}
          ],
          budget: %{used: 12.4, limit: 20, unit: "USD", period: "day"},
          limits: [{"Runs at once", "2"}, {"Run timeout", "15 minutes"}]
        }
      }
    ]
  end
end
