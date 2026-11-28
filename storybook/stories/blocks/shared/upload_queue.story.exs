defmodule JidokaUIStorybook.Shared.UploadQueueStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Pass the host's LiveView upload and handle its cancel event."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     allow_upload(socket, :sample_files,
       accept: ~w(.txt .md),
       auto_upload: true,
       max_entries: 2,
       max_file_size: 65_536
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("select", _, socket), do: {:noreply, socket}

  def handle_event("cancel", %{"upload" => "sample_files", "ref" => ref}, socket) do
    if Enum.any?(socket.assigns.uploads.sample_files.entries, &(&1.ref == ref)),
      do: {:noreply, cancel_upload(socket, :sample_files, ref)},
      else: {:noreply, socket}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview">
      <form id="example-upload-form" phx-change="select" phx-submit="select">
        <UI.Upload.queue
          id="example-upload-queue"
          upload={@uploads.sample_files}
          label="Choose sample files"
          description="Choose up to two .txt or .md files. The limit is 64 KB per file."
          on_cancel="cancel"
        />
      </form>
    </div>
    """
  end
end
