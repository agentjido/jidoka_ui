defmodule JidokaUIStorybook.Agentic.Oversight.InputRequestStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Oversight.input_request/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :choice,
        description: "H3. The agent pauses and asks for a choice, text, or a file.",
        attributes: %{
          id: "ask-1",
          agent: "Release agent",
          kind: "choice",
          question: "Which key signs this release?",
          reason: "Key A failed. Key B is new.",
          options: [{"Key B (new)", "key-b"}, {"Key A again", "key-a"}],
          on_submit: "answer",
          on_skip: "skip"
        }
      },
      %Variation{
        id: :text,
        attributes: %{
          id: "ask-2",
          agent: "Notes writer",
          question: "What is the release name?",
          on_submit: "answer"
        }
      }
    ]
  end
end
