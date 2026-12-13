defmodule JidokaUIStorybook.ReleaseReviewStory do
  use PhoenixStorybook.Story, :example
  alias Jidoka.UI

  def doc, do: "Review a release change with its timeline, run and evidence."

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, following: true)}

  @impl Phoenix.LiveView
  def handle_event("follow", %{"following" => following}, socket),
    do: {:noreply, assign(socket, following: following == "true")}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <UI.Layout.container>
      <UI.Layout.panel title="Release review" class="jidoka-stack">
        <UI.Review.revision_summary id="revision" revision={3} description="Update the release notes" />
        <UI.Review.diff_viewer id="diff" label="Release notes" text="-Draft\n+Ready for review" />
        <UI.Activity.timeline_break label="Yesterday" />
        <UI.Review.run_summary
          id="run"
          run_id="release-42"
          title="Publish checklist"
          state="complete"
        />
        <UI.Review.tool_call_row
          id="verify"
          tool="verify_checklist"
          at={~U[2026-12-12 10:42:00Z]}
          duration="84 ms"
          state="complete"
        />
        <UI.Activity.log_viewer
          id="logs"
          following={@following}
          rows={[%{id: 1, at: ~U[2026-12-12 10:42:00Z], text: "All checks passed"}]}
          on_follow_change="follow"
        />
        <UI.Evidence.freshness state="verified" />
        <UI.Review.artifact_inspector id="report" />
      </UI.Layout.panel>
    </UI.Layout.container>
    """
  end
end
