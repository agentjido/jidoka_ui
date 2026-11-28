defmodule JidokaUIStorybook.AdvancedChatStory do
  use PhoenixStorybook.Story, :example
  use PhxIcons

  alias Jidoka.UI
  alias Jidoka.UI.Chat
  alias JidokaUIStorybook.Demo.AdvancedChat, as: Demo
  alias Phoenix.LiveView.JS

  @modes [{"Balanced", "balanced"}, {"Thorough", "thorough"}]
  @shortcuts [
    {"/brief", "Summarize the handoff", "Summarize the handoff and list the open actions. "},
    {"/risks", "List release risks", "List the risks that could block this release. "},
    {"/verify", "Plan verification", "Write a short verification plan. "}
  ]

  def doc,
    do:
      "Switch chats, guide an active run, and review the resulting brief. Try voice controls with sample input."

  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    rooms = Demo.new_rooms()

    {:ok,
     socket
     |> assign(
       rooms: rooms,
       room_id: "release",
       room_options: Demo.rooms(),
       sources: Demo.sources(),
       source_preview: nil,
       source_drawer: false,
       modes: @modes,
       shortcuts: @shortcuts,
       voice: nil,
       voice_mode: "hands-free",
       captions: true,
       speech_rate: "1",
       mobile_panel: false,
       notice: nil
     )
     |> stream_configure(:messages, dom_id: &"desk-message-#{&1.id}")
     |> stream(:messages, rooms["release"].messages)}
  end

  @impl Phoenix.LiveView
  def handle_event("chat-room", %{"id" => id}, socket) when id in ["release", "docs"] do
    socket = push_event(socket, "advanced-chat:stop", %{})

    {:noreply,
     socket
     |> assign(
       room_id: id,
       notice: nil,
       voice: nil,
       mobile_panel: false,
       source_preview: nil,
       source_drawer: false
     )
     |> update_room(id, &%{&1 | following: true, unread: 0})
     |> stream(:messages, socket.assigns.rooms[id].messages, reset: true)}
  end

  def handle_event("chat-draft", %{"desk" => %{"message" => text}}, socket) do
    {:noreply, change_room(socket, &%{&1 | draft: text})}
  end

  def handle_event("chat-fill", %{"id" => id}, socket) do
    case Enum.find(@shortcuts, fn {key, _, _} -> key == id end) do
      {_, _, prompt} -> {:noreply, change_room(socket, &%{&1 | draft: String.trim(prompt)})}
      nil -> {:noreply, socket}
    end
  end

  def handle_event("chat-mode", %{"id" => mode}, socket) when mode in ["balanced", "thorough"] do
    {:noreply, change_room(socket, &%{&1 | mode: mode})}
  end

  def handle_event("chat-source", %{"id" => id}, socket) do
    if Map.has_key?(Demo.sources(), id) do
      {:noreply, change_room(socket, &%{&1 | sources: Enum.uniq(&1.sources ++ [id])})}
    else
      {:noreply, socket}
    end
  end

  def handle_event("chat-drop-source", %{"id" => id}, socket) do
    {:noreply, change_room(socket, &%{&1 | sources: List.delete(&1.sources, id)})}
  end

  def handle_event("chat-source-preview", %{"values" => [id]}, socket) do
    {:noreply, assign(socket, :source_preview, Demo.source_records()[id])}
  end

  def handle_event("chat-source-preview", %{"values" => []}, socket),
    do: {:noreply, assign(socket, :source_preview, nil)}

  def handle_event("chat-source-drawer", %{"open" => open}, socket) when is_boolean(open),
    do: {:noreply, assign(socket, :source_drawer, open)}

  def handle_event("chat-follow-up", %{"mode" => follow}, socket)
      when follow in ["queue", "steer"] do
    {:noreply, change_room(socket, &%{&1 | follow: follow})}
  end

  def handle_event("chat-scroll", %{"following" => following}, socket)
      when is_boolean(following) do
    {:noreply,
     change_room(
       socket,
       &%{&1 | following: following, unread: if(following, do: 0, else: &1.unread)}
     )}
  end

  def handle_event("chat-send", %{"desk" => %{"message" => text}}, socket) do
    {:noreply, submit(socket, String.trim(text))}
  end

  def handle_event("chat-stop", _, socket),
    do: {:noreply, stop_run(socket, socket.assigns.room_id)}

  def handle_event("chat-retry", %{"id" => token}, socket) do
    room = current(socket)

    case {room.run, Enum.find(room.messages, &(&1.id == token))} do
      {nil, %{retry: prompt}} ->
        sources = Enum.filter(prompt.sources, &Map.has_key?(socket.assigns.sources, &1))
        {:noreply, begin_run(socket, socket.assigns.room_id, %{prompt | sources: sources}, true)}

      {nil, _} ->
        {:noreply, socket}

      {_, _} ->
        {:noreply, assign(socket, :notice, "Wait for the current response before you retry.")}
    end
  end

  def handle_event("queue-remove", _, socket),
    do: {:noreply, change_room(socket, &%{&1 | queue: nil})}

  def handle_event("queue-edit", _, socket) do
    room = current(socket)

    if room.queue && String.trim(room.draft) == "" && room.sources == [] do
      {:noreply,
       change_room(
         socket,
         &%{
           &1
           | draft: room.queue.text,
             sources: room.queue.sources,
             mode: room.queue.mode,
             queue: nil
         }
       )}
    else
      {:noreply, socket}
    end
  end

  def handle_event("queue-send", _, socket) do
    id = socket.assigns.room_id

    if current(socket).queue do
      {:noreply, socket |> stop_run(id) |> run_queued(id)}
    else
      {:noreply, socket}
    end
  end

  def handle_event("brief-open", _, socket), do: {:noreply, assign(socket, :mobile_panel, true)}

  def handle_event("brief-change", %{"open" => false}, socket),
    do: {:noreply, assign(socket, :mobile_panel, false)}

  def handle_event("brief-review", %{"id" => choice}, socket)
      when choice in ["approved", "held"] do
    id = socket.assigns.room_id

    [latest | previous] = current(socket).briefs

    if latest.approval == "pending" do
      {:noreply,
       socket
       |> change_room(&%{&1 | briefs: [%{latest | approval: choice} | previous]})
       |> log(id, if(choice == "approved", do: "Brief approved", else: "Brief held for review"))}
    else
      {:noreply, socket}
    end
  end

  def handle_event("voice-open", %{"id" => type}, socket)
      when type in ["dictation", "conversation"] do
    {:noreply, assign(socket, :voice, %{type: type, muted: false, phrase: nil})}
  end

  def handle_event("voice-close", _, socket) do
    {:noreply, socket |> assign(:voice, nil) |> push_event("advanced-chat:stop", %{})}
  end

  def handle_event(
        "voice-mute",
        _,
        %{assigns: %{voice: %{type: "conversation"} = voice}} = socket
      ) do
    {:noreply, assign(socket, :voice, %{voice | muted: !voice.muted})}
  end

  def handle_event("voice-captions", _, socket), do: {:noreply, update(socket, :captions, &(!&1))}

  def handle_event("voice-rate", %{"id" => rate}, socket) when rate in ["0.85", "1", "1.2"],
    do: {:noreply, assign(socket, :speech_rate, rate)}

  def handle_event("voice-mode", %{"id" => mode}, socket)
      when mode in ["hands-free", "push-to-talk"],
      do: {:noreply, assign(socket, :voice_mode, mode)}

  def handle_event("voice-sample", _, %{assigns: %{voice: %{muted: false} = voice}} = socket) do
    {:noreply, assign(socket, :voice, %{voice | phrase: Demo.voice_sample()})}
  end

  def handle_event("voice-discard", _, %{assigns: %{voice: %{phrase: _} = voice}} = socket) do
    {:noreply, assign(socket, :voice, %{voice | phrase: nil})}
  end

  def handle_event(
        "voice-insert",
        _,
        %{assigns: %{voice: %{type: "dictation", phrase: phrase}}} = socket
      )
      when is_binary(phrase) do
    {:noreply,
     socket
     |> change_room(
       &%{
         &1
         | draft:
             Enum.join(
               Enum.reject([String.trim_trailing(&1.draft), phrase], fn text -> text == "" end),
               " "
             )
       }
     )
     |> assign(:voice, nil)}
  end

  def handle_event(
        "voice-send",
        _,
        %{assigns: %{voice: %{type: "conversation", muted: false, phrase: phrase} = voice}} =
          socket
      )
      when is_binary(phrase) do
    id = socket.assigns.room_id

    if current(socket).run do
      {:noreply, socket}
    else
      {:noreply,
       socket
       |> assign(:voice, %{voice | phrase: nil})
       |> begin_run(id, Demo.prompt(current(socket), phrase))}
    end
  end

  def handle_event(event, _, socket)
      when event in ~w(voice-mute voice-sample voice-discard voice-insert voice-send),
      do: {:noreply, socket}

  @impl Phoenix.LiveView
  def handle_info({:desk_tick, id, token}, socket) do
    case socket.assigns.rooms[id].run do
      %{token: ^token} = run -> {:noreply, advance_run(socket, id, run)}
      _ -> {:noreply, socket}
    end
  end

  defp current(socket), do: socket.assigns.rooms[socket.assigns.room_id]

  defp update_room(socket, id, change) do
    update(socket, :rooms, &Map.update!(&1, id, change))
  end

  defp change_room(socket, change), do: update_room(socket, socket.assigns.room_id, change)

  defp submit(socket, ""), do: socket

  defp submit(socket, text) do
    id = socket.assigns.room_id
    room = current(socket)
    prompt = Demo.prompt(room, text)
    socket = assign(socket, :notice, nil)

    case room do
      %{run: nil} ->
        socket |> clear_draft() |> begin_run(id, prompt)

      %{follow: "steer", run: run} ->
        socket
        |> clear_draft()
        |> change_room(&%{&1 | run: %{run | steer: text}})
        |> add_message(id, Demo.message(unique("steer"), "self", "Steer · #{text}"))
        |> log(id, "New guidance applied")

      %{queue: nil} ->
        socket
        |> clear_draft()
        |> change_room(&%{&1 | queue: prompt})
        |> log(id, "Follow-up queued")

      _ ->
        assign(socket, :notice, "Send or remove the queued message first.")
    end
  end

  defp clear_draft(socket), do: change_room(socket, &%{&1 | draft: "", sources: []})

  defp begin_run(socket, id, prompt, retry? \\ false) do
    token = unique("run")
    run = %{token: token, prompt: prompt, index: 0, steer: nil}
    sent = %{Demo.message(unique("prompt"), "self", prompt.text) | sources: prompt.sources}
    reply = %{Demo.message(token, "agent", "") | state: "streaming", sources: prompt.sources}

    Process.send_after(self(), {:desk_tick, id, token}, 1250)

    socket = if retry?, do: socket, else: add_message(socket, id, sent)

    socket
    |> assign(:notice, nil)
    |> update_room(id, &%{&1 | run: run})
    |> add_message(id, reply)
    |> log(id, if(prompt.sources == [], do: "Started review", else: "Opened selected sources"))
  end

  defp advance_run(socket, id, run) do
    segments = Demo.segments(id, run.prompt, run.steer)
    chunk = Enum.at(segments, run.index)
    done = run.index + 1 >= length(segments)

    socket =
      change_message(socket, id, run.token, fn message ->
        %{message | text: message.text <> chunk, state: if(done, do: "ready", else: "streaming")}
      end)

    if done do
      room = socket.assigns.rooms[id]
      brief = Demo.brief(id, length(room.briefs) + 1, run.steer || run.prompt.text)

      socket
      |> update_room(id, &%{&1 | run: nil, briefs: [brief | &1.briefs]})
      |> log(id, "Published brief version #{brief.version}")
      |> run_queued(id)
    else
      Process.send_after(self(), {:desk_tick, id, run.token}, 1300)
      update_room(socket, id, &%{&1 | run: %{run | index: run.index + 1}})
    end
  end

  defp stop_run(socket, id) do
    case socket.assigns.rooms[id].run do
      nil ->
        socket

      run ->
        socket
        |> change_message(id, run.token, &Map.merge(&1, %{state: "failed", retry: run.prompt}))
        |> update_room(id, &%{&1 | run: nil})
        |> log(id, "Response stopped")
    end
  end

  defp run_queued(socket, id) do
    case socket.assigns.rooms[id].queue do
      nil -> socket
      prompt -> socket |> update_room(id, &%{&1 | queue: nil}) |> begin_run(id, prompt)
    end
  end

  defp add_message(socket, id, message) do
    socket =
      update_room(
        socket,
        id,
        &%{
          &1
          | messages: &1.messages ++ [message],
            unread: if(&1.following, do: 0, else: &1.unread + 1)
        }
      )

    if id == socket.assigns.room_id, do: stream_insert(socket, :messages, message), else: socket
  end

  defp change_message(socket, id, message_id, change) do
    message = socket.assigns.rooms[id].messages |> Enum.find(&(&1.id == message_id)) |> change.()

    socket =
      update_room(
        socket,
        id,
        &%{
          &1
          | messages:
              Enum.map(&1.messages, fn item ->
                if item.id == message_id, do: message, else: item
              end)
        }
      )

    if id == socket.assigns.room_id, do: stream_insert(socket, :messages, message), else: socket
  end

  defp log(socket, id, event),
    do: update_room(socket, id, &%{&1 | activity: [event | &1.activity]})

  defp unique(prefix), do: "#{prefix}-#{System.unique_integer([:positive, :monotonic])}"

  @impl Phoenix.LiveView
  def render(assigns) do
    room = assigns.rooms[assigns.room_id]

    source_nodes =
      for {id, label} <- Enum.sort_by(assigns.sources, &elem(&1, 1)),
          do: %{value: id, label: label}

    assigns =
      assign(assigns,
        room: room,
        form: to_form(%{"message" => room.draft}, as: :desk),
        source_nodes: source_nodes,
        composer_field: "#desk-composer-#{assigns.room_id} textarea"
      )

    ~H"""
    <div
      id="advanced-chat"
      class="desk"
      phx-hook="AdvancedChatPlayback"
      data-speech-rate={@speech_rate}
    >
      <div class="desk__surface">
        <header class="desk__header">
          <UI.Data.avatar initials="O" data-object="agent" class="desk__identity" />
          <div class="desk__heading">
            <strong>Operator desk</strong>
            <span>{@room.title}</span>
          </div>
          <Chat.action_menu id="desk-rooms" label="Chats">
            <:item :for={{id, label} <- @room_options} label={label} value={id} click="chat-room" />
          </Chat.action_menu>
          <UI.Button.button class="desk__brief-button" variant="secondary" phx-click="brief-open">Open brief</UI.Button.button>
        </header>

        <div class="desk__layout">
          <section class="desk__chat" aria-label={@room.title}>
            <Chat.transcript
              id={"desk-transcript-#{@room_id}"}
              label={"#{@room.title} messages"}
              new_count={@room.unread}
              on_follow_change="chat-scroll"
            >
              <div id={"desk-messages-#{@room_id}"} class="desk__messages" phx-update="stream">
                <.turn
                  :for={{dom_id, message} <- @streams.messages}
                  id={dom_id}
                  message={message}
                  sources={@sources}
                  composer_field={@composer_field}
                />
              </div>
              <:footer :if={@room.activity == []}>
                <div class="desk__starters" aria-label="Suggested prompts" role="group">
                  <UI.Button.button
                    :for={{key, label, _} <- @shortcuts}
                    variant="secondary"
                    phx-click="chat-fill"
                    phx-value-id={key}
                  >{label}</UI.Button.button>
                </div>
              </:footer>
            </Chat.transcript>

            <footer class="desk__footer">
              <p :if={@notice} role="status" class="desk__notice">{@notice}</p>
              <Chat.activity_status :if={@room.run}>Operator is responding</Chat.activity_status>
              <Chat.queue
                :if={@room.queue}
                label={
                  if @room.run, do: "Queued after this response", else: "Queued message is ready"
                }
                message={@room.queue.text}
              >
                <:actions>
                  <UI.Button.button
                    variant="quiet"
                    phx-click="queue-edit"
                    disabled={String.trim(@room.draft) != "" || @room.sources != []}
                  >Edit</UI.Button.button>
                  <UI.Button.button
                    variant="secondary"
                    phx-click="queue-send"
                    title={if @room.run, do: "Stop the active response and send this message"}
                  >Send now</UI.Button.button>
                  <UI.Button.button
                    variant="quiet"
                    phx-click="queue-remove"
                    aria-label="Remove queued message"
                  >Remove</UI.Button.button>
                </:actions>
              </Chat.queue>
              <.voice_controls
                :if={@voice}
                voice={@voice}
                mode={@voice_mode}
                captions={@captions}
                rate={@speech_rate}
                busy={@room.run != nil}
              />

              <Chat.disclosure
                id={"desk-source-picker-#{@room_id}"}
                title="Browse context sources"
                kind="sources"
                class="desk__source-picker"
                phx-mounted={JS.ignore_attributes("open")}
              >
                <UI.Sources.browser
                  id={"desk-source-browser-#{@room_id}"}
                  nodes={@source_nodes}
                  source={@source_preview}
                  on_select="chat-source-preview"
                  drawer_open={@source_drawer}
                  on_drawer_change="chat-source-drawer"
                />
                <UI.Button.button
                  :if={@source_preview}
                  variant="secondary"
                  phx-click={
                    JS.push("chat-source", value: %{id: @source_preview.id})
                    |> JS.focus(to: @composer_field)
                  }
                  disabled={@source_preview.id in @room.sources}
                >Use {@source_preview.label}</UI.Button.button>
              </Chat.disclosure>

              <.form
                for={@form}
                id={"desk-form-#{@room_id}"}
                phx-change="chat-draft"
                phx-submit="chat-send"
              >
                <div
                  id={"desk-suggestions-#{@room_id}"}
                  class="desk__composer"
                  phx-hook="AdvancedChatSuggestions"
                >
                  <Chat.composer
                    id={"desk-composer-#{@room_id}"}
                    field={@form[:message]}
                    label="Message Operator"
                    placeholder="Message Operator"
                  >
                    <:context>
                      <Chat.context_scope scope={"Room: #{@room.title}"}>
                        <:source
                          :for={id <- @room.sources}
                          label={Map.fetch!(@sources, id)}
                          on_remove={
                            JS.push("chat-drop-source", value: %{id: id})
                            |> JS.focus(to: @composer_field)
                          }
                        />
                      </Chat.context_scope>
                    </:context>
                    <:tools>
                      <Chat.action_menu
                        id="desk-source-menu"
                        side="top"
                        align="start"
                        label="Add context"
                      >
                        <:icon><.icon name="lucide:plus" class="desk__icon" /></:icon>
                        <:item
                          :for={{id, title} <- Enum.sort_by(@sources, &elem(&1, 1))}
                          label={title}
                          value={id}
                          click="chat-source"
                        />
                      </Chat.action_menu>
                    </:tools>
                    <:actions>
                      <UI.Button.button
                        variant="quiet"
                        class="desk__icon-button"
                        phx-click="voice-open"
                        phx-value-id="dictation"
                        aria-label="Dictate"
                        title="Dictate"
                      >
                        <.icon name="lucide:mic" class="desk__icon" aria-hidden="true" />
                      </UI.Button.button>
                      <UI.Button.button
                        variant="quiet"
                        class="desk__icon-button"
                        phx-click="voice-open"
                        phx-value-id="conversation"
                        aria-label="Voice conversation"
                        title="Voice conversation"
                      >
                        <.icon name="lucide:audio-lines" class="desk__icon" aria-hidden="true" />
                      </UI.Button.button>
                      <UI.Button.button
                        :if={@room.run}
                        variant="secondary"
                        phx-click={JS.push("chat-stop") |> JS.focus(to: @composer_field)}
                      >Stop</UI.Button.button>
                      <UI.Button.button type="submit" data-chat-send>{send_label(@room)}</UI.Button.button>
                    </:actions>
                  </Chat.composer>
                  <.suggestion_list
                    id={"desk-suggestion-list-#{@room_id}"}
                    shortcuts={@shortcuts}
                    sources={@sources}
                  />
                </div>
              </.form>

              <div class="desk__settings">
                <Chat.action_menu
                  id="desk-mode-menu"
                  side="top"
                  align="start"
                  label={mode_label(@room.mode, @modes)}
                >
                  <:item
                    :for={{label, value} <- @modes}
                    label={label}
                    value={value}
                    click="chat-mode"
                  />
                </Chat.action_menu>
                <div :if={@room.run} class="desk__follow" role="group" aria-label="Follow-up behavior">
                  <UI.Button.button
                    :for={mode <- ~w(queue steer)}
                    variant="quiet"
                    aria-pressed={to_string(@room.follow == mode)}
                    phx-click="chat-follow-up"
                    phx-value-mode={mode}
                  >{String.capitalize(mode)}</UI.Button.button>
                </div>
                <span :if={!@room.run} class="desk__hints"><kbd>@</kbd> Context <kbd>/</kbd> Prompts</span>
                <span :if={@room.run} class="desk__hints">{if @room.follow == "queue",
                  do: "Enter queues a follow-up",
                  else: "Enter guides this run"}</span>
              </div>
              <p
                data-chat-playback-status
                role="status"
                class="desk__playback-status"
                phx-update="ignore"
                id="desk-playback-status"
              >
              </p>
            </footer>
          </section>

          <aside class="desk__brief" aria-label="Handoff brief">
            <.brief room={@room} />
          </aside>
        </div>
      </div>
      <Chat.panel
        id="desk-brief-panel"
        title="Handoff brief"
        open={@mobile_panel}
        on_open_change="brief-change"
        final_focus=".desk__brief-button"
      >
        <.brief room={@room} />
      </Chat.panel>
    </div>
    """
  end

  defp mode_label(mode, modes),
    do: Enum.find_value(modes, fn {label, value} -> if value == mode, do: label end)

  defp send_label(%{run: nil}), do: "Send"
  defp send_label(%{follow: "steer"}), do: "Steer"
  defp send_label(_), do: "Queue"

  attr :id, :string, required: true
  attr :shortcuts, :list, required: true
  attr :sources, :map, required: true

  defp suggestion_list(assigns) do
    ~H"""
    <div
      id={@id}
      class="desk__suggestions"
      data-chat-suggestions
      role="listbox"
      aria-label="Composer suggestions"
      hidden
    >
      <div
        :for={{key, label, text} <- @shortcuts}
        id={@id <> "-prompt-" <> String.trim_leading(key, "/")}
        data-chat-suggestion={key}
        data-insert={text}
        role="option"
        aria-selected="false"
      >
        <kbd>{key}</kbd><span>{label}</span>
      </div>
      <div
        :for={{key, label} <- Enum.sort(@sources)}
        id={@id <> "-source-" <> key}
        data-chat-suggestion={"@#{key}"}
        data-source={key}
        role="option"
        aria-selected="false"
      >
        <kbd>@{key}</kbd><span>{label}</span>
      </div>
    </div>
    """
  end

  attr :id, :string, required: true
  attr :message, :map, required: true
  attr :sources, :map, required: true
  attr :composer_field, :string, required: true

  defp turn(assigns) do
    ~H"""
    <Chat.message
      id={@id}
      role={@message.role}
      author={if @message.role == "agent", do: "Operator", else: "You"}
      initials="O"
      state={@message.state}
      text={
        if @message.state == "streaming" && @message.text == "",
          do: "Preparing a response…",
          else: @message.text
      }
      class="desk__turn"
    >
      <:details>
        <Chat.disclosure
          :if={@message.sources != [] && @message.state != "streaming"}
          title={if @message.role == "self", do: "Selected context", else: "Sources used"}
          kind="sources"
          open={@message[:retry] != nil}
        >
          <ul class="desk__sources">
            <li :for={id <- @message.sources}>{Map.fetch!(@sources, id)}</li>
          </ul>
        </Chat.disclosure>
        <Chat.recovery :if={@message[:retry]} description="Retry with the sources from this message.">
          <:actions>
            <UI.Button.button
              variant="secondary"
              phx-click={
                JS.push("chat-retry", value: %{id: @message.id}) |> JS.focus(to: @composer_field)
              }
            >Retry response</UI.Button.button>
          </:actions>
        </Chat.recovery>
        <UI.Button.button
          :if={@message.role == "agent" && @message.state == "ready"}
          id={@id <> "-read"}
          variant="quiet"
          class="desk__read"
          data-chat-read-aloud={@id}
          aria-pressed="false"
          aria-label="Read reply aloud"
          title="Read reply aloud"
        >
          <.icon name="lucide:volume-2" class="desk__icon" aria-hidden="true" />
          <span>Read aloud</span>
        </UI.Button.button>
      </:details>
    </Chat.message>
    """
  end

  attr :voice, :map, required: true
  attr :mode, :string, required: true
  attr :captions, :boolean, required: true
  attr :rate, :string, required: true
  attr :busy, :boolean, required: true

  defp voice_controls(assigns) do
    ~H"""
    <section
      class="desk-voice"
      aria-label={if @voice.type == "dictation", do: "Dictation", else: "Voice conversation"}
    >
      <div class="desk-voice__signal" aria-hidden="true" data-muted={to_string(@voice.muted)}>
        <i></i><i></i><i></i><i></i><i></i>
      </div>
      <div class="desk-voice__main">
        <div class="desk-voice__title">
          <strong>{if @voice.type == "dictation", do: "Dictation", else: "Voice conversation"}</strong>
          <small>Sample microphone input</small>
        </div>
        <p role="status" class="desk-voice__status">{voice_status(@voice, @mode, @busy)}</p>
        <blockquote
          :if={@voice.phrase && (@captions || @voice.type == "dictation")}
          class="desk-voice__caption"
        >
          {@voice.phrase}
        </blockquote>

        <div
          :if={@voice.type == "conversation"}
          class="desk-voice__preferences"
          aria-label="Voice settings"
        >
          <Chat.action_menu
            id="desk-voice-mode"
            side="top"
            align="start"
            label={if @mode == "hands-free", do: "Hands-free", else: "Push to talk"}
          >
            <:item label="Hands-free" click="voice-mode" value="hands-free" />
            <:item label="Push to talk" click="voice-mode" value="push-to-talk" />
          </Chat.action_menu>
          <Chat.action_menu
            id="desk-voice-speed"
            side="top"
            align="start"
            label={"Playback #{@rate}×"}
          >
            <:item label="Slower (0.85×)" click="voice-rate" value="0.85" />
            <:item label="Normal (1×)" click="voice-rate" value="1" />
            <:item label="Faster (1.2×)" click="voice-rate" value="1.2" />
          </Chat.action_menu>
          <UI.Button.button
            variant="quiet"
            phx-click="voice-captions"
            aria-pressed={to_string(@captions)}
          >Captions</UI.Button.button>
        </div>

        <div class="desk-voice__buttons">
          <UI.Button.button
            :if={@voice.type == "conversation"}
            variant="secondary"
            phx-click="voice-mute"
            aria-pressed={to_string(@voice.muted)}
          >Mute</UI.Button.button>
          <UI.Button.button
            :if={!@voice.phrase}
            variant="secondary"
            phx-click="voice-sample"
            disabled={@voice.muted || (@voice.type == "conversation" && @busy)}
          >{sample_label(@voice.type, @mode)}</UI.Button.button>
          <UI.Button.button :if={@voice.phrase && @voice.type == "dictation"} phx-click="voice-insert">Insert in draft</UI.Button.button>
          <UI.Button.button
            :if={@voice.phrase && @voice.type == "conversation"}
            phx-click="voice-send"
            disabled={@voice.muted || @busy}
          >Send voice turn</UI.Button.button>
          <UI.Button.button :if={@voice.phrase} variant="quiet" phx-click="voice-discard">Discard phrase</UI.Button.button>
          <UI.Button.button variant="quiet" phx-click="voice-close">{if @voice.type == "dictation",
            do: "Close dictation",
            else: "End voice"}</UI.Button.button>
        </div>
      </div>
    </section>
    """
  end

  defp voice_status(%{muted: true}, _, _), do: "Microphone muted"
  defp voice_status(%{phrase: phrase}, _, _) when is_binary(phrase), do: "Phrase ready for review"
  defp voice_status(%{type: "dictation"}, _, _), do: "Ready to transcribe a sample"
  defp voice_status(_, _, true), do: "Operator is responding"
  defp voice_status(_, "hands-free", _), do: "Ready to listen"
  defp voice_status(_, _, _), do: "Ready for your turn"

  defp sample_label("dictation", _), do: "Use sample phrase"
  defp sample_label(_, "push-to-talk"), do: "Simulate push to talk"
  defp sample_label(_, _), do: "Simulate speaking"

  attr :room, :map, required: true

  defp brief(assigns) do
    [latest | previous] = assigns.room.briefs
    assigns = assign(assigns, latest: latest, previous: previous)

    ~H"""
    <div class="desk-brief">
      <header class="desk-brief__heading">
        <div>
          <span class="desk-brief__label">Handoff brief</span>
          <h3>{@latest.title}</h3>
        </div>
        <UI.Badge.badge tone="info">v{@latest.version}</UI.Badge.badge>
      </header>
      <.brief_body brief={@latest} />

      <Chat.request_card
        :if={@latest.approval}
        kind="decision"
        title="Review this brief"
        status={approval_label(@latest.approval)}
        tone={if @latest.approval == "pending", do: "warning", else: "neutral"}
      >
        <p>Record your decision for version {@latest.version}.</p>
        <:actions :if={@latest.approval == "pending"}>
          <UI.Button.button variant="secondary" phx-click="brief-review" phx-value-id="held">Keep on hold</UI.Button.button>
          <UI.Button.button phx-click="brief-review" phx-value-id="approved">Approve brief</UI.Button.button>
        </:actions>
      </Chat.request_card>

      <Chat.disclosure
        :if={@previous != []}
        title="Previous versions"
        summary={Integer.to_string(length(@previous))}
      >
        <div class="desk-brief__history">
          <UI.Navigation.disclosure :for={version <- @previous}>
            <:summary>
              Version {version.version}{if version.approval,
                do: " · #{approval_label(version.approval)}"}
            </:summary>
            <.brief_body brief={version} />
          </UI.Navigation.disclosure>
        </div>
      </Chat.disclosure>

      <Chat.disclosure
        :if={@room.activity != []}
        title="Run activity"
        kind="activity"
        summary={Integer.to_string(length(@room.activity))}
      >
        <ol class="desk-brief__history">
          <li :for={event <- @room.activity}>{event}</li>
        </ol>
      </Chat.disclosure>
    </div>
    """
  end

  attr :brief, :map, required: true

  defp brief_body(assigns) do
    ~H"""
    <div class="desk-brief__body">
      <p>{@brief.summary}</p>
      <Chat.steps label="Review checklist">
        <:step
          :for={{title, status, state} <- @brief.items}
          title={title}
          state={state}
          status={status}
        />
      </Chat.steps>
      <p :if={@brief.prompt} class="desk-brief__prompt"><strong>Request</strong> {@brief.prompt}</p>
    </div>
    """
  end

  defp approval_label("pending"), do: "Decision needed"
  defp approval_label("approved"), do: "Approved"
  defp approval_label("held"), do: "On hold"
end
