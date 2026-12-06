defmodule JidokaUIStorybook.Agentic.Oversight.DraftReviewStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Oversight.draft_review/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :edited,
        description: "H5. The agent drafts, the person edits, then approves.",
        attributes: %{
          id: "draft-1",
          title: "Reply to the release thread",
          agent: "Notes writer",
          original: "Release rc-12 is ready.",
          draft: "Release rc-12 is ready. Signatures pass with key B.",
          destination: "#release on the team chat",
          on_change: "edit_draft",
          on_approve: "approve_draft",
          on_discard: "discard_draft"
        }
      }
    ]
  end
end
