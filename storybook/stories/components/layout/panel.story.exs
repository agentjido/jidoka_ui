defmodule JidokaUIStorybook.PanelStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Layout.panel/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :work_plane,
        attributes: %{title: "Release readiness"},
        slots: ["The core checks are complete."]
      },
      %Variation{
        id: :inline,
        attributes: %{surface: "inline", title: "Recent activity"},
        slots: ["The release check passed at 09:15."]
      },
      %Variation{
        id: :well,
        attributes: %{surface: "well", title: "Evidence coverage"},
        slots: ["Four repositories have a current snapshot."]
      },
      %Variation{
        id: :accent,
        attributes: %{surface: "accent", title: "Ready to run"},
        slots: ["Two maintenance actions are ready to review."]
      },
      %Variation{
        id: :floating,
        attributes: %{surface: "floating", title: "Review action"},
        slots: ["Check the target before you continue."]
      },
      %Variation{
        id: :narrow_form,
        attributes: %{title: "Add repository"},
        template: """
        <div style="width: min(100%, 18rem)">
          <.psb-variation />
        </div>
        """,
        slots: [
          ~s|<Jidoka.UI.Field.input id="panel-repository-profile" name="profile" type="select" label="Repository profile" options={[{"Library with required security, dependency, and branch checks", "library"}]} value="library" />|
        ]
      }
    ]
  end
end
