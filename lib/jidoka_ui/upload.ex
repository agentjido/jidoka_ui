defmodule Jidoka.UI.Upload do
  @moduledoc "File selection and ingestion status for host-owned uploads."
  use Phoenix.Component

  alias Jidoka.UI.{Button, Content, Data, Feedback, Layout, Navigation}

  @doc """
  Renders the file picker and queue for a Phoenix LiveView upload. Place it
  inside the host's upload form. Cancel sends the entry ref and the configured
  upload name. Set `drop?` to false for a compact picker.
  """
  attr(:id, :string, required: true)
  attr(:upload, Phoenix.LiveView.UploadConfig, required: true)
  attr(:label, :string, default: "Choose files")
  attr(:description, :string, default: nil)

  attr(:on_cancel, :string,
    required: true,
    doc: "Requests cancellation with the `upload` name and entry `ref`."
  )

  attr(:target, :any, default: nil)
  attr(:drop?, :boolean, default: true)
  attr(:disabled, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec queue(map()) :: Phoenix.LiveView.Rendered.t()
  def queue(assigns) do
    ~H"""
    <div id={@id} class={["jidoka-upload-queue jidoka-stack", @class]} {@rest}>
      <div
        class={["jidoka-stack", @drop? && "jidoka-upload-drop"]}
        phx-drop-target={if @drop? && !@disabled, do: @upload.ref}
      >
        <p :if={@drop? && !@disabled}>Drop files here or use the picker.</p>
        <Content.file_input
          id={@id <> "-file"}
          label={@label}
          upload={@upload}
          description={@description}
          errors={Enum.map(upload_errors(@upload), &error_text/1)}
          disabled={@disabled}
        />
      </div>
      <Content.attachments :if={@upload.entries != []} label="Selected files">
        <:item
          :for={entry <- @upload.entries}
          name={entry.client_name}
          detail={size_text(entry.client_size)}
        >
          <div class="jidoka-upload-entry">
            <Feedback.progress
              :if={entry.valid?}
              id={@id <> "-" <> entry.ref}
              label={"Upload " <> entry.client_name}
              value={entry.progress}
            />
            <p :for={error <- upload_errors(@upload, entry)} class="jidoka-field__errors">
              {error_text(error)}
            </p>
            <Button.button
              variant="quiet"
              aria-label={"Cancel " <> entry.client_name}
              phx-click={@on_cancel}
              phx-target={@target}
              phx-value-upload={to_string(@upload.name)}
              phx-value-ref={entry.ref}
              disabled={@disabled}
            >Cancel</Button.button>
          </div>
        </:item>
      </Content.attachments>
    </div>
    """
  end

  @doc "Shows the state of a host ingestion run and actions for recovery and inspection."
  attr(:id, :string, required: true)
  attr(:state, :string, values: ~w(queued processing complete partial), required: true)
  attr(:processed, :integer, required: true)
  attr(:total, :integer, required: true)
  attr(:failed, :list, default: [])

  attr(:on_retry, :string,
    default: nil,
    doc: "Event sent by Retry failed sources. It has no values."
  )

  attr(:source_href, :string, default: nil)
  attr(:target, :any, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec ingestion_run(map()) :: Phoenix.LiveView.Rendered.t()
  def ingestion_run(assigns) do
    {tone, status} =
      case assigns.state do
        "queued" -> {"ready", "Queued"}
        "processing" -> {"running", "Processing"}
        "complete" -> {"complete", "Complete"}
        "partial" -> {"warning", "Some sources need a retry"}
      end

    assigns = assign(assigns, tone: tone, status: status)

    ~H"""
    <Layout.panel id={@id} title="Ingestion run" class={@class} {@rest}>
      <div class="jidoka-stack">
        <div role="status" aria-atomic="true">
          <Feedback.status_indicator state={@tone} label={@status} />
        </div>
        <Feedback.progress
          :if={@state in ["queued", "processing"]}
          id={@id <> "-progress"}
          label="Source ingestion"
          value={@processed}
          max={@total}
          value_text={"#{@processed} of #{@total} sources processed"}
        />
        <Data.facts>
          <:item label="Processed">{@processed} of {@total}</:item>
          <:item label="Needs retry">{length(@failed)}</:item>
        </Data.facts>
        <ul :if={@failed != []} aria-label="Sources that need a retry">
          <li :for={name <- @failed}>{name}</li>
        </ul>
        <div :if={@source_href || (@state == "partial" && @on_retry)} class="jidoka-actions">
          <Navigation.link :if={@source_href} href={@source_href} variant="secondary">Open sources</Navigation.link>
          <Button.button
            :if={@state == "partial" && @on_retry}
            phx-click={@on_retry}
            phx-target={@target}
          >Retry failed sources</Button.button>
        </div>
      </div>
    </Layout.panel>
    """
  end

  defp error_text(:too_large), do: "The file exceeds the size limit."
  defp error_text(:not_accepted), do: "This file type is unavailable."
  defp error_text(:too_many_files), do: "Choose fewer files."
  defp error_text(_error), do: "The file could not upload. Choose the file again."

  defp size_text(bytes) when bytes < 1024, do: "#{bytes} bytes"
  defp size_text(bytes), do: "#{Float.round(bytes / 1024, 1)} KB"
end
