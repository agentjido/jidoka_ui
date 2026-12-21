Code.require_file("../../examples/blocks/definition.ex", __DIR__)

defmodule Jidoka.UI.BlockSetTest do
  use ExUnit.Case, async: true
  import Phoenix.LiveViewTest, only: [render_component: 2]
  alias Jidoka.UI.{Authoring, Blocks, BlockSet, Examples.Workspace}
  alias Jidoka.UI.{Interaction, Release, Surface}
  alias Jidoka.UI.LiveView
  alias Jidoka.UI.SurfaceCatalog.Basic, as: BasicCatalog

  @data "examples/blocks/data.json" |> File.read!() |> Jason.decode!()
  @doc_json File.read!("examples/blocks/candidate.json")
  @owner Jido.Agent.Address.new!(namespace: "demo", id: "reviewer")

  test "the compiled block catalog matches its source and protects writes" do
    catalog = Blocks.build()
    assert catalog.digest == Blocks.catalog().digest
    assert catalog.capabilities["records.create"].risk == :guarded
    assert catalog.capabilities["chat.send"].risk == :guarded

    for {{component, _event}, {name, _accepts}} <- Blocks.events() do
      assert Map.has_key?(catalog.components, component)
      assert Map.has_key?(catalog.capabilities, name)
    end
  end

  defp region(data) do
    Workspace.definition()
    |> Jidoka.UI.project!(data)
    |> Jidoka.UI.instantiate(owner: @owner, revision: 3, catalog: Blocks)
  end

  defp html(data) do
    {:ok, r} = region(data)

    render_component(&LiveView.surface/1,
      surface: Surface.compose!("demo", r, []),
      components: BlockSet
    )
  end

  test "all seven blocks have equivalent Spark and JSON definitions and keep host data out of releases" do
    policy = Blocks.policy!(Map.keys(Blocks.catalog().components), Map.keys(Blocks.events()))
    d = Workspace.definition()
    assert {:ok, ^d} = Authoring.from_json(policy, @doc_json)
    assert {:ok, ^d} = Authoring.validate(policy, d)

    assert {:ok, %{release: r}} =
             Authoring.freeze(policy, d, application_id: "demo", goal: "Preview")

    assert {:ok, bytes} = Release.encode_json(r)
    refute bytes =~ "Mira"
    refute bytes =~ "Local preview"
    assert {:ok, ^d} = Release.definition(r, catalog: Blocks)
    refute Blocks.catalog().id == BasicCatalog.catalog().id
    assert map_size(Blocks.catalog().components) == 15
    doc = Jason.decode!(@doc_json)

    for bad <- [
          @data["inference"]["selector"],
          Jidoka.UI.bind("/credentials"),
          Jidoka.UI.bind("/record/form")
        ] do
      assert {:error, _} =
               Authoring.validate(policy, put_in(doc, ["nodes", "picker", "props", "data"], bad))
    end

    assert {:error, _} =
             Authoring.validate(Blocks.policy!(Map.keys(Blocks.catalog().components)), doc)

    assert {:error, _} =
             Authoring.validate(
               policy,
               put_in(doc, ["nodes", "draft", "events", "send"], "create")
             )
  end

  test "render existing controls and escape projected content" do
    content = html(put_in(@data, ["review", "evidence", "text"], "<script>bad()</script>"))

    for text <-
          ~w(jidoka-permission-scope jidoka-evidence-panel jidoka-table jidoka-chat-transcript jidoka-chat-composer jidoka-inference) ++
            [
              "&lt;script&gt;",
              "values[fields][due_date]",
              "values[text]",
              "Earlier messages",
              "Save record",
              "Local preview"
            ] do
      assert content =~ text
    end

    refute content =~ "Scan sources"
    assert html(put_in(@data, ["record", "list", "rows"], [])) =~ "No records yet"
    assert html(put_in(@data, ["chat", "composer", "error"], "Retry send")) =~ "Retry send"
    assert html(put_in(@data, ["record", "form", "mode"], "update")) =~ "update"
  end

  test "reject invalid projected data before rendering" do
    for bad <- [
          put_in(@data, ["inference", "selector", "secret"], "never show"),
          put_in(
            @data,
            ["record", "list", "rows"],
            List.duplicate(%{"id" => "id", "title" => "A"}, 51)
          ),
          put_in(@data, ["chat", "transcript", "messages"], [%{"id" => "bad", "text" => 1}]),
          put_in(@data, ["record", "form", "fields"], [
            %{"key" => "x[owner]", "type" => "text", "label" => "Title", "required" => true}
          ])
        ] do
      assert {:error, %{code: :invalid_component_props}} = region(bad)
    end
  end

  test "selector actions use only the stored node and current revision" do
    {:ok, r} = region(@data)
    surface = Surface.compose!("demo", r, [])

    params = %{
      "node" => "picker",
      "surface_id" => "demo",
      "region_id" => "workspace",
      "region_revision" => 3,
      "action_id" => "send",
      "intent" => "test",
      "values" => %{"source_id" => "local", "model_id" => "small"}
    }

    assert {:ok, i} = BlockSet.selector_interaction(surface, params)
    assert {:ok, @owner, %Jido.Signal{type: "inference.test"}} = Interaction.route(i, surface)
    assert {:error, _} = BlockSet.selector_interaction(surface, %{params | "node" => "draft"})
    assert {:error, _} = Interaction.route(%{i | values: %{"key" => "unknown"}}, surface)

    assert {:error, %{code: :stale_region}} =
             Interaction.route(%{i | region_revision: 1}, surface)
  end
end
