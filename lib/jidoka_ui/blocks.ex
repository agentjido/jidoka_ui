defmodule Jidoka.UI.Blocks do
  @moduledoc """
  Opt-in compound controls. The host selects allowed components and events.
  Each block reads a single typed projection. No credentials, operation
  implementations, room IDs or write grants belong in authored documents.
  """
  alias Jidoka.UI.{Authoring, SurfaceCatalog}
  alias Jidoka.UI.Blocks.Compiled

  @events %{
    {"review.scope", "inspect"} => {"ui.inspect", []},
    {"review.evidence", "inspect"} => {"ui.inspect", []},
    {"record.list", "edit"} => {"records.edit", ["id"]},
    {"record.list", "next"} => {"records.next", []},
    {"record.list", "previous"} => {"records.previous", []},
    {"record.form", "create"} => {"records.create", ["fields"]},
    {"record.form", "update"} => {"records.update", ["fields"]},
    {"chat.transcript", "history"} => {"chat.history", []},
    {"chat.composer", "send"} => {"chat.send", ["text"]},
    {"inference.selector", "change"} => {"inference.change", ["source_id", "model_id"]},
    {"inference.selector", "test"} => {"inference.test", ["source_id", "model_id"]},
    {"inference.selector", "save"} => {"inference.save", ["source_id", "model_id"]}
  }

  @doc "Lists the supported block events and their local input keys."
  @spec events() :: %{{String.t(), String.t()} => {String.t(), [String.t()]}}
  def events, do: @events

  @doc "The single host projection path for a compound node."
  @spec path(String.t()) :: String.t()
  def path(component), do: "/" <> String.replace(component, ".", "/")

  @doc "Build a policy from trusted component IDs and enabled event pairs."
  @spec policy!([String.t()], [{String.t(), String.t()}]) :: Authoring.t()
  def policy!(components, enabled \\ []) do
    events = Map.new(enabled, fn key -> {key, elem(Map.fetch!(@events, key), 0)} end)

    bindings =
      for component <- components, String.contains?(component, "."), into: %{} do
        {{component, ["data"]}, {:only, [path(component)]}}
      end

    Authoring.new!(__MODULE__, components: components, bindings: bindings, events: events)
  end

  @doc "The versioned catalog includes the eight basic schemas. Its identity is independent."
  @spec catalog() :: SurfaceCatalog.t()
  def catalog, do: Compiled.get()

  @doc false
  @spec build() :: SurfaceCatalog.t()
  def build do
    basic = SurfaceCatalog.Basic.catalog()

    capabilities =
      Map.new(@events, fn {_, {name, accepts}} ->
        {name,
         %{
           id: name,
           event: name,
           accepts: accepts,
           risk:
             if(name in ~w(records.create records.update chat.send inference.test inference.save),
               do: :guarded,
               else: :local
             )
         }}
      end)

    components = Map.new(schemas(), fn {id, schema} -> {id, object(%{"data" => schema})} end)

    SurfaceCatalog.new!(
      "jidoka.ui.blocks/v1",
      Map.merge(basic.components, components),
      capabilities
    )
  end

  defp schemas do
    id = Zoi.string() |> Zoi.regex(~r/^[A-Za-z0-9_-]{1,96}$/)
    label = Zoi.string() |> Zoi.min(1) |> Zoi.max(256)
    text = Zoi.string() |> Zoi.max(16_384)
    optional = Zoi.optional(text)
    row = object(%{"id" => id, "title" => label, "detail" => optional})

    field =
      object(%{
        "key" => id,
        "label" => label,
        "type" => Zoi.enum(~w(text enum date)),
        "required" => Zoi.boolean(),
        "options" => Zoi.optional(Zoi.max(Zoi.list(label), 32)),
        "value" => optional,
        "error" => optional
      })

    message =
      object(%{
        "id" => id,
        "author" => label,
        "text" => text,
        "role" => Zoi.enum(~w(agent person self))
      })

    source =
      object(%{
        "id" => id,
        "label" => label,
        "status" => Zoi.enum(~w(ready unavailable unverified)),
        "kind" => Zoi.enum(~w(local api harness)),
        "models" => Zoi.max(Zoi.list(object(%{"id" => id, "label" => label})), 100)
      })

    %{
      "review.scope" =>
        object(%{
          "target" => label,
          "permission" => label,
          "effect" => text,
          "source" => optional
        }),
      "review.evidence" => object(%{"title" => label, "text" => text, "freshness" => label}),
      "record.list" =>
        object(%{
          "label" => label,
          "rows" => Zoi.max(Zoi.list(row), 50),
          "previous" => Zoi.boolean(),
          "next" => Zoi.boolean()
        }),
      "record.form" =>
        object(%{
          "label" => label,
          "mode" => Zoi.enum(~w(create update)),
          "fields" => Zoi.list(field) |> Zoi.min(1) |> Zoi.max(24)
        }),
      "chat.transcript" =>
        object(%{
          "label" => label,
          "messages" => Zoi.max(Zoi.list(message), 100),
          "older" => Zoi.boolean()
        }),
      "chat.composer" => object(%{"label" => label, "draft" => text, "error" => optional}),
      "inference.selector" =>
        object(%{
          "sources" => Zoi.max(Zoi.list(source), 50),
          "source_id" => Zoi.optional(id),
          "model_id" => Zoi.optional(id),
          "error" => optional
        })
    }
  end

  defp object(fields), do: Zoi.object(fields, unrecognized_keys: :error)
end

defmodule Jidoka.UI.Blocks.Compiled do
  @moduledoc false
  @catalog Jidoka.UI.Blocks.build()

  @doc "Return the block catalog built at compile time."
  @spec get() :: Jidoka.UI.SurfaceCatalog.t()
  def get, do: @catalog
end
