defmodule Jidoka.UI.RecordEditor do
  @moduledoc "Form bodies and inline edits for records owned by a Phoenix host."

  use Phoenix.Component

  alias Jidoka.UI.{Button, Field, Layout, Navigation}
  alias Phoenix.LiveView.JS

  @doc """
  Renders host-defined text, enum and date fields with inline errors.

  Pass string-keyed field maps with key, label, type, value, required,
  optional options and error. Leave on_submit unset for a read-only form.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:fields, :list, required: true)
  attr(:name, :string, default: "record")
  attr(:on_submit, :any, default: nil, doc: "Submit the fields under the form name.")

  @spec field_form(map()) :: Phoenix.LiveView.Rendered.t()
  def field_form(assigns) do
    ~H"""
    <form id={@id} class="jidoka-stack" phx-submit={@on_submit}>
      <Field.group label={@label} disabled={!@on_submit}>
        <Field.input
          :for={field <- @fields}
          id={"#{@id}-field-#{field["key"]}"}
          name={"#{@name}[#{field["key"]}]"}
          label={field["label"]}
          type={if field["type"] == "enum", do: "select", else: field["type"]}
          options={field["options"] || []}
          value={field["value"]}
          required={field["required"]}
          errors={List.wrap(field["error"])}
        />
      </Field.group>
      <Layout.toolbar>
        <Button.button type="submit" disabled={!@on_submit}>Save record</Button.button>
      </Layout.toolbar>
    </form>
    """
  end

  @doc """
  Renders a record editor with the same form contract in a page, drawer, or dialog.

  Pass a Phoenix form with title, summary, and status. The profile variant uses
  email and role. The metadata variant uses source_url and label. The event
  variant uses date, time, and zone. All variants accept advanced notes.
  For an existing record, pass its reference as display data. The host chooses
  the record and owns validation, uploads, persistence, and cancel behavior.
  """
  attr(:id, :string, required: true)
  attr(:form, Phoenix.HTML.Form, required: true)
  attr(:variant, :string, values: ~w(basic profile metadata event), default: "basic")
  attr(:reference, :string, default: nil)
  attr(:on_change, :any, default: nil, doc: "Form change event. It sends the form params.")
  attr(:on_submit, :any, default: nil, doc: "Form submit event. It sends the form params.")
  attr(:on_cancel, :any, default: nil, doc: "Event sent by Cancel or Close. It has no values.")
  attr(:pending, :boolean, default: false)
  attr(:read_only, :boolean, default: false)
  attr(:save_label, :string, default: "Save record")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:attachment, doc: "Optional file input with a host-owned upload or file policy.")
  slot(:feedback, doc: "Optional form-level feedback from the host.")

  @spec record_form(map()) :: Phoenix.LiveView.Rendered.t()
  def record_form(assigns) do
    title =
      case assigns.variant do
        "profile" -> "Display name"
        "metadata" -> "Resource name"
        "event" -> "Event name"
        "basic" -> "Record name"
      end

    assigns = assign(assigns, title: title, unavailable: assigns.read_only || assigns.pending)

    ~H"""
    <.form
      for={@form}
      id={@id}
      phx-change={@on_change}
      phx-submit={@on_submit}
      aria-busy={@pending && "true"}
      class={["jidoka-stack", @class]}
      {@rest}
    >
      {render_slot(@feedback)}
      <Field.group label="Details" disabled={@unavailable}>
        <Field.input
          :if={@reference}
          id={@id <> "-reference"}
          label="Reference"
          value={@reference}
          readonly
        />
        <Field.input
          id={@id <> "-title"}
          field={@form[:title]}
          label={@title}
          required
          maxlength="100"
          data-record-editor-title
        />
        <Field.input
          id={@id <> "-summary"}
          field={@form[:summary]}
          label="Summary"
          type="textarea"
          rows="3"
        />
        <Field.input
          id={@id <> "-status"}
          field={@form[:status]}
          label="State"
          type="select"
          options={[{"Draft", "draft"}, {"Ready", "ready"}, {"On hold", "on_hold"}]}
        />
      </Field.group>

      <Field.group :if={@variant == "profile"} label="Profile" disabled={@unavailable}>
        <Field.input
          id={@id <> "-email"}
          field={@form[:email]}
          label="Email address"
          type="email"
          autocomplete="email"
          required
        />
        <Field.input
          id={@id <> "-role"}
          field={@form[:role]}
          type="select"
          label="Role"
          options={[{"Reviewer", "reviewer"}, {"Operator", "operator"}, {"Observer", "observer"}]}
        />
      </Field.group>

      <Field.group :if={@variant == "metadata"} label="Resource metadata" disabled={@unavailable}>
        <Field.input id={@id <> "-url"} field={@form[:source_url]} label="Source URL" type="url" />
        <Field.input id={@id <> "-label"} field={@form[:label]} label="Label" maxlength="60" />
      </Field.group>

      <Field.group :if={@variant == "event"} label="Schedule" disabled={@unavailable}>
        <Field.input id={@id <> "-date"} field={@form[:date]} label="Date" type="date" required />
        <Field.input id={@id <> "-time"} field={@form[:time]} label="Time" type="time" required />
        <Field.input
          id={@id <> "-zone"}
          field={@form[:zone]}
          label="Time zone"
          type="select"
          options={[{"UTC", "Etc/UTC"}, {"America/Chicago", "America/Chicago"}]}
        />
      </Field.group>

      <Navigation.disclosure id={@id <> "-advanced"} phx-mounted={JS.ignore_attributes("open")}>
        <:summary>Advanced details</:summary>
        <Field.group label="Notes and evidence" disabled={@unavailable}>
          <Field.input
            id={@id <> "-notes"}
            field={@form[:notes]}
            label="Internal notes"
            type="textarea"
            rows="3"
          />
          {render_slot(@attachment)}
        </Field.group>
      </Navigation.disclosure>

      <div class="jidoka-actions">
        <Button.button
          :if={@on_cancel}
          type="button"
          variant="secondary"
          phx-click={@on_cancel}
          disabled={@pending}
        >{if @read_only, do: "Close", else: "Cancel"}</Button.button>
        <Button.button :if={!@read_only} type="submit" loading={@pending} disabled={@pending}>
          {if @pending, do: "Saving…", else: @save_label}
        </Button.button>
      </div>
    </.form>
    """
  end

  @doc "Shows a host-owned editable value. The host handles the edit, submit, and cancel events."
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:value, :string, default: nil)
  attr(:form, Phoenix.HTML.Form, required: true, doc: "A form with a value field.")
  attr(:editing, :boolean, default: false)
  attr(:on_edit, :any, required: true, doc: "Requests edit mode. Sends no form fields.")
  attr(:on_submit, :any, required: true, doc: "Form submit event. It sends the form params.")
  attr(:on_cancel, :any, required: true, doc: "Event sent by Cancel or Close. It has no values.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec inline(map()) :: Phoenix.LiveView.Rendered.t()
  def inline(assigns) do
    ~H"""
    <div id={@id} class={["jidoka-stack", @class]} {@rest}>
      <div :if={!@editing} class="jidoka-toolbar">
        <span>{@label}: {@value || "No value"}</span>
        <Button.button
          id={@id <> "-edit"}
          type="button"
          variant="quiet"
          phx-click={@on_edit}
          aria-label={"Edit #{@label}"}
        >Edit</Button.button>
      </div>
      <.form
        :if={@editing}
        for={@form}
        id={@id <> "-form"}
        phx-submit={@on_submit}
        class="jidoka-toolbar"
        phx-mounted={JS.focus(to: "##{@id}-value")}
      >
        <Field.input id={@id <> "-value"} field={@form[:value]} label={@label} />
        <Button.button type="submit" variant="secondary">Save</Button.button>
        <Button.button type="button" variant="quiet" phx-click={@on_cancel}>Cancel</Button.button>
      </.form>
    </div>
    """
  end
end
