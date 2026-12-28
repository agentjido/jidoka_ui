defmodule Jidoka.UI.SurfaceCatalogTest do
  use ExUnit.Case, async: true

  alias Jidoka.UI.{Error, SurfaceCatalog}
  alias Jidoka.UI.JSON, as: UIJSON
  alias Jidoka.UI.SurfaceCatalog.Basic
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

  test "the built-in catalog agrees with the public constructor and both lookup paths" do
    catalog = Basic.catalog()

    assert {:ok, ^catalog} =
             SurfaceCatalog.new(catalog.id, catalog.components, catalog.capabilities)

    assert {:ok, ^catalog} = SurfaceCatalog.resolve(catalog.id)
    assert {:ok, ^catalog} = SurfaceCatalog.resolve(Basic)
    assert {:error, %Error{code: :unknown_catalog}} = SurfaceCatalog.resolve("unregistered/v1")
  end

  test "a capability cannot claim a different identity from its catalog key" do
    components = Basic.catalog().components
    capabilities = %{"read" => %{id: "write", event: "workspace.write"}}

    assert {:error, %Error{code: :identity_mismatch, details: %{key: "read", id: "write"}}} =
             SurfaceCatalog.new("test/v1", components, capabilities)
  end

  test "a duplicate input reports the capability that rejected it" do
    components = Basic.catalog().components
    capabilities = %{"read" => %{event: "workspace.read", accepts: ["path", "path"]}}

    assert {:error,
            %Error{
              code: :invalid_capability,
              path: [:capabilities, "read"],
              details: %{reason: :duplicate_accepts}
            }} =
             SurfaceCatalog.new("test/v1", components, capabilities)
  end

  test "resolve revalidates a Catalog struct" do
    invalid = %{Fixtures.catalog() | components: %{}}

    assert {:error, %Jidoka.UI.Error{code: :invalid_catalog}} = SurfaceCatalog.resolve(invalid)
  end

  test "a DSL definition compiles with a catalog module from the same project" do
    # Mix compiles a project's files in parallel, so the definition can start
    # compiling before its catalog module exists.
    dir = Path.join(System.tmp_dir!(), "jidoka-ui-catalog-#{System.unique_integer([:positive])}")
    ebin = Path.join(dir, "ebin")
    File.mkdir_p!(ebin)
    on_exit(fn -> File.rm_rf!(dir) end)
    screen = Path.join(dir, "a_screen.ex")
    catalog = Path.join(dir, "b_catalog.ex")

    File.write!(screen, """
    defmodule Jidoka.UITest.SameProjectScreen do
      use Jidoka.UI, name: "same_project", catalog: Jidoka.UITest.SameProjectCatalog

      ui do
        root "root"
        node "root", "text", props: %{"text" => "Ready"}
      end
    end
    """)

    File.write!(catalog, """
    defmodule Jidoka.UITest.SameProjectCatalog do
      def catalog, do: Jidoka.UI.SurfaceCatalog.Basic.catalog()
    end
    """)

    assert {:ok, modules, _diagnostics} =
             Kernel.ParallelCompiler.compile_to_path([screen, catalog], ebin,
               return_diagnostics: true
             )

    on_exit(fn ->
      for module <- modules do
        :code.purge(module)
        :code.delete(module)
      end
    end)

    # The module exists only after the compile above, so build its name at runtime.
    screen_module = Module.concat([Jidoka.UITest, "SameProjectScreen"])
    definition = screen_module.definition()
    assert definition.nodes["root"].props == %{"text" => "Ready"}
  end

  test "canonical JSON does not depend on map insertion order" do
    left = %{"z" => [1, %{"b" => 2, "a" => 1}], "a" => true}
    right = %{"a" => true, "z" => [1, %{"a" => 1, "b" => 2}]}

    assert {:ok, left_json} = UIJSON.encode_canonical(left)
    assert {:ok, ^left_json} = UIJSON.encode_canonical(right)
    assert left_json == ~s({"a":true,"z":[1,{"a":1,"b":2}]})
  end
end
