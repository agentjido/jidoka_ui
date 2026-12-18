defmodule Jidoka.UI.DSL do
  @moduledoc false

  alias Jidoka.UI.DSL.Compiler

  use Spark.Dsl,
    default_extensions: [extensions: [Jidoka.UI.DSL.Extension]],
    opt_schema: [
      id: [type: :string],
      name: [type: :string, required: true],
      description: [type: :string],
      vsn: [type: :pos_integer, default: 1],
      catalog: [type: :atom, required: true],
      metadata: [type: :any]
    ]

  @impl true
  def handle_before_compile(opts) do
    quote do
      {definition, catalog} =
        Compiler.compile!(
          @spark_dsl_config,
          unquote(Macro.escape(opts)),
          __MODULE__
        )

      @jidoka_ui_definition definition
      @jidoka_ui_catalog catalog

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
      def __jido_authoring_kind__, do: :ui_definition

      @doc false
      def __jido_authoring__ do
        %{
          id: unquote(opts[:id] || opts[:name]),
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
