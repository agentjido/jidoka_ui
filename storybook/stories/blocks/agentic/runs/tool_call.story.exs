defmodule JidokaUIStorybook.Agentic.Runs.ToolCallStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Run.tool_call/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :complete,
        description: "B3. A tool call, collapsed by default. A failed call offers Retry.",
        attributes: %{
          id: "call-fetch",
          name: "web.fetch",
          state: "complete",
          duration: "1.2 s",
          arguments: ~s({"url": "https://example.com/release-notes"}),
          result: ~s({"status": 200, "bytes": 18432})
        }
      },
      %Variation{
        id: :failed,
        attributes: %{
          id: "call-publish",
          name: "release.publish",
          state: "failed",
          attempt: 2,
          duration: "30 s",
          open: true,
          arguments: ~s({"checklist": "rc-12"}),
          error: "Timeout after 30 s. The release desk did not answer.",
          on_retry: "retry_tool_call"
        }
      }
    ]
  end
end
