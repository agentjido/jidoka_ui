defmodule Jidoka.UI.BindingSchemaTest do
  use ExUnit.Case, async: true
  alias Jidoka.UI.{Binding, Builder, SurfaceCatalog}

  defp candidate(component, props) do
    %{
      "name" => "review",
      "catalog" => SurfaceCatalog.Basic.catalog().id,
      "root" => "one",
      "nodes" => %{"one" => %{"component" => component, "props" => props}}
    }
  end

  test "schema and catalog agree on bindings, defaults and nested literals" do
    {:ok, schema} = Builder.output_schema(SurfaceCatalog.Basic)
    compiled = JSV.build!(schema)
    binding = Jidoka.UI.bind("/case/title")

    valid = [
      candidate("heading", %{"text" => "Review"}),
      candidate("heading", %{"text" => binding, "level" => 1}),
      candidate("key_value", %{"entries" => [%{"label" => "Title", "value" => binding}]}),
      candidate("key_value", %{"entries" => Jidoka.UI.bind("/facts")})
    ]

    for doc <- valid do
      assert JSV.valid?(doc, compiled), inspect(doc)
      assert {:ok, _} = Jidoka.UI.define(doc)
    end

    invalid =
      [
        candidate("heading", %{"level" => 9, "text" => binding}),
        candidate("heading", %{"other" => "extra", "text" => binding}),
        candidate("heading", %{"level" => binding}),
        candidate("key_value", %{"entries" => [%{"label" => 1, "value" => binding}]})
      ] ++
        for path <- [
              %{"$path" => "/a", "more" => 4},
              Jidoka.UI.bind("bad"),
              Jidoka.UI.bind("/a/~3"),
              %{"$path" => 1}
            ] do
          candidate("text", %{"text" => path})
        end

    for doc <- invalid do
      refute JSV.valid?(doc, compiled), inspect(doc)
      assert {:error, %{code: :invalid_component_props}} = Jidoka.UI.define(doc)
    end

    refute JSV.valid?(update_in(hd(valid), ["nodes", "one"], &Map.delete(&1, "props")), compiled)
  end

  test "JSON pointers allow escaped keys and canonical array indexes" do
    data = %{"a/b" => %{"~" => ["first"]}, "~2" => 2}
    assert {:ok, "first"} = Binding.resolve(Jidoka.UI.bind("/a~1b/~0/0"), data)
    assert {:ok, ^data} = Binding.resolve(Jidoka.UI.bind(""), data)

    for path <- ["/a~1b/~0/00", "/a~1b/~0/+0", "/~2", "/a~1b/~0/1"] do
      assert {:error, %{code: :invalid_binding}} = Binding.resolve(Jidoka.UI.bind(path), data)
    end
  end
end
