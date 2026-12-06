defmodule JidokaUIStorybook.Agentic.Oversight.UndoNoticeStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Oversight.undo_notice/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :open,
        description: "H6. Undo an agent action within a time window.",
        attributes: %{
          id: "undo-1",
          message: "Triage agent archived 12 threads",
          remaining: "28 seconds",
          on_undo: "undo"
        }
      },
      %Variation{
        id: :final,
        attributes: %{id: "undo-2", message: "Triage agent archived 12 threads", on_undo: "undo"}
      }
    ]
  end
end
