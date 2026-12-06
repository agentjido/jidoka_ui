defmodule JidokaUIStorybook.Agentic.Evidence.ContextMeterStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Evidence.context_meter/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :near_limit,
        description:
          "E5. Tokens used by system, history, tools, and files. It warns at 80 percent.",
        attributes: %{
          id: "context",
          limit: 200_000,
          parts: [{"System", 4200}, {"History", 121_000}, {"Tools", 18000}, {"Files", 26000}]
        }
      }
    ]
  end
end
