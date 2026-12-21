defmodule Jidoka.UI.ReviewTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  alias Jidoka.UI.{Activity, Review}
  import Phoenix.LiveViewTest, only: [render_component: 2, rendered_to_string: 1]

  @action %{
    id: "deploy",
    revision: 5,
    target: "Preview",
    permission: "Publish",
    effect: "Update preview"
  }
  @at ~U[2026-07-10 13:05:01Z]

  test "an open confirmation submits the reviewed identity and revision after a host update" do
    reviewed = %{@action | id: "build", revision: 4, target: "Sandbox"}
    html = panel(open: true, reviewed: reviewed)

    assert html =~ "Current revision 5"
    assert html =~ "Reviewed revision 4"
    assert html =~ "Preview"
    assert html =~ "Sandbox"
    assert html =~ ~s(phx-value-id="build")
    assert html =~ ~s(phx-value-revision="4")
    refute html =~ ~s(phx-value-revision="5")
    assert html =~ ~s(phx-target="#approvals")
  end

  test "confirmation requires an open dialog with a captured scope" do
    for opts <- [[open: false, reviewed: @action], [open: true, reviewed: nil]] do
      html = panel(opts)
      assert html =~ ~r/<button(?=[^>]*phx-click="approve")(?=[^>]*\bdisabled\b)/
    end

    refute panel(open: true, reviewed: @action) =~
             ~r/<button(?=[^>]*phx-click="approve")(?=[^>]*\bdisabled\b)/
  end

  test "file and diff previews escape markup and link to the supplied revision" do
    artifact = %{
      name: "report.md",
      type: "Markdown",
      size: "3 KB",
      text: "<script>preview</script>",
      href: "/files/7",
      revision: 7,
      comparison: %{label: "Changes", text: "+<b>draft</b>"}
    }

    html = render_component(&Review.artifact_inspector/1, id: "report", artifact: artifact)
    assert html =~ ~s(href="/files/7")
    assert html =~ "Revision 7"
    assert html =~ ~s(aria-labelledby="report-revision-diff-caption")
    assert html =~ "&lt;script&gt;preview"
    assert html =~ "+&lt;b&gt;draft"
    refute html =~ "<script>"
  end

  test "a file preview cannot leak into an error, loading or empty state" do
    for {state, label} <- [
          {"error", "Artifact unavailable"},
          {"loading", "Loading artifact"},
          {"ready", "No artifact selected"}
        ] do
      artifact = if state != "ready", do: %{name: "report.txt", text: "old contents"}

      html =
        render_component(&Review.artifact_inspector/1,
          id: "report",
          state: state,
          artifact: artifact
        )

      assert html =~ label
      refute html =~ "old contents"
    end
  end

  test "a run summary identifies the run, tool, timing and duration separately" do
    assigns = %{at: @at}

    html =
      rendered_to_string(~H"""
      <Review.run_summary id="review" title="Review" run_id="run-42" state="complete" started_at={@at}>
        <Review.tool_call_row id="read" tool="read_file" state="complete" at={@at} duration="8 ms" />
      </Review.run_summary>
      """)

    assert html =~ "run-42"
    assert html =~ "read_file"
    assert html =~ "8 ms"
    assert html =~ ~s(id="review-started")
    assert html =~ ~s(id="read-time")
  end

  test "the log limits the visible range before matching and copying" do
    rows =
      for {text, i} <- Enum.with_index(["Old error", "OK", "ERROR: <job>"]),
          do: %{id: i, text: text, at: @at}

    html = log(rows: rows, max_rows: 2, query: " error ", following: true)
    assert html =~ ~s(id="log-line-2")
    refute html =~ ~s(id="log-line-1")
    refute html =~ "Old error"
    assert html =~ "&lt;job&gt;"
    refute html =~ "<job>"
    assert html =~ ~s(phx-value-following="false")
    assert html =~ ~s(phx-hook="JidokaLogViewport")
    assert html =~ "Copy visible lines"
  end

  test "an empty log distinguishes filtering, loading and failure" do
    assert log([]) =~ "No log lines yet"
    assert log(query: "text") =~ "No matching log lines"
    assert log(state: "loading") =~ "Loading run log"
    assert log(state: "error") =~ "Run log unavailable"
    refute log([]) =~ "Copy visible lines"
  end

  test "the current stage and the agent status remain readable without color" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Activity.run_summary
        id="task"
        title="Import"
        status="running"
        value={1}
        max={2}
        progress_label="Steps"
      >
        <Activity.stage_progress>
          <:stage label="Collect" state="complete" />
          <:stage label="Check" state="running" current />
        </Activity.stage_progress>
        <Activity.agent_status_row name="Worker" initials="W" state="running" status="Checking data" />
      </Activity.run_summary>
      """)

    assert html =~ ~s(id="task-progress")
    assert length(Regex.scan(~r/aria-current="step"/, html)) == 1
    assert html =~ "Worker"
    assert html =~ "Checking data"
  end

  defp panel(opts) do
    defaults = [
      id: "confirm",
      dialog_title: "Publish?",
      action: @action,
      on_open_change: "toggle",
      on_confirm: "approve",
      target: "#approvals"
    ]

    render_component(&Review.approval_panel/1, Keyword.merge(defaults, opts))
  end

  defp log(opts) do
    render_component(
      &Activity.log_viewer/1,
      Keyword.merge([id: "log", rows: [], on_follow_change: "follow"], opts)
    )
  end
end
