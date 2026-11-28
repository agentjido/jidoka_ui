defmodule JidokaUIStorybook.RecordEditorStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.{Dialog, Drawer}
  alias Phoenix.LiveView.JS

  @variants [
    {"Basic", "basic"},
    {"Profile", "profile"},
    {"Metadata", "metadata"},
    {"Event", "event"}
  ]
  @placements [{"Page", "page"}, {"Drawer", "drawer"}, {"Dialog", "dialog"}]
  @blank %{
    "title" => "",
    "summary" => "",
    "status" => "draft",
    "email" => "",
    "role" => "reviewer",
    "source_url" => "",
    "label" => "",
    "date" => "",
    "time" => "",
    "zone" => "Etc/UTC",
    "notes" => ""
  }
  @samples %{
    "basic" => %{"title" => "Release checklist", "summary" => "Prepare the next release review."},
    "profile" => %{"title" => "Sam Lee", "email" => "sam@example.test"},
    "metadata" => %{
      "title" => "Build report",
      "source_url" => "https://example.test/build-report",
      "label" => "Release"
    },
    "event" => %{"title" => "Review handoff", "date" => "2026-12-04", "time" => "10:30"}
  }

  def doc, do: "Create or edit sample records with the same form in a page, drawer, or dialog."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    records =
      Map.new(@samples, fn {variant, params} ->
        {variant,
         %{
           reference: "DEMO-" <> String.upcase(variant),
           values: Map.merge(@blank, params),
           file: nil
         }}
      end)

    socket =
      socket
      |> assign(
        records: records,
        variant: "basic",
        placement: "page",
        operation: nil,
        version: 0,
        pending: nil,
        transition: nil,
        fail_next: false,
        report: nil,
        inline_value: "Release operations",
        inline_editing: false,
        inline_form: to_form(%{"value" => "Release operations"}, as: :inline),
        inline_return: 0
      )
      |> allow_upload(:evidence, accept: [".txt"], max_entries: 1, max_file_size: 65_536)
      |> begin_edit("edit")

    {:ok, socket}
  end

  @impl Phoenix.LiveView
  def handle_event("record-variant", %{"variant" => variant}, socket)
      when variant in ~w(basic profile metadata event),
      do: {:noreply, request_change(socket, {:variant, variant})}

  def handle_event("record-placement", %{"placement" => placement}, socket)
      when placement in ~w(page drawer dialog),
      do: {:noreply, change_placement(socket, placement)}

  def handle_event("record-open", %{"operation" => operation}, socket)
      when operation in ~w(create edit read),
      do: {:noreply, request_change(socket, {:open, operation})}

  def handle_event("record-change", %{"record" => fields}, %{assigns: %{pending: nil}} = socket)
      when is_map(fields) do
    values = merge_draft(socket.assigns.draft, fields)
    {:noreply, assign(socket, draft: values, form: build_form(values))}
  end

  def handle_event("record-save", %{"record" => fields}, socket) when is_map(fields) do
    case socket.assigns do
      %{operation: operation, transition: nil, pending: nil}
      when operation in ["create", "edit"] ->
        {:noreply, save_record(socket, fields)}

      _ ->
        {:noreply, socket}
    end
  end

  def handle_event("record-cancel", _, socket), do: {:noreply, request_change(socket, :close)}

  def handle_event("record-surface", %{"open" => false}, socket),
    do: {:noreply, request_change(socket, :close)}

  def handle_event("record-discard-dismiss", %{"open" => false}, socket),
    do: {:noreply, assign(socket, :transition, nil)}

  def handle_event("record-discard", _, %{assigns: %{transition: transition}} = socket)
      when not is_nil(transition),
      do: {:noreply, perform_change(socket, transition)}

  def handle_event("record-fail", _, socket), do: {:noreply, assign(socket, :fail_next, true)}

  def handle_event("record-remove-file", %{"ref" => ref}, socket),
    do: {:noreply, cancel_upload(socket, :evidence, ref)}

  def handle_event("inline-edit", _, socket) do
    form = to_form(%{"value" => socket.assigns.inline_value}, as: :inline)
    {:noreply, assign(socket, inline_editing: true, inline_form: form)}
  end

  def handle_event("inline-cancel", _, socket), do: {:noreply, close_inline(socket)}

  def handle_event("inline-save", %{"inline" => %{"value" => text}}, socket)
      when is_binary(text) do
    case String.trim(text) do
      "" ->
        {:noreply,
         assign(
           socket,
           :inline_form,
           to_form(%{"value" => text},
             as: :inline,
             action: :validate,
             errors: [value: {"Enter a preview label.", []}]
           )
         )}

      value ->
        {:noreply, socket |> assign(:inline_value, value) |> close_inline()}
    end
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def handle_info({:record_saved, request}, %{assigns: %{pending: request}} = socket) do
    if socket.assigns.fail_next do
      {:noreply,
       assign(socket,
         pending: nil,
         fail_next: false,
         report: {:error, "The sample save failed. Try again."}
       )}
    else
      {:noreply, finish_save(socket)}
    end
  end

  def handle_info({:record_saved, _}, socket), do: {:noreply, socket}

  defp build_form(values, errors \\ []) do
    to_form(values, as: :record, errors: errors, action: if(errors != [], do: :validate))
  end

  defp merge_draft(draft, fields) do
    Enum.reduce(fields, draft, fn {key, value}, current ->
      if key in Map.keys(@blank) && is_binary(value),
        do: Map.put(current, key, value),
        else: current
    end)
  end

  defp begin_edit(socket, operation) do
    record = socket.assigns.records[socket.assigns.variant]
    values = if operation == "create", do: @blank, else: record.values

    socket
    |> clear_uploads()
    |> assign(
      operation: operation,
      draft: values,
      baseline: values,
      form: build_form(values),
      transition: nil,
      report: nil
    )
    |> update(:version, &(&1 + 1))
  end

  defp change_placement(%{assigns: %{pending: nil}} = socket, placement),
    do: assign(socket, :placement, placement)

  defp change_placement(socket, _), do: socket

  defp request_change(%{assigns: %{pending: nil}} = socket, transition) do
    if dirty?(socket),
      do: assign(socket, :transition, transition),
      else: perform_change(socket, transition)
  end

  defp request_change(socket, _), do: socket

  defp dirty?(%{assigns: %{operation: operation}} = socket)
       when operation in ["create", "edit"] do
    socket.assigns.draft != socket.assigns.baseline ||
      socket.assigns.uploads.evidence.entries != []
  end

  defp dirty?(_socket), do: false

  defp perform_change(socket, :close) do
    socket
    |> clear_uploads()
    |> assign(operation: nil, transition: nil, report: nil)
  end

  defp perform_change(socket, {:open, operation}), do: begin_edit(socket, operation)

  defp perform_change(%{assigns: %{operation: nil}} = socket, {:variant, variant}),
    do: assign(socket, variant: variant, transition: nil, report: nil)

  defp perform_change(socket, {:variant, variant}) do
    socket
    |> assign(:variant, variant)
    |> begin_edit(socket.assigns.operation)
  end

  defp clear_uploads(socket) do
    Enum.reduce(socket.assigns.uploads.evidence.entries, socket, fn entry, current ->
      cancel_upload(current, :evidence, entry.ref)
    end)
  end

  defp save_record(socket, fields) do
    values = merge_draft(socket.assigns.draft, fields)
    errors = validate(values, socket.assigns.variant)
    socket = assign(socket, draft: values, form: build_form(values, errors), report: nil)

    if errors == [] && upload_errors(socket.assigns.uploads.evidence) == [] do
      request = make_ref()
      Process.send_after(self(), {:record_saved, request}, 650)
      assign(socket, :pending, request)
    else
      assign(socket, :report, {:error, "Check the record details."})
    end
  end

  defp validate(values, variant) do
    required_fields =
      case variant do
        "profile" -> [title: "Enter a display name.", email: "Enter an email address."]
        "event" -> [title: "Enter an event name.", date: "Enter a date.", time: "Enter a time."]
        _ -> [title: "Enter a name."]
      end

    for {key, error} <- required_fields,
        String.trim(values[Atom.to_string(key)]) == "",
        do: {key, {error, []}}
  end

  defp finish_save(socket) do
    %{variant: variant, draft: values, records: records, operation: operation} = socket.assigns

    file =
      consume_uploaded_entries(socket, :evidence, fn _metadata, entry ->
        {:ok, entry.client_name}
      end)

    previous = records[variant]

    record = %{
      reference:
        if(operation == "create",
          do: "SAMPLE-#{socket.assigns.version}",
          else: previous.reference
        ),
      values: values,
      file: List.first(file) || if(operation == "edit", do: previous.file)
    }

    socket
    |> assign(
      records: Map.put(records, variant, record),
      operation: nil,
      pending: nil,
      report:
        {:ok,
         if(operation == "create", do: "Sample record created.", else: "Sample record updated.")}
    )
  end

  defp close_inline(socket) do
    socket |> assign(:inline_editing, false) |> update(:inline_return, &(&1 + 1))
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns =
      assign(assigns,
        variants: @variants,
        placements: @placements,
        current: assigns.records[assigns.variant],
        active: assigns.operation != nil && assigns.transition == nil
      )

    ~H"""
    <section id="record-editor-example" class="jidoka-preview jidoka-stack">
      <UI.Layout.page_header
        title="Record editor"
        description="Use the same fields for a page, drawer, or dialog."
      />
      <UI.Layout.toolbar>
        <form id="record-variant-form" phx-change="record-variant">
          <UI.Field.input
            id="example-record-variant"
            type="select"
            name="variant"
            label="Record type"
            value={@variant}
            options={@variants}
            disabled={@pending != nil}
          />
        </form>
        <form id="record-placement-form" phx-change="record-placement">
          <UI.Field.input
            id="example-record-placement"
            type="select"
            name="placement"
            label="Editor placement"
            value={@placement}
            options={@placements}
            disabled={@pending != nil}
          />
        </form>
        <UI.Button.button
          :for={
            {label, operation} <- [
              {"New record", "create"},
              {"Edit record", "edit"},
              {"View record", "read"}
            ]
          }
          id={"record-open-#{operation}"}
          type="button"
          variant="secondary"
          phx-click="record-open"
          phx-value-operation={operation}
          disabled={@pending != nil}
        >{label}</UI.Button.button>
        <UI.Button.button
          type="button"
          variant="quiet"
          phx-click="record-fail"
          disabled={@pending != nil || @fail_next}
        >Fail next save</UI.Button.button>
      </UI.Layout.toolbar>

      <UI.Feedback.alert
        :if={match?({:ok, _}, @report)}
        id="record-editor-success"
        tone="success"
      >
        {elem(@report, 1)}
      </UI.Feedback.alert>

      <UI.Layout.split rail_label="Record preview">
        <UI.Layout.panel :if={@operation && @placement == "page"} title={editor_title(@operation)}>
          <.editor
            id={"page-record-editor-#{@version}"}
            form={@form}
            operation={@operation}
            variant={@variant}
            reference={@current.reference}
            pending={@pending != nil}
            report={@report}
            evidence={@uploads.evidence}
          />
        </UI.Layout.panel>
        <UI.Layout.panel :if={!@operation} title="Saved record">
          <UI.Data.facts>
            <:item label="Name">{@current.values["title"]}</:item>
            <:item label="Reference">{@current.reference}</:item>
            <:item :if={@current.file} label="Attachment">{@current.file}</:item>
          </UI.Data.facts>
        </UI.Layout.panel>
        <:rail>
          <UI.Layout.panel title="Preview" surface="well">
            <div class="jidoka-stack">
              <UI.Data.facts>
                <:item label="Name">{preview_title(@operation, @draft, @current)}</:item>
                <:item label="State">{preview_state(@operation, @draft, @current)}</:item>
                <:item :if={@current.file} label="Saved attachment">{@current.file}</:item>
              </UI.Data.facts>
              <UI.RecordEditor.inline
                id="record-preview-label"
                label="Preview label"
                value={@inline_value}
                form={@inline_form}
                editing={@inline_editing}
                on_edit="inline-edit"
                on_submit="inline-save"
                on_cancel="inline-cancel"
              />
              <span
                :if={@inline_return > 0 && !@inline_editing}
                id={"inline-return-#{@inline_return}"}
                phx-mounted={JS.focus(to: "#record-preview-label-edit")}
                hidden
              />
            </div>
          </UI.Layout.panel>
        </:rail>
      </UI.Layout.split>

      <Drawer.drawer
        id="record-editor-drawer"
        open={@active && @placement == "drawer"}
        on_open_change="record-surface"
        dismissible={false}
        swipe={false}
      >
        <:title>{editor_title(@operation)}</:title>
        <.editor
          :if={@operation && @placement == "drawer"}
          id={"drawer-record-editor-#{@version}"}
          form={@form}
          operation={@operation}
          variant={@variant}
          reference={@current.reference}
          pending={@pending != nil}
          report={@report}
          evidence={@uploads.evidence}
        />
      </Drawer.drawer>

      <Dialog.dialog
        id="record-editor-dialog"
        open={@active && @placement == "dialog"}
        on_open_change="record-surface"
        initial_focus="[data-record-editor-title]"
        dismissible={false}
        class="jidoka-chat-panel"
        data-side="center"
      >
        <:title>{editor_title(@operation)}</:title>
        <.editor
          :if={@operation && @placement == "dialog"}
          id={"dialog-record-editor-#{@version}"}
          form={@form}
          operation={@operation}
          variant={@variant}
          reference={@current.reference}
          pending={@pending != nil}
          report={@report}
          evidence={@uploads.evidence}
        />
      </Dialog.dialog>

      <UI.Review.confirmation_dialog
        id="discard-record-edits"
        title="Discard changes?"
        description="The draft and its attachment will be cleared."
        open={@transition != nil}
        on_open_change="record-discard-dismiss"
      >
        <:actions>
          <UI.Button.button type="button" variant="secondary" data-close>Keep editing</UI.Button.button>
          <UI.Button.button type="button" variant="danger" phx-click="record-discard">
            Discard changes
          </UI.Button.button>
        </:actions>
      </UI.Review.confirmation_dialog>
    </section>
    """
  end

  attr :id, :string, required: true
  attr :form, Phoenix.HTML.Form, required: true
  attr :operation, :string, required: true
  attr :variant, :string, required: true
  attr :reference, :string, required: true
  attr :pending, :boolean, required: true
  attr :evidence, :any, required: true
  attr :report, :any, default: nil

  defp editor(assigns) do
    ~H"""
    <UI.RecordEditor.record_form
      id={@id}
      form={@form}
      variant={@variant}
      reference={if @operation != "create", do: @reference}
      pending={@pending}
      read_only={@operation == "read"}
      save_label={if @operation == "create", do: "Create record", else: "Save record"}
      on_change={if @operation != "read", do: "record-change"}
      on_submit={if @operation != "read", do: "record-save"}
      on_cancel="record-cancel"
    >
      <:feedback :if={match?({:error, _}, @report)}>
        <UI.Feedback.alert id={@id <> "-error"} tone="danger">{elem(@report, 1)}</UI.Feedback.alert>
      </:feedback>
      <:attachment :if={@operation != "read"}>
        <UI.Content.file_input
          id={@id <> "-attachment"}
          label="Evidence file"
          upload={@evidence}
          description="Choose a .txt file up to 64 KB."
          errors={Enum.map(upload_errors(@evidence), &upload_error/1)}
        />
        <div :for={entry <- @evidence.entries} class="jidoka-toolbar">
          <span>{entry.client_name}</span>
          <p :for={error <- upload_errors(@evidence, entry)} class="jidoka-field__errors">
            {upload_error(error)}
          </p>
          <UI.Button.button
            type="button"
            variant="quiet"
            phx-click="record-remove-file"
            phx-value-ref={entry.ref}
          >Remove file</UI.Button.button>
        </div>
      </:attachment>
    </UI.RecordEditor.record_form>
    """
  end

  defp preview_title(nil, _draft, current), do: current.values["title"]
  defp preview_title(_operation, %{"title" => ""}, _current), do: "Untitled record"
  defp preview_title(_operation, draft, _current), do: draft["title"]

  defp preview_state(nil, _draft, current), do: state_label(current.values["status"])
  defp preview_state(_operation, draft, _current), do: state_label(draft["status"])

  defp state_label("ready"), do: "Ready"
  defp state_label("on_hold"), do: "On hold"
  defp state_label(_), do: "Draft"

  defp editor_title("create"), do: "Create record"
  defp editor_title("read"), do: "View record"
  defp editor_title(_), do: "Edit record"

  defp upload_error(:too_large), do: "This file is larger than 64 KB."
  defp upload_error(:not_accepted), do: "Choose a .txt file."
  defp upload_error(:too_many_files), do: "Choose one file."
  defp upload_error(_), do: "This file could not be used."
end
