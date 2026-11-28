# Authentication forms

Use `Jidoka.UI.Auth` in a Phoenix LiveView or controller template. Wrap the
screen in `UI.Theme.scope`. The host supplies the form, strategy routes, flash
messages, and access rules. Ash Authentication owns the account, tokens,
session, email delivery, and provider callbacks.

Open [Authentication](http://localhost:4013/storybook/templates/authentication)
in Storybook to try sign-in, recovery, verification, and their error states.
The preview uses sample data. Each public component also has its own story.

## Map the forms to Ash Authentication

The password, magic link, and confirmation examples use the contracts from
Ash Authentication 4.15 and Ash Authentication Phoenix 2.17.

Use the resource's authentication subject name as the form name. For a
resource with subject `:user`, `to_form(%{}, as: :user)` produces inputs with
names such as `user[email]`. You can also pass `to_form(ash_form)` to show
validation errors from AshPhoenix. Give each form its own DOM ID.

| Screen | Component | Host action |
| --- | --- | --- |
| Password sign-in | `password_form mode={:sign_in}` | Password strategy `:sign_in` |
| Account registration | `password_form mode={:register}` | Password strategy `:register` |
| Request a password reset link | `request_form` | Password strategy `:reset_request` |
| Set a password from a reset link | `password_form mode={:reset}` | Password strategy `:reset` with `token` from the link |
| Change a password | `password_form mode={:change}` | The host's authenticated Ash update action |
| Request an email sign-in link | `request_form` | Magic link strategy `:request` |
| Sign in from an email link | `confirmation_form mode={:magic_link}` | Magic link strategy `:sign_in` with interaction enabled |
| Confirm an email address | `confirmation_form mode={:email}` | Confirmation add-on `:confirm` with interaction enabled |
| Request another confirmation email | `request_form` | The host's resend action, when available |
| OAuth or single sign-on | `providers` | Each provider's start URL |
| Sign out | `confirmation_form mode={:sign_out}` | The host's `DELETE` sign-out route |
| Request an email or text code | `request_form` | A configured one-time code strategy's request action |
| Verify a one-time, authenticator, or recovery code | `code_form` | The configured strategy's sign-in or verification action |

Use `screen` with a title, description, and footer link for email sent,
invalid link, and completion states. Show the same email request result
regardless of whether an account exists. Show only the sign-in methods and
account actions that the host has enabled.

## Use a native POST

Keep the strategy routes from `AshAuthentication.Phoenix.Router.auth_routes/3`
in the host browser pipeline. Give the custom display page a route in the host
router. For a password strategy named `:password` and an auth prefix of `/auth`,
the sign-in form can use the following assigns.

```elixir
alias AshAuthentication.{Info, Strategy}

strategy = Info.strategy!(MyApp.Accounts.User, :password)
subject = Info.authentication_subject_name!(strategy.resource)
{path, :sign_in} = List.keyfind(Strategy.routes(strategy), :sign_in, 1)

assign(socket,
  form: to_form(%{}, as: subject),
  strategy: strategy,
  sign_in_action: "/auth" <> path
)
```

Use the same prefix that the host uses in its router, including any mount path.
Pass the strategy's configured field names.

```heex
<UI.Auth.screen id="sign-in" title="Sign in">
  <:brand>My App</:brand>
  <UI.Auth.password_form
    id="password-sign-in"
    form={@form}
    mode={:sign_in}
    action={@sign_in_action}
    identity_field={@strategy.identity_field}
    password_field={@strategy.password_field}
    error={Phoenix.Flash.get(@flash, :error)}
  />
  <:footer>
    <UI.Navigation.link href={~p"/register"}>Create an account</UI.Navigation.link>
  </:footer>
</UI.Auth.screen>
```

- Set `identity_type="text"` and `identity_label="Username"` for a username
  strategy. Pass `remember_me_field` when the strategy accepts that argument.
- For registration and reset, pass `confirmation?={@strategy.confirmation_required?}`
  and `confirmation_field={@strategy.password_confirmation_field}`. Use the
  `extra` slot for additional registration fields. It receives the Phoenix form.
- Supply the token from the reset or confirmation page to `token`. The forms
  post it as a hidden field under the subject. The reset argument is
  `reset_token`. The confirmation argument is `confirm`. For a magic link,
  pass the strategy's `token_param_name` as `token_field` if it differs from
  `:token`.
- Phoenix adds the CSRF token for native POST and DELETE submissions. The
  host's auth controller handles the result and flash messages.

## Use a LiveView action

Pass `phx-submit`, `phx-change`, and `phx-target` as required by the host's
LiveView or LiveComponent. For password change, build an AshPhoenix update
form for the signed-in user and pass its errors back as a Phoenix form.
The password and code controls render empty values. Use a direct POST if
the strategy endpoint needs the entered values.

```heex
<UI.Auth.password_form
  id="change-password"
  mode={:change}
  form={@form}
  phx-submit="change-password"
/>
```

The code forms also fit the OTP, TOTP, and recovery code interfaces in the
Ash Authentication Phoenix 3 release candidate. Pass the action's code
argument name as `code_field` and use `numeric?={false}` for a recovery code.
Use `extra` to send the identity
or challenge token required by the selected action. Keep passkey setup,
passkey verification, and authenticator enrollment in the host's Ash
Authentication Phoenix components and hooks. `UI.Auth.screen` can wrap those
components.

See the upstream [Phoenix router reference](https://ash-authentication-phoenix.hexdocs.pm/AshAuthentication.Phoenix.Router.html),
[password change guide](https://ash-authentication-phoenix.hexdocs.pm/password-change.html),
and [Phoenix 3 release history](https://hex.pm/packages/ash_authentication_phoenix/3.0.0-rc.12/files/CHANGELOG.md).
