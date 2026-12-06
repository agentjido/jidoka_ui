defmodule JidokaUIStorybook.Agentic.Runs.ReplayStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Run.replay/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :replay,
        description: "B10. Step through a past run with a scrubber.",
        attributes: %{
          id: "replay-41",
          position: 2,
          on_seek: "seek",
          on_play_toggle: "toggle_play",
          steps: [
            %{title: "Plan the check", time: "09:41:02"},
            %{title: "Fetch the checklist", time: "09:41:03"},
            %{title: "Verify signatures", time: "09:41:05"}
          ]
        },
        slots: ["<p>The agent read 18 KB from the checklist.</p>"]
      }
    ]
  end
end
