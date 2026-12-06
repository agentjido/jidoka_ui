defmodule JidokaUIStorybook.Agentic.Evidence.ContextChipsStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Evidence.context_chips/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :chips,
        description: "E6. Composer chips with a scope: this turn or this thread.",
        attributes: %{
          id: "chips",
          on_scope: "set_scope",
          on_remove: "remove_context",
          items: [
            %{id: "c1", label: "checklist.md", kind: "file", scope: "turn"},
            %{id: "c2", label: "Release thread", kind: "thread", scope: "thread"}
          ]
        }
      }
    ]
  end
end
