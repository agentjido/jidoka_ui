defmodule Jidoka.UI.PersistenceTest do
  use ExUnit.Case, async: true

  alias Jidoka.UI.{Persistence, Release, Snapshot}
  alias Jidoka.UI.Persistence.ETS
  alias Jidoka.UI.SurfaceCatalog.Basic

  setup do
    server = start_supervised!(ETS)
    %{adapter: ETS.adapter(server)}
  end

  test "a new code default does not overwrite the active snapshot", %{adapter: adapter} do
    original = snapshot_document("v1", "First")
    next = snapshot_document("v2", "Next")
    open = &Snapshot.open(&1, &2, catalog: Basic)
    assert {:ok, first} = Persistence.ensure_application(adapter, "test/crud", original)
    assert {:ok, updated} = Persistence.ensure_application(adapter, first.id, next)
    assert updated.golden_snapshot_id == next["id"]
    assert updated.active_snapshot_id == first.active_snapshot_id
    assert {:ok, active} = Persistence.resolve(adapter, first.id, "customers", next, open)
    assert active.source == :active
    assert active.snapshot.id == original["id"]

    unavailable = %{
      updated
      | active_snapshot_id: "missing",
        last_good_snapshot_id: "missing",
        golden_snapshot_id: "missing"
    }

    assert {:ok, fallback} = Persistence.resolve(adapter, unavailable, "customers", next, open)
    assert fallback.source == :code_golden
    assert fallback.stored_snapshot == nil
    assert fallback.snapshot.id == next["id"]
  end

  test "invalid references cannot change an application", %{adapter: adapter} do
    doc = snapshot_document("app", "Example")

    assert {:error, :ui_application_mismatch} =
             Persistence.ensure_application(adapter, "other", doc)

    assert {:error, :invalid_ui_application} = Persistence.ensure_application(adapter, "", doc)

    assert {:error, :invalid_ui_snapshot_annotations} =
             Persistence.put_snapshot(adapter, doc, annotations: [])

    assert {:error, :ui_snapshot_not_found} = Persistence.fetch_snapshot(adapter, doc["id"])

    assert {:error, :invalid_ui_activation} =
             Persistence.activate(adapter, "test/crud", doc["id"], 0)

    assert {:error, :ui_application_not_found} = Persistence.fetch_application(adapter, "other")
  end

  test "the ETS adapter stores immutable Snapshots and activates by revision", %{
    adapter: adapter
  } do
    golden_document = snapshot_document("golden", "Golden")
    candidate_document = snapshot_document("candidate", "Candidate")

    assert {:ok, application} =
             Persistence.ensure_application(adapter, "test/crud", golden_document)

    assert application.revision == 1
    assert application.active_snapshot_id == golden_document["id"]

    assert {:ok, repeated} =
             Persistence.ensure_application(adapter, "test/crud", golden_document)

    assert repeated == application

    assert {:ok, stored} =
             Persistence.put_snapshot(adapter, candidate_document,
               annotations: %{evaluation: %{"status" => "passed"}}
             )

    assert stored.annotations.evaluation["status"] == "passed"

    assert {:ok, activated} =
             Persistence.activate(adapter, "test/crud", candidate_document["id"], 1)

    assert activated.revision == 2
    assert activated.active_snapshot_id == candidate_document["id"]
    assert activated.last_good_snapshot_id == golden_document["id"]

    assert {:error, :stale_ui_revision} =
             Persistence.activate(adapter, "test/crud", golden_document["id"], 1)
  end

  test "resolution falls back from an unavailable active Snapshot", %{adapter: adapter} do
    golden_document = snapshot_document("golden", "Golden")
    candidate_document = snapshot_document("candidate", "Candidate")
    open_snapshot = &Snapshot.open(&1, &2, catalog: Basic)

    assert {:ok, application} =
             Persistence.ensure_application(adapter, "test/crud", golden_document)

    assert {:ok, _stored} = Persistence.put_snapshot(adapter, candidate_document)

    assert {:ok, application} =
             Persistence.activate(adapter, application.id, candidate_document["id"], 1)

    assert {:ok, preview} =
             Persistence.preview(
               adapter,
               application,
               candidate_document["id"],
               "customers",
               open_snapshot
             )

    assert preview.source == :preview

    unavailable_active = %{application | active_snapshot_id: "missing-snapshot"}

    assert {:ok, resolved} =
             Persistence.resolve(
               adapter,
               unavailable_active,
               "customers",
               golden_document,
               open_snapshot
             )

    assert resolved.source == :last_good
    assert resolved.snapshot.id == golden_document["id"]
  end

  test "the ETS adapter makes activation revision checks atomic", %{adapter: adapter} do
    golden_document = snapshot_document("golden", "Golden")
    first_document = snapshot_document("first", "First")
    second_document = snapshot_document("second", "Second")

    assert {:ok, application} =
             Persistence.ensure_application(adapter, "test/crud", golden_document)

    assert {:ok, _stored} = Persistence.put_snapshot(adapter, first_document)
    assert {:ok, _stored} = Persistence.put_snapshot(adapter, second_document)

    results =
      [first_document["id"], second_document["id"]]
      |> Task.async_stream(
        &Persistence.activate(adapter, application.id, &1, application.revision),
        ordered: false
      )
      |> Enum.map(fn {:ok, result} -> result end)

    assert Enum.count(results, &match?({:ok, %{revision: 2}}, &1)) == 1
    assert Enum.count(results, &match?({:error, :stale_ui_revision}, &1)) == 1
  end

  defp snapshot_document(build_id, title) do
    definition =
      Jidoka.UI.define!(
        %{
          name: "customers",
          catalog: Basic.catalog().id,
          root: "root",
          nodes: %{"root" => %{component: "text", props: %{"text" => title}}}
        },
        catalog: Basic
      )

    {:ok, release} =
      Release.freeze(definition,
        application_id: "test/crud",
        build_id: build_id,
        catalog: Basic
      )

    {:ok, snapshot} =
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
        build_id: build_id,
        catalog: Basic,
        source: %{"kind" => build_id}
      )

    {:ok, document} = Snapshot.encode(snapshot)
    document
  end
end
