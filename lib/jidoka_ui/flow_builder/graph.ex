defmodule Jidoka.UI.FlowBuilder.Graph do
  @moduledoc """
  A local editing model for a Flow Builder board. The host owns the draft.

  Each step has a unique string ID, a label and a declaration kind. A step
  can take data from one result and wait for several other results. Positions
  are logical pixels in a separate layout. This model does not execute a Flow.
  """

  @kinds ~w(step subflow map reduce parallel choice scope iterate invoke handoff timer await selection)
  @wait ~w(timer await selection)
  @width 672
  @height 340
  @card_width 164
  @card_height 100
  @padding 20

  defstruct [:id, :selected, :pending, nodes: [], layout: %{}, revision: 0]

  @type step :: %{
          required(:id) => String.t(),
          required(:label) => String.t(),
          required(:kind) => String.t(),
          optional(:data) => String.t() | nil,
          optional(:needs) => [String.t()],
          optional(:x) => non_neg_integer(),
          optional(:y) => non_neg_integer()
        }
  @type t :: %__MODULE__{
          id: String.t(),
          selected: String.t() | nil,
          pending: String.t() | nil,
          nodes: [step()],
          layout: %{String.t() => %{x: non_neg_integer(), y: non_neg_integer()}},
          revision: non_neg_integer()
        }

  @doc "List the supported declarations in the order shown by the step picker."
  @spec kinds() :: [String.t()]
  def kinds, do: @kinds

  @doc "Return true if the step can receive a result on its Data port."
  @spec takes_data?(step()) :: boolean()
  def takes_data?(node), do: node.kind not in @wait

  @doc "Return true if the step has a Result port."
  @spec result?(step()) :: boolean()
  def result?(node), do: node.kind != "handoff"

  @doc "Find a step by ID. Return nil if the step does not exist."
  @spec node(t(), String.t() | nil) :: step() | nil
  def node(graph, id), do: Enum.find(graph.nodes, &(&1.id == id))

  @doc "Return the width and height of the drawing area in logical pixels."
  @spec size(t()) :: {pos_integer(), pos_integer()}
  def size(graph) do
    bottom = graph.layout |> Map.values() |> Enum.map(& &1.y) |> Enum.max(fn -> 0 end)
    {@width, max(@height, bottom + @card_height + @padding)}
  end

  @doc "Return the width and height of one step in logical pixels."
  @spec card_size() :: {pos_integer(), pos_integer()}
  def card_size, do: {@card_width, @card_height}

  @doc "Return the margin for step movement in logical pixels."
  @spec padding() :: non_neg_integer()
  def padding, do: @padding

  @doc "Build a draft from trusted steps with optional data, needs, x and y fields."
  @spec new!(String.t(), [step()]) :: t()
  def new!(id, steps) do
    nodes = Enum.map(steps, &Map.merge(%{data: nil, needs: []}, Map.drop(&1, [:x, :y])))

    layout =
      for {step, i} <- Enum.with_index(steps), into: %{} do
        %{x: x, y: y} = position(i)
        {step.id, %{x: Map.get(step, :x, x), y: Map.get(step, :y, y)}}
      end

    graph = %__MODULE__{id: id, nodes: nodes, layout: layout, selected: first_id(nodes)}

    case validate(graph) do
      {:ok, graph} -> graph
      {:error, message} -> raise ArgumentError, message
    end
  end

  @doc "Validate a board event. Store the returned draft only after a successful edit."
  @spec change(t(), map()) :: {:ok, t()} | {:error, String.t()}
  def change(%{id: id} = graph, %{"board" => id, "revision" => revision} = event) do
    if revision in [graph.revision, to_string(graph.revision)] do
      with %__MODULE__{} = next <- edit(graph, event) do
        validate(%{next | revision: graph.revision + 1})
      end
    else
      {:error, "The board changed. Try again."}
    end
  end

  def change(_, _), do: {:error, "Unknown board."}

  defp edit(graph, %{"op" => "add", "kind" => kind}) when kind in @kinds do
    number =
      Enum.find(1..(length(graph.nodes) + 1), fn i ->
        !Map.has_key?(graph.layout, "#{kind}-#{i}")
      end)

    id = "#{kind}-#{number}"

    node = %{
      id: id,
      kind: kind,
      label: "#{String.capitalize(kind)} #{number}",
      data: nil,
      needs: []
    }

    spot = Enum.find_value(0..(length(graph.nodes) * 4), &free_position(graph.layout, &1))

    %{
      graph
      | nodes: graph.nodes ++ [node],
        layout: Map.put(graph.layout, id, spot),
        selected: id,
        pending: nil
    }
  end

  defp edit(graph, %{"op" => "cancel"}), do: %{graph | pending: nil}

  defp edit(graph, %{"node" => id} = event) do
    case node(graph, id) do
      nil -> {:error, "Unknown step."}
      step -> edit_step(graph, step, event)
    end
  end

  defp edit(_, _), do: {:error, "Unknown edit."}

  defp edit_step(graph, step, %{"op" => "select"}),
    do: %{graph | selected: step.id, pending: nil}

  defp edit_step(graph, step, %{"op" => "move", "x" => x, "y" => y})
       when is_integer(x) and is_integer(y) do
    {width, height} = size(graph)

    pos = %{
      x: min(max(@padding, x), width - @card_width - @padding),
      y: min(max(@padding, y), height - @card_height - @padding)
    }

    %{graph | layout: Map.put(graph.layout, step.id, pos), selected: step.id}
  end

  defp edit_step(graph, step, %{"op" => "result"}) when step.kind != "handoff" do
    pending = if graph.pending != step.id, do: step.id
    %{graph | pending: pending, selected: step.id}
  end

  defp edit_step(%{pending: nil}, _, %{"op" => "connect"}),
    do: {:error, "Select a Result first."}

  defp edit_step(graph, step, %{"op" => "connect", "port" => "data"}),
    do: replace(graph, %{step | data: graph.pending})

  defp edit_step(graph, step, %{"op" => "connect", "port" => "needs"}),
    do: replace(graph, %{step | needs: Enum.uniq(step.needs ++ [graph.pending])})

  defp edit_step(graph, step, %{"op" => "apply", "label" => label} = event)
       when is_binary(label) and byte_size(label) <= 256 do
    data =
      case event["data"] do
        "" -> nil
        id -> id
      end

    replace(graph, %{
      step
      | label: String.trim(label),
        data: data,
        needs: Map.get(event, "needs", [])
    })
  end

  defp edit_step(graph, step, %{"op" => "remove"}) do
    nodes =
      for other <- graph.nodes, other.id != step.id do
        %{
          other
          | data: if(other.data != step.id, do: other.data),
            needs: List.delete(other.needs, step.id)
        }
      end

    %{
      graph
      | nodes: nodes,
        layout: Map.delete(graph.layout, step.id),
        selected: first_id(nodes),
        pending: nil
    }
  end

  defp edit_step(_, _, _), do: {:error, "Invalid step or port."}

  defp replace(graph, step) do
    nodes = Enum.map(graph.nodes, fn old -> if old.id == step.id, do: step, else: old end)
    %{graph | nodes: nodes, selected: step.id, pending: nil}
  end

  defp first_id([]), do: nil
  defp first_id([first | _]), do: first.id
  defp position(i), do: %{x: 24 + 230 * rem(i, 3), y: 32 + 148 * div(i, 3)}

  defp free_position(layout, i) do
    pos = position(i)

    occupied =
      Enum.any?(layout, fn {_, other} ->
        abs(other.x - pos.x) < @card_width + 24 and abs(other.y - pos.y) < @card_height + 16
      end)

    if !occupied, do: pos
  end

  defp validate(%{nodes: nodes} = graph) do
    results = nodes |> Enum.filter(&result?/1) |> MapSet.new(& &1.id)

    cond do
      !is_binary(graph.id) or !Regex.match?(~r/^[a-zA-Z0-9_-]+$/, graph.id) ->
        {:error, "Use a board ID with letters, digits, hyphens or underscores."}

      !Enum.all?(graph.layout, &valid_position?/1) ->
        {:error, "Check the step positions."}

      length(nodes) != map_size(graph.layout) ->
        {:error, "Use a unique ID for each step."}

      !Enum.all?(nodes, &valid_step?/1) ->
        {:error, "Check the step type and name."}

      !Enum.all?(nodes, &valid_inputs?(&1, results)) ->
        {:error, "Check the input ports."}

      cycle?(nodes) ->
        {:error, "This connection would create a cycle."}

      true ->
        {:ok, graph}
    end
  end

  defp valid_position?({_, %{x: x, y: y}}) do
    is_integer(x) and x >= 0 and x <= @width - @card_width and is_integer(y) and y >= 0
  end

  defp valid_step?(step) do
    is_binary(step.id) and step.id != "" and step.kind in @kinds and
      is_binary(step.label) and String.length(step.label) in 1..64
  end

  defp valid_inputs?(step, results) do
    (is_nil(step.data) or (takes_data?(step) and MapSet.member?(results, step.data))) and
      is_list(step.needs) and Enum.uniq(step.needs) == step.needs and
      Enum.all?(step.needs, &MapSet.member?(results, &1))
  end

  defp cycle?([]), do: false

  defp cycle?(nodes) do
    remaining = MapSet.new(nodes, & &1.id)

    blocked =
      Enum.filter(nodes, fn step ->
        Enum.any?([step.data | step.needs], &MapSet.member?(remaining, &1))
      end)

    length(blocked) == length(nodes) or cycle?(blocked)
  end
end
