defmodule JidokaUIStorybook.Agentic.Evidence.MemoryInspectorStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Evidence.memory_inspector/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :memories,
        description:
          "E3. What the agent remembers, where it came from, and edit or forget controls.",
        attributes: %{
          id: "memory",
          agent: "Release agent",
          on_edit: "edit_memory",
          on_forget: "forget_memory",
          memories: [
            %{
              id: "m1",
              text: "Mike approves releases on weekdays only.",
              origin: "thread #release, 2 Dec",
              kind: "Preference"
            },
            %{
              id: "m2",
              text: "Key B signs releases after 1 December.",
              origin: "run 42",
              kind: "Fact",
              created: "today"
            }
          ]
        }
      }
    ]
  end
end
