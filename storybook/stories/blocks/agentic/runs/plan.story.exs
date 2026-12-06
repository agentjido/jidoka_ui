defmodule JidokaUIStorybook.Agentic.Runs.PlanStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Run.plan/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :revised,
        description: "B5. The plan, the current step, and changes to the plan in text.",
        attributes: %{revision: "Revision 2, changed at 09:42"},
        slots: [
          ~s(<:step title="Read the release checklist" state="complete" />),
          ~s(<:step title="Check the signatures" state="current" change="revised" note="The agent added a second key after a failed check." />),
          ~s(<:step title="Ask for publish approval" change="added" />),
          ~s(<:step title="Email the release desk" change="removed" />)
        ]
      }
    ]
  end
end
