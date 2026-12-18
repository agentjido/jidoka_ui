defmodule Jidoka.UI.RecipeTest do
  use ExUnit.Case, async: true
  import Phoenix.LiveViewTest, only: [render_component: 2]
  alias Jido.Agent.Address
  alias Jidoka.UI.{Authoring, Blocks, BlockSet, Collection, Recipe, Recipes, RecordEditor}
  alias Jidoka.UI.LiveView
  alias Jidoka.UI.{Release, Surface}

  @data "examples/blocks/data.json" |> File.read!() |> Jason.decode!()

  defp policy,
    do: Blocks.policy!(Map.keys(Blocks.catalog().components), Map.keys(Blocks.events()))

  defmodule MyLog do
    import Jidoka.UI.Recipe

    block :decision_log do
      stack do
        heading("Decisions")
        record_list(:decisions)
        record_form(:decision)
      end
    end
  end

  test "a custom layout preserves the declared order and the host controls its events" do
    json =
      ~s({"block":"decision_log","children":[{"heading":"Decisions"},{"record_list":"decisions"},{"record_form":"decision"}]})

    p = policy()
    assert {:ok, d} = Recipe.from_json(p, json)
    assert d == MyLog.definition()
    assert Enum.map(d.nodes["root"].children, & &1.id) == ~w(heading decisions decision)
    assert {:error, _} = Recipe.from_json(put_in(p.catalog.digest, "other"), json)
    altered = put_in(p.events[{"record.form", "create"}], "records.update")
    refute JSV.valid?(MyLog.recipe(), JSV.build!(Recipe.schema(altered)))
  end

  test "five layouts compile to the same Spark and JSON definitions and survive a release" do
    p = policy()
    schema = JSV.build!(Recipe.schema(p))
    owner = Address.new!(namespace: "examples", id: "demo")
    assert length(Recipes.all()) == 5
    assert map_size(Blocks.catalog().components) == 15

    assert Blocks.catalog().digest ==
             "72b876c30e77827930e5b7f7ef0b348d74ba3d7d7fd17c1e626a2bea53c66448"

    for mod <- Recipes.all() do
      d = mod.definition()
      json = Jason.encode!(mod.recipe())
      assert JSV.valid?(mod.recipe(), schema)
      assert {:ok, ^d} = Recipe.from_json(p, json)
      assert {:ok, ^d} = Authoring.validate(p, d)

      assert {:ok, %{release: release}} =
               Authoring.freeze(p, d, application_id: "demo", goal: "Preview")

      assert {:ok, ^d} = Release.definition(release, catalog: Blocks)
      {:ok, projection} = mod.project(@data)
      {:ok, region} = mod.instantiate(projection, owner: owner, revision: 1)

      html =
        render_component(&LiveView.surface/1,
          surface: Surface.compose!("demo", region, []),
          components: BlockSet
        )

      assert html =~ "jidoka-node-stack"
      refute html =~ "phx-click=\"approve"
    end
  end

  test "short inputs cannot add a path, override an operation, duplicate an ID or exceed the host policy" do
    p = Blocks.policy!(~w(stack heading chat.transcript), [{"chat.transcript", "history"}])

    doc = %{
      "block" => "notes",
      "children" => [%{"heading" => "Notes"}, %{"chat_transcript" => "entries"}]
    }

    assert {:ok, d} = Recipe.from_json(p, Jason.encode!(doc))
    assert d.nodes["entries"].props["data"] == %{"$path" => "/chat/transcript"}
    assert Enum.map(d.nodes["root"].children, & &1.id) == ~w(heading entries)
    assert d.intents["history"].capability == "chat.history"

    assert {:error, _} =
             Recipe.from_json(
               Blocks.policy!(~w(stack chat.transcript heading)),
               Jason.encode!(doc)
             )

    for invalid <- [
          nil,
          ["bad"],
          %{},
          Map.put(doc, "intents", %{}),
          Map.put(doc, "block", "/view"),
          Map.put(doc, "children", []),
          Map.put(doc, "children", [%{"heading" => String.duplicate("a", 257)}]),
          Map.put(doc, "children", [%{"chat_transcript" => "root"}]),
          Map.put(doc, "children", [%{"chat_transcript" => %{"$path" => "/private"}}]),
          Map.put(doc, "children", [%{"chat_transcript" => "view", "on_send" => "send"}]),
          Map.put(doc, "children", [%{"heading" => "One"}, %{"heading" => "Two"}]),
          Map.put(doc, "children", [%{"chat_composer" => "draft"}]),
          Map.put(doc, "children", [%{"custom" => "view"}]),
          Map.put(doc, "children", for(i <- 1..17, do: %{"chat_transcript" => "view#{i}"}))
        ] do
      assert {:error, _} = Recipe.from_json(p, Jason.encode!(invalid)), inspect(invalid)
    end

    assert {:error, _} = Recipe.from_json(p, "{")
    assert {:error, _} = Recipe.from_json(p, String.duplicate(" ", 16_384) <> Jason.encode!(doc))

    assert {:error, _} =
             Recipe.from_json(
               policy(),
               ~s({"block":"other","children":[{"record_list":"records"},{"record_form":"records"}]})
             )

    refute JSV.valid?(Recipes.InferenceSettings.recipe(), JSV.build!(Recipe.schema(p)))
    refute JSV.valid?(doc, JSV.build!(Recipe.schema(Blocks.policy!([]))))
  end

  test "direct HEEx records need only page data, fields and ordinary events" do
    page = @data["record"]["list"]
    readonly = render_component(&Collection.record_page/1, id: "page", page: page)
    refute readonly =~ "phx-click"

    actions =
      render_component(&Collection.record_page/1,
        id: "other",
        page: page,
        on_edit: "select",
        on_next: "next"
      )

    assert actions =~ ~s(phx-click="select")
    assert actions =~ ~s(phx-value-id="one")
    assert actions =~ ~s(id="other-row-one")
    fields = @data["record"]["form"]["fields"]

    form =
      render_component(&RecordEditor.field_form/1,
        id: "new",
        fields: fields,
        label: "New",
        on_submit: "save"
      )

    assert form =~ ~s(name="record[title]")
    assert form =~ ~s(phx-submit="save")
    refute form =~ "jido_ui.action"

    locked =
      render_component(&RecordEditor.field_form/1, id: "locked", fields: fields, label: "Saved")

    assert locked =~ "disabled"
    refute locked =~ "phx-submit"
  end
end
