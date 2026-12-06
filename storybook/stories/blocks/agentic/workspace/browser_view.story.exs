defmodule JidokaUIStorybook.Agentic.Workspace.BrowserViewStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Workspace.browser_view/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :default,
        description:
          "W3. The page the agent sees, with a text alternative, and its actions. `on_select` receives `step`.",
        attributes: %{
          id: "browser",
          url: "https://example.com/releases",
          title: "Releases",
          screenshot_alt: "The Releases page lists rc-12 as Draft and rc-11 as Published.",
          current: 3,
          on_select: "select_step",
          actions: [
            %{
              step: 1,
              kind: "navigate",
              target: "https://example.com/releases",
              time: "09:12:01"
            },
            %{step: 2, kind: "click", target: "rc-12", time: "09:12:04"},
            %{
              step: 3,
              kind: "type",
              target: "Release title",
              value: "Spring release",
              time: "09:12:09"
            },
            %{step: 4, kind: "read", target: "Status", time: "09:12:11"}
          ]
        }
      }
    ]
  end
end
