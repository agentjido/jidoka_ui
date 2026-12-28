defmodule Jidoka.UI.SurfaceCatalog do
  @moduledoc """
  A trusted set of component schemas and interaction capabilities.

  Authored Definitions use stable capability IDs. Only a server-owned Catalog
  maps those IDs to application Signal types.
  """

  alias Jidoka.UI.Authoring.Properties
  alias Jidoka.UI.{Binding, Definition, Error, Region}
  alias Jidoka.UI.Surface
  alias Jidoka.UI.SurfaceCatalog.Basic, as: BasicCatalog
  alias Jidoka.UI.SurfaceCatalog.{Capability, Compiler}

  @enforce_keys [:id, :components, :capabilities, :document, :digest]
  defstruct [:id, :components, :capabilities, :document, :digest]

  @type t :: %__MODULE__{
          id: String.t(),
          components: %{required(String.t()) => Zoi.schema()},
          capabilities: %{required(String.t()) => Capability.t()},
          document: map(),
          digest: String.t()
        }

  @doc "Creates one trusted Catalog."
  @spec new(String.t(), map(), map()) :: {:ok, t()} | {:error, Error.t()}
  def new(id, components, capabilities \\ %{}) do
    with {:ok, fields} <- Compiler.fields(id, components, capabilities) do
      {:ok, struct!(__MODULE__, fields)}
    end
  end

  @doc "Creates one Catalog or raises its error."
  @spec new!(String.t(), map(), map()) :: t()
  def new!(id, components, capabilities \\ %{}) do
    case new(id, components, capabilities) do
      {:ok, catalog} -> catalog
      {:error, error} -> raise error
    end
  end

  @doc "Resolves a Catalog value, trusted compiled module, or built-in ID."
  @spec resolve(t() | module() | String.t()) :: {:ok, t()} | {:error, Error.t()}
  def resolve(%__MODULE__{} = catalog) do
    new(catalog.id, catalog.components, catalog.capabilities)
  end

  def resolve(module) when is_atom(module) do
    # ensure_compiled waits for a module that the same compile run has not finished yet.
    if match?({:module, _}, Code.ensure_compiled(module)) and
         function_exported?(module, :catalog, 0) do
      case module.catalog() do
        %__MODULE__{} = catalog ->
          {:ok, catalog}

        value ->
          invalid(:invalid_catalog, "Catalog module returned an invalid value", %{catalog: value})
      end
    else
      invalid(:unknown_catalog, "Catalog module does not export catalog/0", %{catalog: module})
    end
  end

  def resolve(id) when is_binary(id) do
    catalog = BasicCatalog.catalog()

    if catalog.id == id do
      {:ok, catalog}
    else
      invalid(:unknown_catalog, "Catalog ID is not registered", %{catalog: id})
    end
  end

  def resolve(value), do: invalid(:invalid_catalog, "Catalog value is invalid", %{catalog: value})

  @doc "Returns the portable Catalog document used for identity and persistence."
  @spec document(t() | module()) :: {:ok, map()} | {:error, Error.t()}
  def document(catalog) do
    with {:ok, catalog} <- resolve(catalog), do: {:ok, catalog.document}
  end

  @doc "Returns the SHA-256 identity of one portable Catalog document."
  @spec digest(t() | module()) :: {:ok, String.t()} | {:error, Error.t()}
  def digest(catalog) do
    with {:ok, catalog} <- resolve(catalog), do: {:ok, catalog.digest}
  end

  @doc "Returns one trusted capability."
  @spec fetch_capability(t(), String.t()) :: {:ok, Capability.t()} | {:error, Error.t()}
  def fetch_capability(%__MODULE__{} = catalog, id) do
    case Map.fetch(catalog.capabilities, id) do
      {:ok, capability} ->
        {:ok, capability}

      :error ->
        invalid(:unknown_capability, "Capability is not in the Catalog", %{capability: id})
    end
  end

  @doc "Validates authored references and literal component properties."
  @spec validate_definition(t(), Definition.t()) ::
          {:ok, Definition.t()} | {:error, Error.t()}
  def validate_definition(%__MODULE__{} = catalog, %Definition{} = definition) do
    with :ok <- matching_catalog(catalog, definition.catalog),
         :ok <- validate_definition_nodes(catalog, definition),
         :ok <- validate_intents(catalog, definition) do
      {:ok, definition}
    end
  end

  @doc "Validates all bound component properties in one runtime Region."
  @spec validate_region(t(), Region.t()) :: {:ok, Region.t()} | {:error, Error.t()}
  def validate_region(%__MODULE__{} = catalog, %Region{} = region) do
    with :ok <- matching_catalog(catalog, region.definition.catalog),
         :ok <- validate_runtime_nodes(catalog, region) do
      {:ok, region}
    end
  end

  @doc "Validates every Region in one complete Surface."
  @spec validate_surface(t(), Jidoka.UI.Surface.t()) ::
          {:ok, Jidoka.UI.Surface.t()} | {:error, Exception.t()}
  def validate_surface(%__MODULE__{} = catalog, %Jidoka.UI.Surface{} = surface) do
    with {:ok, surface} <- Surface.validate(surface),
         :ok <- matching_catalog(catalog, surface.catalog),
         :ok <- validate_surface_regions(catalog, surface) do
      {:ok, surface}
    end
  end

  defp matching_catalog(%__MODULE__{id: id}, id), do: :ok

  defp matching_catalog(catalog, actual) do
    invalid(:catalog_mismatch, "Definition Catalog ID does not match the Catalog", %{
      expected: catalog.id,
      actual: actual
    })
  end

  defp validate_definition_nodes(catalog, definition) do
    Enum.reduce_while(definition.nodes, :ok, fn {_id, node}, :ok ->
      case Map.fetch(catalog.components, node.component) do
        {:ok, schema} ->
          validate_node_props(catalog, node, schema)

        :error ->
          {:halt,
           invalid(:unknown_component, "Node component is not in the Catalog", %{
             node: node.id,
             component: node.component
           })}
      end
    end)
  end

  defp validate_node_props(catalog, node, schema) do
    if Binding.bound?(node.props) do
      document = catalog.document["components"][node.component]

      if Properties.valid_template?(document, node) do
        {:cont, :ok}
      else
        {:halt, invalid(:invalid_component_props, "Invalid bound properties", %{node: node.id})}
      end
    else
      validation_result(schema, node.props, node.id, node.component)
    end
  end

  defp validate_intents(catalog, definition) do
    Enum.reduce_while(definition.intents, :ok, fn {_id, intent}, :ok ->
      case fetch_capability(catalog, intent.capability) do
        {:ok, _capability} -> {:cont, :ok}
        {:error, error} -> {:halt, {:error, Error.prepend_path(error, [:intents, intent.id])}}
      end
    end)
  end

  defp validate_runtime_nodes(catalog, region) do
    Enum.reduce_while(region.nodes, :ok, fn {_id, node}, :ok ->
      case Map.fetch(catalog.components, node.component) do
        {:ok, schema} ->
          validation_result(schema, node.props, node.id, node.component)

        :error ->
          {:halt,
           invalid(:unknown_component, "Node component is not in the Catalog", %{
             region: region.id,
             node: node.id,
             component: node.component
           })}
      end
    end)
  end

  defp validate_surface_regions(catalog, surface) do
    Enum.reduce_while(surface.regions, :ok, fn {_id, region}, :ok ->
      case validate_region(catalog, region) do
        {:ok, _region} -> {:cont, :ok}
        {:error, error} -> {:halt, {:error, error}}
      end
    end)
  end

  defp validation_result(schema, props, node, component) do
    case Zoi.parse(schema, props) do
      {:ok, _props} ->
        {:cont, :ok}

      {:error, issues} ->
        {:halt,
         invalid(:invalid_component_props, "Node properties do not match the Catalog", %{
           node: node,
           component: component,
           issues: issues
         })}
    end
  end

  defp invalid(code, message, details) do
    {:error, Error.new(code, message, details: details)}
  end
end
