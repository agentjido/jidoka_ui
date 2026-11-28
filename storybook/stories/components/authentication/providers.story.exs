defmodule JidokaUIStorybook.AuthProvidersStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Auth.providers/1

  def variations do
    [
      %Variation{
        id: :providers,
        slots: [
          ~s|<:provider href="#github">Continue with GitHub</:provider>|,
          ~s|<:provider href="#google">Continue with Google</:provider>|,
          ~s|<:provider href="#sso">Sign in with SSO</:provider>|
        ]
      }
    ]
  end
end
