defmodule JidokaUIStorybook.Collections.ReorderListStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Collection

  def doc, do: "Drag an item or use the move buttons. The host stores the order."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    items = [
      {"checks", "Verify checks"},
      {"notes", "Write release notes"},
      {"approve", "Request approval"}
    ]

    {:ok, assign(socket, items: items, message: nil)}
  end

  @impl Phoenix.LiveView
  def handle_event("move-item", %{"id" => id, "direction" => direction}, socket)
      when direction in ["up", "down"] do
    offset = if direction == "up", do: -1, else: 1
    items = socket.assigns.items

    with index when is_integer(index) <- Enum.find_index(items, &(elem(&1, 0) == id)),
         new_index = index + offset,
         true <- new_index >= 0 and new_index < length(items) do
      item = Enum.at(items, index)
      updated = items |> List.delete_at(index) |> List.insert_at(new_index, item)

      {:noreply,
       assign(socket, items: updated, message: "#{elem(item, 1)} is now item #{new_index + 1}.")}
    else
      _ -> {:noreply, socket}
    end
  end

  def handle_event(
        "drop-item",
        %{"id" => id, "target_id" => target, "placement" => placement},
        socket
      )
      when id != target and placement in ["before", "after"] do
    items = socket.assigns.items

    with {^id, label} = item <- List.keyfind(items, id, 0),
         remaining = List.keydelete(items, id, 0),
         target_index when is_integer(target_index) <-
           Enum.find_index(remaining, &(elem(&1, 0) == target)) do
      index = if placement == "after", do: target_index + 1, else: target_index

      {:noreply,
       assign(socket,
         items: List.insert_at(remaining, index, item),
         message: "#{label} is now item #{index + 1}."
       )}
    else
      _ -> {:noreply, socket}
    end
  end

  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Collection.reorder_list
        id="example-reorder"
        label="Release tasks"
        on_move="move-item"
        on_drop="drop-item"
      >
        <:item :for={{id, label} <- @items} id={id} label={label} />
      </Collection.reorder_list>
      <p role="status">{@message}</p>
    </div>
    """
  end
end
