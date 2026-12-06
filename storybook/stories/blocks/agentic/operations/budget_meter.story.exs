defmodule JidokaUIStorybook.Agentic.Operations.BudgetMeterStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Operations.budget_meter/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :ok,
        description:
          "O2. Progress to a limit. It warns before the stop and states what happens at the limit. The warning bar has stripes, not only a new color.",
        attributes: %{id: "budget-ok", label: "Daily budget", used: 6, limit: 20, unit: "USD"}
      },
      %Variation{
        id: :warning,
        attributes: %{
          id: "budget-warn",
          label: "Daily budget",
          used: 17,
          limit: 20,
          unit: "USD",
          resets: "at 00:00 UTC",
          on_raise: "raise_limit"
        }
      },
      %Variation{
        id: :stopped,
        attributes: %{
          id: "budget-stop",
          label: "Requests per minute",
          used: 60,
          limit: 60,
          effect: "New requests wait until the next minute."
        }
      }
    ]
  end
end
