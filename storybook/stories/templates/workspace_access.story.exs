defmodule JidokaUIStorybook.WorkspaceAccessStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.Stepper
  alias Phoenix.LiveView.JS

  @screens [
    {"Sign in", "sign_in"},
    {"Register", "register"},
    {"Recover access", "recovery"},
    {"Reset password", "reset"},
    {"Account setup", "choice"},
    {"Workspace access", "access"}
  ]
  @layouts [
    {"Compact", "compact"},
    {"With description", "description"},
    {"With preview", "proof"}
  ]
  @steps [
    {"Account type", "choice"},
    {"Details", "details"},
    {"Verify email", "verify"},
    {"Complete", "ready"}
  ]
  @titles Map.merge(Map.new(@screens, fn {label, key} -> {key, label} end), %{
            "choice" => "Choose your account type",
            "details" => "Enter your account details",
            "verify" => "Verify your email",
            "ready" => "Your account is ready",
            "recovery_sent" => "Check your email",
            "reset_done" => "Password updated",
            "access_done" => "Workspace access ready",
            "access_denied" => "You do not have access"
          })
  @descriptions %{
    "sign_in" => "Use your work account to open the review desk.",
    "register" => "Create an account with an email address you can access.",
    "recovery" => "Request a password reset link for the account you use.",
    "reset" => "Choose a new password for your account.",
    "choice" => "Decide whether you will work alone or with a team.",
    "details" => "Use an email address where you can receive a verification code.",
    "verify" => "Enter the six digits from your sample email.",
    "ready" => "Continue to join or create a workspace.",
    "recovery_sent" => "If an account uses that address, it will receive a reset link.",
    "reset_done" => "Sign in again with your new password.",
    "access" => "Use an invitation or create a workspace.",
    "access_done" => "Open the workspace to continue.",
    "access_denied" => "Ask the workspace owner for an invitation or create a workspace."
  }
  @permissions %{
    "observer" => "View review records and source summaries.",
    "reviewer" => "View review records and submit review decisions.",
    "owner" => "Manage members, workspace settings, sources, and reviews."
  }

  def doc, do: "Try authentication, account verification, and workspace access with sample data."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     socket
     |> assign(
       layout: "compact",
       chosen_screen: "sign_in",
       account_type: "team",
       account: %{},
       verification_version: 1,
       access: %{"action" => "join", "role" => "observer"},
       access_role: nil,
       workspace_route: "/storybook/templates/workspace_shell"
     )
     |> show("sign_in")}
  end

  @impl Phoenix.LiveView
  def handle_event("choose-screen", %{"screen" => screen}, socket)
      when screen in ~w(sign_in register recovery reset choice access),
      do: {:noreply, socket |> assign(:chosen_screen, screen) |> show(screen)}

  def handle_event("choose-layout", %{"layout" => layout}, socket)
      when layout in ~w(compact description proof),
      do: {:noreply, assign(socket, :layout, layout)}

  def handle_event("open", %{"screen" => screen}, socket)
      when screen in ~w(sign_in register recovery reset choice access),
      do: {:noreply, show(socket, screen)}

  def handle_event("provider", _, %{assigns: %{screen: screen}} = socket)
      when screen in ~w(sign_in register),
      do: {:noreply, assign(socket, :notice, "The sample GitHub provider is selected.")}

  def handle_event(
        "save-type",
        %{"account" => %{"type" => type}},
        %{assigns: %{screen: "choice"}} = socket
      )
      when type in ~w(personal team),
      do: {:noreply, socket |> assign(:account_type, type) |> show("details")}

  def handle_event(
        "save-account",
        %{"account" => params},
        %{assigns: %{screen: "details"}} = socket
      ) do
    account = Map.take(params, ["display_name", "email"])
    socket = assign(socket, :account, account)

    if String.trim(account["display_name"] || "") != "" && valid_email?(account["email"]) do
      {:noreply, show(socket, "verify")}
    else
      {:noreply, assign(socket, :error, "Enter your name and a valid email address.")}
    end
  end

  def handle_event("resend", _, %{assigns: %{screen: "verify"}} = socket) do
    {:noreply,
     socket
     |> update(:verification_version, &(&1 + 1))
     |> assign(error: nil, notice: "A new sample code is available.")}
  end

  def handle_event(
        "verify",
        %{"account" => %{"code" => "624817"}},
        %{assigns: %{screen: "verify"}} = socket
      ),
      do: {:noreply, show(socket, "ready")}

  def handle_event("verify", _, %{assigns: %{screen: "verify"}} = socket),
    do:
      {:noreply,
       assign(
         socket,
         :error,
         "That code did not match. Enter all six digits from the sample email."
       )}

  def handle_event("auth-submit", %{"account" => params}, socket),
    do: {:noreply, auth_result(socket, socket.assigns.screen, params)}

  def handle_event(
        "change-access",
        %{"access" => params},
        %{assigns: %{screen: "access"}} = socket
      ),
      do: {:noreply, assign(socket, :access, access_fields(params))}

  def handle_event(
        "request-access",
        %{"access" => params},
        %{assigns: %{screen: "access"}} = socket
      ) do
    access = access_fields(params)
    socket = assign(socket, :access, access)

    case access do
      %{"action" => "create", "name" => name} when is_binary(name) ->
        if String.trim(name) == "",
          do: {:noreply, assign(socket, :error, "Enter a workspace name.")},
          else: {:noreply, socket |> assign(:access_role, "owner") |> show("access_done")}

      %{"action" => "join", "invite" => "REVIEW-DESK", "role" => role} ->
        {:noreply, socket |> assign(:access_role, role) |> show("access_done")}

      _ ->
        {:noreply, show(socket, "access_denied")}
    end
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  defp show(socket, screen), do: assign(socket, screen: screen, error: nil, notice: nil)

  defp auth_result(socket, "sign_in", _params),
    do: assign(socket, :error, "The sample sign-in could not verify these details.")

  defp auth_result(socket, "recovery", _params), do: show(socket, "recovery_sent")

  defp auth_result(socket, screen, %{
         "password" => password,
         "password_confirmation" => confirmation
       })
       when screen in ~w(register reset) and is_binary(password) do
    if String.length(password) >= 12 && password == confirmation do
      show(socket, if(screen == "reset", do: "reset_done", else: "choice"))
    else
      assign(socket, :error, "Enter matching passwords with at least 12 characters.")
    end
  end

  defp auth_result(socket, _screen, _params), do: socket

  defp valid_email?(email),
    do: is_binary(email) && Regex.match?(~r/^\S+@[^\s@]+\.[^\s@]+$/, email)

  defp access_fields(params) do
    params
    |> Map.take(["name", "invite"])
    |> Map.put("role", if(params["role"] == "reviewer", do: "reviewer", else: "observer"))
    |> Map.put("action", if(params["action"] == "create", do: "create", else: "join"))
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns =
      assign(assigns,
        screens: @screens,
        layouts: @layouts,
        step_index: Enum.find_index(@steps, fn {_label, step} -> step == assigns.screen end),
        steps: @steps,
        title: Map.fetch!(@titles, assigns.screen),
        description: Map.fetch!(@descriptions, assigns.screen),
        form: to_form(assigns.account, as: :account),
        access_form: to_form(assigns.access, as: :access),
        role: if(assigns.access["action"] == "create", do: "owner", else: assigns.access["role"]),
        permissions: @permissions
      )

    ~H"""
    <div id="workspace-access-example" class="jidoka-preview jidoka-stack">
      <UI.Layout.toolbar>
        <form id="workspace-access-screen" phx-change="choose-screen">
          <UI.Field.input
            id="workspace-access-screen-choice"
            name="screen"
            type="select"
            label="Start at"
            value={@chosen_screen}
            options={@screens}
          />
        </form>
        <form id="workspace-access-layout" phx-change="choose-layout">
          <UI.Field.input
            id="workspace-access-layout-choice"
            name="layout"
            type="select"
            label="Layout"
            value={@layout}
            options={@layouts}
          />
        </form>
      </UI.Layout.toolbar>
      <UI.Auth.screen
        id="workspace-access"
        title={@title}
        description={
          if @layout != "compact" || @screen not in ~w(sign_in register recovery reset),
            do: @description
        }
      >
        <:brand>Review Desk</:brand>
        <:aside :if={@layout == "proof"}>
          <UI.Layout.panel title="Review workspace">
            <UI.Data.record_list aria-label="Sample workspace activity">
              <UI.Data.record_row>
                <:title>Open a review</:title><:meta>Review an assigned release check.</:meta>
              </UI.Data.record_row>
              <UI.Data.record_row>
                <:title>Check source evidence</:title><:meta>
                  Review the records linked to the decision.
                </:meta>
              </UI.Data.record_row>
            </UI.Data.record_list>
          </UI.Layout.panel>
        </:aside>

        <span
          :if={@screen not in ~w(sign_in register recovery reset)}
          id={"workspace-access-focus-#{@screen}"}
          phx-mounted={JS.focus(to: "#workspace-access-heading")}
          hidden
        ></span>
        <Stepper.stepper
          :if={@step_index != nil}
          id="account-setup-steps"
          active={@step_index}
          label="Account setup"
        >
          <:step :for={{label, _id} <- @steps} label={label} />
        </Stepper.stepper>
        <p
          id="onboarding-notice"
          class={if is_nil(@notice), do: "jidoka-visually-hidden"}
          role="status"
          aria-atomic="true"
        >
          {@notice}
        </p>

        <UI.Auth.password_form
          :if={@screen in ~w(sign_in register reset)}
          id={"workspace-auth-#{@screen}"}
          form={@form}
          mode={String.to_existing_atom(@screen)}
          reveal?
          password_minlength={12}
          password_hint="Use at least 12 characters."
          error={@error}
          phx-submit="auth-submit"
          novalidate
        >
          <:extra :if={@screen == "sign_in"}>
            <.step_link screen="recovery">Forgot your password?</.step_link>
          </:extra>
        </UI.Auth.password_form>
        <UI.Auth.providers :if={@screen in ~w(sign_in register)}>
          <:provider href="#workspace-access-heading" attrs={%{"phx-click" => "provider"}}>
            Continue with GitHub
          </:provider>
        </UI.Auth.providers>
        <UI.Auth.request_form
          :if={@screen == "recovery"}
          id="workspace-auth-recovery"
          form={@form}
          submit="Send reset link"
          phx-submit="auth-submit"
        />
        <.step_link :if={@screen == "recovery_sent"} screen="reset">Open sample reset link</.step_link>
        <.step_link :if={@screen == "reset_done"} screen="sign_in">Return to sign in</.step_link>

        <UI.Auth.action_form
          :if={@screen == "choice"}
          id="onboarding-choice"
          submit="Continue"
          phx-submit="save-type"
        >
          <UI.Field.input
            id="onboarding-account-type"
            type="select"
            name="account[type]"
            label="Account type"
            value={@account_type}
            options={[{"Personal", "personal"}, {"Team", "team"}]}
          />
        </UI.Auth.action_form>
        <UI.Auth.action_form
          :let={form}
          :if={@screen == "details"}
          id="onboarding-details"
          form={@form}
          submit="Send verification code"
          error={@error}
          phx-submit="save-account"
          novalidate
        >
          <UI.Field.input
            field={form[:display_name]}
            label="Display name"
            autocomplete="name"
            required
          />
          <UI.Field.input
            field={form[:email]}
            type="email"
            label="Email address"
            autocomplete="email"
            required
          />
        </UI.Auth.action_form>
        <UI.Auth.code_form
          :if={@screen == "verify"}
          id="onboarding-verify"
          form={@form}
          segmented?
          code_version={Integer.to_string(@verification_version)}
          description="Sample code: 624817"
          error={@error}
          phx-submit="verify"
        />
        <UI.Button.button :if={@screen == "verify"} variant="secondary" phx-click="resend">Resend code</UI.Button.button>
        <.step_link :if={@screen == "ready"} screen="access">Set up workspace access</.step_link>

        <UI.Auth.action_form
          :let={form}
          :if={@screen == "access"}
          id="workspace-access-form"
          form={@access_form}
          submit={if @role == "owner", do: "Create workspace", else: "Join workspace"}
          error={@error}
          phx-change="change-access"
          phx-submit="request-access"
          novalidate
        >
          <UI.Field.input
            field={form[:action]}
            type="select"
            label="Workspace action"
            options={[{"Join a workspace", "join"}, {"Create a workspace", "create"}]}
          />
          <UI.Field.input :if={@role == "owner"} field={form[:name]} label="Workspace name" required />
          <UI.Field.input
            :if={@role != "owner"}
            field={form[:invite]}
            label="Invitation code"
            description="Sample invitation: REVIEW-DESK"
            required
          />
          <UI.Field.input
            :if={@role != "owner"}
            field={form[:role]}
            type="select"
            label="Role"
            options={[{"Observer", "observer"}, {"Reviewer", "reviewer"}]}
          />
          <UI.Data.facts>
            <:item label="Role">{String.capitalize(@role)}</:item>
            <:item label="Permissions">{Map.fetch!(@permissions, @role)}</:item>
          </UI.Data.facts>
        </UI.Auth.action_form>
        <.step_link :if={@screen == "access_denied"} screen="access">Try another invitation or create a workspace</.step_link>
        <div :if={@screen == "access_done"} class="jidoka-stack">
          <p>Access granted as {String.capitalize(@access_role)}.</p>
          <UI.Navigation.link href={@workspace_route} variant="primary">Open workspace</UI.Navigation.link>
        </div>

        <:footer :if={@screen in ~w(sign_in register recovery)}>
          <.step_link :if={@screen == "sign_in"} screen="register">Create an account</.step_link>
          <.step_link :if={@screen != "sign_in"} screen="sign_in">Back to sign in</.step_link>
        </:footer>
      </UI.Auth.screen>
    </div>
    """
  end

  attr :screen, :string, required: true
  slot :inner_block, required: true

  defp step_link(assigns) do
    ~H"""
    <UI.Navigation.link href="#workspace-access-heading" phx-click="open" phx-value-screen={@screen}>
      {render_slot(@inner_block)}
    </UI.Navigation.link>
    """
  end
end
