defmodule JidokaUIStorybook.AuthRequestFormStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Auth.request_form/1

  def variations do
    blank = {:eval, ~s|Phoenix.Component.to_form(%{}, as: :user)|}

    [
      %Variation{
        id: :password_reset,
        attributes: %{form: blank, submit: "Send password reset link"}
      },
      %Variation{id: :magic_link, attributes: %{form: blank, submit: "Send sign-in link"}},
      %Variation{id: :confirmation, attributes: %{form: blank, submit: "Send confirmation link"}}
    ]
  end
end
