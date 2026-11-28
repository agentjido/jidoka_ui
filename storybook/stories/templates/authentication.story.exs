defmodule JidokaUIStorybook.AuthenticationStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  @screens [
    {"sign-in", "Sign in", "Use your account to open your workspace."},
    {"register", "Create an account", "Use an email address you can access."},
    {"reset-request", "Forgot your password?",
     "Enter your email address to request a reset link."},
    {"reset-sent", "Check your email",
     "If an account uses that address, it will receive a password reset link."},
    {"reset-password", "Reset your password", "Choose a new password for your account."},
    {"change-password", "Change your password",
     "Enter your current password and choose a new one."},
    {"magic-request", "Sign in with an email link",
     "We will send a sign-in link to your email address."},
    {"magic-sent", "Check for a sign-in link",
     "If the address can sign in, it will receive a link."},
    {"magic-accept", "Continue signing in",
     "Use the link from your email to sign in on this device."},
    {"confirm-email", "Confirm your email address",
     "Confirm this address to complete the request from your email."},
    {"confirmation-request", "Request a confirmation link",
     "Enter the email address for your account."},
    {"confirmation-sent", "Check for a confirmation link",
     "If the address needs confirmation, it will receive a link."},
    {"email-code", "Sign in with an email code",
     "Enter your email address to request a one-time code."},
    {"verify-email-code", "Enter your email code",
     "If the address can sign in, it will receive a code by email."},
    {"verify-app-code", "Verify your sign-in",
     "Enter the current code from your authenticator app."},
    {"recovery-code", "Use a recovery code", "Enter one of your unused recovery codes."},
    {"expired-link", "This link is no longer valid", "Request a new link to continue."},
    {"sign-out", "Sign out?", "This ends your session on this device."},
    {"complete", "Request complete", "The preview finished this step."}
  ]

  def doc, do: "Templates for password, email link, and verification flows."

  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    {:ok, select_screen(socket, "sign-in")}
  end

  @impl Phoenix.LiveView
  def handle_event(event, %{"screen" => screen}, socket)
      when event in ["select-screen", "open-screen"] do
    {:noreply, select_screen(socket, screen)}
  end

  def handle_event("submit-auth", params, socket) do
    {:noreply, submit_screen(socket, socket.assigns.screen, Map.get(params, "user", %{}))}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns =
      assign(assigns, :screens, Enum.map(@screens, fn {key, title, _} -> {title, key} end))

    ~H"""
    <div class="jidoka-preview auth-preview">
      <.form
        for={%{}}
        id="auth-preview-controls"
        phx-change="select-screen"
        class="auth-preview__controls"
      >
        <UI.Field.input
          id="auth-preview-step"
          type="select"
          name="screen"
          label="Preview screen"
          options={@screens}
          value={@screen}
        />
        <p>Use sample data. This preview simulates authentication and email delivery.</p>
      </.form>

      <UI.Auth.screen id="auth-preview" title={@title} description={@description}>
        <:brand>Jidoka</:brand>

        <UI.Auth.password_form
          :if={@screen in ["sign-in", "register", "reset-password", "change-password"]}
          id={"auth-#{@screen}"}
          form={@form}
          mode={password_mode(@screen)}
          token={if(@screen == "reset-password", do: "sample-reset-token")}
          remember_me_field={:remember_me}
          password_hint="Use at least 12 characters."
          password_minlength={12}
          error={@error}
          phx-submit="submit-auth"
        >
          <:extra :if={@screen == "sign-in"}>
            <.step_link screen="reset-request">Forgot your password?</.step_link>
          </:extra>
        </UI.Auth.password_form>

        <UI.Auth.providers :if={@screen == "sign-in"}>
          <:provider href="#auth-preview-heading" attrs={screen_link_attrs("magic-request")}>
            Sign in with an email link
          </:provider>
          <:provider href="#auth-preview-heading" attrs={screen_link_attrs("email-code")}>
            Sign in with an email code
          </:provider>
          <:provider href="#auth-preview-heading" attrs={screen_link_attrs("complete")}>
            Continue with GitHub
          </:provider>
        </UI.Auth.providers>

        <UI.Auth.request_form
          :if={@screen in ["reset-request", "magic-request", "confirmation-request", "email-code"]}
          id={"auth-#{@screen}"}
          form={@form}
          submit={request_label(@screen)}
          phx-submit="submit-auth"
        />

        <UI.Auth.confirmation_form
          :if={@screen in ["magic-accept", "confirm-email", "sign-out"]}
          id={"auth-#{@screen}"}
          form={@form}
          mode={confirmation_mode(@screen)}
          token={if(@screen != "sign-out", do: "sample-link-token")}
          remember_me_field={:remember_me}
          phx-submit="submit-auth"
        />

        <UI.Auth.code_form
          :if={@screen in ["verify-email-code", "verify-app-code", "recovery-code"]}
          id={"auth-#{@screen}"}
          form={@form}
          label={if(@screen == "recovery-code", do: "Recovery code", else: "Verification code")}
          numeric?={@screen != "recovery-code"}
          error={@error}
          phx-submit="submit-auth"
        />

        <.step_link :if={@screen == "expired-link"} screen="reset-request">
          Request a new reset link
        </.step_link>
        <.step_link :if={@screen == "verify-app-code"} screen="recovery-code">
          Use a recovery code
        </.step_link>

        <:footer>
          <p :if={@screen == "sign-in"}>
            <.step_link screen="register">Create an account</.step_link>
          </p>
          <p :if={@screen == "verify-email-code"}>
            <.step_link screen="email-code">Request a new code</.step_link>
          </p>
          <p :if={@screen == "sign-out"}>
            <.step_link screen="sign-in">Cancel</.step_link>
          </p>
          <p :if={@screen not in ["sign-in", "sign-out", "verify-email-code"]}>
            <.step_link screen="sign-in">Back to sign in</.step_link>
          </p>
        </:footer>
      </UI.Auth.screen>
    </div>
    """
  end

  attr(:screen, :string, required: true)
  slot(:inner_block, required: true)

  defp step_link(assigns) do
    ~H"""
    <UI.Navigation.link href="#auth-preview-heading" {screen_link_attrs(@screen)}>
      {render_slot(@inner_block)}
    </UI.Navigation.link>
    """
  end

  defp screen_link_attrs(screen),
    do: %{"phx-click" => "open-screen", "phx-value-screen" => screen}

  defp select_screen(socket, screen) do
    case List.keyfind(@screens, screen, 0) do
      {screen, title, description} ->
        assign(socket,
          screen: screen,
          title: title,
          description: description,
          error: nil,
          form: to_form(%{}, as: :user)
        )

      nil ->
        socket
    end
  end

  defp submit_screen(socket, "sign-in", params) do
    assign(socket,
      form: to_form(Map.take(params, ["email", "remember_me"]), as: :user),
      error: "The email address or password is incorrect."
    )
  end

  defp submit_screen(socket, screen, params)
       when screen in ["register", "reset-password", "change-password"] do
    if params["password"] == params["password_confirmation"] do
      select_screen(socket, "complete")
    else
      assign(socket,
        form:
          to_form(Map.put(Map.take(params, ["email"]), "password_confirmation", ""),
            as: :user,
            action: :validate,
            errors: [password_confirmation: {"Enter the same password in both fields.", []}]
          )
      )
    end
  end

  defp submit_screen(socket, "reset-request", _params), do: select_screen(socket, "reset-sent")
  defp submit_screen(socket, "magic-request", _params), do: select_screen(socket, "magic-sent")

  defp submit_screen(socket, "confirmation-request", _params),
    do: select_screen(socket, "confirmation-sent")

  defp submit_screen(socket, "email-code", _params),
    do: select_screen(socket, "verify-email-code")

  defp submit_screen(socket, screen, %{"code" => "000000"})
       when screen in ["verify-email-code", "verify-app-code"],
       do: assign(socket, :error, "The code is invalid or has expired. Try again.")

  defp submit_screen(socket, _screen, _params), do: select_screen(socket, "complete")

  defp password_mode("sign-in"), do: :sign_in
  defp password_mode("register"), do: :register
  defp password_mode("reset-password"), do: :reset
  defp password_mode("change-password"), do: :change

  defp request_label("reset-request"), do: "Send password reset link"
  defp request_label("magic-request"), do: "Send sign-in link"
  defp request_label("confirmation-request"), do: "Send confirmation link"
  defp request_label("email-code"), do: "Send code"

  defp confirmation_mode("magic-accept"), do: :magic_link
  defp confirmation_mode("confirm-email"), do: :email
  defp confirmation_mode("sign-out"), do: :sign_out
end
