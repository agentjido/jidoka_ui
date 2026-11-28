defmodule JidokaUIStorybook.FileInputStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Content.file_input/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :single,
        attributes: %{
          name: "evidence",
          label: "Attach evidence",
          accept: ".txt",
          description: "Select a plain text file."
        }
      },
      %Variation{
        id: :multiple,
        attributes: %{
          name: "evidence[]",
          label: "Attach evidence",
          accept: ".txt,.csv",
          multiple: true
        }
      },
      %Variation{
        id: :with_error,
        attributes: %{
          name: "evidence",
          label: "Attach evidence",
          errors: ["This file is too large."]
        }
      }
    ]
  end
end
