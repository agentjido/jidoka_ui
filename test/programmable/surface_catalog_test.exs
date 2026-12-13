defmodule Jidoka.UI.SurfaceCatalogTest do
  use ExUnit.Case, async: true

  alias Jidoka.UI.SurfaceCatalog
  alias Jidoka.UITest.Fixtures

  test "a Catalog has a portable identity document and digest" do
    catalog = Fixtures.catalog()

    assert {:ok, document} = SurfaceCatalog.document(catalog)
    assert document["type"] == "jido.ui.catalog"
    assert document["components"]["button"]["type"] == "object"

    assert document["capabilities"]["workspace.continue"]["event"] ==
             "workspace.continue"

    assert {:ok, _json} = Jason.encode(document)
    assert {:ok, digest} = SurfaceCatalog.digest(catalog)
    assert byte_size(digest) == 64
    assert {:ok, ^digest} = SurfaceCatalog.digest(catalog)
    assert catalog.document == document
    assert catalog.digest == digest

    changed = %{catalog | id: "changed/v1"}
    assert {:ok, changed_digest} = SurfaceCatalog.digest(changed)
    refute changed_digest == digest
  end

  test "a Catalog rejects missing and non-Zoi component schemas" do
    assert {:error, %Jidoka.UI.Error{code: :invalid_catalog}} =
             SurfaceCatalog.new("empty/v1", %{})

    assert {:error, %Jidoka.UI.Error{code: :invalid_catalog}} =
             SurfaceCatalog.new("invalid/v1", %{"button" => %{}})
  end

  test "resolve revalidates a Catalog struct" do
    invalid = %{Fixtures.catalog() | components: %{}}

    assert {:error, %Jidoka.UI.Error{code: :invalid_catalog}} = SurfaceCatalog.resolve(invalid)
  end

  test "canonical JSON does not depend on map insertion order" do
    left = %{"z" => [1, %{"b" => 2, "a" => 1}], "a" => true}
    right = %{"a" => true, "z" => [1, %{"a" => 1, "b" => 2}]}

    assert {:ok, left_json} = Jidoka.UI.JSON.encode_canonical(left)
    assert {:ok, ^left_json} = Jidoka.UI.JSON.encode_canonical(right)
    assert left_json == ~s({"a":true,"z":[1,{"a":1,"b":2}]})
  end
end
