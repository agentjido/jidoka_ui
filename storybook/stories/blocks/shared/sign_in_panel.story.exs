defmodule JidokaUIStorybook.SignInPanelBlockStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc do
    "Supply the host's user form and sign-in action. This example uses a sample form and a mock result."
  end

  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    {:ok, assign(socket, form: to_form(%{}, as: :user), error: nil)}
  end

  @impl Phoenix.LiveView
  def handle_event("preview-sign-in", _params, socket) do
    {:noreply, assign(socket, :error, "The sample account needs a valid sign-in.")}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <UI.Auth.screen
      id="sign-in-block"
      title="Sign in"
      description="Use your work email to open the release desk."
    >
      <UI.Auth.password_form
        id="sign-in-block-form"
        form={@form}
        mode={:sign_in}
        error={@error}
        phx-submit="preview-sign-in"
      />
    </UI.Auth.screen>
    """
  end
end
