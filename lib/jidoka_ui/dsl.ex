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

      use Jidoka.UI.DSL.Runtime, id: unquote(opts[:id] || opts[:name])
    end
  end
end
