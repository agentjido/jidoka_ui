defmodule Northline.Account do
  @moduledoc false
  use Phoenix.Component

  import Phoenix.LiveView, only: [push_event: 3, push_patch: 2, put_flash: 3]

  alias Jidoka.UI

  def initial, do: %{email: "", error: nil, step: :start}

  def event(%{assigns: %{live_action: action}} = socket, "account-request", %{
        "account" => %{"email" => email}
      })
      when action in [:sign_in, :recover_account] and is_binary(email) do
    email = String.trim(email)
    owner_email = socket.assigns.settings_values["profile"]["email"]

    error =
      cond do
        String.length(email) > 120 || !Regex.match?(~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/, email) ->
          "Enter a valid email address."

        action == :sign_in && String.downcase(email) != String.downcase(owner_email) ->
          "Use the sample account address shown below."

        true ->
          nil
      end

    if error do
      assign(socket, :account, %{email: email, error: error, step: :start})
    else
      socket
      |> assign(:account, %{email: email, error: nil, step: :requested})
      |> push_event("account-step", %{})
    end
  end

  def event(%{assigns: %{live_action: action}} = socket, "account-restart", _)
      when action in [:sign_in, :recover_account] do
    socket |> assign(:account, initial()) |> push_event("account-step", %{})
  end

  def event(%{assigns: %{live_action: :sign_in}} = socket, "account-open", _) do
    socket
    |> put_flash(:info, "You opened the sample workspace.")
    |> push_patch(to: "/")
  end

  def event(%{assigns: %{live_action: :accept_invite}} = socket, "account-accept", _) do
    case invited_member(socket.assigns.team, socket.assigns.operation_id) do
      %{status: "Invited"} = member ->
        socket
        |> update(:team, fn team ->
          Enum.map(team, &if(&1.id == member.id, do: %{&1 | status: "Active"}, else: &1))
        end)
        |> push_event("account-step", %{})

      _ ->
        socket
    end
  end

  def event(socket, _, _), do: socket

  defp invited_member(team, id),
    do: Enum.find(team, &(&1.id == id && Map.get(&1, :sample_invite)))

  attr :action, :atom, required: true
  attr :state, :map, required: true
  attr :team, :list, required: true
  attr :id, :string, default: nil
  attr :email, :string, required: true

  def page(assigns) do
    {title, description} = information(assigns.action)

    assigns =
      assign(assigns,
        title: title,
        description: description,
        invite: invited_member(assigns.team, assigns.id),
        request_form: to_form(%{"email" => assigns.state.email}, as: :account)
      )

    ~H"""
    <main id="main-content" class="sign-in-shell" tabindex="-1">
      <UI.Auth.screen id="northline-account" title={@title} description={@description}>
        <:brand>
          <span class="northline-mark" aria-hidden="true"></span><strong>Northline Equipment Co.</strong>
        </:brand>
        <.step {assigns} />
        <:footer>
          <nav aria-label="Account links" class="account-links">
            <UI.Navigation.link :if={@action != :sign_in} patch="/sign-in">Back to sign in</UI.Navigation.link>
            <UI.Navigation.link patch="/status">View system status</UI.Navigation.link>
          </nav>
        </:footer>
      </UI.Auth.screen>
    </main>
    """
  end

  defp information(:sign_in), do: {"Sign in", "Open the sample Northline workspace."}

  defp information(:recover_account),
    do: {"Recover account", "Preview an email recovery request."}

  defp information(:accept_invite), do: {"Accept invitation", "Join the sample Northline team."}

  defp step(%{action: :sign_in, state: %{step: :start}} = assigns) do
    ~H"""
    <UI.Auth.request_form
      id="account-sign-in"
      form={@request_form}
      phx-submit="account-request"
      submit="Preview sign-in link"
      error={@state.error}
      novalidate
    />
    <p class="record-empty">Sample account <strong>{@email}</strong></p>
    <UI.Button.button variant="secondary" phx-click="account-open">Open sample workspace</UI.Button.button>
    <UI.Navigation.link patch="/recover-account">Recover account</UI.Navigation.link>
    """
  end

  defp step(%{action: :sign_in} = assigns) do
    ~H"""
    <UI.Feedback.alert
      id="sample-sign-in-link"
      tone="info"
      urgency="polite"
      title="Sample sign-in link ready"
    >
      Open the workspace from this preview.
    </UI.Feedback.alert>
    <UI.Button.button phx-click="account-open">Open sample workspace</UI.Button.button>
    <UI.Button.button phx-click="account-restart" variant="quiet">Use another address</UI.Button.button>
    """
  end

  defp step(%{action: :recover_account, state: %{step: :start}} = assigns) do
    ~H"""
    <UI.Auth.request_form
      id="account-recovery"
      form={@request_form}
      phx-submit="account-request"
      submit="Preview recovery request"
      error={@state.error}
      novalidate
    />
    """
  end

  defp step(%{action: :recover_account} = assigns) do
    ~H"""
    <UI.Feedback.alert
      id="sample-recovery-complete"
      tone="success"
      urgency="polite"
      title="Recovery request complete"
    >
      A matching account would receive a recovery link by email.
    </UI.Feedback.alert>
    <UI.Button.button phx-click="account-restart" variant="quiet">Use another address</UI.Button.button>
    """
  end

  defp step(%{invite: %{status: "Invited"}} = assigns) do
    ~H"""
    <Northline.Settings.facts facts={[
      {"Invited member", @invite.name},
      {"Email address", @invite.email},
      {"Workspace role", @invite.role}
    ]} />
    <UI.Button.button phx-click="account-accept">Accept sample invitation</UI.Button.button>
    """
  end

  defp step(%{invite: %{status: "Active"}} = assigns) do
    ~H"""
    <UI.Feedback.alert
      id="sample-invite-accepted"
      tone="success"
      urgency="polite"
      title="Invitation accepted"
    >
      {@invite.name} is an active team member.
    </UI.Feedback.alert>
    <UI.Navigation.link patch="/team" variant="primary">View team</UI.Navigation.link>
    """
  end

  defp step(assigns) do
    ~H"""
    <UI.Feedback.alert id="sample-invite-unavailable" tone="warning" title="Invitation unavailable">
      Open Team and select an invited member.
    </UI.Feedback.alert>
    <UI.Navigation.link patch="/team" variant="secondary">View team</UI.Navigation.link>
    """
  end
end
