defmodule JidokaUIStorybook.Agentic.Runs.SignalLogStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Run.signal_log/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :following,
        description: "B7. Signals with filters and live follow. The list is a log region.",
        attributes: %{
          id: "signals",
          following: true,
          on_filter: "filter_signals",
          on_follow_change: "follow_signals",
          signals: [
            %{
              id: 1,
              type: "jido.agent.cmd.run",
              source: "/agents/release",
              subject: "rc-12",
              time: "09:41:02",
              data: ~s({"step": 1})
            },
            %{
              id: 2,
              type: "jido.action.complete",
              source: "/actions/web.fetch",
              subject: "checklist",
              time: "09:41:04",
              data: ~s({"bytes": 18432})
            },
            %{
              id: 3,
              type: "jido.action.error",
              source: "/actions/release.verify",
              subject: "key-a",
              time: "09:41:06"
            }
          ]
        }
      }
    ]
  end
end
