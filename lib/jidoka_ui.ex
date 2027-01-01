defmodule Jidoka.UI do
  @moduledoc """
  Phoenix components and styles for Jidoka Labs tools.

  Alias this module as UI to use component families in HEEx, such as
  UI.Button.button and UI.Badge.badge. Load the package stylesheet and
  use UI.Theme.scope to set the color mode, palette, density and typography.

  For programmable UI, use this module to define and project a UI, then
  instantiate a region. Author with a map, JSON or the Spark DSL
  (`use Jidoka.UI`). Use `Jidoka.UI.SurfaceCatalog` for trusted components
  and actions. `Jidoka.UI.Catalog` lists component owners and support levels.

  The authoring and release path is

      DSL | Map | JSON -> Definition -> Builder -> Release
                                             |
                                             v
                                          Projection

  After the owning Agent commits its state, the application adds the trusted
  Agent reference and revision to make a Region. `Jidoka.UI.Surface.compose/4`
  composes Regions into a Surface, and `validate/2` checks it against a
  trusted Catalog. Renderers only receive a complete Surface.
  """

  alias Jidoka.UI.{Definition, Error, Interaction, Projection, Region, Surface, SurfaceCatalog}
  alias Jidoka.UI.Region.Builder, as: RegionBuilder

  @doc """
  Validates one Surface against its trusted Catalog.

  Pass the Catalog first, as in `Jidoka.UI.SurfaceCatalog.validate_surface/2`.
  The Surface-first order `validate(surface, catalog)` still works but is
  deprecated.
  """
  @spec validate(
          SurfaceCatalog.t() | module() | Surface.t(),
          Surface.t() | SurfaceCatalog.t() | module()
        ) ::
          {:ok, Surface.t()} | {:error, Exception.t()}
  def validate(%Surface{} = surface, catalog), do: validate(catalog, surface)

  def validate(catalog, surface) do
    with {:ok, catalog} <- SurfaceCatalog.resolve(catalog) do
      SurfaceCatalog.validate_surface(catalog, surface)
    end
  end

  @doc """
  Creates one canonical UI Definition.

  Pass `catalog:` to validate against a trusted Catalog or Catalog module.
  Without it, the Definition's own Catalog ID is resolved. The Catalog ID
  must match the Definition in both cases.
  """
  @spec define(Definition.t() | map() | keyword(), keyword()) ::
          {:ok, Definition.t()} | {:error, Exception.t()}
  def define(value, opts \\ []) do
    with {:ok, definition} <- Definition.new(value),
         {:ok, catalog} <- SurfaceCatalog.resolve(opts[:catalog] || definition.catalog) do
      SurfaceCatalog.validate_definition(catalog, definition)
    end
  end

  @doc "Creates one canonical UI Definition or raises its error."
  @spec define!(Definition.t() | map() | keyword(), keyword()) :: Definition.t()
  def define!(value, opts \\ []), do: unwrap!(define(value, opts))

  @doc """
  Projects one Definition with runtime data.

  Options are `:status` (default `:ready`), `:metadata` (default `%{}`) and
  `:catalog`. Any other option returns an `:invalid_options` error.

  A Definition from `define/2` is already validated. A map is validated against
  `:catalog`, or against the Catalog it names, before it is projected. Pass
  `:catalog` to validate a Definition struct again.
  """
  @spec project(Definition.t() | map(), map(), keyword()) ::
          {:ok, Projection.t()} | {:error, Exception.t()}
  def project(definition, data, opts \\ []) do
    with :ok <- known_options(opts, [:status, :metadata, :catalog]),
         {:ok, definition} <- project_definition(definition, opts) do
      Projection.new(%{
        definition: definition,
        data: data,
        status: Keyword.get(opts, :status, :ready),
        metadata: Keyword.get(opts, :metadata, %{})
      })
    end
  end

  @doc "Projects one Definition or raises its error."
  @spec project!(Definition.t() | map(), map(), keyword()) :: Projection.t()
  def project!(definition, data, opts \\ []), do: unwrap!(project(definition, data, opts))

  @doc """
  Makes an Agent-owned Region from a committed Projection.

  Requires `:owner`, the owning Agent address, and `:revision`. `:id` defaults
  to the Definition name. `:catalog` works as in `define/2`.
  """
  @spec instantiate(Projection.t() | map(), keyword()) ::
          {:ok, Region.t()} | {:error, Exception.t()}
  def instantiate(projection, opts), do: RegionBuilder.build(projection, opts)

  @doc "Makes an Agent-owned Region or raises its error."
  @spec instantiate!(Projection.t() | map(), keyword()) :: Region.t()
  def instantiate!(projection, opts), do: unwrap!(instantiate(projection, opts))

  @doc "Creates a portable runtime-data binding."
  @spec bind(String.t()) :: map()
  def bind(path) when is_binary(path), do: %{"$path" => path}

  @doc """
  Resolves one UI interaction to the Agent that owns its Region.

  Returns that Agent's address and the Signal to send. The caller sends it.
  """
  @spec route(Interaction.t(), Surface.t(), keyword()) ::
          {:ok, Jido.Agent.Address.t(), Jido.Signal.t()} | {:error, Exception.t()}
  defdelegate route(interaction, surface, opts \\ []), to: Interaction

  defmacro __using__(opts) do
    quote do
      use Jidoka.UI.DSL, unquote(opts)
    end
  end

  defp project_definition(%Definition{} = definition, opts) do
    if Keyword.has_key?(opts, :catalog), do: define(definition, opts), else: {:ok, definition}
  end

  defp project_definition(definition, opts), do: define(definition, opts)

  defp known_options(opts, allowed) when is_list(opts) do
    case Keyword.keys(opts) -- allowed do
      [] ->
        :ok

      unknown ->
        {:error,
         Error.new(:invalid_options, "Unknown options",
           details: %{options: unknown, allowed: allowed}
         )}
    end
  end

  defp unwrap!({:ok, value}), do: value
  defp unwrap!({:error, error}), do: raise(error)
end
