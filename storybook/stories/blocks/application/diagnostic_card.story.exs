defmodule JidokaUIStorybook.Application.DiagnosticCardStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Feedback.diagnostic_card/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :degraded,
        attributes: %{
          id: "sample-connection",
          title: "Review service",
          state: "warning",
          status: "Degraded",
          description: "The review service can read records. New updates can take longer."
        },
        slots: [
          ~s(<:details><Jidoka.UI.Data.facts><:item label="Scope">Review feed</:item><:item label="Code">FEED_DELAY</:item></Jidoka.UI.Data.facts></:details>)
        ]
      }
    ]
  end
end
