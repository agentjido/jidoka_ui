defmodule JidokaUIStorybook.Agentic.Runs.StreamControlsStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Run.stream_controls/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :streaming,
        description:
          "B4. Stop while the agent writes. Continue after a stop. The status is a polite live region.",
        attributes: %{id: "stream-1", state: "streaming", tokens: 412, on_stop: "stop_stream"}
      },
      %Variation{
        id: :stopped,
        attributes: %{
          id: "stream-1",
          state: "stopped",
          tokens: 412,
          on_continue: "continue_stream"
        }
      }
    ]
  end
end
