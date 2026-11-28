defmodule JidokaUIStorybook.AuthScreenStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Auth.screen/1

  def variations do
    [
      %Variation{
        id: :reset_link_sent,
        attributes: %{
          title: "Check your email",
          description: "If an account uses that address, it will receive a password reset link."
        },
        slots: [
          "<:brand>Jidoka</:brand>",
          ~s|<:footer><Jidoka.UI.Navigation.link href="#">Back to sign in</Jidoka.UI.Navigation.link></:footer>|
        ]
      }
    ]
  end
end
