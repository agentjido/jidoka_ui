defmodule Jido.UI.BindingSchemaTest do
  use ExUnit.Case, async: true
  alias Jido.UI.{Binding, Builder, Catalog}

  defp candidate(component, props) do
    %{
      "name" => "review",
      "catalog" => Catalog.Basic.catalog().id,
      "root" => "one",
      "nodes" => %{"one" => %{"component" => component, "props" => props}}
    }
  end

  test "schema and catalog agree on bindings, defaults and nested literals" do
    {:ok, schema} = Builder.output_schema(Catalog.Basic)
    compiled = JSV.build!(schema)
    binding = Jido.UI.bind("/case/title")

    valid = [
      candidate("heading", %{"text" => "Review"}),
      candidate("heading", %{"text" => binding, "level" => 1}),
      candidate("key_value", %{"entries" => [%{"label" => "Title", "value" => binding}]}),
      candidate("key_value", %{"entries" => Jido.UI.bind("/facts")})
    ]

    for doc <- valid do
      assert JSV.valid?(doc, compiled), inspect(doc)
      assert {:ok, _} = Jido.UI.define(doc)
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
              Jido.UI.bind("bad"),
              Jido.UI.bind("/a/~3"),
              %{"$path" => 1}
            ] do
          candidate("text", %{"text" => path})
        end

    for doc <- invalid do
      refute JSV.valid?(doc, compiled), inspect(doc)
      assert {:error, %{code: :invalid_component_props}} = Jido.UI.define(doc)
    end

    refute JSV.valid?(update_in(hd(valid), ["nodes", "one"], &Map.delete(&1, "props")), compiled)
  end

  test "JSON pointers allow escaped keys and canonical array indexes" do
    data = %{"a/b" => %{"~" => ["first"]}, "~2" => 2}
    assert {:ok, "first"} = Binding.resolve(Jido.UI.bind("/a~1b/~0/0"), data)
    assert {:ok, ^data} = Binding.resolve(Jido.UI.bind(""), data)

    for path <- ["/a~1b/~0/00", "/a~1b/~0/+0", "/~2", "/a~1b/~0/1"] do
      assert {:error, %{code: :invalid_binding}} = Binding.resolve(Jido.UI.bind(path), data)
    end
  end
end
