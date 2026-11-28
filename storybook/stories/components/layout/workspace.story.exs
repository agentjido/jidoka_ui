defmodule JidokaUIStorybook.Layout.WorkspaceStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Layout.workspace/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :with_rails,
        slots: [
          ~s(<:navigation><Jidoka.UI.Navigation.sidebar label="Workspace"><:item label="Release queue" href="/storybook/templates/workspace_shell" current /></Jidoka.UI.Navigation.sidebar></:navigation>),
          ~s(<Jidoka.UI.Layout.panel title="Release queue">Two runs need review.</Jidoka.UI.Layout.panel>),
          ~s(<:rail><Jidoka.UI.Layout.panel title="Project status" surface="well">Release checks are up to date.</Jidoka.UI.Layout.panel></:rail>)
        ]
      },
      %Variation{
        id: :work_area_only,
        slots: [
          ~s(<Jidoka.UI.Layout.panel title="Review queue">Two runs need review.</Jidoka.UI.Layout.panel>)
        ]
      }
    ]
  end
end
