defmodule Jidoka.UI.CatalogTest do
  use ExUnit.Case, async: true

  alias Jidoka.UI.Catalog

  test "T3: every public module has a status and an owner" do
    for module <- Catalog.modules() do
      {status, owner} = Catalog.status(module)
      assert status in ~w(beta stable deprecated)
      assert byte_size(owner) > 0
    end

    assert Catalog.status(Jidoka.UI.NewExample) == {"alpha", "Jidoka UI maintainers"}
    assert Catalog.status(Jidoka.UI.Chat, :choice_card) == {"alpha", "Jidoka UI maintainers"}
    assert Catalog.status(Jidoka.UI.Theme, :editor) == {"alpha", "Jidoka UI maintainers"}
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

  test "public event attributes describe the interaction for the host" do
    for module <- Catalog.modules(),
        {name, component} <- module.__components__(),
        function_exported?(module, name, 1),
        attr <- component.attrs,
        String.starts_with?(to_string(attr.name), "on_") do
      assert is_binary(attr.doc) and String.trim(attr.doc) != "",
             "Describe #{inspect(module)}.#{name} #{attr.name}"
    end
  end

  test "T8: the component index lists every public component" do
    index = "docs/reference/component-index.json" |> File.read!() |> Jason.decode!()
    entries = Enum.map(index["components"], & &1["name"])

    expected =
      for module <- Catalog.modules(),
          {:docs_v1, _, _, _, _, _, docs} = Code.fetch_docs(module),
          {fun, 1} <- module.__info__(:functions),
          Map.has_key?(module.__components__(), fun),
          not Enum.any?(docs, &match?({{:function, ^fun, 1}, _, _, :hidden, _}, &1)),
          do: "#{module |> inspect() |> String.replace_prefix("Jidoka.UI.", "")}.#{fun}"

    assert index["count"] == length(entries)
    assert entries == Enum.uniq(entries)
    assert entries -- expected == []
    assert expected -- entries == []

    for %{"name" => name, "story" => path} <- index["components"] do
      assert is_binary(path) and File.regular?("storybook/stories/#{path}.story.exs"),
             "Missing Storybook preview for #{name}"
    end

    tool_call = Enum.find(index["components"], &(&1["name"] == "Run.tool_call"))
    assert tool_call["status"] == "beta"
    assert [%{"attribute" => "on_retry"}] = tool_call["events"]
    assert tool_call["example"] =~ "<.tool_call"
  end
end
