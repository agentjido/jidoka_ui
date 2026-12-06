defmodule JidokaUIStorybook.Agentic.Evidence.ArtifactVersionsStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Evidence.artifact_versions/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :diff,
        description: "E4. Artifact versions with the run that made each one, and a diff.",
        attributes: %{
          id: "notes-versions",
          title: "Release notes",
          selected: "v3",
          compare_to: "v2",
          on_select: "select_version",
          versions: [
            %{
              id: "v3",
              label: "Version 3",
              run: "run_42",
              author: "Notes writer",
              created: "09:44"
            },
            %{id: "v2", label: "Version 2", run: "run_41", created: "Yesterday"}
          ],
          diff: [
            {:same, "# Release rc-12"},
            {:removed, "Signed with key A."},
            {:added, "Signed with key B."}
          ]
        }
      }
    ]
  end
end
