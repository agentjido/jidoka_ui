defmodule JidokaUIStorybook.AuthPasswordFormStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Auth.password_form/1

  def variations do
    blank = {:eval, ~s|Phoenix.Component.to_form(%{}, as: :user)|}

    [
      %Variation{
        id: :sign_in,
        attributes: %{mode: :sign_in, form: blank, remember_me_field: :remember_me}
      },
      %Variation{
        id: :register,
        attributes: %{
          mode: :register,
          form: blank,
          password_hint: "Use at least 12 characters.",
          password_minlength: 12
        }
      },
      %Variation{
        id: :reset,
        attributes: %{mode: :reset, form: blank, token: "sample-reset-token"}
      },
      %Variation{id: :change, attributes: %{mode: :change, form: blank}}
    ]
  end
end
