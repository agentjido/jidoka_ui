defmodule JidokaUIStorybook.Agentic.Oversight.SteerStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Oversight.steer/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :running,
        description: "H4. Add guidance, redirect, pause, or stop a running agent.",
        attributes: %{
          id: "steer-1",
          agent: "Research agent",
          step: "Reading source 4 of 9",
          on_steer: "steer",
          on_pause_toggle: "pause_toggle",
          on_stop: "stop_agent"
        }
      }
    ]
  end
end
