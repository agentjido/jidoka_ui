defmodule Jidoka.UITest.DSLView do
  use Jidoka.UI,
    id: "tests/dsl-view",
    name: "dsl-view",
    catalog: Jidoka.UI.SurfaceCatalog.Basic,
    metadata: %{"source" => "spark"}

  ui do
    root("root")

    node("root", "stack", children: ["title", "inspect"])
    node("title", "heading", props: %{"text" => bind("/title"), "level" => 1})

    node("inspect", "button",
      props: %{"label" => "Inspect"},
      events: %{"activate" => "inspect"}
    )

    intent("inspect", capability: "ui.inspect", input: %{"target" => bind("/target")})
  end
end

defmodule Jidoka.UI.DefinitionTest do
  use ExUnit.Case, async: true

  alias Jidoka.UI.Child
  alias Jidoka.UI.{Definition, Projection, SurfaceCatalog}
  alias Jidoka.UITest.{DSLView, Fixtures}

  test "normalizes map authoring into one canonical Definition" do
    definition = Fixtures.root_definition()

    assert %Definition{name: "workspace"} = definition
    assert definition.nodes["title"].props["text"] == %{"$path" => "/title"}
    assert definition.intents["continue"].capability == "workspace.continue"
  end

  test "normalizes JSON object fields without creating runtime atoms" do
    document = %{
      "name" => "json-view",
      "catalog" => "jido.ui.basic/v1",
      "root" => "root",
      "nodes" => %{
        "root" => %{
          "component" => "stack",
          "children" => [%{"kind" => "node", "id" => "label"}]
        },
        "label" => %{"component" => "text", "props" => %{"text" => "Ready"}}
      }
    }

    assert {:ok, definition} =
             Jidoka.UI.define(document, catalog: Jidoka.UI.SurfaceCatalog.Basic)

    assert definition.name == "json-view"
    assert definition.nodes["root"].children == [Child.new!("label")]
  end

  test "the DSL lowers to the same canonical value shape" do
    definition = DSLView.definition()

    assert %Definition{name: "dsl-view"} = definition
    assert definition.root == "root"
    assert definition.metadata == %{"source" => "spark"}
    assert definition.nodes["title"].props["text"] == %{"$path" => "/title"}
    assert DSLView.__jido_authoring__().kind == :ui_definition
    assert DSLView.__jido_authoring__().id == "tests/dsl-view"
    refute function_exported?(DSLView, :recipe, 0)
  end

  test "the generated host API projects data and uses the declared catalog" do
    data = %{"title" => "Inspection", "target" => "room"}
    assert {:ok, projection} = DSLView.project(data)

    assert {:ok, region} =
             DSLView.instantiate(projection, owner: Fixtures.root_owner(), revision: 1)

    assert region.definition == DSLView.definition()
    assert region.definition.catalog == DSLView.catalog().id
    assert region.nodes["title"].props["text"] == "Inspection"
    assert region.actions["inspect"].input == %{"target" => "room"}
  end

  test "a Projection has data but no Agent boundary" do
    assert %Projection{} = projection = Fixtures.root_projection()
    refute Map.has_key?(projection, :owner)
    refute Map.has_key?(projection, :revision)
  end

  test "an authored definition cannot select an arbitrary Signal type" do
    attrs = %{
      name: "unsafe",
      catalog: "jido.ui.basic/v1",
      root: "root",
      nodes: %{"root" => %{component: "button", props: %{"label" => "Run"}}},
      intents: %{"run" => %{capability: "system.shell.execute"}}
    }

    assert {:error, %Jidoka.UI.Error{code: :unknown_capability}} =
             Jidoka.UI.define(attrs, catalog: Jidoka.UI.SurfaceCatalog.Basic)
  end

  test "project/3 keeps the status and metadata options" do
    definition = Fixtures.root_definition()

    assert {:ok, %Projection{status: :busy, metadata: %{"step" => 2}}} =
             Jidoka.UI.project(definition, %{}, status: :busy, metadata: %{"step" => 2})

    assert {:ok, %Projection{status: :ready, metadata: metadata}} =
             Jidoka.UI.project(definition, %{})

    assert metadata == %{}
  end

  test "the raising variants raise the error that the tuple variants return" do
    projection = Fixtures.root_projection()

    assert {:error, define_error} = Jidoka.UI.define(%{})
    assert catch_error(Jidoka.UI.define!(%{})) == define_error

    assert {:error, project_error} =
             Jidoka.UI.project(Fixtures.root_definition(), %{"x" => self()})

    assert catch_error(Jidoka.UI.project!(Fixtures.root_definition(), %{"x" => self()})) ==
             project_error

    assert {:error, %Jidoka.UI.Error{code: :missing_runtime_boundary} = instantiate_error} =
             Jidoka.UI.instantiate(projection, revision: 1)

    assert catch_error(Jidoka.UI.instantiate!(projection, revision: 1)) == instantiate_error
  end

  test "project/3 rejects unknown options" do
    assert {:error, %Jidoka.UI.Error{code: :invalid_options, details: %{options: [:stauts]}}} =
             Jidoka.UI.project(Fixtures.root_definition(), %{}, stauts: :busy)
  end

  test "project/3 validates a map definition against its catalog" do
    raw = %{
      name: "raw",
      catalog: "jido.ui.basic/v1",
      root: "n",
      nodes: %{"n" => %{component: "not_in_catalog"}}
    }

    assert {:error, %Jidoka.UI.Error{code: :unknown_component}} = Jidoka.UI.project(raw, %{})

    with_intent = %{
      name: "raw",
      catalog: "jido.ui.basic/v1",
      root: "n",
      nodes: %{
        "n" => %{component: "heading", props: %{"text" => "Hi", "level" => 1}}
      },
      intents: %{"go" => %{capability: "worker.refresh"}}
    }

    assert {:error, %Jidoka.UI.Error{code: :unknown_capability}} =
             Jidoka.UI.project(with_intent, %{})

    assert {:ok, %Projection{}} =
             Jidoka.UI.project(with_intent, %{}, catalog: Fixtures.catalog())
  end

  test "define/2 with catalog: nil uses the catalog the definition names" do
    definition = Fixtures.root_definition()

    assert {:error, %Jidoka.UI.Error{code: :unknown_capability}} =
             Jidoka.UI.define(definition, catalog: nil)

    assert {:ok, ^definition} = Jidoka.UI.define(definition, catalog: Fixtures.catalog())
  end

  test "validate/2 takes the catalog first and still accepts the surface first" do
    surface = Fixtures.surface()
    catalog = Fixtures.catalog()

    assert {:ok, ^surface} = Jidoka.UI.validate(catalog, surface)
    assert {:ok, ^surface} = Jidoka.UI.validate(surface, catalog)

    other = SurfaceCatalog.new!("other/v1", catalog.components, %{})

    assert {:error, %Jidoka.UI.Error{code: :catalog_mismatch}} =
             Jidoka.UI.validate(other, surface)

    assert {:error, %Jidoka.UI.Error{code: :catalog_mismatch}} =
             Jidoka.UI.validate(surface, other)
  end
end
