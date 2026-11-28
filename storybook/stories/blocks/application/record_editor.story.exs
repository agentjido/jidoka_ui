defmodule JidokaUIStorybook.Application.RecordEditorStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.RecordEditor.record_form/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :record,
        attributes: %{
          id: "shared-record-editor",
          form:
            Phoenix.Component.to_form(%{"title" => "Release checklist", "status" => "draft"},
              as: :record
            ),
          on_submit: "preview-save"
        },
        slots: [
          ~s(<:attachment><Jidoka.UI.Content.file_input id="shared-record-attachment" label="Evidence file" name="evidence" accept=".txt" /></:attachment>)
        ]
      },
      %Variation{
        id: :profile,
        attributes: %{
          id: "shared-profile-editor",
          form:
            Phoenix.Component.to_form(
              %{"title" => "Sam Lee", "email" => "sam@example.test", "role" => "reviewer"},
              as: :record
            ),
          variant: "profile",
          reference: "DEMO-REVIEWER",
          on_submit: "preview-save"
        }
      }
    ]
  end
end
