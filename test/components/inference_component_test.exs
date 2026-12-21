defmodule Jidoka.UI.InferenceComponentTest do
  use ExUnit.Case, async: true
  use Phoenix.Component

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  alias Jidoka.UI.Inference

  @sources [
    %{
      id: "hosted",
      label: "Hosted provider",
      kind: :api,
      status: :ready,
      models: [
        %{id: "reasoning", label: "Reasoning model", efforts: [{"High", "high"}]},
        %{id: "basic", label: "Basic model"}
      ]
    },
    %{
      id: "local",
      label: "Model server",
      kind: :local,
      status: :ready,
      models: [%{id: "local-model", label: "Local model"}]
    },
    %{
      id: "agent",
      label: "Agent tool",
      kind: :harness,
      status: :unverified,
      allow_custom_model?: true,
      allow_default_model?: true,
      models: [%{id: "fast", label: "Fast model"}]
    },
    %{
      id: "unavailable",
      label: "Offline server",
      kind: :local,
      status: :unavailable,
      detail: "Start the server."
    }
  ]

  test "groups selectable sources and shows only applicable fields" do
    html = render(%{"source_id" => "hosted", "model_id" => "reasoning"})

    for group <- ["Hosted APIs", "Local model servers", "Agent CLIs"] do
      assert html =~ ~s(<optgroup label="#{group}">)
    end

    assert html =~ "3 sources available"
    assert html =~ ~s(name="inference[reasoning_effort]")
    assert html =~ ~s(name="intent" value="save")
    assert html =~ ~s(name="intent" value="test")
    assert html =~ "Offline server"
    assert html =~ "Start the server."
    refute html =~ ~s(<option value="unavailable")

    local = render(%{"source_id" => "local", "model_id" => "local-model"})
    assert local =~ "ReqLLM · Local model server"
    refute local =~ ~s(name="inference[reasoning_effort]")
  end

  test "shows busy and error states, preserves a stale saved selection, and disables unchanged saves" do
    saved = %{source_id: "local", source_label: "Model server", model_id: "local-model"}
    params = Inference.form_params(@sources, saved)
    unchanged = render(params, %{saved: saved})
    assert unchanged =~ ~r/<button\b[^>]*\bid="example-save"[^>]*\bdisabled\b/
    refute unchanged =~ ~r/<button\b[^>]*\bid="example-test"[^>]*\bdisabled\b/

    scanning = render(params, %{saved: saved, busy: :scan})
    assert scanning =~ "Looking for sources"
    [button] = Regex.run(~r/<button[^>]+id="example-scan"[^>]*>/, scanning)
    assert button =~ ~s(aria-disabled="true")
    refute button =~ "phx-click"
    refute button =~ ~r/\sdisabled\b/
    assert scanning =~ ~r/<fieldset\b[^>]*\bdisabled\b/

    empty = render(params, %{sources: [], saved: saved})
    assert empty =~ "No sources are available"
    assert empty =~ "Saved source"
    assert empty =~ "This saved source is unavailable."
    assert empty =~ "local-model"
    refute empty =~ ~s(id="example-form")

    failed = render(params, %{saved: saved, scan_error: "Scan again to retry."})
    assert failed =~ "Source scan failed"
    assert failed =~ "Scan again to retry."
    assert failed =~ ~s(id="example-form")
  end

  test "the opt-in summary keeps the host value visible and separates a fallback" do
    saved = %{source_id: "local", model_id: "local-model"}
    opts = %{saved: saved, effective: saved, summarize: true}
    html = render(%{}, opts)
    assert html =~ "Saved and effective source"
    assert html =~ "local-model"
    assert html =~ ~s(id="example-effective")
    fallback = render(%{}, %{opts | effective: %{source_id: "hosted"}})
    assert fallback =~ "Effective source"
    assert fallback =~ "Saved source"
    assert render(%{}, %{opts | summarize: false}) =~ "Effective source"
  end

  test "search mode submits the same source field and exposes unavailable options as disabled" do
    html = render(%{"source_id" => "local"}, %{search_sources: true})

    assert html =~ ~s(phx-hook="HeadlessCombobox")
    assert html =~ ~s(name="inference[source_id]" value="local")
    assert html =~ ~s(role="group")
    assert html =~ ~r/data-value="unavailable"[^>]*aria-disabled="true"/
    refute html =~ ~s(<select id="inference_source_id")
  end

  test "keeps unavailable saved values visible and shows the host's effective selection" do
    fallback = %{source_id: "agent", source_label: "Workspace default", model_id: "fast"}
    removed_model = %{source_id: "local", model_id: "previous-model"}
    removed_effort = %{source_id: "hosted", model_id: "reasoning", reasoning_effort: "medium"}

    model = render(%{}, %{saved: removed_model, effective: fallback})
    assert model =~ "This saved model is unavailable."
    assert model =~ "previous-model"
    assert model =~ "Effective source"
    assert model =~ "Workspace default"

    effort = render(%{}, %{saved: removed_effort, effective: fallback})
    assert effort =~ "This saved reasoning effort is unavailable."
    assert effort =~ "Medium reasoning"

    inherited = render(%{}, %{effective: fallback})
    assert inherited =~ ~s(id="example-effective")
    refute inherited =~ "Saved source"
  end

  test "distinguishes a removed catalog model from a custom ID when the host records its origin" do
    saved = %{source_id: "agent", model_id: "previous-model", model_mode: :listed}
    html = render(Inference.form_params(@sources, saved), %{saved: saved})
    assert html =~ "This saved model is unavailable."
    refute html =~ ~s(name="inference[custom_model_id]")

    legacy_saved = Map.delete(saved, :model_mode)
    legacy = render(Inference.form_params(@sources, legacy_saved), %{saved: legacy_saved})
    refute legacy =~ "This saved model is unavailable."
    assert legacy =~ ~s(name="inference[custom_model_id]")
  end

  test "keeps actions locked during a test and lets hosts opt in to draft changes" do
    params = %{"source_id" => "local", "model_id" => "local-model"}
    locked = render(params, %{busy: :test})
    editable = render(params, %{busy: :test, editable_while_testing: true})

    assert locked =~ ~r/<fieldset\b[^>]*\bdisabled\b/
    refute editable =~ ~r/<fieldset\b[^>]*\bdisabled\b/
    assert editable =~ ~r/<button\b[^>]*\bid="example-save"[^>]*\bdisabled\b/
    assert editable =~ ~r/<button\b[^>]*\bid="example-test"[^>]*\bdisabled\b/
  end

  test "rejects disabled sources, missing models and stale model or effort values" do
    assert Inference.selection(@sources, %{"source_id" => "unavailable"}) == {:error, :source_id}
    assert Inference.selection(@sources, %{"source_id" => "gone"}) == {:error, :source_id}
    assert Inference.selection(@sources, %{"source_id" => "hosted"}) == {:error, :model_id}

    assert Inference.selection(@sources, %{"source_id" => "local", "model_id" => "reasoning"}) ==
             {:error, :model_id}

    assert Inference.selection(@sources, %{
             "source_id" => "hosted",
             "model_id" => "basic",
             "reasoning_effort" => "high"
           }) == {:error, :reasoning_effort}

    assert Inference.selection(@sources, %{
             "source_id" => "hosted",
             "model_id" => "reasoning",
             "reasoning_effort" => "high"
           }) == {:ok, %{source_id: "hosted", model_id: "reasoning", reasoning_effort: "high"}}
  end

  test "restores source defaults and custom model IDs in both input modes" do
    default = %{source_id: "agent", model_id: nil, reasoning_effort: nil}
    custom = %{default | model_id: "other"}

    for selection <- [default, custom] do
      params = Inference.form_params(@sources, selection)
      assert Inference.selection(@sources, params) == {:ok, selection}
    end

    custom_params = Inference.form_params(@sources, custom)
    assert render(custom_params) =~ ~s(name="inference[custom_model_id]")

    assert Inference.selection(@sources, Map.delete(custom_params, "custom_model_id")) ==
             {:error, :model_id}

    manual_sources = Enum.map(@sources, &Map.delete(&1, :models))
    manual_params = Inference.form_params(manual_sources, custom)
    assert Inference.selection(manual_sources, manual_params) == {:ok, custom}
    assert render(manual_params, %{sources: manual_sources}) =~ "Model ID"
  end

  test "fits an existing settings page and waits for a first source scan" do
    saved = %{source_id: "agent", model_id: "fast"}

    loading =
      render(%{}, %{sources: [], saved: saved, inventory_loaded: false, show_heading: false})

    refute loading =~ "<h1"
    refute loading =~ "This saved source is unavailable."
    refute loading =~ "No sources are available."
    assert loading =~ "Sources have not been scanned."

    sources =
      Enum.map(@sources, fn
        %{id: "agent"} = source ->
          Map.merge(source, %{
            engine_label: "Standalone CLI",
            test_notice: "The provider can charge."
          })

        source ->
          source
      end)

    html = render(Inference.form_params(sources, saved), %{saved: saved, sources: sources})
    assert html =~ "Standalone CLI"
    assert html =~ "The provider can charge."
    assert html =~ "ignore_attrs"

    locked =
      render(Inference.form_params(sources, saved), %{sources: sources, save_disabled: true})

    assert locked =~ ~r/<button\b[^>]*\bid="example-save"[^>]*\bdisabled\b/
    refute locked =~ ~r/<button\b[^>]*\bid="example-test"[^>]*\bdisabled\b/
  end

  defp render(params, overrides \\ %{}) do
    defaults = %{
      form: to_form(params, as: :inference),
      sources: @sources,
      inventory_loaded: true,
      show_heading: true,
      save_disabled: false,
      busy: nil,
      saved: nil,
      effective: nil,
      summarize: false,
      editable_while_testing: false,
      scan_error: nil,
      search_sources: false
    }

    assigns = Map.merge(defaults, overrides)

    rendered_to_string(~H"""
    <Inference.selector
      id="example"
      form={@form}
      sources={@sources}
      inventory_loaded={@inventory_loaded}
      show_heading={@show_heading}
      save_disabled={@save_disabled}
      search_sources={@search_sources}
      busy={@busy}
      saved={@saved}
      effective={@effective}
      summarize_match={@summarize}
      editable_while_testing={@editable_while_testing}
      scan_error={@scan_error}
      on_scan="scan"
      on_change="change"
      on_submit="submit"
      on_clear="clear"
    />
    """)
  end
end
