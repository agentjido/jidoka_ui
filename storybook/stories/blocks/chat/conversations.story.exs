defmodule JidokaUIStorybook.ConversationsStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.{Chat, Field, Button}

  @rooms [{"release", "Release review"}, {"help", "Agent help"}, {"direct", "Morgan"}]
  @messages [
    %{
      id: "notes",
      room: "release",
      author: "Morgan",
      text: "Are the notes ready?",
      replies: ["I checked the links.", "All checks passed."]
    },
    %{
      id: "build",
      room: "release",
      author: "Assistant",
      text: "The build passed.",
      replies: ["I will review the notes."]
    },
    %{
      id: "draft",
      room: "help",
      author: "Assistant",
      text: "The saved draft is available.",
      replies: []
    }
  ]

  def doc,
    do:
      "Find a conversation. Search the current room and open a thread without losing the result list."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       room: "release",
       query: "",
       filter: "",
       pending: nil,
       results: search("release", "")
     )}
  end

  defp contains?(text, query),
    do: String.contains?(String.downcase(text), String.downcase(String.trim(query)))

  defp search(room, query),
    do: Enum.filter(@messages, &(&1.room == room and contains?(&1.text, query)))

  @impl Phoenix.LiveView
  def handle_event("room", %{"id" => room}, socket) when room in ~w(release help direct) do
    {:noreply, assign(socket, room: room, query: "", pending: nil, results: search(room, ""))}
  end

  def handle_event("filter", %{"filter" => term}, socket) when is_binary(term),
    do: {:noreply, assign(socket, filter: term)}

  def handle_event("search", %{"query" => term}, socket)
      when is_binary(term) and byte_size(term) <= 512 do
    token = make_ref()
    delay = if String.length(term) == 1, do: 500, else: 100
    Process.send_after(self(), {:results, token, socket.assigns.room, term}, delay)
    {:noreply, assign(socket, query: term, pending: token, results: [])}
  end

  def handle_event("clear", _, socket) do
    {:noreply, assign(socket, query: "", pending: nil, results: search(socket.assigns.room, ""))}
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def handle_info(
        {:results, ref, room, query},
        %{assigns: %{pending: ref, room: room, query: query}} = socket
      ),
      do: {:noreply, assign(socket, results: search(room, query), pending: nil)}

  def handle_info({:results, _, _, _}, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    rooms = Enum.filter(@rooms, fn {_, label} -> contains?(label, assigns.filter) end)
    assigns = assign(assigns, rooms: rooms, title: elem(List.keyfind(@rooms, assigns.room, 0), 1))

    ~H"""
    <section class="jidoka-stack">
      <h1>Conversations</h1>
      <div class="jidoka-studio-grid">
        <nav aria-label="Conversations" class="jidoka-stack">
          <form id="room-filter" phx-change="filter" phx-submit="filter">
            <Field.input
              id="filter-rooms"
              type="search"
              label="Filter conversations"
              name="filter"
              value={@filter}
            />
          </form>
          <p :if={@rooms == []} role="status">No conversations match.</p>
          <Button.button
            :for={{id, label} <- @rooms}
            variant="filter"
            aria-pressed={to_string(id == @room)}
            phx-click="room"
            phx-value-id={id}
          >{label}</Button.button>
        </nav>
        <section class="jidoka-stack" aria-label={@title}>
          <Chat.room_header title={@title} />
          <form id="message-search" phx-change="search" phx-submit="search" class="jidoka-stack">
            <Field.input
              id="search-messages"
              type="search"
              label="Search messages in this room"
              name="query"
              value={@query}
              maxlength="128"
            />
            <Button.button :if={@query != ""} variant="quiet" phx-click="clear">Clear search</Button.button>
          </form>
          <p role="status">
            {cond do
              @pending -> "Searching…"
              @results == [] and @query == "" -> "No messages yet."
              @results == [] -> "No messages match."
              true -> "Messages found · #{length(@results)}"
            end}
          </p>
          <Chat.message
            :for={row <- @results}
            id={"message-" <> row.id}
            author={row.author}
            text={row.text}
          >
            <Chat.panel
              id={"thread-" <> row.id}
              title={"Thread · " <> row.author}
              description={row.text}
            >
              <:trigger>
                <Chat.thread_link count={length(row.replies)} empty_label="Open thread" />
              </:trigger>
              <Chat.message
                :for={{reply, i} <- Enum.with_index(row.replies)}
                id={"#{row.id}-reply-#{i}"}
                author="Reviewer"
                text={reply}
              />
              <p :if={row.replies == []}>No replies yet.</p>
              <Chat.disclosure :if={row.id == "build"} title="Check details" kind="activity">
                <Chat.steps>
                  <:step title="Build" state="complete" status="Passed" />
                  <:step title="Review" state="incomplete" status="Waiting" />
                </Chat.steps>
                <Chat.preview_card title="Build report" detail="Summary only" />
              </Chat.disclosure>
            </Chat.panel>
          </Chat.message>
        </section>
      </div>
    </section>
    """
  end
end
