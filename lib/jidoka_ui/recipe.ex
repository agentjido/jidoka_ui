defmodule Jidoka.UI.Recipe do
  @moduledoc """
  Short authoring syntax for a stack of approved blocks. The macro emits
  ordinary Spark nodes. JSON uses the same expansion without evaluating code.
  Keep the full Jidoka.UI DSL for nested layouts and custom intent names.

      defmodule MyRoom do
        import Jidoka.UI.Recipe

        block :room do
          stack do
            heading "Discussion"
            chat_transcript :messages
            chat_composer :draft
          end
        end
      end

  Use a server-selected Blocks.policy!/2 with Authoring.validate/2 or
  from_json/2. A shortcut requests its fixed events. The host can reject
  that request and must authorize writes separately.
  """
  alias Jidoka.UI.{Authoring, Blocks}
  alias Jidoka.UI.Error

  # Explicit shortcuts keep a new catalog capability out of existing recipes.
  @parts %{
    "heading" => {"heading", []},
    "text" => {"text", []},
    "review_scope" => {"review.scope", ["inspect"]},
    "review_evidence" => {"review.evidence", []},
    "record_list" => {"record.list", ~w(previous next edit)},
    "record_form" => {"record.form", ~w(create update)},
    "chat_transcript" => {"chat.transcript", ["history"]},
    "chat_composer" => {"chat.composer", ["send"]},
    "inference_selector" => {"inference.selector", ~w(change test save)}
  }
  @id %{"type" => "string", "pattern" => "^[a-zA-Z][a-zA-Z0-9_-]{0,63}$"}
  @literal %{"type" => "string", "minLength" => 1, "maxLength" => 256}

  @doc "Declares one Spark definition and its compact, string-keyed recipe."
  defmacro block(name, do: {:stack, _, [[do: body]]}) when is_atom(name) do
    doc = recipe_document(name, body)

    candidate =
      case expand(doc, schema_for(@parts)) do
        {:ok, candidate} ->
          candidate

        {:error, _} ->
          raise ArgumentError, "Invalid recipe #{name}. Check parts, text and unique IDs."
      end

    statements =
      for {id, node} <- candidate["nodes"] do
        quote do
          node(unquote(id), unquote(node["component"]),
            props: unquote(Macro.escape(node["props"] || %{})),
            children: unquote(node["children"] || []),
            events: unquote(Macro.escape(node["events"] || %{}))
          )
        end
      end

    intents =
      for {id, intent} <- candidate["intents"] do
        quote do
          intent(unquote(id), capability: unquote(intent["capability"]))
        end
      end

    quote do
      use Jidoka.UI, name: unquote(doc["block"]), catalog: Jidoka.UI.Blocks

      @jidoka_ui_recipe unquote(Macro.escape(doc))

      ui do
        root("root")
        unquote_splicing(statements)
        unquote_splicing(intents)
      end
    end
  end

  defp recipe_document(name, body) do
    entries =
      case body do
        {:__block__, _, items} -> items
        entry -> [entry]
      end

    children =
      Enum.map(entries, fn
        {part, _, [value]} when is_atom(part) and (is_atom(value) or is_binary(value)) ->
          %{Atom.to_string(part) => to_string(value)}

        _ ->
          raise ArgumentError, "Expected a recipe part with a literal ID or text"
      end)

    %{"block" => Atom.to_string(name), "children" => children}
  end

  @doc "Produces the compact generation schema for the host's allowed parts."
  @spec schema(Authoring.t()) :: map()
  def schema(%Authoring{} = policy) do
    catalog = Blocks.catalog()

    parts =
      for {_, {component, events}} = pair <- @parts,
          policy.catalog.id == catalog.id and policy.catalog.digest == catalog.digest,
          "stack" in policy.components and component in policy.components,
          Enum.all?(events, fn event ->
            key = {component, event}
            policy.events[key] == elem(Map.fetch!(Blocks.events(), key), 0)
          end),
          do: pair

    schema_for(parts)
  end

  defp schema_for(parts) do
    options =
      for {key, _} <- parts do
        type =
          if key in ~w(heading text),
            do: @literal,
            else: Map.put(@id, "not", %{"enum" => ~w(root heading text)})

        object(%{key => type})
      end

    object(%{
      "block" => @id,
      "children" => %{
        "type" => "array",
        "minItems" => 1,
        "maxItems" => 16,
        "uniqueItems" => true,
        "items" => if(options == [], do: false, else: %{"oneOf" => options})
      }
    })
  end

  defp object(props),
    do: %{
      "type" => "object",
      "properties" => props,
      "required" => Map.keys(props),
      "additionalProperties" => false
    }

  @doc "Validates compact JSON and checks the expanded definition against the same host policy."
  @spec from_json(Authoring.t(), binary()) :: {:ok, Jidoka.UI.Definition.t()} | {:error, term()}
  def from_json(%Authoring{} = policy, bytes)
      when is_binary(bytes) and byte_size(bytes) <= 16_384 do
    with {:ok, doc} <- Jason.decode(bytes),
         {:ok, candidate} <- expand(doc, schema(policy)),
         do: Authoring.validate(policy, candidate)
  end

  def from_json(_, _), do: invalid()

  defp expand(doc, schema) do
    with true <- JSV.valid?(doc, JSV.build!(schema)),
         items = Enum.map(doc["children"], &part/1),
         nodes = Map.new(items),
         true <- map_size(nodes) == length(items) do
      root = %{"component" => "stack", "children" => Enum.map(items, &elem(&1, 0))}

      intents =
        for {_, node} <- items, {event, id} <- node["events"], into: %{} do
          {capability, _} = Map.fetch!(Blocks.events(), {node["component"], event})
          {id, %{"capability" => capability}}
        end

      {:ok,
       %{
         "name" => doc["block"],
         "root" => "root",
         "catalog" => Blocks.catalog().id,
         "nodes" => Map.put(nodes, "root", root),
         "intents" => intents
       }}
    else
      false -> invalid()
    end
  end

  defp part(child) do
    [{key, value}] = Map.to_list(child)
    {component, events} = Map.fetch!(@parts, key)

    {id, props} =
      if key in ~w(heading text),
        do: {key, %{"text" => value}},
        else: {value, %{"data" => Jidoka.UI.bind(Blocks.path(component))}}

    {id, %{"component" => component, "props" => props, "events" => Map.new(events, &{&1, &1})}}
  end

  defp invalid,
    do: {:error, Error.new(:invalid_recipe, "Invalid or unavailable recipe part")}
end
