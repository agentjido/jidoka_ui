defmodule Jidoka.UI.CompatibilityTest do
  use ExUnit.Case, async: true
  alias Jido.Agent.Address
  alias Jidoka.UI.{Interaction, Release, Snapshot, Surface, SurfaceCatalog}

  # Exported with the original jido_ui v1 writer (6cce8e7). Never regenerate
  # these documents from the code under test.
  @codec [codec: Jidoka.UI.Authoring.Codec, catalog: Jido.Catalog.new!([])]

  test "one application owns the components and the programmable API" do
    modules = Application.spec(:jidoka_ui, :modules)

    assert Jidoka.UI.Button in Jidoka.UI.Catalog.modules()
    refute Jidoka.UI.LiveView in Jidoka.UI.Catalog.modules()
    assert Code.ensure_loaded?(Jidoka.UI.LiveView)
    assert function_exported?(Jidoka.UI.LiveView, :surface, 1)

    for module <- [
          Jidoka.UI,
          Jidoka.UI.Button,
          Jidoka.UI.Catalog,
          SurfaceCatalog,
          Jidoka.UI.Authoring.Codec,
          Jidoka.UI.LiveView,
          Release,
          Snapshot
        ] do
      assert module in modules
      assert Application.get_application(module) == :jidoka_ui
    end

    refute Enum.any?(modules, &(Module.split(&1) |> List.starts_with?(["Jido", "UI"])))
  end

  defp fixture(name) do
    Path.expand("../fixtures/jido_ui/v1/#{name}.json", __DIR__)
    |> File.read!()
    |> Jason.decode!()
  end

  test "both v1 catalogs, definitions, releases and routes retain identity" do
    basic = SurfaceCatalog.Basic.catalog()

    approval =
      SurfaceCatalog.new!("example.approval/v1", %{"button" => basic.components["button"]}, %{
        "request.approve" => %{id: "request.approve", event: "request.approved"}
      })

    for {name, catalog, event} <- [
          {"basic", basic, "ui.inspect"},
          {"approval", approval, "request.approved"}
        ] do
      saved = fixture(name)
      assert saved["digest"] == catalog.digest
      assert saved["catalog"] == catalog.document
      assert {:ok, d} = Jido.Codec.decode(saved["definition"], @codec)
      assert {:ok, ^d} = SurfaceCatalog.validate_definition(catalog, d)
      assert Jido.Codec.encode(d, @codec) == {:ok, saved["definition"]}
      assert {:ok, r, ^d} = Release.open(saved["release"], catalog: catalog)
      assert Release.encode(r) == {:ok, saved["release"]}

      assert {:ok, %{definition: ^d, release: ^r, snapshot: snapshot}} =
               Snapshot.open(saved["snapshot"], "detail", catalog: catalog)

      assert Snapshot.encode(snapshot) == {:ok, saved["snapshot"]}
      assert {:error, _} = Snapshot.open(snapshot, "absent", catalog: catalog)
      changed = SurfaceCatalog.new!(catalog.id, catalog.components, %{})
      assert {:error, _} = Snapshot.open(snapshot, "detail", catalog: changed)
      assert {:error, _} = Release.open(saved["release"], catalog: changed)

      owner = Address.new!(namespace: "test/ui", id: "reviewer")

      region =
        d
        |> Jidoka.UI.project!(%{"label" => "Continue"})
        |> Jidoka.UI.instantiate!(id: name, owner: owner, revision: 7, catalog: catalog)

      view = Surface.compose!(name, region, [])

      action =
        Interaction.new!(
          surface_id: name,
          region_id: name,
          region_revision: 7,
          action_id: "submit"
        )

      assert {:ok, ^owner, %Jido.Signal{type: ^event}} = Interaction.route(action, view)

      assert {:error, %{code: :stale_region}} =
               Interaction.route(%{action | region_revision: 6}, view)
    end
  end
end
