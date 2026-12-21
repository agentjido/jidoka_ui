defmodule Jidoka.UI.Topology do
  @moduledoc false

  @doc "Check a rooted graph after the caller has verified all referenced IDs."
  @spec check(String.t(), %{String.t() => item}, (item -> [String.t()])) ::
          :ok | {:cycle, String.t()} | {:unreachable, [String.t()]}
        when item: term()
  def check(root, items, children) do
    case visit(root, items, children, %{}) do
      {:ok, marks} when map_size(marks) == map_size(items) ->
        :ok

      {:ok, marks} ->
        missing = for {id, _} <- items, not Map.has_key?(marks, id), do: id
        {:unreachable, missing}

      {:cycle, _} = cycle ->
        cycle
    end
  end

  # An edge to a node on the current path closes a cycle. Completed nodes
  # can be shared by several parents.
  defp visit(id, items, children, marks) do
    case Map.get(marks, id) do
      :active -> {:cycle, id}
      :done -> {:ok, marks}
      nil -> visit_children(id, items, children, marks)
    end
  end

  defp visit_children(id, items, children, marks) do
    next = children.(Map.fetch!(items, id))

    result =
      Enum.reduce_while(next, {:ok, Map.put(marks, id, :active)}, fn child, {:ok, acc} ->
        case visit(child, items, children, acc) do
          {:ok, _} = ok -> {:cont, ok}
          {:cycle, _} = cycle -> {:halt, cycle}
        end
      end)

    with {:ok, visited} <- result, do: {:ok, Map.put(visited, id, :done)}
  end
end
