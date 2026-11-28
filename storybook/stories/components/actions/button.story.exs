defmodule JidokaUIStorybook.ButtonStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Button.button/1

  def variations do
    [
      %Variation{id: :primary, slots: ["Save changes"]},
      %Variation{
        id: :leading_icon,
        slots: [
          """
          <:start_icon>
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M12 5v14m-7-7h14" />
            </svg>
          </:start_icon>
          """,
          "Add repository"
        ]
      },
      %Variation{
        id: :trailing_icon,
        slots: [
          "Continue",
          """
          <:end_icon>
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M4 12h15m-6-6 6 6-6 6" />
            </svg>
          </:end_icon>
          """
        ]
      },
      %Variation{id: :secondary, attributes: %{variant: "secondary"}, slots: ["Preview"]},
      %Variation{id: :quiet, attributes: %{variant: "quiet"}, slots: ["Cancel"]},
      %Variation{id: :danger, attributes: %{variant: "danger"}, slots: ["Remove draft"]},
      %Variation{
        id: :danger_outline,
        attributes: %{variant: "danger-outline"},
        slots: ["Disconnect account"]
      },
      %Variation{
        id: :selected_filter,
        attributes: %{:variant => "filter", :"aria-pressed" => "true"},
        slots: ["All cases"]
      },
      %Variation{id: :disabled, attributes: %{disabled: true}, slots: ["Save changes"]},
      %Variation{id: :loading, attributes: %{loading: true}, slots: ["Saving changes"]}
    ]
  end
end
