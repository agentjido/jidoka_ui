defmodule JidokaUIStorybook.AuthCodeFormStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Auth.code_form/1

  def variations do
    blank = {:eval, ~s|Phoenix.Component.to_form(%{}, as: :user)|}

    [
      %Variation{
        id: :one_time_code,
        attributes: %{form: blank, description: "Enter the code from your authenticator app."}
      },
      %Variation{
        id: :six_digit_code,
        attributes: %{form: blank, segmented?: true, description: "Enter the six-digit code."}
      },
      %Variation{
        id: :recovery_code,
        attributes: %{form: blank, label: "Recovery code", numeric?: false}
      }
    ]
  end
end
