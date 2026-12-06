defmodule JidokaUIStorybook.Agentic.Operations.ModelFallbackStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Operations.model_fallback/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :default,
        description:
          "O6. The order of model sources. Up and Down buttons give a keyboard path for reordering. `on_move` receives `id` and `direction`.",
        attributes: %{
          id: "models",
          on_move: "move_source",
          on_test: "test_source",
          on_scan: "scan_sources",
          sources: [
            %{
              id: "s1",
              name: "Anthropic",
              model: "claude-sonnet-5-5",
              kind: "cloud",
              state: "ok",
              latency: "820 ms"
            },
            %{
              id: "s2",
              name: "Bedrock",
              model: "claude-sonnet-5-5",
              kind: "cloud",
              state: "untested"
            },
            %{id: "s3", name: "Ollama", model: "llama-4-8b", kind: "local", state: "failed"}
          ]
        }
      }
    ]
  end
end
