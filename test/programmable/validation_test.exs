defmodule Jidoka.UI.ValidationTest do
  use ExUnit.Case, async: true

  alias Jidoka.UI.{Definition, Error, Region, Surface}
  alias Jidoka.UITest.Fixtures

  test "constructors round-trip attributes and report malformed inputs consistently" do
    for {module, value, code} <- [
          {Definition, Fixtures.root_definition(), :invalid_definition},
          {Region, Fixtures.child_region(), :invalid_region},
          {Surface, Fixtures.surface(), :invalid_surface}
        ] do
      attrs = Map.from_struct(value)
      assert {:ok, ^value} = module.new(Map.to_list(attrs))
      assert {:ok, ^value} = module.new(value)
      assert {:error, %Error{code: ^code}} = module.validate(attrs)
      assert {:error, %Error{code: ^code}} = module.new([:bad])
      assert_raise Error, fn -> module.new!([:bad]) end
      assert {:error, %Error{code: ^code}} = module.new(nil)
      assert {:error, %Error{code: ^code}} = module.new(%{})
    end
  end

  test "collections must be keyed by ID" do
    assert {:error, %Error{code: :invalid_surface}} = Surface.new(%{regions: []})
    assert {:error, %Error{code: :invalid_definition}} = Definition.new(%{nodes: []})
    assert {:error, %Error{code: :invalid_region}} = Region.new(%{nodes: []})

    definition = Fixtures.root_definition()
    region = Fixtures.child_region()
    surface = Fixtures.surface()

    assert {:error, %Error{code: :identity_mismatch}} =
             Definition.validate(put_in(definition.nodes["title"].id, "other"))

    assert {:error, %Error{code: :identity_mismatch}} =
             Region.validate(put_in(region.nodes["status"].id, "other"))

    assert {:error, %Error{code: :identity_mismatch}} =
             Surface.validate(put_in(surface.regions["worker"].id, "other"))
  end

  test "definitions require a root and declared event targets" do
    definition = Fixtures.root_definition()

    assert {:error, %Error{code: :unknown_root}} =
             Definition.validate(%{definition | root: "absent"})

    assert {:error, %Error{code: :unknown_intent}} =
             Definition.validate(put_in(definition.nodes["continue"].events["activate"], "lost"))
  end

  test "a projection must keep the authored components, nodes and actions" do
    region = Fixtures.child_region()
    assert Region.root(region) == region.nodes["root"]

    for changed <- [
          %{region | actions: %{}},
          %{region | nodes: Map.delete(region.nodes, "status")},
          put_in(region.nodes["status"].component, "button")
        ] do
      assert {:error, %Error{code: :projection_mismatch}} = Region.validate(changed)
    end
  end

  test "a surface requires a shared catalog and an existing root" do
    surface = Fixtures.surface()

    assert {:error, %Error{code: :catalog_mismatch}} =
             Surface.validate(%{surface | catalog: "old"})

    assert {:error, %Error{code: :unknown_root_region}} =
             Surface.validate(%{surface | root_region: "missing"})

    assert_raise Error, fn -> Surface.compose!("app", Fixtures.root_region()) end
  end

  test "region replacement preserves the root and cannot add a new region" do
    surface = Fixtures.surface()
    worker = %{surface.regions["worker"] | revision: 4}
    assert {:ok, updated} = Surface.replace_region(surface, worker)
    assert {:ok, ^worker} = Surface.fetch_region(updated, "worker")
    assert updated.regions["workspace"] == surface.regions["workspace"]
    assert {:error, %Error{code: :unknown_region}} = Surface.fetch_region(surface, "missing")

    assert {:error, %Error{code: :unknown_region}} =
             Surface.replace_region(surface, %{worker | id: "missing"})
  end
end
