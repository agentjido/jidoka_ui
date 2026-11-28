defmodule JidokaUIStorybook.WorkspaceStateStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Feedback.workspace_state/1
  def render_source, do: :function

  def variations do
    [
      %Variation{id: :loading, attributes: %{state: "loading", title: "Loading cases"}},
      %Variation{id: :empty, attributes: %{state: "empty", title: "No matching cases"}},
      %Variation{
        id: :error,
        attributes: %{
          state: "error",
          title: "Could not load cases",
          description: "The source did not respond."
        },
        slots: [
          "<:actions><Jidoka.UI.Button.button variant=\"secondary\">Retry</Jidoka.UI.Button.button></:actions>"
        ]
      },
      %Variation{
        id: :ready,
        attributes: %{state: "ready"},
        slots: ["<p>Two cases are ready for review.</p>"]
      }
    ]
  end
end
