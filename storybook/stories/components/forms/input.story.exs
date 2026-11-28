defmodule JidokaUIStorybook.InputStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Field.input/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :search,
        attributes: %{
          name: "query",
          label: "Search cases",
          type: "search",
          description: "Use a repository name or a case title."
        }
      },
      %Variation{
        id: :required_error,
        attributes: %{
          name: "schedule",
          label: "Schedule name",
          required: true,
          errors: ["Enter a schedule name."]
        }
      },
      %Variation{
        id: :select,
        attributes: %{
          name: "state",
          label: "Evidence status",
          type: "select",
          value: "current",
          options: [{"Current", "current"}, {"Stale", "stale"}]
        }
      },
      %Variation{
        id: :textarea,
        attributes: %{
          name: "note",
          label: "Review note",
          type: "textarea",
          control_class: "preview-note",
          value: "Check the failed jobs before closing."
        }
      },
      %Variation{
        id: :checkbox,
        attributes: %{
          name: "digest",
          label: "Include a daily summary",
          type: "checkbox",
          checked: true
        }
      },
      %Variation{
        id: :disabled,
        attributes: %{name: "repo", label: "Repository", value: "example/tooling", disabled: true}
      }
    ]
  end
end
