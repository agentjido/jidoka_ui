defmodule Jidoka.UI.TopologyTest do
  use ExUnit.Case, async: true

  alias Jidoka.UI.{Child, Definition, Error, Region, Surface}
  alias Jidoka.UITest.Fixtures

  describe "node references" do
    @describetag requirement: "definition.topology"

    @tag scenario: "shared"
    test "two branches can share a completed node and mount an external region" do
      nodes = %{
        "root" => ["left", "right"],
        "left" => ["shared"],
        "right" => ["shared"],
        "shared" => [Child.region("external")]
      }

      assert {:ok, definition} = Definition.new(document(nodes))
      assert definition.nodes["shared"].children == [Child.region("external")]
      assert map_size(definition.nodes) == 4
    end

    @tag scenario: "cycle"
    test "a back edge below the root identifies the active node" do
      nodes = %{"root" => ["a"], "a" => ["b"], "b" => ["a"]}

      assert {:error, %Error{code: :node_cycle, details: %{node: "a"}}} =
               Definition.new(document(nodes))
    end

    @tag scenario: "unreachable"
    test "a node outside the root graph is unreachable" do
      assert {:error, %Error{code: :unreachable_node, details: %{nodes: ["extra"]}}} =
               Definition.new(document(%{"root" => [], "extra" => []}))
    end

    @tag scenario: "missing"
    test "a missing child is a reference error" do
      assert {:error, %Error{code: :unknown_node, details: %{node: "root", child: "lost"}}} =
               Definition.new(document(%{"root" => ["lost"]}))
    end
  end

  describe "region mounts" do
    @describetag requirement: "surface.topology"

    @tag scenario: "shared"
    test "the same child can be reached from two regions" do
      root = region("main", ["left", "right"])
      shared = region("shared", [])
      others = [region("left", ["shared"]), region("right", ["shared"]), shared]

      assert {:ok, surface} = Surface.compose("app", root, others)
      assert {:ok, ^shared} = Surface.fetch_region(surface, "shared")
      assert map_size(surface.regions) == 4
    end

    @tag scenario: "cycle"
    test "a child cannot mount its parent" do
      root = region("main", ["child"])
      child = region("child", ["main"])

      assert {:error, %Error{code: :region_cycle, details: %{region: "main"}}} =
               Surface.compose("app", root, [child])
    end

    @tag scenario: "unreachable"
    test "a supplied region must have a mount" do
      assert {:error, %Error{code: :unreachable_region, details: %{regions: ["extra"]}}} =
               Surface.compose("app", region("main", []), [region("extra", [])])
    end

    @tag scenario: "missing"
    test "a missing mount identifies its parent" do
      assert {:error, %Error{code: :unknown_region, details: %{region: "main", child: "lost"}}} =
               Surface.compose("app", region("main", ["lost"]), [])
    end
  end

  defp document(edges) do
    nodes =
      Map.new(edges, fn {id, children} -> {id, %{component: "stack", children: children}} end)

    %{name: "layout", catalog: "jido.ui.basic/v1", root: "root", nodes: nodes}
  end

  defp region(id, mounts) do
    definition = Definition.new!(document(%{"root" => Enum.map(mounts, &Child.region/1)}))

    Region.new!(
      id: id,
      definition: definition,
      nodes: definition.nodes,
      owner: Fixtures.root_owner(),
      revision: 1
    )
  end
end
