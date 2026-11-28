defmodule JidokaUIStorybook.Forms.InlineEditStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.RecordEditor.inline/1
  def render_source, do: :function

  def variations do
    form = Phoenix.Component.to_form(%{"value" => "Release operations"}, as: :inline)

    for {id, editing} <- [display: false, edit: true] do
      %Variation{
        id: id,
        attributes: %{
          id: "inline-#{id}",
          label: "Workspace label",
          value: "Release operations",
          form: form,
          editing: editing,
          on_edit: "preview-edit",
          on_submit: "preview-save",
          on_cancel: "preview-cancel"
        }
      }
    end
  end
end
