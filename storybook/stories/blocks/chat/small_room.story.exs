defmodule JidokaUIStorybook.SmallRoomStory do
  use PhoenixStorybook.Story, :example
  alias Jidoka.UI.{Button, Chat, Theme}
  alias Phoenix.LiveView.JS

  @rooms [{"release", "Release review", "plum"}, {"help", "Agent help", "ocean"}]
  @tools [
    %{trigger: "/", title: "Commands", items: [%{label: "/attach", control: "[data-add-file]"}]},
    %{trigger: "@", title: "People", items: [%{label: "@Morgan", insert: "@Morgan "}]},
    %{trigger: "$", title: "Skills", items: [%{label: "$review", insert: "$review "}]}
  ]
  @empty %{
    draft: "",
    error: nil,
    retry: 1,
    closed: false,
    fail: false,
    attached: false,
    dark: false,
    turn: nil,
    history: false,
    selected: nil
  }

  def doc,
    do:
      "Post, retry and stop in two independent rooms. The second room uses the plain editor. Files and replies are local samples."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    rooms = Map.new(@rooms, fn {id, _, _} -> {id, @empty} end)
    socket = assign(socket, rooms: rooms)
    {:ok, socket |> stream(:release, []) |> stream(:help, [])}
  end

  defp stream_name("release"), do: :release
  defp stream_name("help"), do: :help

  @impl Phoenix.LiveView
  def handle_event(action, %{"post" => %{"room" => id, "retry" => retry, "text" => text}}, socket)
      when id in ~w(release help) and is_binary(text) and action in ~w(validate-post post) do
    room = socket.assigns.rooms[id]

    cond do
      room.closed or retry != to_string(room.retry) ->
        {:noreply, socket}

      action == "validate-post" ->
        change(socket, id, draft: text, error: if(text == room.draft, do: room.error))

      room.turn != nil ->
        change(socket, id, error: "Wait for the reply or stop it.")

      String.trim(text) == "" and !room.attached ->
        change(socket, id, error: "Enter a message or attach a file.")

      room.fail ->
        change(socket, id,
          draft: text,
          fail: false,
          error: "Delivery failed. Retry with the same draft."
        )

      true ->
        turn = room.retry
        Process.send_after(self(), {:answer, id, turn}, 3500)

        socket =
          socket
          |> stream_insert(stream_name(id), %{
            id: "post-#{turn}",
            author: "You",
            role: "self",
            text: text,
            file: room.attached
          })
          |> push_event("jidoka:chat:follow", %{id: id <> "-transcript"})

        change(socket, id, draft: "", attached: false, error: nil, retry: turn + 1, turn: turn)
    end
  end

  def handle_event("respond-to-card", %{"message" => id, "option" => option}, socket)
      when id in ~w(release help) and option in ~w(short full) do
    room = socket.assigns.rooms[id]

    if room.closed or not is_nil(room.selected) do
      {:noreply, socket}
    else
      change(socket, id, selected: if(option == "short", do: "Short summary", else: "Full list"))
    end
  end

  def handle_event(event, %{"room" => id} = params, socket) when id in ~w(release help) do
    room = socket.assigns.rooms[id]

    case event do
      "mode" ->
        change(socket, id, dark: !room.dark)

      "close" ->
        change(socket, id, closed: !room.closed, turn: nil, error: nil)

      "fail" when not room.closed ->
        change(socket, id, fail: !room.fail)

      "attach" when not room.closed ->
        change(socket, id, attached: true, error: nil)

      "remove" when not room.closed ->
        change(socket, id, attached: false, error: nil)

      "history" ->
        change(socket, id, history: true)

      "stop-reply" ->
        if room.turn && params["agent"] == "assistant" && params["turn"] == to_string(room.turn) do
          finish(socket, id, room.turn, "Response stopped.")
        else
          {:noreply, socket}
        end

      _ ->
        {:noreply, socket}
    end
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def handle_info({:answer, id, turn}, socket) do
    if socket.assigns.rooms[id].turn == turn do
      finish(socket, id, turn, "I received your message.")
    else
      {:noreply, socket}
    end
  end

  defp finish(socket, id, turn, text) do
    socket =
      stream_insert(socket, stream_name(id), %{
        id: "answer-#{turn}",
        role: "agent",
        author: "Assistant",
        text: text,
        file: false
      })

    change(socket, id, turn: nil)
  end

  defp change(socket, id, attrs) do
    rooms = Map.update!(socket.assigns.rooms, id, &Map.merge(&1, Map.new(attrs)))
    {:noreply, assign(socket, rooms: rooms)}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns = assign(assigns, examples: @rooms, tools: @tools)

    ~H"""
    <div class="jidoka-stack">
      <header>
        <h1>Two small rooms</h1>
        <p>
          Use /attach, @ or $ in Release review. The second room uses a plain text field. No file or message leaves this example.
        </p>
      </header>
      <div class="jidoka-studio-grid">
        <%= for {id, title, palette} <- @examples do %>
          <% room = @rooms[id] %>
          <% form = to_form(%{"text" => room.draft}, as: :post, id: "#{id}-post-#{room.retry}") %>
          <Theme.scope
            id={id}
            mode={if room.dark, do: "dark", else: "light"}
            palette={palette}
            class="jidoka-studio-sample jidoka-stack"
          >
            <Chat.room label={title} class="jidoka-room-example">
              <:header>
                <Chat.room_header
                  title={title}
                  description={if room.closed, do: "Closed", else: "2 participants"}
                >
                  <:actions>
                    <Button.button variant="quiet" phx-click="mode" phx-value-room={id}>{if room.dark,
                      do: "Light",
                      else: "Dark"}</Button.button>
                    <Button.button variant="quiet" phx-click="close" phx-value-room={id}>{if room.closed,
                      do: "Reopen",
                      else: "Close"}</Button.button>
                  </:actions>
                </Chat.room_header>
              </:header>
              <Chat.transcript id={id <> "-transcript"} label={title <> " messages"}>
                <:history :if={!room.history}>
                  <Button.button variant="quiet" phx-click="history" phx-value-room={id}>Load earlier messages</Button.button>
                </:history>
                <Chat.message
                  :if={room.history}
                  id={id <> "-history"}
                  author="Morgan"
                  role="person"
                  text="I added the last review notes."
                />
                <Chat.message id={id <> "-intro"} author="Assistant" text="The checks passed.">
                  <Chat.choice_card
                    title="Which version should I prepare?"
                    id={id <> "-choice"}
                    message_id={id}
                    options={[{"Short summary", "short"}, {"Full list", "full"}]}
                    can_respond={!room.closed}
                    selected={room.selected}
                    on_response="respond-to-card"
                  />
                </Chat.message>
                <div id={id <> "-messages"} phx-update="stream" class="jidoka-stack">
                  <Chat.message
                    :for={{dom_id, message} <- @streams[stream_name(id)]}
                    id={dom_id}
                    author={message.author}
                    role={message.role}
                    text={message.text}
                  >
                    <Chat.preview_card
                      :if={message.file}
                      title="release-notes.md"
                      detail="Sample file"
                    />
                  </Chat.message>
                </div>
                <:footer :if={room.turn}>
                  <Chat.activity_status>Assistant is responding</Chat.activity_status>
                  <Button.button
                    variant="quiet"
                    phx-click="stop-reply"
                    phx-value-agent="assistant"
                    phx-value-room={id}
                    phx-value-turn={room.turn}
                  >Stop reply</Button.button>
                </:footer>
              </Chat.transcript>
              <:composer>
                <p :if={room.closed} role="status">This room is closed.</p>
                <.form
                  :if={!room.closed}
                  for={form}
                  id={id <> "-post"}
                  phx-change="validate-post"
                  phx-submit="post"
                >
                  <input type="hidden" name="post[room]" value={id} />
                  <input type="hidden" name="post[retry]" value={room.retry} />
                  <Chat.composer
                    id={"#{id}-composer-#{room.retry}"}
                    field={form[:text]}
                    rich={id == "release"}
                    label={"Message " <> title}
                    suggestions={@tools}
                  >
                    <:context>
                      <Chat.draft_items :if={room.attached}>
                        <:item
                          label="release-notes.md"
                          on_remove={JS.push("remove", value: %{room: id})}
                        />
                      </Chat.draft_items>
                      <Chat.recovery :if={room.error} label={room.error} />
                    </:context>
                    <:tools>
                      <Button.button
                        variant="quiet"
                        data-add-file
                        phx-click="attach"
                        phx-value-room={id}
                        disabled={room.attached}
                      >Attach</Button.button>
                    </:tools>
                    <:actions>
                      <Button.button type="submit" data-chat-send disabled={room.turn != nil}>{if room.error,
                        do: "Retry",
                        else: "Send"}</Button.button>
                    </:actions>
                  </Chat.composer>
                </.form>
              </:composer>
            </Chat.room>
            <Button.button
              variant="filter"
              aria-pressed={to_string(room.fail)}
              disabled={room.closed}
              phx-click="fail"
              phx-value-room={id}
            >Fail the next post</Button.button>
          </Theme.scope>
        <% end %>
      </div>
    </div>
    """
  end
end
