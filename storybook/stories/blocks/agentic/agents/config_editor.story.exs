defmodule JidokaUIStorybook.Agentic.Agents.ConfigEditorStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Agent.config_editor/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :default,
        description:
          "A4. Edit instructions, model, tools, and memory. The table lists each change from the saved version. The host computes `changes` on `on_change`.",
        attributes: %{
          id: "agent-config",
          version: 7,
          on_change: "draft_agent",
          on_submit: "save_agent",
          instructions:
            "Publish release candidates after all checks pass. Ask before you publish to production.",
          model: "claude-sonnet-5-5",
          models: [
            {"Claude Sonnet 5.5", "claude-sonnet-5-5"},
            {"Claude Haiku 5.5", "claude-haiku-5-5"}
          ],
          tools: [
            {"web.fetch", "web.fetch", true},
            {"release.publish", "release.publish", true},
            {"fs.write", "fs.write", false}
          ],
          memory: true,
          changes: [
            {"Model", "claude-haiku-5-5", "claude-sonnet-5-5"},
            {"Tools", "web.fetch", "web.fetch, release.publish"}
          ]
        }
      }
    ]
  end
end
