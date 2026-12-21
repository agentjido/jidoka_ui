defmodule Jidoka.UI.Auth do
  @moduledoc """
  Authentication screens and forms for Phoenix hosts.

  Supply the host's Phoenix form, action path, and strategy field names. The
  host runs the authentication actions and supplies feedback.
  """
  use Phoenix.Component

  alias Jidoka.UI.{Button, Feedback, Field, Navigation}
  alias Jidoka.UI.Chelekom.OtpField

  @doc "Places one authentication step on a centered surface."
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:brand)
  slot(:inner_block)
  slot(:footer)
  slot(:aside, doc: "Optional supporting content below the form on narrow screens.")

  @spec screen(map()) :: Phoenix.LiveView.Rendered.t()
  def screen(assigns) do
    ~H"""
    <section
      id={@id}
      aria-labelledby={@id <> "-heading"}
      class={["jidoka-auth", @aside != [] && "jidoka-auth--split", @class]}
      {@rest}
    >
      <div class="jidoka-auth__panel">
        <header class="jidoka-auth__header">
          <div :if={@brand != []} class="jidoka-auth__brand">{render_slot(@brand)}</div>
          <h1 id={@id <> "-heading"} tabindex="-1">{@title}</h1>
          <p :if={@description}>{@description}</p>
        </header>
        <div :if={@inner_block != []} class="jidoka-auth__body">{render_slot(@inner_block)}</div>
        <footer :if={@footer != []} class="jidoka-auth__footer">{render_slot(@footer)}</footer>
      </div>
      <aside :if={@aside != []} class="jidoka-auth__aside">{render_slot(@aside)}</aside>
    </section>
    """
  end

  @doc "Renders an authentication form with a primary action and optional form-level error."
  attr(:id, :string, required: true)
  attr(:form, Phoenix.HTML.Form, default: nil)
  attr(:action, :string, default: nil)
  attr(:method, :string, default: "post")
  attr(:submit, :string, required: true)
  attr(:submitting, :string, default: nil)
  attr(:error, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global, include: ~w(autocomplete novalidate))
  slot(:inner_block, doc: "Receives the Phoenix form with this component's ID.")

  @spec action_form(map()) :: Phoenix.LiveView.Rendered.t()
  def action_form(assigns) do
    ~H"""
    <Phoenix.Component.form
      :let={form}
      for={@form}
      id={@id}
      action={@action}
      method={@method}
      class={["jidoka-auth__form", @class]}
      {@rest}
    >
      <Feedback.alert :if={@error} id={@id <> "-error"} tone="danger" urgency="assertive">
        {@error}
      </Feedback.alert>
      {render_slot(@inner_block, form)}
      <Button.button type="submit" class="jidoka-auth__submit" phx-disable-with={@submitting}>
        {@submit}
      </Button.button>
    </Phoenix.Component.form>
    """
  end

  @doc "Renders password sign-in, registration, reset completion, or password change fields."
  attr(:id, :string, required: true)
  attr(:form, Phoenix.HTML.Form, required: true)
  attr(:mode, :atom, values: [:sign_in, :register, :reset, :change], required: true)
  attr(:action, :string, default: nil)
  attr(:identity_field, :atom, default: :email)
  attr(:identity_label, :string, default: "Email address")
  attr(:identity_type, :string, default: "email")
  attr(:password_field, :atom, default: :password)
  attr(:confirmation_field, :atom, default: :password_confirmation)
  attr(:confirmation?, :boolean, default: true)
  attr(:current_password_field, :atom, default: :current_password)
  attr(:remember_me_field, :atom, default: nil)
  attr(:token, :string, default: nil, doc: "The reset token from the host's reset page.")
  attr(:password_hint, :string, default: nil)
  attr(:password_minlength, :integer, default: nil)
  attr(:reveal?, :boolean, default: false)
  attr(:submit, :string, default: nil)
  attr(:submitting, :string, default: nil)
  attr(:error, :string, default: nil)
  attr(:rest, :global, include: ~w(autocomplete novalidate))
  slot(:extra, doc: "Additional fields or links. Receives the Phoenix form.")

  @spec password_form(map()) :: Phoenix.LiveView.Rendered.t()
  def password_form(assigns) do
    {submit, submitting} = password_labels(assigns.mode)

    assigns =
      assign(assigns,
        submit: assigns.submit || submit,
        submitting: assigns.submitting || submitting
      )

    ~H"""
    <.action_form
      :let={form}
      form={@form}
      id={@id}
      action={@action}
      submit={@submit}
      submitting={@submitting}
      error={@error}
      {@rest}
    >
      <Field.input
        :if={@mode in [:sign_in, :register]}
        field={form[@identity_field]}
        type={@identity_type}
        label={@identity_label}
        autocomplete="username"
        autocapitalize="none"
        spellcheck="false"
        required
      />
      <Field.input :if={@mode == :reset} field={form[:reset_token]} type="hidden" value={@token} />
      <.password_input
        :if={@mode == :change}
        field={form[@current_password_field]}
        label="Current password"
        autocomplete="current-password"
        reveal?={@reveal?}
      />
      <.password_input
        field={form[@password_field]}
        label={if(@mode in [:reset, :change], do: "New password", else: "Password")}
        autocomplete={if(@mode == :sign_in, do: "current-password", else: "new-password")}
        description={if(@mode != :sign_in, do: @password_hint)}
        minlength={if(@mode != :sign_in, do: @password_minlength)}
        reveal?={@reveal?}
      />
      <.password_input
        :if={@mode != :sign_in && @confirmation?}
        field={form[@confirmation_field]}
        label="Confirm password"
        autocomplete="new-password"
        reveal?={@reveal?}
      />
      <Field.input
        :if={@mode == :sign_in && @remember_me_field}
        field={form[@remember_me_field]}
        type="checkbox"
        label="Keep me signed in"
      />
      {render_slot(@extra, form)}
    </.action_form>
    """
  end

  @doc "Requests an email or one-time code using the strategy's identity field."
  attr(:id, :string, required: true)
  attr(:form, Phoenix.HTML.Form, required: true)
  attr(:action, :string, default: nil)
  attr(:identity_field, :atom, default: :email)
  attr(:identity_label, :string, default: "Email address")
  attr(:identity_type, :string, default: "email")
  attr(:submit, :string, required: true)
  attr(:submitting, :string, default: "Sending…")
  attr(:error, :string, default: nil)
  attr(:rest, :global, include: ~w(autocomplete novalidate))
  slot(:extra, doc: "Additional fields. Receives the Phoenix form.")

  @spec request_form(map()) :: Phoenix.LiveView.Rendered.t()
  def request_form(assigns) do
    ~H"""
    <.action_form
      :let={form}
      form={@form}
      id={@id}
      action={@action}
      submit={@submit}
      submitting={@submitting}
      error={@error}
      {@rest}
    >
      <Field.input
        field={form[@identity_field]}
        type={@identity_type}
        label={@identity_label}
        autocomplete="username"
        autocapitalize="none"
        spellcheck="false"
        required
      />
      {render_slot(@extra, form)}
    </.action_form>
    """
  end

  @doc "Renders the POST step for a magic sign-in link or confirmation link, or a sign-out form."
  attr(:id, :string, required: true)
  attr(:form, Phoenix.HTML.Form, default: nil)
  attr(:mode, :atom, values: [:magic_link, :email, :sign_out], required: true)
  attr(:action, :string, default: nil)
  attr(:token, :string, default: nil)
  attr(:token_field, :atom, default: nil)
  attr(:remember_me_field, :atom, default: nil)
  attr(:submit, :string, default: nil)
  attr(:submitting, :string, default: "Please wait…")
  attr(:error, :string, default: nil)
  attr(:rest, :global)

  @spec confirmation_form(map()) :: Phoenix.LiveView.Rendered.t()
  def confirmation_form(assigns) do
    {submit, token_field, method} = confirmation_defaults(assigns.mode)

    assigns =
      assign(assigns,
        submit: assigns.submit || submit,
        token_field: assigns.token_field || token_field,
        method: method
      )

    ~H"""
    <.action_form
      :let={form}
      form={@form}
      id={@id}
      action={@action}
      method={@method}
      submit={@submit}
      submitting={@submitting}
      error={@error}
      {@rest}
    >
      <Field.input
        :if={@token_field}
        field={form[@token_field]}
        type="hidden"
        value={@token}
      />
      <Field.input
        :if={@mode == :magic_link && @remember_me_field}
        field={form[@remember_me_field]}
        type="checkbox"
        label="Keep me signed in"
      />
    </.action_form>
    """
  end

  @doc "Accepts a one-time code or a recovery code from the host's verification flow."
  attr(:id, :string, required: true)
  attr(:form, Phoenix.HTML.Form, required: true)
  attr(:action, :string, default: nil)
  attr(:code_field, :atom, default: :code)
  attr(:numeric?, :boolean, default: true)
  attr(:segmented?, :boolean, default: false, doc: "Show six numeric entry slots.")

  attr(:code_version, :string,
    default: "current",
    doc: "Change after resending to clear the slots."
  )

  attr(:label, :string, default: "Verification code")
  attr(:description, :string, default: nil)
  attr(:submit, :string, default: "Verify code")
  attr(:submitting, :string, default: "Verifying…")
  attr(:error, :string, default: nil)
  attr(:rest, :global, include: ~w(autocomplete novalidate))
  slot(:extra, doc: "Supplies additional fields from the host. Receives the Phoenix form.")

  @spec code_form(map()) :: Phoenix.LiveView.Rendered.t()
  def code_form(assigns) do
    ~H"""
    <.action_form
      :let={form}
      form={@form}
      id={@id}
      action={@action}
      submit={@submit}
      submitting={@submitting}
      error={@error}
      {@rest}
    >
      <Field.input
        :if={!(@numeric? && @segmented?)}
        field={form[@code_field]}
        value=""
        label={@label}
        description={@description}
        inputmode={if(@numeric?, do: "numeric", else: "text")}
        autocomplete={if(@numeric?, do: "one-time-code", else: "off")}
        autocapitalize="none"
        spellcheck="false"
        required
      />
      <div :if={@numeric? && @segmented?} class="jidoka-field">
        <span id={@id <> "-label"} class="jidoka-field__label">{@label}</span>
        <p :if={@description} id={@id <> "-hint"} class="jidoka-field__help">
          {@description}
        </p>
        <span id={@id <> "-code-error"} class="jidoka-visually-hidden">{@error}</span>
        <OtpField.otp_field
          id={@id <> "-digits-" <> @code_version}
          name={form[@code_field].name}
          label={@label}
          aria-labelledby={@id <> "-label"}
          aria-describedby={
            if @description, do: @id <> "-hint " <> @id <> "-code-error", else: @id <> "-code-error"
          }
          group={3}
          separator="·"
        />
      </div>
      {render_slot(@extra, form)}
    </.action_form>
    """
  end

  @doc "Groups links to OAuth or single sign-on providers."
  attr(:label, :string, default: "More sign-in options")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :provider, required: true do
    attr(:href, :string, required: true)
    attr(:attrs, :map, doc: "Optional attributes on the provider link.")
  end

  @spec providers(map()) :: Phoenix.LiveView.Rendered.t()
  def providers(assigns) do
    ~H"""
    <nav aria-label={@label} class={["jidoka-auth__providers", @class]} {@rest}>
      <p class="jidoka-auth__divider" aria-hidden="true">{@label}</p>
      <ul>
        <li :for={provider <- @provider}>
          <Navigation.link href={provider.href} variant="secondary" {Map.get(provider, :attrs, %{})}>
            {render_slot(provider)}
          </Navigation.link>
        </li>
      </ul>
    </nav>
    """
  end

  attr(:field, Phoenix.HTML.FormField, required: true)
  attr(:label, :string, required: true)
  attr(:autocomplete, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:minlength, :integer, default: nil)
  attr(:reveal?, :boolean, default: false)

  defp password_input(assigns) do
    ~H"""
    <Field.password_input
      :if={@reveal?}
      field={@field}
      label={@label}
      autocomplete={@autocomplete}
      description={@description}
      minlength={@minlength}
      required
    />
    <Field.input
      :if={!@reveal?}
      field={@field}
      value=""
      type="password"
      label={@label}
      autocomplete={@autocomplete}
      description={@description}
      minlength={@minlength}
      required
    />
    """
  end

  defp password_labels(:sign_in), do: {"Sign in", "Signing in…"}
  defp password_labels(:register), do: {"Create account", "Creating account…"}
  defp password_labels(:reset), do: {"Reset password", "Resetting password…"}
  defp password_labels(:change), do: {"Change password", "Changing password…"}

  defp confirmation_defaults(:magic_link), do: {"Sign in", :token, "post"}
  defp confirmation_defaults(:email), do: {"Confirm email address", :confirm, "post"}
  defp confirmation_defaults(:sign_out), do: {"Sign out", nil, "delete"}
end
