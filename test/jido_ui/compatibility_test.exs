defmodule Jidoka.UI.CompatibilityTest do
  use ExUnit.Case, async: true
  alias Jido.UI.{Catalog, Interaction, Release, Snapshot, Surface}

  # Exported with the original jido_ui v1 writer (6cce8e7). Never regenerate
  # these documents from the code under test.
  @codec [codec: Jido.UI.Authoring.Codec, catalog: Jido.Catalog.new!([])]

  defp fixture(name) do
    Path.expand("../fixtures/jido_ui/v1/#{name}.json", __DIR__)
    |> File.read!()
    |> Jason.decode!()
  end

  test "both v1 catalogs, definitions, releases and routes retain identity" do
    basic = Catalog.Basic.catalog()

    approval =
      Catalog.new!("example.approval/v1", %{"button" => basic.components["button"]}, %{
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
      assert {:ok, ^d} = Catalog.validate_definition(catalog, d)
      assert Jido.Codec.encode(d, @codec) == {:ok, saved["definition"]}
      assert {:ok, r, ^d} = Release.open(saved["release"], catalog: catalog)
      assert Release.encode(r) == {:ok, saved["release"]}

      assert {:ok, %{definition: ^d, release: ^r, snapshot: snapshot}} =
               Snapshot.open(saved["snapshot"], "detail", catalog: catalog)

      assert Snapshot.encode(snapshot) == {:ok, saved["snapshot"]}
      assert {:error, _} = Snapshot.open(snapshot, "absent", catalog: catalog)
      changed = Catalog.new!(catalog.id, catalog.components, %{})
      assert {:error, _} = Snapshot.open(snapshot, "detail", catalog: changed)
      assert {:error, _} = Release.open(saved["release"], catalog: changed)

      owner = Jido.Agent.Address.new!(namespace: "test/ui", id: "reviewer")

      region =
        d
        |> Jido.UI.project!(%{"label" => "Continue"})
        |> Jido.UI.instantiate!(id: name, owner: owner, revision: 7, catalog: catalog)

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
