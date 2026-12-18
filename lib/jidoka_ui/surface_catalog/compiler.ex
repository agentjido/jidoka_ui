defmodule Jidoka.UI.SurfaceCatalog.Compiler do
  @moduledoc false

  alias Jidoka.UI.{Error, JSON}
  alias Jidoka.UI.SurfaceCatalog.Capability

  @doc "Validate the components and capabilities and compute the catalog identity."
  @spec fields(term(), term(), term()) :: {:ok, map()} | {:error, Error.t()}
  def fields(id, components, capabilities)
      when is_binary(id) and byte_size(id) > 0 and is_map(components) and
             not is_struct(components) and is_map(capabilities) and not is_struct(capabilities) do
    with :ok <- component_names(components),
         {:ok, component_documents} <- component_documents(components),
         {:ok, capabilities} <- normalize_capabilities(capabilities),
         document <- catalog_document(id, component_documents, capabilities),
         :ok <- JSON.validate(document),
         {:ok, digest} <- JSON.digest(document) do
      {:ok,
       %{
         id: id,
         components: components,
         capabilities: capabilities,
         document: document,
         digest: digest
       }}
    end
  end

  def fields(id, components, capabilities) do
    invalid(:invalid_catalog, "Catalog fields are invalid", %{
      id: id,
      components: components,
      capabilities: capabilities
    })
  end

  defp component_names(components) do
    case Enum.find(components, fn {name, _schema} -> not is_binary(name) or name == "" end) do
      nil when map_size(components) > 0 -> :ok
      nil -> invalid(:invalid_catalog, "Catalog must define at least one component", %{})
      {name, _schema} -> invalid(:invalid_catalog, "Component name is invalid", %{name: name})
    end
  end

  defp component_documents(components) do
    Enum.reduce_while(components, {:ok, %{}}, fn {id, schema}, {:ok, result} ->
      case component_document(id, schema) do
        {:ok, document} -> {:cont, {:ok, Map.put(result, id, document)}}
        {:error, _error} = error -> {:halt, error}
      end
    end)
  end

  defp catalog_document(id, components, capabilities) do
    capabilities =
      Map.new(capabilities, fn {capability_id, capability} ->
        {capability_id,
         %{
           "id" => capability.id,
           "event" => capability.event,
           "input" => capability.input,
           "accepts" => capability.accepts,
           "risk" => Atom.to_string(capability.risk)
         }}
      end)

    %{
      "type" => "jido.ui.catalog",
      "vsn" => 1,
      "id" => id,
      "components" => components,
      "capabilities" => capabilities
    }
  end

  defp component_document(id, schema) do
    if is_struct(schema) and not is_nil(Zoi.Type.impl_for(schema)) do
      try do
        document = schema |> Zoi.to_json_schema() |> JSON.portable()

        case JSON.validate(document) do
          :ok -> {:ok, document}
          {:error, error} -> {:error, Error.prepend_path(error, [:components, id])}
        end
      rescue
        error ->
          invalid(:invalid_catalog, "Component schema cannot be exported as JSON Schema", %{
            component: id,
            error: Exception.message(error)
          })
      end
    else
      invalid(:invalid_catalog, "Component must use a Zoi schema", %{component: id})
    end
  end

  defp normalize_capabilities(values) do
    Enum.reduce_while(values, {:ok, %{}}, fn {id, value}, {:ok, result} ->
      value =
        if is_map(value) and not is_struct(value), do: Map.put_new(value, :id, id), else: value

      case Capability.new(value) do
        {:ok, %{id: ^id} = capability} ->
          {:cont, {:ok, Map.put(result, id, capability)}}

        {:ok, capability} ->
          {:halt,
           invalid(:identity_mismatch, "Capability key does not match its ID", %{
             key: id,
             id: capability.id
           })}

        {:error, error} ->
          {:halt, {:error, Error.prepend_path(error, [:capabilities, id])}}
      end
    end)
  end

  defp invalid(code, message, details) do
    {:error, Error.new(code, message, details: details)}
  end
end
