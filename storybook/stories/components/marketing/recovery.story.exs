defmodule JidokaUIStorybook.Marketing.RecoveryStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Marketing.recovery/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :missing_page,
        attributes: %{
          title: "Page unavailable",
          description: "Check the address or return to Release Desk.",
          compact: true
        },
        slots: [
          ~s(<:actions><Jidoka.UI.Navigation.link href="/storybook/templates/marketing" variant="primary">Return home</Jidoka.UI.Navigation.link></:actions>)
        ]
      }
    ]
  end
end
