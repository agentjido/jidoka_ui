defmodule JidokaUIStorybook.RunSummaryStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Activity.run_summary/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :running,
        attributes: %{
          title: "Package audit",
          status: "running",
          progress_label: "Repositories scanned",
          value: 2,
          max: 4
        }
      },
      %Variation{
        id: :failed,
        attributes: %{
          title: "Package audit",
          status: "failed",
          description: "The package source did not respond."
        },
        slots: [
          "<:actions><Jidoka.UI.Button.button variant=\"secondary\">Retry</Jidoka.UI.Button.button></:actions>"
        ]
      }
    ]
  end
end
