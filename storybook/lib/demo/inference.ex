defmodule JidokaUIStorybook.Demo.Inference do
  @moduledoc false

  alias Jidoka.UI.Inference

  def sources do
    [
      %{
        id: "api:openai",
        label: "OpenAI",
        kind: :api,
        status: :ready,
        detail: "Credentials are configured. Requests go to OpenAI.",
        models: [
          %{id: "gpt-5.4-mini", label: "GPT-5.4 mini", efforts: reasoning_efforts()},
          %{id: "gpt-5.4", label: "GPT-5.4", efforts: reasoning_efforts()}
        ]
      },
      %{
        id: "api:google",
        label: "Google Gemini",
        kind: :api,
        status: :unavailable,
        detail: "Set the API credentials in this app's configuration."
      },
      %{
        id: "local:ollama",
        label: "Ollama",
        kind: :local,
        status: :ready,
        detail: "The local server lists two models.",
        models: [
          %{id: "qwen3:8b", label: "Qwen3 8B"},
          %{id: "gemma3:4b", label: "Gemma 3 4B"}
        ]
      },
      %{
        id: "local:lmstudio",
        label: "LM Studio",
        kind: :local,
        status: :unavailable,
        detail: "Start the local server and load a model."
      },
      %{
        id: "harness:codex",
        label: "Codex CLI",
        kind: :harness,
        status: :unverified,
        detail: "The CLI and ACP adapter are installed. Test to check access.",
        allow_custom_model?: true,
        allow_default_model?: true
      },
      %{
        id: "harness:claude",
        label: "Claude Code",
        kind: :harness,
        status: :ready,
        detail: "Runs use the installed CLI and ACP adapter.",
        models: [%{id: "sonnet", label: "Sonnet"}, %{id: "opus", label: "Opus"}],
        allow_custom_model?: true,
        allow_default_model?: true
      },
      %{
        id: "local:shared",
        label: "Shared inference server for evaluation and regression checks",
        kind: :local,
        status: :ready,
        models: [
          %{id: "evaluation/model-with-a-long-release-identifier", label: "Evaluation model"}
        ]
      }
    ]
  end

  def draft do
    %{"source_id" => "api:openai", "model_id" => "gpt-5.4-mini", "reasoning_effort" => "medium"}
  end

  def saved, do: %{source_id: "local:ollama", model_id: "qwen3:8b", reasoning_effort: nil}

  def effective(sources, saved) do
    case Inference.selection(sources, Inference.form_params(sources, saved)) do
      {:ok, valid} -> valid
      {:error, _} -> %{source_label: "Workspace default (OpenAI)", model_id: "gpt-5.4-mini"}
    end
  end

  def scan("empty"), do: {:ok, []}
  def scan("failure"), do: {:error, "The source scan failed. Scan again to retry."}
  def scan("available"), do: {:ok, sources()}

  def scan("removed-model") do
    {:ok,
     update_source("local:ollama", fn source ->
       Map.update!(source, :models, &Enum.reject(&1, fn model -> model.id == "qwen3:8b" end))
     end)}
  end

  def scan("removed-effort") do
    {:ok,
     update_source("api:openai", fn source ->
       Map.update!(
         source,
         :models,
         &Enum.map(&1, fn model -> %{model | efforts: [{"Low", "low"}]} end)
       )
     end)}
  end

  def save("failure", _sources, _selection),
    do: {:error, "Save failed. Your saved source is unchanged."}

  def save("success", sources, selection) do
    source = Enum.find(sources, &(&1.id == selection.source_id))

    model_mode =
      if Enum.any?(source[:models] || [], &(&1.id == selection.model_id)), do: :listed

    {:ok, Map.merge(selection, %{source_label: source.label, model_mode: model_mode})}
  end

  def clear("failure"), do: {:error, "Clear failed. Your saved source is unchanged."}
  def clear("success"), do: {:ok, nil}

  def test_result(%{source_id: "harness:codex"}) do
    %{
      status: :failed,
      message: "Codex CLI could not authenticate. Sign in to the CLI, then test again."
    }
  end

  def test_result(selection) do
    %{
      status: :passed,
      message: "The source returned a response.",
      model_id: selection.model_id,
      duration_ms: 328
    }
  end

  defp reasoning_efforts, do: [{"Low", "low"}, {"Medium", "medium"}, {"High", "high"}]

  defp update_source(id, update) do
    Enum.map(sources(), fn source -> if source.id == id, do: update.(source), else: source end)
  end
end
