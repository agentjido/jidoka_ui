defmodule JidokaUIStorybook.AuthConfirmationFormStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Auth.confirmation_form/1

  def variations do
    blank = {:eval, ~s|Phoenix.Component.to_form(%{}, as: :user)|}

    [
      %Variation{
        id: :magic_link,
        attributes: %{mode: :magic_link, form: blank, token: "sample-link-token"}
      },
      %Variation{
        id: :confirm_email,
        attributes: %{mode: :email, form: blank, token: "sample-link-token"}
      },
      %Variation{id: :sign_out, attributes: %{mode: :sign_out}}
    ]
  end
end
