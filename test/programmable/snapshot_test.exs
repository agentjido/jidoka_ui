defmodule Jidoka.UI.SnapshotTest do
  use ExUnit.Case, async: true

  alias Jidoka.UI.{Error, Release, Snapshot}
  alias Jidoka.UI.SurfaceCatalog.Basic

  test "a Snapshot freezes, opens, and verifies routed Releases" do
    release = release("customers", "/title")

    assert {:ok, snapshot} =
             Snapshot.freeze(
               [
                 %{
                   id: "customers",
                   path: "/customers",
                   label: "Customers",
                   release: release
                 }
               ],
               application_id: "test/crud",
               build_id: "golden-v1",
               catalog: Basic,
               source: %{"kind" => "test"}
             )

    assert {:ok, document} = Snapshot.encode(snapshot)
    assert {:ok, decoded} = Snapshot.decode(document)
    assert decoded.id == snapshot.id

    assert {:ok, opened} = Snapshot.open(document, "customers", catalog: Basic)
    assert opened.release.id == release.id
    assert opened.definition.name == "customers"
  end

  test "a Snapshot detects changed routed content" do
    assert {:ok, snapshot} =
             Snapshot.freeze(
               [
                 %{
                   id: "customers",
                   path: "/customers",
                   label: "Customers",
                   release: release("customers", "/title")
                 }
               ],
               application_id: "test/crud",
               build_id: "golden-v1",
               catalog: Basic
             )

    assert {:ok, document} = Snapshot.encode(snapshot)
    changed = put_in(document, ["metadata", "changed"], true)

    assert {:error, %Jidoka.UI.Error{code: :snapshot_digest_mismatch}} = Snapshot.decode(changed)
  end

  test "a Snapshot accepts string-keyed route maps" do
    release = release("customers", "/title")

    assert {:ok, snapshot} =
             Snapshot.freeze(
               %{
                 "customers" => %{
                   "id" => "customers",
                   "path" => "/customers",
                   "label" => "Customers",
                   "release" => release
                 }
               },
               application_id: "test/crud",
               build_id: "golden-v1",
               catalog: Basic
             )

    assert snapshot.routes["customers"].id == "customers"
  end

  @opts [application_id: "test/crud", build_id: "golden-v1", catalog: Basic]

  test "route IDs, paths and application IDs must be unambiguous" do
    route = %{
      id: "customers",
      path: "/customers",
      label: "Customers",
      release: release("customers", "/title")
    }

    assert {:ok, snapshot} = Snapshot.freeze(%{"customers" => Map.delete(route, :id)}, @opts)
    assert {:ok, ^snapshot} = Snapshot.new(snapshot)
    assert {:ok, ^snapshot} = Snapshot.new(Map.to_list(Map.from_struct(snapshot)))

    for {routes, code} <- [
          {[], :invalid_snapshot},
          {false, :invalid_snapshot},
          {[route, route], :duplicate_snapshot_route},
          {[route, %{route | id: "other"}], :duplicate_snapshot_path},
          {[%{route | path: "relative"}], :invalid_snapshot_route},
          {%{"other" => route}, :snapshot_identity_mismatch},
          {%{"customers" => %{}}, :invalid_snapshot_route}
        ] do
      assert {:error, %Error{code: ^code}} = Snapshot.freeze(routes, @opts)
    end

    assert {:error, %Error{code: :snapshot_release_mismatch}} =
             Snapshot.freeze([route], Keyword.put(@opts, :application_id, "other"))

    assert {:error, %Error{code: :snapshot_identity_mismatch}} =
             Snapshot.validate(put_in(snapshot.routes["customers"].id, "other"))
  end

  test "invalid stored routes return an error without opening the application" do
    route = %{id: "home", path: "/", label: "Home", release: release("home", "/title")}
    assert {:ok, snapshot} = Snapshot.freeze([route], @opts)
    assert {:ok, document} = Snapshot.encode(snapshot)

    assert {:error, %Error{code: :snapshot_identity_mismatch}} =
             Snapshot.decode(put_in(document, ["routes", "home", "id"], "other"))

    for invalid <- [nil, "bad", 12, [], %{}] do
      assert {:error, %Error{code: :invalid_snapshot_route}} =
               Snapshot.decode(put_in(document, ["routes", "home"], invalid))
    end

    for invalid <- [%{}, Map.put(document, "routes", []), Map.put(document, "extra", true)] do
      assert {:error, %Error{code: :invalid_snapshot_document}} = Snapshot.decode(invalid)
    end

    assert {:error, %Error{code: :invalid_snapshot}} = Snapshot.open(snapshot, "home")
    assert {:error, %Error{code: :invalid_options}} = Snapshot.open(snapshot, "home", [:bad])
  end

  test "release metadata must match the frozen definition" do
    frozen = release("customers", "/title")
    assert frozen == Release.new!(frozen)
    assert frozen == Release.new!(Map.to_list(Map.from_struct(frozen)))
    definition = Release.definition!(frozen)
    assert definition == Release.definition!(frozen, catalog: nil)
    assert definition.name == "customers"

    for {changed, code} <- [
          {%{frozen | catalog: "unknown"}, :release_catalog_mismatch},
          {%{frozen | definition_version: definition.vsn + 1},
           :release_definition_version_mismatch},
          {%{frozen | document: %{}}, :release_decode_failed}
        ] do
      assert {:error, %Error{code: ^code}} = Release.definition(changed)
      assert_raise Error, fn -> Release.definition!(changed) end
    end

    assert {:error, %Error{code: :invalid_release_document}} = Release.decode(%{})
    assert {:error, %Error{code: :invalid_release_json}} = Release.decode_json("{")
    assert {:error, %Error{code: :invalid_release_json}} = Release.decode_json(nil)
  end

  test "freezing reports missing options before saving anything" do
    frozen = release("home", "/title")
    definition = Release.definition!(frozen)

    for opts <- [[], Keyword.delete(@opts, :catalog)] do
      assert {:error, %Error{code: :invalid_release}} = Release.freeze(definition, opts)
      assert {:error, %Error{code: :invalid_snapshot}} = Snapshot.freeze([], opts)
    end

    for opts <- [[:invalid], %{}] do
      assert {:error, %Error{code: :invalid_options}} = Snapshot.freeze([], opts)
      assert {:error, %Error{code: :invalid_options}} = Release.freeze(definition, opts)
    end

    assert {:error, %Error{code: :invalid_release_definition}} = Release.freeze(nil, @opts)
    assert {:error, %Error{code: :invalid_options}} = Release.definition(frozen, [:bad])
    assert_raise Error, fn -> Release.new!(%{}) end
  end

  defp release(name, binding) do
    definition =
      Jidoka.UI.define!(
        %{
          name: name,
          catalog: Basic.catalog().id,
          root: "root",
          nodes: %{
            "root" => %{
              component: "text",
              props: %{"text" => Jidoka.UI.bind(binding)}
            }
          }
        },
        catalog: Basic
      )

    {:ok, release} =
      Release.freeze(definition,
        application_id: "test/crud",
        build_id: "golden-v1/#{name}",
        catalog: Basic
      )

    release
  end
end
