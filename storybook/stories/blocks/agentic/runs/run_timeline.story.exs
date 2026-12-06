defmodule JidokaUIStorybook.Agentic.Runs.RunTimelineStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Run.run_timeline/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :run,
        description:
          "B1. Instructions and actions as steps with status, duration, input, and output.",
        attributes: %{id: "run-42"},
        slots: [
          ~s(<:step title="Plan the check" action="Jido.AI.Plan" state="complete" started="09:41:02" duration="0.8 s" input="Check rc-12" output="4 steps" />),
          ~s(<:step title="Fetch the checklist" action="web.fetch" state="complete" started="09:41:03" duration="1.2 s" />),
          ~s(<:step title="Verify signatures" action="release.verify" state="running" started="09:41:05" />)
        ]
      }
    ]
  end
end
