defmodule Jidoka.UI.AuthoredExample do
  use Jidoka.UI, name: "review", catalog: Jidoka.UI.SurfaceCatalog.Basic

  ui do
    root("view")
    node("view", "stack", children: ["title", "button"])
    node("title", "heading", props: %{"text" => bind("/case/title")})
    node("button", "button", props: %{"label" => "Inspect"}, events: %{"activate" => "open"})
    intent("open", capability: "ui.inspect")
  end
end

defmodule Jidoka.UI.TrustedAuthoringTest do
  use ExUnit.Case, async: true
  alias Jidoka.UI.{AuthoredExample, Authoring}
  alias Jidoka.UI.{Release, SurfaceCatalog.Basic}
  alias Jidoka.UITest.Fixtures
  @codec [codec: Jidoka.UI.Authoring.Codec, catalog: Jido.Catalog.new!([])]

  setup do
    policy =
      Authoring.new!(Basic,
        components: ~w(stack heading button),
        bindings: %{{"heading", ["text"]} => ["/case/title"]},
        events: %{{"button", "activate"} => "ui.inspect"}
      )

    candidate = %{
      "name" => "review",
      "catalog" => "jido.ui.basic/v1",
      "root" => "view",
      "nodes" => %{
        "view" => %{"component" => "stack", "children" => ["title", "button"]},
        "title" => %{
          "component" => "heading",
          "props" => %{"text" => %{"$path" => "/case/title"}}
        },
        "button" => %{
          "component" => "button",
          "props" => %{"label" => "Inspect"},
          "events" => %{"activate" => "open"}
        }
      },
      "intents" => %{"open" => %{"capability" => "ui.inspect"}}
    }

    %{policy: policy, candidate: candidate}
  end

  test "one host policy applies to Spark, JSON, Builder and v1 storage", %{
    policy: p,
    candidate: c
  } do
    d = AuthoredExample.definition()
    assert {:ok, ^d} = Authoring.validate(p, d)
    assert {:ok, ^d} = Authoring.from_json(p, Jason.encode!(c))
    assert {:ok, doc} = Jido.Codec.encode(d, @codec)
    assert {:ok, ^d} = Authoring.decode(p, doc)
    assert {:error, _} = Authoring.validate(p, doc)

    assert {:ok, %{release: release}} =
             Authoring.freeze(p, c, application_id: "review", goal: "Show review")

    assert {:ok, ^d} = Release.definition(release, catalog: Basic)
    assert {:ok, bytes} = Release.encode_json(release)
    refute bytes =~ "private value"

    for {data, error} <- [
          {%{}, :invalid_binding},
          {%{"case" => %{"title" => 5}}, :invalid_component_props}
        ] do
      assert {:error, %{code: ^error}} =
               Jidoka.UI.instantiate(Jidoka.UI.project!(d, data),
                 owner: Fixtures.root_owner(),
                 revision: 1,
                 catalog: Basic
               )
    end
  end

  test "refuse forged capabilities and bindings before freeze", %{policy: p, candidate: c} do
    for altered <- [
          put_in(c, ["nodes", "title", "props", "text"], Jidoka.UI.bind("/private")),
          put_in(c, ["nodes", "button", "props", "label"], Jidoka.UI.bind("/case/title")),
          put_in(c, ["nodes", "title", "component"], "text"),
          put_in(c, ["nodes", "title", "component"], "unknown"),
          put_in(c, ["nodes", "title", "events"], %{"activate" => "open"}),
          put_in(c, ["nodes", "view", "children"], ["view"]),
          put_in(c, ["nodes", "view", "children"], ["button", "title", "button"]),
          put_in(c, ["intents", "open", "input"], %{"owner" => "other"}),
          put_in(c, ["intents", "open", "capability"], "ui.write"),
          Map.put(c, "catalog", "custom/v1"),
          Map.put(c, "metadata", %{"credentials" => Jidoka.UI.bind("/case/title")})
        ] do
      assert {:error, _} = Authoring.validate(p, altered), inspect(altered)
      assert {:error, _} = Authoring.freeze(p, altered, application_id: "review", goal: "Review")
    end

    {:ok, doc} = Jido.Codec.encode(AuthoredExample.definition(), @codec)
    bad = put_in(doc, ["nodes", "title", "component"], "unknown")
    assert {:ok, _} = Jido.Codec.decode(bad, @codec)
    assert {:error, %{code: :unknown_component}} = Authoring.decode(p, bad)
    assert {:error, _} = Authoring.from_json(p, "no")
    assert {:error, _} = Authoring.from_json(p, String.duplicate(" ", 65_537))
    assert {:error, _} = Authoring.validate(Authoring.new!(Basic), c)

    refute JSV.valid?(
             put_in(c, ["nodes", "title", "props", "text"], Jidoka.UI.bind("/private")),
             JSV.build!(p.schema)
           )
  end
end
