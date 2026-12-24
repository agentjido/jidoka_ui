defmodule Jidoka.UI.RuntimeTest do
  use ExUnit.Case, async: true

  alias Jido.Agent.Address
  alias Jidoka.UI.Agent.Projector
  alias Jidoka.UI.{Error, Interaction, Surface, SurfaceCatalog}
  alias Jidoka.UI.Region
  alias Jidoka.UITest.Fixtures

  test "LiveView accepts a complete revision number and checks the surface and action" do
    params = %{
      "surface-id" => "agent-workspace",
      "region-id" => "workspace",
      "action-id" => "continue",
      "region-revision" => "7"
    }

    assert {:ok, interaction} = Interaction.from_params(params)
    assert interaction.region_revision == 7
    assert {:ok, ^interaction} = Interaction.new(interaction)
    assert {:ok, _, _} = Interaction.route(interaction, Fixtures.surface())

    for bad_revision <- ["7x", "-1", "", -1, 1.5, nil] do
      assert {:error, %Error{code: :invalid_interaction}} =
               Interaction.from_params(Map.put(params, "region-revision", bad_revision))
    end

    assert {:error, %Error{code: :surface_mismatch}} =
             Interaction.route(%{interaction | surface_id: "other"}, Fixtures.surface())

    assert {:error, %Error{code: :unknown_action}} =
             Interaction.route(%{interaction | action_id: "other"}, Fixtures.surface())
  end

  test "incomplete interactions are rejected before dispatch" do
    assert {:error, %Error{code: :invalid_interaction}} = Interaction.from_params(nil)
    assert {:error, %Error{code: :invalid_interaction}} = Interaction.new(nil)
    assert {:error, %Error{code: :invalid_interaction}} = Interaction.validate(%{})
    assert_raise Error, fn -> Interaction.new!(%{}) end
  end

  test "instantiation binds data and adds the committed Agent boundary" do
    region = Fixtures.root_region()

    assert region.owner == Fixtures.root_owner()
    assert region.revision == 7
    assert region.nodes["title"].props["text"] == "Agent workspace"
    assert region.actions["continue"].event == "workspace.continue"
    assert region.actions["continue"].input == %{"mode" => "local"}
  end

  test "a Surface composes Regions from separate Agent boundaries" do
    surface = Fixtures.surface()

    assert surface.regions["workspace"].owner == Fixtures.root_owner()
    assert surface.regions["worker"].owner == Fixtures.child_owner()
    assert surface.regions["worker"].revision == 3
    refute Map.has_key?(surface, :revision)
    assert {:ok, ^surface} = Surface.validate(surface)
    assert {:ok, ^surface} = SurfaceCatalog.validate_surface(Fixtures.catalog(), surface)
  end

  test "an interaction routes to the Region owner and trusted Signal" do
    interaction =
      Interaction.new!(%{
        surface_id: "agent-workspace",
        region_id: "workspace",
        region_revision: 7,
        action_id: "continue",
        values: %{"note" => "Ready"}
      })

    assert {:ok, owner, signal} = Interaction.route(interaction, Fixtures.surface())
    assert owner == Fixtures.root_owner()
    assert signal.type == "workspace.continue"
    assert signal.data["input"] == %{"mode" => "local", "note" => "Ready"}
  end

  test "a stale Region interaction is rejected" do
    interaction =
      Interaction.new!(%{
        surface_id: "agent-workspace",
        region_id: "worker",
        region_revision: 2,
        action_id: "refresh"
      })

    assert {:error, %Jidoka.UI.Error{code: :stale_region}} =
             Interaction.route(interaction, Fixtures.surface())
  end

  test "browser values cannot replace trusted Action input" do
    surface = Fixtures.surface()
    region = surface.regions["workspace"]
    action = region.actions["continue"]
    action = %{action | accepts: ["mode", "note"]}
    region = %{region | actions: Map.put(region.actions, action.id, action)}
    surface = %{surface | regions: Map.put(surface.regions, region.id, region)}

    interaction =
      Interaction.new!(%{
        surface_id: "agent-workspace",
        region_id: "workspace",
        region_revision: 7,
        action_id: "continue",
        values: %{"mode" => "browser"}
      })

    assert {:error, %Jidoka.UI.Error{code: :protected_values}} =
             Interaction.route(interaction, surface)
  end

  test "Region ownership uses an exact Address and rejects malformed identity" do
    owner = Address.new!(namespace: "test/ui", partition: "tenant-1", id: "worker")
    assert {:ok, document} = Address.to_map(owner)
    assert {:ok, ^owner} = Address.from_map(document)

    assert {:ok, region} =
             Jidoka.UI.instantiate(Fixtures.root_projection(),
               owner: owner,
               revision: 0,
               catalog: Fixtures.catalog()
             )

    assert region.owner == owner
    assert region.owner.partition == "tenant-1"

    assert {:error, _} = Region.new(%{region | owner: %{owner | id: ""}})
    assert {:error, _} = Region.new(Map.put(Map.from_struct(region), :owner, [:bad]))
    assert {:error, _} = Region.new([:bad])
  end

  test "a Projector cannot choose the trusted owner or revision" do
    agent = Jidoka.UITest.Agent.instantiate!(id: "workspace-1")

    assert {:ok, region} =
             Projector.instantiate(
               Jidoka.UITest.Projector,
               agent,
               Fixtures.root_owner(),
               9,
               catalog: Fixtures.catalog()
             )

    assert region.owner == Fixtures.root_owner()
    assert region.revision == 9
    assert region.nodes["root"].props["text"] == "Test"
  end

  test "Projector.instantiate/5 wraps a Projector error that is not an exception" do
    agent = Jidoka.UITest.Agent.instantiate!(id: "workspace-1")

    assert {:error, %Jidoka.UI.Error{code: :projector_failed, details: %{reason: :boom}}} =
             Projector.instantiate(
               Jidoka.UITest.FailingProjector,
               agent,
               Fixtures.root_owner(),
               1
             )

    error = Error.new(:unknown_node, "lost")

    assert {:error, ^error} =
             Projector.instantiate(
               Jidoka.UITest.FailingProjector,
               agent,
               Fixtures.root_owner(),
               1,
               context: %{error: error}
             )
  end
end
