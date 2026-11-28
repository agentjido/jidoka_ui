defmodule JidokaUIStorybook.PermissionScopeStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Review.permission_scope/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :with_source,
        attributes: %{
          target: "Workflow run 42",
          source: "Failed run on the default branch",
          permission: "Actions write",
          effect: "Retry failed jobs"
        }
      },
      %Variation{
        id: :without_source,
        attributes: %{target: "Case 12", permission: "Case review", effect: "Record a decision"}
      }
    ]
  end
end
