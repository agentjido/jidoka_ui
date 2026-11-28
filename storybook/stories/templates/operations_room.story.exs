defmodule JidokaUIStorybook.OperationsRoomStory do
  use PhoenixStorybook.Story, :example
  use PhxIcons

  alias Jidoka.UI
  alias Jidoka.UI.Chat
  alias Phoenix.LiveView.JS

  @messages [
    %{
      id: "lead",
      author: "Jido",
      initials: "J",
      description: "Lead agent",
      time: "10:42",
      body:
        "I found three failed ingress items. Scout will review the payloads and Relay will check the retry status."
    },
    %{
      id: "scout",
      author: "Scout",
      initials: "S",
      description: "Analysis agent",
      time: "10:43",
      body: "Two requests timed out. The third came from a sender that still uses schema v1."
    },
    %{
      id: "owner",
      author: "You",
      role: "self",
      time: "10:44",
      body: "Keep the schema mismatch paused until we review the replay plan."
    },
    %{
      id: "failed",
      author: "You",
      role: "self",
      time: "10:45",
      body: "Attach the original sample to the replay report."
    },
    %{
      id: "maya",
      author: "Maya Chen",
      initials: "MC",
      role: "person",
      description: "Operator",
      time: "10:46",
      body: "I confirmed the source of the mismatch. Devon is checking the current deploy."
    },
    %{
      id: "report",
      author: "Relay",
      initials: "R",
      description: "Operations agent",
      time: "10:47",
      body: "The two timed-out requests are ready for another attempt."
    },
    %{
      id: "permission",
      author: "Jido",
      initials: "J",
      description: "Lead agent",
      time: "10:48",
      body: "I need your permission to post the findings."
    },
    %{
      id: "decision",
      author: "Jido",
      initials: "J",
      description: "Lead agent",
      time: "10:49",
      body: "Relay is waiting for a decision on the v1 compatibility window."
    }
  ]
  @history [
    %{
      id: "history-1",
      author: "Devon Lee",
      initials: "DL",
      role: "person",
      time: "16:14",
      body: "I saved the original ingress sample for tomorrow’s review."
    },
    %{
      id: "history-2",
      author: "Relay",
      initials: "R",
      description: "Operations agent",
      time: "16:18",
      body: "The replay workspace is ready."
    }
  ]
  @diagram "/preview/mailbox-replay-flow.png"
  @diagram_alt "The v1 sender sends the legacy envelope to the adapter. The adapter normalizes and validates the event for the v2 mailbox."
  @files %{
    "diff" => %{
      title: "schema-diff.md",
      text: "sender_id is required in v2. The version belongs in the envelope."
    },
    "snapshot" => %{
      title: "mailbox-replay-flow.png",
      image: @diagram,
      alt: @diagram_alt
    }
  }
  @context_sources [{"sample", "Original sample"}, {"trace", "Relay retry trace"}]
  @code "def normalize(%{\"version\" => 1} = signal) do\n  signal\n  |> Map.put(\"version\", 2)\n  |> Map.put_new(\"sender_id\", \"legacy\")\nend"
  @response [
    "I checked the sample against the v2 envelope.",
    " The replay can proceed after the sender supplies its ID.",
    " The remaining mismatch stays paused."
  ]

  def doc,
    do: "Use the chat components together in a room with people, agents, evidence, and decisions."

  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(
       form: draft_form(),
       thread_form: to_form(%{"body" => ""}, as: :thread),
       messages: @messages,
       history: false,
       received: 0,
       following: false,
       failed: true,
       reacted: false,
       permission: nil,
       decision: nil,
       panel: nil,
       preview: nil,
       search: "",
       reply: nil,
       editing: nil,
       confirmation: nil,
       queue: nil,
       run: nil,
       notice: nil,
       mentions: [],
       context_sources: [],
       picker: nil,
       thread: nil,
       thread_replies: %{
         "maya" => [
           %{
             author: "Devon Lee",
             body: "The active deploy still accepts v1. I saved the test result."
           }
         ]
       },
       resolved: MapSet.new()
     )
     |> allow_upload(:files,
       accept: ~w(.md .txt .json .csv .pdf),
       max_entries: 3,
       auto_upload: true
     )
     |> allow_upload(:images,
       accept: ~w(.png .jpg .jpeg .webp),
       max_entries: 3,
       auto_upload: true
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("draft", %{"chat" => draft}, socket) do
    {:noreply, assign(socket, :form, draft_form(draft["body"] || ""))}
  end

  def handle_event("add-context", %{"id" => id}, socket) do
    if id in Enum.map(@context_sources, &elem(&1, 0)) do
      {:noreply, update(socket, :context_sources, &Enum.uniq(&1 ++ [id]))}
    else
      {:noreply, socket}
    end
  end

  def handle_event("drop-context", %{"id" => id}, socket),
    do: {:noreply, update(socket, :context_sources, &List.delete(&1, id))}

  def handle_event("send", %{"chat" => %{"body" => body}}, socket) do
    body = String.trim(body)
    %{editing: editing, run: run, queue: queue} = socket.assigns

    case {editing, run, queue, uploads_pending?(socket)} do
      {_, _, _, true} ->
        {:noreply, assign(socket, :notice, "Wait for the attachments to finish uploading.")}

      {nil, run, queue, false} when run != nil and queue != nil ->
        {:noreply, assign(socket, :notice, "Send or remove the queued message first.")}

      {id, _, _, false} when id != nil and body != "" ->
        {:noreply,
         socket
         |> update_message(id, &Map.merge(&1, %{body: body, state: "edited"}))
         |> clear_draft()}

      {nil, _, _, false} ->
        files = take_uploads(socket)
        mentions = socket.assigns.mentions

        if body == "" and files == [] and mentions == [] do
          {:noreply, socket}
        else
          message = %{
            body: body,
            files: files,
            mentions: mentions,
            reply: socket.assigns.reply,
            sources: socket.assigns.context_sources
          }

          socket = clear_draft(socket)

          socket =
            if run do
              assign(socket, :queue, message)
            else
              socket
              |> assign(following: true, received: 0)
              |> start_turn(message)
              |> push_event("jidoka:chat:follow", %{id: "operations-transcript"})
            end

          {:noreply, socket}
        end

      _ ->
        {:noreply, socket}
    end
  end

  def handle_event("stop", _, socket),
    do: {:noreply, socket |> finish_turn("Response stopped.") |> send_queued()}

  def handle_event("retry-response", %{"id" => id}, %{assigns: %{run: nil}} = socket) do
    case find_message(socket, id) do
      %{stopped: true, sources: sources} ->
        sources = Enum.filter(sources, &List.keymember?(@context_sources, &1, 0))
        {:noreply, begin_response(socket, sources)}

      _ ->
        {:noreply, socket}
    end
  end

  def handle_event("retry-response", _, socket),
    do: {:noreply, assign(socket, :notice, "Wait for the current response before you retry.")}

  def handle_event("send-queued", _, socket),
    do: {:noreply, socket |> finish_turn("Response stopped.") |> send_queued()}

  def handle_event("remove-queued", _, socket),
    do: {:noreply, assign(socket, queue: nil, notice: "Queued message removed.")}

  def handle_event("edit-queued", _, %{assigns: %{queue: queue}} = socket)
      when not is_nil(queue) do
    # Keep uploaded files on the queued message while its text is edited.
    {:noreply, assign(socket, form: draft_form(queue.body), editing: :queued)}
  end

  def handle_event(
        "save-queued",
        %{"chat" => %{"body" => body}},
        %{assigns: %{queue: queue}} = socket
      )
      when not is_nil(queue) do
    body = String.trim(body)

    if body == "" and queue.files == [] and queue.mentions == [] do
      {:noreply, assign(socket, :notice, "Enter a message before saving.")}
    else
      socket = socket |> update(:queue, &%{&1 | body: body}) |> clear_draft()
      {:noreply, resume_queue(socket)}
    end
  end

  def handle_event("history", _, socket), do: {:noreply, assign(socket, :history, true)}

  def handle_event("follow-chat", %{"following" => true}, socket),
    do: {:noreply, assign(socket, following: true, received: 0)}

  def handle_event("follow-chat", %{"following" => false}, socket),
    do: {:noreply, assign(socket, :following, false)}

  def handle_event("retry-delivery", _, socket),
    do: {:noreply, assign(socket, failed: false, notice: "Message sent.")}

  def handle_event("react", _, socket), do: {:noreply, update(socket, :reacted, &(!&1))}

  def handle_event("permission", %{"id" => choice}, socket) when choice in ["allowed", "denied"],
    do: {:noreply, assign(socket, :permission, choice)}

  def handle_event("decision", %{"id" => choice}, socket) when choice in ["approved", "paused"],
    do: {:noreply, assign(socket, :decision, choice)}

  def handle_event("reply", %{"id" => id}, socket) do
    {:noreply, assign(socket, reply: find_message(socket, id), editing: nil)}
  end

  def handle_event("edit", %{"id" => id}, socket) do
    case find_message(socket, id) do
      %{role: "self", body: body} ->
        {:noreply, assign(socket, editing: id, reply: nil, form: draft_form(body))}

      _ ->
        {:noreply, socket}
    end
  end

  def handle_event("cancel-context", _, socket) do
    {:noreply,
     if(socket.assigns.editing,
       do: socket |> clear_draft() |> resume_queue(),
       else: assign(socket, :reply, nil)
     )}
  end

  def handle_event("confirm-delete", %{"id" => id}, socket) do
    {:noreply, assign(socket, :confirmation, id)}
  end

  def handle_event("close-delete", %{"open" => false}, socket),
    do: {:noreply, assign(socket, :confirmation, nil)}

  def handle_event("delete", _, socket) do
    id = socket.assigns.confirmation

    socket =
      case find_message(socket, id) do
        %{role: "self"} ->
          update(socket, :messages, &Enum.reject(&1, fn message -> message.id == id end))

        _ ->
          socket
      end

    {:noreply, assign(socket, confirmation: nil, notice: "Message deleted.")}
  end

  def handle_event("respond-again", _, %{assigns: %{run: nil}} = socket),
    do: {:noreply, start_turn(socket)}

  def handle_event("respond-again", _, socket), do: {:noreply, socket}

  def handle_event("picker", %{"id" => kind}, socket) when kind in ["files", "images"],
    do: {:noreply, assign(socket, :picker, kind)}

  def handle_event("close-picker", _, socket), do: {:noreply, assign(socket, :picker, nil)}

  def handle_event("mention", %{"id" => agent}, socket)
      when agent in ["Jido", "Scout", "Relay"] do
    {:noreply, update(socket, :mentions, &Enum.uniq(&1 ++ [agent]))}
  end

  def handle_event("remove-mention", %{"name" => name}, socket),
    do: {:noreply, update(socket, :mentions, &List.delete(&1, name))}

  def handle_event("remove-file", %{"kind" => kind, "ref" => ref}, socket)
      when kind in ["files", "images"] do
    {:noreply, cancel_upload(socket, String.to_existing_atom(kind), ref)}
  end

  def handle_event("open-panel", %{"id" => panel}, socket)
      when panel in ["workspace", "search", "details", "report"],
      do: {:noreply, assign(socket, panel: panel)}

  def handle_event("close-panel", %{"open" => false}, socket),
    do: {:noreply, assign(socket, panel: nil)}

  def handle_event("search", %{"query" => query}, socket),
    do: {:noreply, assign(socket, :search, query)}

  def handle_event("preview", %{"id" => id}, socket) when is_map_key(@files, id) do
    {:noreply, assign(socket, panel: "preview", preview: Map.fetch!(@files, id))}
  end

  def handle_event("thread", %{"id" => id}, socket) do
    {:noreply,
     assign(socket,
       panel: "thread",
       thread: find_message(socket, id),
       thread_form: to_form(%{"body" => ""}, as: :thread)
     )}
  end

  def handle_event(
        "thread-reply",
        %{"thread" => %{"body" => body}},
        %{assigns: %{thread: %{id: id}}} = socket
      ) do
    body = String.trim(body)

    if body == "" or MapSet.member?(socket.assigns.resolved, id) do
      {:noreply, socket}
    else
      reply = %{author: "You", body: body}

      {:noreply,
       socket
       |> update(:thread_replies, &Map.update(&1, id, [reply], fn items -> items ++ [reply] end))
       |> assign(:thread_form, to_form(%{"body" => ""}, as: :thread))}
    end
  end

  def handle_event("thread-summary", _, %{assigns: %{thread: thread}} = socket)
      when not is_nil(thread) do
    body =
      "Thread summary for #{thread.author}’s message. #{length(Map.get(socket.assigns.thread_replies, thread.id, []))} replies."

    {:noreply, append_message(socket, %{id: unique_id("summary"), author: "Jido", body: body})}
  end

  def handle_event("thread-resolve", _, %{assigns: %{thread: %{id: id}}} = socket) do
    {:noreply, update(socket, :resolved, &MapSet.put(&1, id))}
  end

  @impl Phoenix.LiveView
  def handle_info({:chunk, run, index}, %{assigns: %{run: run}} = socket) do
    text = Enum.at(@response, index)

    socket =
      update_message(socket, run, &Map.update!(&1, :body, fn current -> current <> text end))

    if index + 1 < length(@response) do
      Process.send_after(self(), {:chunk, run, index + 1}, 550)
      {:noreply, socket}
    else
      {:noreply, socket |> finish_turn(nil) |> send_queued()}
    end
  end

  def handle_info({:chunk, _, _}, socket), do: {:noreply, socket}

  defp draft_form(body \\ ""), do: to_form(%{"body" => body}, as: :chat)

  defp clear_draft(socket),
    do:
      assign(socket,
        form: draft_form(),
        reply: nil,
        editing: nil,
        mentions: [],
        context_sources: [],
        picker: nil,
        notice: nil
      )

  defp find_message(socket, id),
    do: Enum.find(socket.assigns.messages ++ @history, &(&1.id == id))

  defp update_message(socket, id, change) do
    update(
      socket,
      :messages,
      &Enum.map(&1, fn message -> if message.id == id, do: change.(message), else: message end)
    )
  end

  defp append_message(socket, message) do
    unread? = !socket.assigns.following && message[:role] != "self"

    socket
    |> update(:messages, &(&1 ++ [message]))
    |> update(:received, fn count -> if unread?, do: count + 1, else: count end)
  end

  defp unique_id(prefix), do: "#{prefix}-#{System.unique_integer([:positive])}"

  defp uploads_pending?(socket) do
    Enum.any?([:files, :images], fn kind ->
      Enum.any?(socket.assigns.uploads[kind].entries, &(!&1.done?))
    end)
  end

  defp take_uploads(socket) do
    Enum.flat_map([:files, :images], fn kind ->
      consume_uploaded_entries(socket, kind, fn _, entry -> {:ok, entry.client_name} end)
    end)
  end

  defp start_turn(socket, message \\ nil) do
    socket =
      if message do
        append_message(
          socket,
          Map.merge(message, %{id: unique_id("sent"), author: "You", role: "self"})
        )
      else
        socket
      end

    begin_response(socket, (message && message.sources) || [])
  end

  defp begin_response(socket, sources) do
    run = unique_id("response")
    Process.send_after(self(), {:chunk, run, 0}, 700)

    socket
    |> append_message(%{id: run, author: "Jido", body: "", state: "streaming", sources: sources})
    |> assign(run: run, notice: nil)
  end

  defp finish_turn(%{assigns: %{run: nil}} = socket, _notice), do: socket

  defp finish_turn(%{assigns: %{run: run}} = socket, notice) do
    socket
    |> update_message(
      run,
      &Map.merge(&1, %{state: if(notice, do: "failed", else: "ready"), stopped: notice != nil})
    )
    |> assign(run: nil, notice: nil)
  end

  defp resume_queue(%{assigns: %{run: nil}} = socket), do: send_queued(socket)
  defp resume_queue(socket), do: socket

  defp send_queued(%{assigns: %{queue: nil}} = socket), do: socket
  defp send_queued(%{assigns: %{editing: :queued}} = socket), do: socket
  defp send_queued(socket), do: socket |> assign(:queue, nil) |> start_turn(socket.assigns.queue)

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns =
      assign(assigns, history_messages: @history, code: @code, context_options: @context_sources)

    ~H"""
    <div class="jidoka-operations-demo">
      <Chat.room label="Operations room" class="jidoka-operations-room">
        <:header>
          <Chat.room_header title="Operations room" description="3 agents, 3 people">
            <:identity><UI.Data.avatar initials="J" data-object="agent" /></:identity>
            <:actions>
              <UI.Button.button
                class="jidoka-operations-search"
                variant="quiet"
                aria-label="Search messages"
                title="Search messages"
                phx-click="open-panel"
                phx-value-id="search"
              >
                <.icon name="lucide:search" class="icon-preview" aria-hidden="true" />
                <span class="jidoka-operations-search__text">Search</span>
              </UI.Button.button>
              <Chat.participants id="demo-participants">
                <:trigger>People</:trigger>
                <:actions>
                  <UI.Button.button
                    variant="quiet"
                    data-close
                    phx-click="open-panel"
                    phx-value-id="details"
                  >Room details</UI.Button.button>
                </:actions>
                <:person
                  name="Jido"
                  initials="J"
                  kind="agent"
                  description="Lead agent"
                  presence="Available"
                />
                <:person
                  name="Scout"
                  initials="S"
                  kind="agent"
                  description="Analysis agent"
                  presence="Available"
                />
                <:person
                  name="Relay"
                  initials="R"
                  kind="agent"
                  description="Operations agent"
                  presence="Available"
                />
                <:person name="You" initials="YO" description="Owner" />
                <:person name="Maya Chen" initials="MC" description="Operator" />
                <:person name="Devon Lee" initials="DL" description="Engineer" />
              </Chat.participants>
            </:actions>
          </Chat.room_header>
        </:header>

        <Chat.transcript
          id="operations-transcript"
          label="Operations room messages"
          initial_position="start"
          new_count={@received}
          on_follow_change="follow-chat"
        >
          <:history :if={!@history}>
            <UI.Button.button variant="quiet" phx-click="history">Load earlier messages</UI.Button.button>
          </:history>
          <Chat.divider :if={@history} label="Yesterday" />
          <.room_message
            :for={message <- if(@history, do: @history_messages, else: [])}
            message={message}
          />
          <Chat.divider label="Today" />
          <.room_message
            :for={message <- @messages}
            message={message}
            failed={@failed}
            thread_replies={@thread_replies}
            reacted={@reacted}
            run={@run}
          >
            <:details :if={message.id == "lead"}>
              <Chat.disclosure kind="activity" title="Worked for 56 seconds" summary="2 agents">
                <Chat.steps>
                  <:step title="Scout" detail="Classified three failures" state="complete" />
                  <:step title="Relay" detail="Checked both retries" state="complete" />
                </Chat.steps>
              </Chat.disclosure>
            </:details>
            <:details :if={message.id == "scout"}><.scout_evidence code={@code} /></:details>
            <:details :if={message.id == "report"}>
              <Chat.request_card title="Mailbox retry report" status="Ready" tone="info">
                <p>Two timed-out requests are ready. The schema mismatch stays paused.</p>
                <:actions>
                  <UI.Button.button variant="secondary" phx-click="open-panel" phx-value-id="report">Open mailbox report</UI.Button.button>
                </:actions>
              </Chat.request_card>
            </:details>
            <:details :if={message.id == "permission"}>
              <.permission_card choice={@permission} />
            </:details>
            <:details :if={message.id == "decision"}><.decision_card choice={@decision} /></:details>
          </.room_message>
        </Chat.transcript>

        <:composer>
          <div class="jidoka-chat-footer-flow">
            <Chat.activity_status :if={@run}>Jido is responding</Chat.activity_status>
            <p :if={@notice} class="jidoka-summary-text" role="status">{@notice}</p>
            <Chat.queue :if={@queue} message={queue_preview(@queue)}>
              <:actions>
                <UI.Button.button
                  variant="quiet"
                  phx-click="edit-queued"
                  disabled={@editing == :queued}
                >Edit</UI.Button.button>
                <UI.Button.button
                  variant="secondary"
                  phx-click="send-queued"
                  disabled={@editing == :queued}
                >Send now</UI.Button.button>
                <UI.Button.button
                  variant="quiet"
                  phx-click="remove-queued"
                  disabled={@editing == :queued}
                >Remove</UI.Button.button>
              </:actions>
            </Chat.queue>

            <.form
              for={@form}
              id="operations-form"
              phx-change="draft"
              phx-submit={if @editing == :queued, do: "save-queued", else: "send"}
            >
              <Chat.composer
                id="operations-composer"
                field={@form[:body]}
                label="Message Operations room"
                placeholder="Message"
              >
                <:context :if={@reply}>
                  <Chat.reply_context
                    label={"Replying to #{@reply.author}"}
                    preview={@reply.body}
                    on_cancel="cancel-context"
                  />
                </:context>
                <:context :if={@editing}>
                  <Chat.reply_context
                    label={
                      if @editing == :queued, do: "Editing queued message", else: "Editing message"
                    }
                    on_cancel="cancel-context"
                    cancel_label="Cancel edit"
                  />
                </:context>
                <:context :if={!@editing}>
                  <Chat.context_scope scope="Room: Operations room">
                    <:source
                      :for={id <- @context_sources}
                      label={context_label(id)}
                      on_remove={
                        JS.push("drop-context", value: %{id: id})
                        |> JS.focus(to: "#operations-composer textarea")
                      }
                    />
                  </Chat.context_scope>
                </:context>
                <:attachments :if={
                  @picker || @mentions != [] || @uploads.files.entries != [] ||
                    @uploads.images.entries != []
                }>
                  <div :if={@picker} class="jidoka-stack">
                    <UI.Content.file_input
                      id="demo-room-files"
                      label={if @picker == "files", do: "Choose files", else: "Choose images"}
                      upload={@uploads[String.to_existing_atom(@picker)]}
                    />
                    <UI.Button.button variant="quiet" phx-click="close-picker">Close file picker</UI.Button.button>
                  </div>
                  <Chat.draft_items :if={
                    @mentions != [] || @uploads.files.entries != [] || @uploads.images.entries != []
                  }>
                    <:item
                      :for={agent <- @mentions}
                      label={"@#{agent}"}
                      on_remove={JS.push("remove-mention", value: %{name: agent})}
                    />
                    <:item
                      :for={entry <- @uploads.files.entries}
                      label={upload_label(entry)}
                      on_remove={JS.push("remove-file", value: %{kind: "files", ref: entry.ref})}
                    />
                    <:item
                      :for={entry <- @uploads.images.entries}
                      label={upload_label(entry)}
                      on_remove={JS.push("remove-file", value: %{kind: "images", ref: entry.ref})}
                    />
                  </Chat.draft_items>
                </:attachments>
                <:tools :if={!@editing}>
                  <Chat.action_menu id="add-to-chat" label="Add to message" side="top" align="start">
                    <:icon>＋</:icon>
                    <:item label="Attach files" click="picker" value="files" />
                    <:item label="Attach images" click="picker" value="images" />
                    <:item
                      :for={{id, label} <- @context_options}
                      label={"Use #{label}"}
                      click="add-context"
                      value={id}
                    />
                    <:submenu
                      label="Mention an agent"
                      items={
                        for agent <- ~w(Jido Scout Relay),
                            do: %{label: "@#{agent}", click: "mention", value: agent}
                      }
                    />
                  </Chat.action_menu>
                </:tools>
                <:actions>
                  <UI.Button.button
                    :if={@run && !@editing}
                    variant="secondary"
                    phx-click={JS.push("stop") |> JS.focus(to: "#operations-composer textarea")}
                  >Stop</UI.Button.button>
                  <UI.Button.button type="submit" data-chat-send>{submit_label(@editing, @run)}</UI.Button.button>
                </:actions>
              </Chat.composer>
            </.form>
          </div>
        </:composer>
      </Chat.room>

      <.room_panels
        panel={@panel}
        preview={@preview}
        search={@search}
        messages={@messages}
        thread={@thread}
        replies={@thread_replies}
        resolved={@resolved}
        thread_form={@thread_form}
      />
      <UI.Review.confirmation_dialog
        id="delete-chat-message"
        title="Delete message?"
        description="This removes your message from this room."
        open={@confirmation != nil}
        on_open_change="close-delete"
      >
        <:actions>
          <UI.Button.button variant="secondary" data-close>Cancel</UI.Button.button>
          <UI.Button.button variant="danger" phx-click="delete">Delete message</UI.Button.button>
        </:actions>
      </UI.Review.confirmation_dialog>
    </div>
    """
  end

  defp queue_preview(%{body: "", files: files, mentions: mentions}),
    do: Enum.join(files ++ Enum.map(mentions, &"@#{&1}"), ", ")

  defp queue_preview(%{body: body}), do: body
  defp upload_label(%{done?: true, client_name: name}), do: name
  defp upload_label(%{client_name: name, progress: progress}), do: "#{name} · #{progress}%"
  defp submit_label(editing, _run) when not is_nil(editing), do: "Save"
  defp submit_label(nil, nil), do: "Send"
  defp submit_label(nil, _run), do: "Queue"

  attr :message, :map, required: true
  attr :failed, :boolean, default: false
  attr :reacted, :boolean, default: false
  attr :thread_replies, :map, default: %{}
  attr :run, :string, default: nil
  slot :details

  defp room_message(assigns) do
    message = assigns.message

    assigns =
      assign(assigns,
        outgoing: message[:role] == "self",
        delivery_failed: message.id == "failed" and assigns.failed,
        replies: length(Map.get(assigns.thread_replies, message.id, [])),
        menu_label: "Actions for #{message.author}’s message"
      )

    ~H"""
    <Chat.message
      id={@message.id}
      author={@message.author}
      initials={@message[:initials]}
      description={@message[:description]}
      role={@message[:role] || "agent"}
      time={@message[:time]}
      datetime={@message[:time]}
      text={if @message.body == "", do: waiting_text(@message), else: @message.body}
      state={if @delivery_failed, do: "failed", else: @message[:state] || "ready"}
    >
      <:receipt :if={@outgoing}>
        <Chat.receipt state={
          if @delivery_failed,
            do: "failed",
            else: if(@message.id == "owner", do: "read", else: "sent")
        } />
      </:receipt>
      <:actions>
        <Chat.action_menu id={"actions-#{@message.id}"} label={@menu_label} align="end">
          <:icon>⋯</:icon>
          <:item label="Reply" click="reply" value={@message.id} />
          <:item label="Open thread" click="thread" value={@message.id} />
          <:item :if={@message.id == "scout"} label="React with thumbs up" click="react" />
          <:item
            :if={@message.id == "scout"}
            label="Try another response"
            click="respond-again"
            disabled={@run != nil}
          />
          <:item
            :if={@message.id == "scout"}
            label="Continue"
            click="respond-again"
            disabled={@run != nil}
          />
          <:item :if={@outgoing} label="Edit" click="edit" value={@message.id} />
          <:item :if={@outgoing} label="Delete" click="confirm-delete" value={@message.id} danger />
        </Chat.action_menu>
      </:actions>
      <:quote :if={@message[:reply]}>
        <Chat.reply_context
          label={"↪ #{@message.reply.author}"}
          preview={@message.reply.body}
          href={"##{@message.reply.id}"}
        />
      </:quote>
      <Chat.draft_items
        :if={(@message[:files] || []) != [] || (@message[:mentions] || []) != []}
        label="Message attachments and mentions"
      >
        <:item :for={file <- @message[:files] || []} label={file} />
        <:item :for={agent <- @message[:mentions] || []} label={"@#{agent}"} />
      </Chat.draft_items>
      <:details>
        <Chat.disclosure
          :if={@message[:sources] not in [nil, []] && @message[:state] != "streaming"}
          title={if @outgoing, do: "Selected context", else: "Sources used"}
          kind="sources"
          open={@message[:stopped] == true}
        >
          <ul class="jidoka-chat-source-list">
            <li :for={id <- @message.sources}>{context_label(id)}</li>
          </ul>
        </Chat.disclosure>
        <Chat.recovery
          :if={@message[:stopped]}
          description="Retry with the sources from this message."
        >
          <:actions>
            <UI.Button.button
              variant="secondary"
              phx-click={
                JS.push("retry-response", value: %{id: @message.id})
                |> JS.focus(to: "#operations-composer textarea")
              }
            >Retry response</UI.Button.button>
          </:actions>
        </Chat.recovery>
        <div :if={@delivery_failed} class="jidoka-chat-actions">
          <UI.Feedback.status_indicator state="failed" label="Connection lost" />
          <UI.Button.button variant="quiet" phx-click="retry-delivery">Retry delivery</UI.Button.button>
        </div>
        <Chat.reactions :if={@message.id == "scout"}>
          <:item
            emoji="👍"
            label="Thumbs up"
            count={if @reacted, do: 2, else: 1}
            selected={@reacted}
            click="react"
          />
        </Chat.reactions>
        <Chat.thread_link
          :if={@replies > 0}
          count={@replies}
          description="Open thread"
          click="thread"
          value={@message.id}
        />
        {render_slot(@details)}
      </:details>
    </Chat.message>
    """
  end

  defp waiting_text(%{state: "streaming"}), do: "Preparing a response…"
  defp waiting_text(_), do: nil

  defp context_label(id) do
    {^id, label} = List.keyfind(@context_sources, id, 0)
    label
  end

  attr :code, :string, required: true

  defp scout_evidence(assigns) do
    assigns = assign(assigns, diagram: @diagram, diagram_alt: @diagram_alt)

    ~H"""
    <Chat.disclosure title="View full analysis" summary="3 findings">
      <Chat.rich_content>
        <h3>Schema replay plan</h3>
        <p>
          The v2 envelope requires a <code>sender_id</code>. Move the version to the envelope before you replay the sample.
        </p>
        <Chat.code_sample id="replay-code" language="Elixir" text={@code} />
        <table tabindex="0" aria-label="Replay results">
          <thead>
            <tr>
              <th scope="col">Check</th><th scope="col">Result</th>
            </tr>
          </thead>
          <tbody>
            <tr>
              <td>Model timeouts</td><td>2 ready to retry</td>
            </tr><tr>
              <td>Schema mismatch</td><td>Paused</td>
            </tr>
          </tbody>
        </table>
        <figure>
          <img src={@diagram} alt={@diagram_alt} width="640" height="280" loading="lazy" />
          <figcaption>Mailbox replay flow</figcaption>
        </figure>
        <Chat.preview_card
          title="Phoenix LiveView"
          detail="Rendering and component guides"
          kind="link"
          href="https://hexdocs.pm/phoenix_live_view/"
        />
      </Chat.rich_content>
    </Chat.disclosure>
    <div class="jidoka-chat-attachment-grid">
      <Chat.preview_card
        title="schema-diff.md"
        detail="Markdown · 4 KB"
        click="preview"
        value="diff"
      />
      <Chat.preview_card
        title="mailbox-replay-flow.png"
        detail="PNG · 640 × 280"
        image={@diagram}
        kind="image"
        click="preview"
        value="snapshot"
      />
    </div>
    <div>
      <UI.Button.button variant="secondary" phx-click="open-panel" phx-value-id="workspace">Open workspace</UI.Button.button>
    </div>
    <Chat.disclosure kind="sources" title="3 sources">
      <ol class="jidoka-chat-source-list">
        <li>
          <UI.Content.citation href="https://hexdocs.pm/phoenix_live_view/">
            Phoenix LiveView documentation
          </UI.Content.citation>
        </li>
        <li>
          <UI.Button.button variant="quiet" phx-click="preview" phx-value-id="diff">Ingress event sample</UI.Button.button>
        </li>
        <li>
          <UI.Button.button variant="quiet" phx-click="open-panel" phx-value-id="report">Relay retry trace</UI.Button.button>
        </li>
      </ol>
    </Chat.disclosure>
    <Chat.disclosure kind="activity" title="2 checks did not finish">
      <Chat.steps>
        <:step title="Validator" detail="Replay archived v1 payload" state="failed" />
        <:step
          title="Backfill"
          detail="Scan older mailbox events"
          state="incomplete"
          status="Canceled"
        />
      </Chat.steps>
    </Chat.disclosure>
    """
  end

  attr :choice, :string, default: nil

  defp permission_card(assigns) do
    ~H"""
    <Chat.request_card
      kind="permission"
      title="Post to the operations channel"
      status={if @choice, do: String.capitalize(@choice), else: "Action needed"}
      tone={if @choice, do: "neutral", else: "warning"}
    >
      <UI.Review.permission_scope
        target="#ops-triage"
        source="Mailbox retry report"
        permission="Post one message"
        effect="Share the replay findings with channel members"
      />
      <:actions :if={!@choice}>
        <UI.Button.button variant="secondary" phx-click="permission" phx-value-id="denied">Deny</UI.Button.button>
        <UI.Button.button phx-click="permission" phx-value-id="allowed">Allow once</UI.Button.button>
      </:actions>
      <:feedback :if={@choice}>
        {if @choice == "allowed", do: "Permission granted for one post.", else: "Permission denied."}
      </:feedback>
    </Chat.request_card>
    """
  end

  attr :choice, :string, default: nil

  defp decision_card(assigns) do
    ~H"""
    <Chat.request_card
      kind="decision"
      title="Approve a 24-hour v1 compatibility window?"
      status={if @choice, do: String.capitalize(@choice), else: "Review"}
      tone={if @choice, do: "neutral", else: "warning"}
    >
      <p>Relay can replay the original sample during the compatibility window.</p>
      <Chat.disclosure
        kind="activity"
        title={if @choice, do: "Decision recorded", else: "Waiting for your decision"}
        summary="Relay"
      >
        <Chat.steps>
          <:step
            title="Replay original sample"
            state={if @choice == "approved", do: "ready", else: "warning"}
            status={if @choice == "approved", do: "Ready", else: "Paused"}
          />
        </Chat.steps>
      </Chat.disclosure>
      <:actions :if={!@choice}>
        <UI.Button.button variant="secondary" phx-click="decision" phx-value-id="paused">Keep paused</UI.Button.button>
        <UI.Button.button phx-click="decision" phx-value-id="approved">Approve 24 hours</UI.Button.button>
      </:actions>
      <:feedback :if={@choice}>
        {if @choice == "approved",
          do: "The compatibility window is approved.",
          else: "The replay remains paused."}
      </:feedback>
    </Chat.request_card>
    """
  end

  attr :panel, :string, default: nil
  attr :preview, :any, default: nil
  attr :search, :string, required: true
  attr :messages, :list, required: true
  attr :thread, :map, default: nil
  attr :replies, :map, required: true
  attr :resolved, :any, required: true
  attr :thread_form, :any, required: true

  defp room_panels(assigns) do
    assigns =
      assign(assigns,
        search_results: search_results(@history ++ assigns.messages, assigns.search)
      )

    ~H"""
    <Chat.panel
      id="chat-workspace"
      title="Workspace"
      description="Schema replay evidence"
      open={@panel == "workspace"}
      on_open_change="close-panel"
    >
      <UI.Content.attachments>
        <:item name="schema-diff.md" detail="Markdown">
          <UI.Button.button variant="secondary" phx-click="preview" phx-value-id="diff">Preview diff</UI.Button.button>
        </:item>
        <:item name="mailbox-replay-flow.png" detail="PNG">
          <UI.Button.button variant="secondary" phx-click="preview" phx-value-id="snapshot">Preview snapshot</UI.Button.button>
        </:item>
      </UI.Content.attachments>
    </Chat.panel>

    <Chat.panel
      id="chat-preview"
      title={if @preview, do: @preview.title, else: "Attachment preview"}
      side="center"
      open={@panel == "preview"}
      on_open_change="close-panel"
    >
      <Chat.rich_content :if={@preview}>
        <img
          :if={@preview[:image]}
          src={@preview.image}
          alt={@preview.alt}
          width="640"
          height="280"
        />
        <p :if={@preview[:text]}>{@preview.text}</p>
      </Chat.rich_content>
    </Chat.panel>

    <Chat.panel
      id="chat-details"
      title="Room details"
      description="Operations room"
      side="center"
      open={@panel == "details"}
      on_open_change="close-panel"
    >
      <UI.Data.facts>
        <:item label="People">3</:item>
        <:item label="Agents">3</:item>
        <:item label="Purpose">Review failed ingress events</:item>
      </UI.Data.facts>
    </Chat.panel>

    <Chat.panel
      id="chat-report"
      title="Mailbox retry report"
      open={@panel == "report"}
      on_open_change="close-panel"
    >
      <Chat.steps label="Replay results">
        <:step title="Model timeouts" detail="2 requests" state="ready" />
        <:step title="Schema mismatch" detail="1 request" state="warning" status="Paused" />
      </Chat.steps>
    </Chat.panel>

    <Chat.panel
      id="chat-search"
      title="Search messages"
      open={@panel == "search"}
      on_open_change="close-panel"
    >
      <form id="chat-search-form" phx-change="search" phx-submit="search" class="jidoka-stack">
        <UI.Field.input
          type="search"
          label="Search messages"
          id="chat-query"
          name="query"
          value={@search}
        />
      </form>
      <p :if={@search != "" && @search_results == []} role="status">No matching messages.</p>
      <ul :if={@search_results != []} class="jidoka-stack" aria-label="Matching messages">
        <li :for={message <- @search_results}>
          <strong>{message.author}</strong>
          <p>{message.body}</p>
        </li>
      </ul>
    </Chat.panel>

    <Chat.panel id="chat-thread" title="Thread" open={@panel == "thread"} on_open_change="close-panel">
      <div :if={@thread} class="jidoka-stack">
        <Chat.reply_context label={@thread.author} preview={@thread.body} />
        <Chat.message
          :for={{reply, index} <- Enum.with_index(Map.get(@replies, @thread.id, []))}
          id={"thread-message-#{index}"}
          author={reply.author}
          role={if reply.author == "You", do: "self", else: "person"}
        >
          {reply.body}
        </Chat.message>

        <div class="jidoka-chat-actions">
          <UI.Button.button variant="secondary" phx-click="thread-summary">Post summary to room</UI.Button.button>
          <UI.Button.button
            :if={!MapSet.member?(@resolved, @thread.id)}
            variant="quiet"
            phx-click="thread-resolve"
          >Resolve thread</UI.Button.button>
          <UI.Feedback.status_indicator
            :if={MapSet.member?(@resolved, @thread.id)}
            state="complete"
            label="Resolved"
          />
        </div>

        <.form
          :if={!MapSet.member?(@resolved, @thread.id)}
          for={@thread_form}
          id="chat-thread-form"
          phx-submit="thread-reply"
        >
          <Chat.composer id="thread-composer" field={@thread_form[:body]} label="Reply in thread">
            <:actions>
              <UI.Button.button type="submit" data-chat-send>Reply</UI.Button.button>
            </:actions>
          </Chat.composer>
        </.form>
      </div>
    </Chat.panel>
    """
  end

  defp search_results(messages, query) do
    case query |> String.trim() |> String.downcase() do
      "" -> []
      term -> Enum.filter(messages, &String.contains?(String.downcase(&1.body), term))
    end
  end
end
