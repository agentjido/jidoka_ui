defmodule JidokaUIStorybook.Application.FieldFormStory do
  use PhoenixStorybook.Story, :component
  def function, do: &Jidoka.UI.RecordEditor.field_form/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    field = %{
      "type" => "text",
      "label" => "Title",
      "key" => "title",
      "value" => "",
      "required" => true
    }

    [
      %Variation{
        id: :create,
        attributes: %{
          id: "create-form",
          label: "New decision",
          fields: [field],
          on_submit: "create"
        }
      },
      %Variation{
        id: :invalid,
        attributes: %{
          id: "invalid-form",
          label: "Edit decision",
          fields: [Map.put(field, "error", "Enter a title.")],
          on_submit: "update"
        }
      },
      %Variation{
        id: :readonly,
        attributes: %{
          id: "readonly-form",
          label: "Decision",
          fields: [%{field | "value" => "Use the shared picker"}]
        }
      }
    ]
  end
end
