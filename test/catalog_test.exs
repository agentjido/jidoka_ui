defmodule Jidoka.UI.CatalogTest do
  use ExUnit.Case, async: true

  alias Jidoka.UI.Catalog

  test "T3: every public module has a status and an owner" do
    for module <- Catalog.modules() do
      {status, owner} = Catalog.status(module)
      assert status in ~w(alpha beta stable deprecated)
      assert is_binary(owner) and owner != ""
    end

    assert Catalog.status(Jidoka.UI.Run) == {"beta", "Jidoka UI maintainers"}
    assert Catalog.status(Jidoka.UI.Button) == {"stable", "Jidoka UI maintainers"}
  end

  test "T1: every public module has a do and a do not" do
    guide = File.read!("docs/reference/do-and-dont.md")

    for module <- Catalog.modules() do
      name = module |> inspect() |> String.replace_prefix("Jidoka.UI.", "")
      assert guide =~ "| `#{name}` |", "#{name} is missing from do-and-dont.md"
    end
  end

  test "T8: the component index lists every public component" do
    index = "docs/reference/component-index.json" |> File.read!() |> Jason.decode!()
    names = MapSet.new(index["components"], & &1["name"])

    for module <- Catalog.modules(), {fun, _} <- module.__components__() do
      name = "#{module |> inspect() |> String.replace_prefix("Jidoka.UI.", "")}.#{fun}"
      {:docs_v1, _, _, _, _, _, docs} = Code.fetch_docs(module)
      hidden = Enum.any?(docs, &match?({{:function, ^fun, 1}, _, _, :hidden, _}, &1))
      assert hidden or MapSet.member?(names, name), "#{name} is missing from the index"
    end

    tool_call = Enum.find(index["components"], &(&1["name"] == "Run.tool_call"))
    assert tool_call["status"] == "beta"
    assert [%{"attribute" => "on_retry"}] = tool_call["events"]
    assert tool_call["example"] =~ "<.tool_call"
  end
end
