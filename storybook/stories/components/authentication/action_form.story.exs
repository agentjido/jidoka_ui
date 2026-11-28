defmodule JidokaUIStorybook.AuthActionFormStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Auth.action_form/1

  def variations do
    [
      %Variation{
        id: :local_session,
        attributes: %{submit: "Continue on this device"},
        slots: ["<p>Open a session on this device.</p>"]
      },
      %Variation{
        id: :form_error,
        attributes: %{submit: "Try again", error: "The request failed. Try again."}
      }
    ]
  end
end
