defmodule Jidoka.UI.Authoring do
  @moduledoc """
  A server-owned authoring policy. Build it once per trusted catalog and
  allowed operation set. The default permits no components, events or paths.

      Authoring.new!(Jidoka.UI.SurfaceCatalog.Basic,
        components: ~w(stack heading button),
        bindings: %{{"heading", ["text"]} => ["/case/title"]},
        events: %{{"button", "activate"} => "ui.inspect"})

  Use `policy.schema` for generation. Use `decode/2` for v1 documents.
  The host supplies a limited projection and checks access on every action.
  """
  alias Jidoka.UI.{Builder, Definition, Error, SurfaceCatalog}
  alias Jidoka.UI.JSON, as: UIJSON

  @codec [codec: Jidoka.UI.Authoring.Codec, catalog: Jido.Catalog.new!([])]
  @limit 65_536
  @id %{"type" => "string", "pattern" => "^[a-zA-Z][a-zA-Z0-9_-]{0,63}$"}
  @empty %{"type" => "object", "maxProperties" => 0}

  @enforce_keys [:catalog, :schema, :compiled, :events]
  defstruct @enforce_keys ++ [components: []]

  @type t :: %__MODULE__{
          catalog: SurfaceCatalog.t(),
          schema: map(),
          compiled: JSV.Root.t(),
          events: %{{String.t(), String.t()} => String.t()},
          components: [String.t()]
        }

  @doc "Compiles the host allowlist. Use :item for a step through a list."
  @spec new!(module() | SurfaceCatalog.t(), keyword()) :: t()
  def new!(catalog, opts \\ []) do
    {:ok, catalog} = SurfaceCatalog.resolve(catalog)
    components = Keyword.get(opts, :components, [])
    events = Keyword.get(opts, :events, %{})
    Enum.each(components, &Map.fetch!(catalog.components, &1))

    for {{component, _}, capability} <- events do
      true = component in components
      _ = Map.fetch!(catalog.capabilities, capability)
    end

    {:ok, base} = Builder.output_schema(catalog, bindings: Keyword.get(opts, :bindings, %{}))
    choices = base["properties"]["nodes"]["additionalProperties"]["oneOf"]

    variants =
      for choice <- choices,
          id = choice["properties"]["component"]["const"],
          id in components do
        allowed = for {{^id, name}, _} <- events, into: %{}, do: {name, @id}
        children = if id in ["stack", "action_bar"], do: 128, else: 0

        choice
        |> put_in(["properties", "events"], %{
          "type" => "object",
          "properties" => allowed,
          "additionalProperties" => false
        })
        |> put_in(["properties", "children"], %{
          "type" => "array",
          "maxItems" => children,
          "items" => @id
        })
      end

    caps = events |> Map.values() |> Enum.uniq() |> Enum.sort()

    intent = %{
      "type" => "object",
      "required" => ["capability"],
      "additionalProperties" => false,
      "properties" => %{"capability" => %{"enum" => caps}, "input" => @empty}
    }

    schema =
      base
      |> put_in(["properties", "metadata"], @empty)
      |> put_in(["properties", "nodes"], collection(variants, 128, 1))
      |> put_in(
        ["properties", "intents"],
        collection(if(caps == [], do: [], else: [intent]), 32, 0)
      )

    %__MODULE__{
      catalog: catalog,
      schema: schema,
      compiled: JSV.build!(schema),
      events: events,
      components: components
    }
  end

  defp collection(variants, limit, min) do
    %{
      "type" => "object",
      "minProperties" => min,
      "maxProperties" => limit,
      "propertyNames" => @id,
      "additionalProperties" => if(variants == [], do: false, else: %{"oneOf" => variants})
    }
  end

  @doc "Accepts a candidate JSON string with at most 64 KiB."
  @spec from_json(t(), binary()) :: {:ok, Definition.t()} | {:error, term()}
  def from_json(policy, json) when is_binary(json) and byte_size(json) <= @limit do
    with {:ok, candidate} <- Jason.decode(json), do: validate(policy, candidate)
  end

  def from_json(_, _), do: denied()

  @doc "Decode a portable document, check its trusted catalog, then apply host limits."
  @spec decode(t(), map()) :: {:ok, Definition.t()} | {:error, term()}
  def decode(policy, document) do
    with {:ok, d} <- Jido.Codec.decode(document, @codec),
         {:ok, ^d} <- SurfaceCatalog.validate_definition(policy.catalog, d),
         {:ok, ^document} <- Jido.Codec.encode(d, @codec) do
      validate(policy, d)
    else
      {:error, _} = error -> error
      _ -> denied()
    end
  end

  @doc "Checks a Spark definition or a candidate with string keys."
  @spec validate(t(), map()) :: {:ok, Definition.t()} | {:error, term()}
  def validate(policy, %Definition{} = d) do
    with {:ok, document} <- Jido.Codec.encode(d, @codec),
         do: validate(policy, candidate(document))
  end

  def validate(policy, value) when is_map(value) and not is_struct(value) do
    with {:ok, bytes} <- UIJSON.encode_canonical(value),
         true <- byte_size(bytes) <= @limit and JSV.valid?(value, policy.compiled),
         {:ok, d} <- Jidoka.UI.define(value, catalog: policy.catalog),
         true <- single_tree?(d) and allowed_events?(policy, d) do
      {:ok, d}
    else
      false -> denied()
      {:error, _} = error -> error
    end
  end

  def validate(_, _), do: denied()

  @doc "Checks the host policy before the Builder can freeze a candidate."
  @spec freeze(t(), map(), keyword()) ::
          {:ok, %{release: Jidoka.UI.Release.t(), state: map(), audit: map()}} | {:error, term()}
  def freeze(policy, value, opts) do
    with {:ok, d} <- validate(policy, value),
         {:ok, document} <- Jido.Codec.encode(d, @codec) do
      Builder.freeze_candidate(candidate(document), Keyword.put(opts, :catalog, policy.catalog))
    end
  end

  defp candidate(document) do
    document
    |> Map.drop(["type", "definition_vsn"])
    |> Map.put("vsn", document["definition_vsn"])
    |> Map.update!("nodes", fn nodes ->
      Map.new(nodes, fn {id, n} ->
        {id,
         n
         |> Map.delete("id")
         |> Map.update!("children", fn children ->
           Enum.map(children, fn
             %{"kind" => "node", "id" => id} -> id
             other -> other
           end)
         end)}
      end)
    end)
    |> Map.update!("intents", fn intents ->
      Map.new(intents, fn {id, i} -> {id, Map.delete(i, "id")} end)
    end)
  end

  # Definition already checks reachability and cycles. Reject shared children
  # to prevent duplicate DOM IDs and exponential expansion during rendering.
  defp single_tree?(d) do
    Enum.sum_by(d.nodes, fn {_, node} -> length(node.children) end) == map_size(d.nodes) - 1
  end

  defp allowed_events?(policy, d) do
    events =
      for {_, node} <- d.nodes,
          {name, intent} <- node.events,
          do: {{node.component, name}, intent}

    used = MapSet.new(events, &elem(&1, 1))

    MapSet.size(used) == map_size(d.intents) and
      Enum.all?(events, fn {slot, intent} ->
        policy.events[slot] == d.intents[intent].capability
      end)
  end

  defp denied, do: {:error, Error.new(:invalid_candidate, "Candidate is outside the host policy")}
end
