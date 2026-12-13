defmodule JidokaUIStorybook.Demo.BlockPreview do
  @moduledoc false
  use Phoenix.Component

  alias Jido.UI.{Interaction, Surface}
  alias Jidoka.UI.{Blocks, BlockSet, Button, Inference}
  alias JidokaUIStorybook.Demo.{Appearance, ManualBlocks}

  @dir Path.expand("../../../examples/blocks", __DIR__)
  @external_resource Path.join(@dir, "data.json")
  @sample File.read!(Path.join(@dir, "data.json")) |> Jason.decode!()
  @owner Jido.Agent.Address.new!(namespace: "storybook/ui", id: "operator")

  def start(socket, definition, group \\ "workspace") do
    socket
    |> assign(
      definition: definition,
      manual_group: group,
      data: sample(definition.name),
      revision: Map.get(socket.assigns, :revision, 0),
      query: "",
      notice: "Local example",
      denied: false,
      compare: Map.get(socket.assigns, :compare, false),
      fail: false,
      second_room: false,
      other_chat: %{
        "composer" => @sample["chat"]["composer"],
        "transcript" => %{"label" => "Notes", "messages" => [], "older" => false}
      },
      probe: nil,
      saved: nil,
      records: %{},
      other_page: [%{"id" => "two", "title" => "Review the results", "detail" => "Open"}],
      editing: nil
    )
    |> project()
  end

  defp sample("record_workbench") do
    update_in(@sample, ["record", "list", "rows"], fn rows ->
      rows ++ [%{"id" => "three", "title" => "Select a test group", "detail" => "Open"}]
    end)
  end

  defp sample(_), do: @sample

  defp filtered(data, ""), do: data

  defp filtered(data, query) do
    text = query |> String.trim() |> String.downcase()

    update_in(data, ["record", "list", "rows"], fn rows ->
      Enum.filter(rows, &String.contains?(String.downcase(&1["title"]), text))
    end)
  end

  defp project(socket) do
    s = socket.assigns
    rev = s.revision + 1

    display = filtered(s.data, s.query)

    region =
      s.definition
      |> Jido.UI.project!(display, status: if(s.denied, do: :complete, else: :ready))
      |> Jido.UI.instantiate!(owner: @owner, revision: rev, catalog: Blocks)

    room = if s.second_room, do: "notes", else: "preview"
    ids = if s.compare, do: ["manual-" <> room, "spark-" <> room, room], else: [room]
    views = Map.new(ids, fn id -> {id, Surface.compose!(id, region, [])} end)

    assign(socket,
      display: display,
      room: room,
      views: views,
      revision: rev
    )
  end

  def handle_event(
        "filter",
        %{"query" => query},
        %{assigns: %{definition: %{name: "record_workbench"}}} = socket
      )
      when is_binary(query) and byte_size(query) <= 256 do
    {:noreply,
     socket
     |> assign(
       query: query,
       editing: nil,
       data: put_in(socket.assigns.data, ["record", "form"], @sample["record"]["form"])
     )
     |> project()}
  end

  def handle_event("compare", _, socket),
    do: {:noreply, socket |> update(:compare, &(!&1)) |> project()}

  def handle_event("appearance", params, socket), do: Appearance.change(params, socket)

  def handle_event("permission", _, socket),
    do: {:noreply, socket |> update(:denied, &(!&1)) |> assign(:probe, nil) |> project()}

  def handle_event("room", _, socket) do
    a = socket.assigns
    data = Map.put(a.data, "chat", a.other_chat)

    {:noreply,
     socket
     |> assign(
       other_chat: a.data["chat"],
       data: data,
       second_room: !a.second_room,
       fail: false,
       notice: "Conversation changed."
     )
     |> project()}
  end

  def handle_event(
        "finish",
        %{"request" => id, "result" => result},
        %{assigns: %{denied: false, probe: %{id: id, source: source}}} = socket
      )
      when result in ["ok", "error"] do
    socket = assign(socket, :probe, nil)

    if result == "error" do
      {:noreply, project(assign(socket, :notice, "Test failed. Saved selection unchanged."))}
    else
      data =
        update_in(socket.assigns.data, ["inference", "selector", "sources"], fn sources ->
          Enum.map(sources, fn item ->
            if item["id"] == source, do: Map.put(item, "status", "ready"), else: item
          end)
        end)

      {:noreply, project(assign(socket, data: data, notice: "Local test passed."))}
    end
  end

  def handle_event("finish", _, socket),
    do: {:noreply, assign(socket, :notice, "Ignored an old test result.")}

  def handle_event("failure", _, socket),
    do: {:noreply, assign(socket, fail: true, notice: "The next send will fail.")}

  def handle_event(event, params, socket) when event in ["jido_ui.action", "jido_ui.selector"] do
    s = socket.assigns

    with false <- s.denied,
         %Surface{} = view <- s.views[params["surface_id"]],
         {:ok, i} <- interaction(event, view, params),
         {:ok, @owner, %Jido.Signal{type: type, data: %{"input" => input}}} <-
           Interaction.route(i, view),
         {:ok, next} <- apply_event(type, input, socket) do
      {:noreply, project(next)}
    else
      _ -> {:noreply, assign(socket, notice: "Old or unavailable action. No change.")}
    end
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  defp interaction("jido_ui.selector", view, params),
    do: BlockSet.selector_interaction(view, params)

  defp interaction("jido_ui.action", _, params), do: Interaction.from_params(params)

  defp apply_event("ui.inspect", _, socket),
    do: {:ok, assign(socket, notice: "Inspected the scope. No permission changed.")}

  defp apply_event("chat.history", _, socket) do
    old = %{
      "id" => "older",
      "role" => "agent",
      "author" => "Sam",
      "text" => "Let’s pick a small example."
    }

    chat = socket.assigns.data["chat"]["transcript"]

    if chat["older"],
      do:
        put_data(
          socket,
          ["chat", "transcript"],
          %{chat | "messages" => [old | chat["messages"]], "older" => false},
          "Loaded earlier messages."
        ),
      else: :error
  end

  defp apply_event("chat.send", %{"text" => text}, socket)
       when is_binary(text) and byte_size(text) <= 4000 do
    s = socket.assigns
    composer = s.data["chat"]["composer"]
    messages = s.data["chat"]["transcript"]["messages"]

    if s.fail or String.trim(text) == "" do
      error = if s.fail, do: "Could not send. Try again.", else: "Enter a message and try again."
      retry = Map.merge(composer, %{"draft" => text, "error" => error})

      put_data(
        assign(socket, :fail, false),
        ["chat", "composer"],
        retry,
        "Message kept as a draft."
      )
    else
      msg = %{"id" => to_string(s.revision), "author" => "You", "role" => "self", "text" => text}
      data = put_in(s.data, ["chat", "transcript", "messages"], Enum.take(messages ++ [msg], -99))

      put_data(
        assign(socket, :data, data),
        ["chat", "composer"],
        @sample["chat"]["composer"],
        "Message sent once."
      )
    end
  end

  defp apply_event("records." <> direction, _, socket) when direction in ~w(previous next) do
    page = socket.assigns.data["record"]["list"]
    first = direction == "previous"

    rows = socket.assigns.other_page

    if page[direction],
      do:
        put_data(
          assign(socket,
            other_page: page["rows"],
            editing: nil,
            data: put_in(socket.assigns.data, ["record", "form"], @sample["record"]["form"])
          ),
          ["record", "list"],
          %{page | "rows" => rows, "previous" => !first, "next" => first},
          "Page changed."
        ),
      else: :error
  end

  defp apply_event("records.edit", %{"id" => id}, socket) do
    s = socket.assigns

    with %{} = row <- Enum.find(s.display["record"]["list"]["rows"], &(&1["id"] == id)) do
      fields = Map.get(s.records, id, %{"title" => row["title"]})
      form = edit_form(@sample["record"]["form"], fields)

      put_data(
        assign(socket, :editing, id),
        ["record", "form"],
        %{form | "label" => "Edit decision", "mode" => "update"},
        "Editing a decision."
      )
    end
  end

  defp apply_event("records." <> mode, %{"fields" => fields}, socket)
       when mode in ~w(create update) and is_map(fields) do
    s = socket.assigns
    form = s.data["record"]["form"]

    with ^mode <- form["mode"],
         true <- Enum.sort(Map.keys(fields)) == ~w(due_date status title),
         %{"title" => title, "due_date" => date, "status" => status}
         when is_binary(title) and byte_size(title) <= 256 and is_binary(date) and
                status in ["open", "decided"] <- fields do
      if String.trim(title) == "" or (date != "" and !match?({:ok, _}, Date.from_iso8601(date))) do
        put_data(
          socket,
          ["record", "form"],
          edit_form(form, fields),
          "Check the title and due date."
        )
      else
        id = s.editing || "created-#{s.revision}"
        row = %{"id" => id, "title" => title, "detail" => status}

        data =
          update_in(s.data, ["record", "list", "rows"], fn rows ->
            Enum.take([row | Enum.reject(rows, &(&1["id"] == id))], 50)
          end)

        put_data(
          assign(socket, data: data, records: Map.put(s.records, id, fields), editing: nil),
          ["record", "form"],
          @sample["record"]["form"],
          "Record saved in this preview."
        )
      end
    end
  end

  defp apply_event("inference." <> operation, values, socket) do
    data = socket.assigns.data["inference"]["selector"]
    sources = BlockSet.sources(data)
    source = Enum.find(sources, &(&1.id == values["source_id"]))

    cond do
      operation == "change" and source != nil and source.models != [] ->
        model = Enum.find(source.models, &(&1.id == values["model_id"])) || hd(source.models)

        put_data(
          assign(socket, :probe, nil),
          ["inference", "selector"],
          %{data | "source_id" => source.id, "model_id" => model.id},
          "Draft changed."
        )

      operation in ["test", "save"] ->
        with {:ok, pick} <- Inference.selection(sources, values) do
          if operation == "save",
            do: {:ok, assign(socket, saved: pick.source_id, notice: "Saved locally.")},
            else:
              {:ok,
               assign(socket,
                 probe: %{id: to_string(socket.assigns.revision), source: pick.source_id},
                 notice: "Test started. Choose a local result."
               )}
        end

      true ->
        :error
    end
  end

  defp apply_event(_, _, _), do: :error

  defp edit_form(form, values),
    do:
      Map.update!(form, "fields", fn fields ->
        Enum.map(fields, fn f -> Map.put(f, "value", Map.get(values, f["key"], f["value"])) end)
      end)

  defp put_data(socket, path, value, notice),
    do: {:ok, assign(socket, data: put_in(socket.assigns.data, path, value), notice: notice)}

  def panels(assigns) do
    ~H"""
    <div :if={@compare} class="lab-compare">
      <section id="blocks-manual" class="lab-panel" aria-label="HEEx">
        <p class="lab-kicker">HEEx</p>
        <ManualBlocks.panel
          data={@display}
          name={@definition.name}
          group={@manual_group}
          heading={@definition.nodes["heading"] && @definition.nodes["heading"].props["text"]}
          text={@definition.nodes["text"] && @definition.nodes["text"].props["text"]}
          room={@room}
          revision={@revision}
          denied={@denied}
        />
      </section>
      <section id="blocks-spark" class="lab-panel" aria-label="Spark DSL">
        <p class="lab-kicker">Spark DSL</p>
        <Jido.UI.LiveView.surface surface={@views["spark-" <> @room]} components={BlockSet} />
      </section>
      <section id="blocks-json" class="lab-panel" aria-label="JSON">
        <p class="lab-kicker">JSON</p>
        <Jido.UI.LiveView.surface surface={@views[@room]} components={BlockSet} />
      </section>
    </div>
    <Jido.UI.LiveView.surface :if={!@compare} surface={@views[@room]} components={BlockSet} />
    <div :if={@probe} class="jidoka-toolbar" role="group" aria-label="Local test result">
      <Button.button
        variant="secondary"
        phx-click="finish"
        phx-value-request={@probe.id}
        phx-value-result="ok"
      >Pass test</Button.button>
      <Button.button
        variant="secondary"
        phx-click="finish"
        phx-value-request={@probe.id}
        phx-value-result="error"
      >Fail test</Button.button>
    </div>
    """
  end
end
