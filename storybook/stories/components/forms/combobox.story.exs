defmodule JidokaUIStorybook.ComboboxStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Controls.combobox/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :single,
        attributes: %{
          label: "Model",
          name: "model",
          value: "local",
          options: [{"Local model", "local"}, {"External model", "external"}],
          placeholder: "Search models"
        }
      },
      %Variation{
        id: :multiple,
        attributes: %{
          label: "Repositories",
          name: "repositories",
          value: ["tooling"],
          options: [{"Tooling", "tooling"}, {"Runner", "runner"}, {"Rules", "rules"}],
          multiple: true,
          placeholder: "Search repositories"
        }
      },
      %Variation{
        id: :invalid,
        attributes: %{
          label: "Approval queue",
          name: "approval_queue",
          options: [{"Release reviews", "releases"}, {"Access reviews", "access"}],
          description: "New requests appear in this queue.",
          errors: ["Select an approval queue."]
        }
      }
    ]
  end
end
