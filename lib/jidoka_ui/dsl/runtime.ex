defmodule Jidoka.UI.DSL.Runtime do
  @moduledoc false

  # Install the host API after Spark has compiled the definition and catalog.
  defmacro __using__(opts) do
    quote do
      if Module.has_attribute?(__MODULE__, :jidoka_ui_recipe) do
        @doc "Returns the compact recipe for this block."
        @spec recipe() :: map()
        def recipe, do: @jidoka_ui_recipe
      end

      @doc "Returns the canonical UI Definition."
      @spec definition() :: Jidoka.UI.Definition.t()
      def definition, do: @jidoka_ui_definition

      @doc "Returns the trusted component and capability Catalog."
      @spec catalog() :: Jidoka.UI.SurfaceCatalog.t()
      def catalog, do: @jidoka_ui_catalog

      @doc "Projects runtime data with this Definition."
      @spec project(map(), keyword()) ::
              {:ok, Jidoka.UI.Projection.t()} | {:error, Exception.t()}
      def project(data, options \\ []), do: Jidoka.UI.project(definition(), data, options)

      @doc "Makes an Agent-owned Region from one Projection."
      @spec instantiate(Jidoka.UI.Projection.t(), keyword()) ::
              {:ok, Jidoka.UI.Region.t()} | {:error, Exception.t()}
      def instantiate(projection, options) do
        Jidoka.UI.instantiate(projection, Keyword.put_new(options, :catalog, catalog()))
      end

      @doc false
      @spec __jido_authoring_kind__() :: :ui_definition
      def __jido_authoring_kind__, do: :ui_definition

      @doc false
      @spec __jido_authoring__() :: map()
      def __jido_authoring__ do
        %{
          id: unquote(Keyword.fetch!(opts, :id)),
          kind: :ui_definition,
          vsn: @jidoka_ui_definition.vsn,
          target: @jidoka_ui_definition,
          name: @jidoka_ui_definition.name,
          description: @jidoka_ui_definition.description
        }
      end
    end
  end
end
