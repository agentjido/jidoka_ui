defmodule Jidoka.UI do
  @moduledoc """
  Phoenix components and styles for Jidoka Labs tools.

  Alias this module as UI to use component families in HEEx, such as
  UI.Button.button and UI.Badge.badge. Load the package stylesheet and
  use UI.Theme.scope to set the color mode, palette, and density.

  For programmable UI, use this module to define and project a UI, then
  instantiate a region. Use `Jidoka.UI.SurfaceCatalog` for trusted components
  and actions. `Jidoka.UI.Catalog` lists component owners and support levels.

  The authoring and release path is

      DSL | Map | JSON -> Definition -> Builder -> Release
                                             |
                                             v
                                          Projection

  After the owning Agent commits its state, the application adds the trusted
  Agent reference and revision to make a Region. A Surface composes Regions.
  Renderers only receive a complete Surface.
  """

  alias Jidoka.UI.{Definition, Interaction, Projection, Region, Surface, SurfaceCatalog}

  @doc "Validates one Surface against its trusted Catalog."
  @spec validate(Surface.t(), SurfaceCatalog.t() | module()) ::
          {:ok, Surface.t()} | {:error, Exception.t()}
  def validate(surface, catalog) do
    with {:ok, catalog} <- SurfaceCatalog.resolve(catalog) do
      SurfaceCatalog.validate_surface(catalog, surface)
    end
  end

  @doc "Creates one canonical UI Definition."
  @spec define(Definition.t() | map() | keyword(), keyword()) ::
          {:ok, Definition.t()} | {:error, Exception.t()}
  def define(value, opts \\ []) do
    with {:ok, definition} <- Definition.new(value),
         {:ok, catalog} <- definition_catalog(definition, opts),
         {:ok, definition} <- SurfaceCatalog.validate_definition(catalog, definition) do
      {:ok, definition}
    end
  end

  @doc "Creates one canonical UI Definition or raises its error."
  @spec define!(Definition.t() | map() | keyword(), keyword()) :: Definition.t()
  def define!(value, opts \\ []) do
    case define(value, opts) do
      {:ok, definition} -> definition
      {:error, error} -> raise error
    end
  end

  @doc "Projects one Definition with runtime data."
  @spec project(Definition.t() | map(), map(), keyword()) ::
          {:ok, Projection.t()} | {:error, Exception.t()}
  def project(definition, data, opts \\ []) do
    Projection.new(%{
      definition: definition,
      data: data,
      status: Keyword.get(opts, :status, :ready),
      metadata: Keyword.get(opts, :metadata, %{})
    })
  end

  @doc "Projects one Definition or raises its error."
  @spec project!(Definition.t() | map(), map(), keyword()) :: Projection.t()
  def project!(definition, data, opts \\ []) do
    case project(definition, data, opts) do
      {:ok, projection} -> projection
      {:error, error} -> raise error
    end
  end

  @doc "Makes an Agent-owned Region from a committed Projection."
  @spec instantiate(Projection.t() | map(), keyword()) ::
          {:ok, Region.t()} | {:error, Exception.t()}
  def instantiate(projection, opts), do: Jidoka.UI.Region.Builder.build(projection, opts)

  @doc "Makes an Agent-owned Region or raises its error."
  @spec instantiate!(Projection.t() | map(), keyword()) :: Region.t()
  def instantiate!(projection, opts) do
    case instantiate(projection, opts) do
      {:ok, region} -> region
      {:error, error} -> raise error
    end
  end

  @doc "Creates a portable runtime-data binding."
  @spec bind(String.t()) :: map()
  def bind(path) when is_binary(path), do: %{"$path" => path}

  @doc "Routes one UI interaction to the Agent that owns its Region."
  @spec route(Interaction.t(), Surface.t(), keyword()) ::
          {:ok, Jido.Agent.Address.t(), Jido.Signal.t()} | {:error, Exception.t()}
  defdelegate route(interaction, surface, opts \\ []), to: Interaction

  defmacro __using__(opts) do
    quote do
      use Jidoka.UI.DSL, unquote(opts)
    end
  end

  defp definition_catalog(definition, opts) do
    case Keyword.get(opts, :catalog) do
      nil -> SurfaceCatalog.resolve(definition.catalog)
      catalog -> SurfaceCatalog.resolve(catalog)
    end
  end
end
