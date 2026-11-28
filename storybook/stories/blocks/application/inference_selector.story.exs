defmodule JidokaUIStorybook.InferenceSelectorStory do
  use PhoenixStorybook.Story, :component

  alias JidokaUIStorybook.Demo.Inference, as: Demo

  def function, do: &Jidoka.UI.Inference.selector/1
  def render_source, do: :function
  def extra_sources, do: ["../../storybook/lib/demo/inference_picker.ex"]

  def variations do
    actions = %{on_scan: "scan", on_change: "change", on_submit: "submit", on_clear: "clear"}
    {:ok, reduced_sources} = Demo.scan("removed-model")

    [
      %Variation{
        id: :choose_source,
        attributes:
          Map.merge(actions, %{
            form: {:eval, ~s|Phoenix.Component.to_form(%{}, as: :inference_choice)|},
            sources: Demo.sources(),
            search_sources: true
          })
      },
      %Variation{
        id: :scanning,
        attributes:
          Map.merge(actions, %{
            form: {:eval, ~s|Phoenix.Component.to_form(%{}, as: :inference_scan)|},
            sources: Demo.sources(),
            busy: :scan
          })
      },
      %Variation{
        id: :saved_source_unavailable,
        attributes:
          Map.merge(actions, %{
            form: {:eval, ~s|Phoenix.Component.to_form(%{}, as: :inference_empty)|},
            sources: [],
            saved: Map.put(Demo.saved(), :source_label, "Ollama"),
            effective: Demo.effective([], Demo.saved())
          })
      },
      %Variation{
        id: :removed_model,
        attributes:
          Map.merge(actions, %{
            form: {:eval, ~s|Phoenix.Component.to_form(%{}, as: :inference_removed)|},
            sources: reduced_sources,
            saved: Demo.saved(),
            effective: Demo.effective(reduced_sources, Demo.saved())
          })
      },
      %Variation{
        id: :scan_failed,
        attributes:
          Map.merge(actions, %{
            form: {:eval, ~s|Phoenix.Component.to_form(%{}, as: :inference_retry)|},
            sources: Demo.sources(),
            saved: Demo.saved(),
            scan_error: "The source scan failed. Scan again to retry."
          })
      }
    ]
  end
end
