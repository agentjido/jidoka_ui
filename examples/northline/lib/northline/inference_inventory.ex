defmodule Northline.InferenceInventory do
  @moduledoc false

  alias Jidoka.UI.Inference

  def sources(checked_at \\ "Nov 27, 2026 at 9:00 AM CT") do
    efforts = [{"Low", "low"}, {"Medium", "medium"}, {"High", "high"}]

    [
      %{
        id: "api:openai",
        label: "OpenAI",
        kind: :api,
        status: :ready,
        detail: "Hosted models for operations reports and support summaries.",
        models: [
          %{id: "gpt-5.4-mini", label: "GPT-5.4 mini", efforts: efforts},
          %{id: "gpt-5.4", label: "GPT-5.4", efforts: efforts}
        ]
      },
      %{
        id: "api:gemini",
        label: "Google Gemini",
        kind: :api,
        status: :unavailable,
        detail: "The sample workspace has no access to this source.",
        models: []
      },
      %{
        id: "local:ollama",
        label: "Warehouse Ollama",
        kind: :local,
        status: :ready,
        detail: "Local models for stock reviews and catalog tasks.",
        models: [
          %{id: "qwen3:8b", label: "Qwen3 8B"},
          %{id: "gemma3:4b", label: "Gemma 3 4B"}
        ]
      },
      %{
        id: "harness:claude",
        label: "Claude Code",
        kind: :harness,
        status: :ready,
        detail: "Agent CLI for jobs that produce local reports.",
        models: [%{id: "sonnet", label: "Sonnet"}, %{id: "opus", label: "Opus"}],
        allow_default_model?: true,
        default_model: "sonnet"
      },
      %{
        id: "harness:codex",
        label: "Codex CLI",
        kind: :harness,
        status: :unverified,
        detail: "This source returns a sign-in error in the sample test.",
        models: [],
        allow_default_model?: true,
        default_model: "Codex CLI default"
      }
    ]
    |> Enum.map(&Map.put(&1, :checked_at, checked_at))
  end

  def scan("failure"), do: {:error, "The scan failed. Select Sources available and scan again."}
  def scan("available"), do: {:ok, sources("Nov 27, 2026 at 9:05 AM CT")}

  def probe(%{source_id: "harness:codex"}, _sources) do
    %{
      status: :failed,
      message: "The sample CLI needs sign-in. Choose another source and test again."
    }
  end

  def probe(selection, sources) do
    %{
      status: :passed,
      message: "The sample source returned a response.",
      model_id: model_name(sources, selection),
      duration_ms: 328
    }
  end

  def initial_selection do
    %{source_id: "local:ollama", model_id: "qwen3:8b", reasoning_effort: nil}
  end

  def effective(sources, saved) do
    case Inference.selection(sources, Inference.form_params(sources, saved)) do
      {:ok, selection} ->
        Map.put(selection, :source_label, source(sources, selection.source_id).label)

      {:error, _field} ->
        %{
          source_id: "api:openai",
          source_label: "OpenAI (workspace default)",
          model_id: "gpt-5.4-mini",
          reasoning_effort: "low"
        }
    end
  end

  def model_name(sources, selection) do
    entry = source(sources, selection.source_id)
    id = selection.model_id || entry[:default_model]

    Enum.find_value(entry.models, id, fn model ->
      if model.id == id, do: model.label
    end)
  end

  def source(sources, id), do: Enum.find(sources, &(&1.id == id))

  def kind(:api), do: "Hosted API"
  def kind(:local), do: "Local server"
  def kind(:harness), do: "Agent CLI"

  def availability(:ready), do: {"Available", "success"}
  def availability(:unverified), do: {"Needs a test", "warning"}
  def availability(:unavailable), do: {"Unavailable", "neutral"}
end
