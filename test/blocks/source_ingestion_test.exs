defmodule Jidoka.UI.SourceIngestionTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  alias Jidoka.UI.{Sources, Upload}
  alias Phoenix.LiveView.{Socket, UploadEntry}
  import Phoenix.LiveViewTest, only: [render_component: 2, rendered_to_string: 1]

  @source %{id: "manual", label: "Manual", kind: "Text", path: "/guide.md"}
  @nodes [%{label: "Files", value: "files", children: [%{label: "Manual", value: "manual"}]}]

  test "desktop and mobile source details have different IDs for the same selection" do
    assigns = %{source: @source, nodes: @nodes}

    html =
      rendered_to_string(~H"""
      <Sources.browser
        :let={prefix}
        id="files"
        nodes={@nodes}
        source={@source}
        on_select="inspect"
        on_drawer_change="drawer"
      >
        <p id={prefix <> "-evidence"}>Review source</p>
      </Sources.browser>
      """)

    assert html =~ ~s(id="files-inline-evidence")
    assert html =~ ~s(id="files-mobile-evidence")
    assert html =~ ~s(aria-selected="true")
    assert html =~ "/guide.md"
    assert html =~ ~s(phx-hook="Splitter")
    assert html =~ ~s(phx-hook="ScrollArea")
    ids = Regex.scan(~r/\sid="([^"]+)"/, html, capture: :all_but_first)
    assert ids == Enum.uniq(ids)
  end

  test "retry uses the selected source ID and is absent during loading and empty states" do
    opts = [
      id: "files",
      nodes: @nodes,
      source: @source,
      on_select: "inspect",
      on_retry: "retry",
      target: "#host"
    ]

    error = render_component(&Sources.browser/1, [state: "error"] ++ opts)
    assert error =~ "Could not load source evidence"
    assert error =~ ~s(phx-value-id="manual")
    assert error =~ ~s(phx-click="retry")
    assert error =~ ~s(phx-target="#host")

    loading = render_component(&Sources.browser/1, [state: "loading"] ++ opts)
    assert loading =~ "Loading source evidence"
    refute loading =~ "Retry source"

    empty = render_component(&Sources.browser/1, Keyword.merge(opts, nodes: [], source: nil))
    assert empty =~ "No matching sources"
    assert empty =~ "No source selected"
    refute empty =~ "Retry source"
  end

  test "an upload shows per-file errors and sends the upload name and entry reference on cancel" do
    socket = Phoenix.LiveView.allow_upload(%Socket{}, :docs, accept: :any, max_entries: 3)
    upload = socket.assigns.uploads.docs

    valid = %UploadEntry{
      ref: "ok",
      valid?: true,
      client_name: "notes.txt",
      client_size: 512,
      progress: 45
    }

    rejected = %UploadEntry{ref: "bad", client_name: "a<b>.txt", client_size: 2048}
    upload = %{upload | entries: [valid, rejected], errors: [{"bad", :too_large}]}
    opts = [id: "upload", upload: upload, on_cancel: "cancel", target: "#host"]
    html = render_component(&Upload.queue/1, opts)
    assert html =~ ~s(phx-drop-target="#{upload.ref}")
    assert html =~ "512 bytes"
    assert html =~ "2.0 KB"
    assert html =~ "The file exceeds the size limit."
    assert html =~ ~s(aria-label="Cancel a&lt;b&gt;.txt")
    assert html =~ ~s(phx-value-upload="docs")
    assert html =~ ~s(phx-value-ref="bad")
    assert html =~ ~s(phx-click="cancel")
    assert html =~ ~s(phx-target="#host")
    disabled = render_component(&Upload.queue/1, [disabled: true] ++ opts)
    refute disabled =~ "phx-drop-target"
    refute disabled =~ "Drop files here"
  end

  test "only partial ingestion offers a retry and only active runs show progress" do
    opts = [id: "run", processed: 2, total: 3, on_retry: "retry", source_href: "/files"]

    for state <- ~w(queued processing complete partial) do
      failed = if state == "partial", do: ["manual.md"], else: []
      html = render_component(&Upload.ingestion_run/1, [state: state, failed: failed] ++ opts)
      assert html =~ ~s(role="status")
      assert html =~ ~s(href="/files")
      assert html =~ ~s(phx-click="retry") == (state == "partial")
      assert html =~ "manual.md" == (state == "partial")
      assert html =~ ~s(id="run-progress") == state in ["queued", "processing"]
    end
  end
end
