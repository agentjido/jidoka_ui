defmodule Jidoka.UI.AuthComponentTest do
  use ExUnit.Case, async: true
  use Phoenix.Component

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  alias Jidoka.UI.Auth

  test "sign-in posts the names configured by the password strategy" do
    assigns = %{
      form: to_form(%{"login" => "example", "secret" => "submitted-password"}, as: :member)
    }

    html =
      rendered_to_string(~H"""
      <Auth.password_form
        id="sign-in"
        form={@form}
        mode={:sign_in}
        action="/workspace/auth/member/password/sign_in"
        identity_field={:login}
        identity_type="text"
        identity_label="Username"
        password_field={:secret}
        remember_me_field={:persist_session}
      />
      """)

    assert html =~ ~s(action="/workspace/auth/member/password/sign_in")
    assert html =~ ~s(method="post")
    assert html =~ ~s(name="_csrf_token")
    assert html =~ ~s(for="sign-in_login")
    assert html =~ ~s(name="member[login]")
    assert html =~ ~s(value="example")
    assert html =~ ~s(autocomplete="username")
    assert html =~ ~s(name="member[secret]")
    assert html =~ ~s(autocomplete="current-password")
    assert html =~ ~s(name="member[persist_session]")
    refute html =~ "password_confirmation"
    refute html =~ "submitted-password"
  end

  test "registration retains its namespace, extra fields, and field errors after validation" do
    assigns = %{
      form:
        to_form(%{"secret" => "first-password", "repeat_secret" => "second-password"},
          as: :member,
          action: :validate,
          errors: [repeat_secret: {"Enter the same password in both fields.", []}]
        )
    }

    html =
      rendered_to_string(~H"""
      <Auth.password_form
        id="register"
        form={@form}
        mode={:register}
        password_field={:secret}
        confirmation_field={:repeat_secret}
        phx-submit="register"
        phx-change="validate"
      >
        <:extra :let={form}>
          <Jidoka.UI.Field.input field={form[:display_name]} label="Display name" />
        </:extra>
      </Auth.password_form>
      """)

    assert html =~ ~s(method="post")
    assert html =~ ~s(phx-submit="register")
    assert html =~ ~s(phx-change="validate")
    assert html =~ ~s(name="member[repeat_secret]")
    assert html =~ ~s(aria-invalid="true")
    assert html =~ ~s(aria-describedby="register_repeat_secret-errors")
    assert html =~ "Enter the same password in both fields."
    assert html =~ ~s(name="member[display_name]")
    assert html =~ ~s(for="register_display_name")
    refute html =~ "first-password"
    refute html =~ "second-password"
  end

  test "reset posts the token and change submits the current password field" do
    assigns = %{blank: to_form(%{}, as: :user)}

    html =
      rendered_to_string(~H"""
      <Auth.password_form
        id="reset"
        form={@blank}
        mode={:reset}
        action="/auth/user/password/reset"
        token="sample-reset-token"
        confirmation?={false}
      />
      <Auth.password_form id="change" form={@blank} mode={:change} phx-submit="change" />
      """)

    assert html =~ ~s(name="user[reset_token]" value="sample-reset-token")
    assert html =~ ~s(id="reset_password")
    assert html =~ ~s(id="change_password")
    assert html =~ ~s(name="user[current_password]")
    assert html =~ ~s(id="change_password_confirmation")
    refute html =~ ~s(id="reset_password_confirmation")
    refute html =~ ~s(name="user[email]")
  end

  test "token confirmation posts nested tokens and sign-out sends a CSRF-protected delete" do
    assigns = %{blank: to_form(%{}, as: :member)}

    html =
      rendered_to_string(~H"""
      <Auth.confirmation_form
        id="verify-email"
        form={@blank}
        mode={:email}
        action="/auth/member/confirm_email"
        token="sample-confirmation"
      />
      <Auth.confirmation_form
        id="magic-sign-in"
        form={@blank}
        mode={:magic_link}
        action="/auth/member/magic_link"
        token="sample-magic-token"
        token_field={:credential}
      />
      <Auth.confirmation_form id="sign-out" mode={:sign_out} action="/sign-out" />
      """)

    assert html =~ ~s(name="member[confirm]" value="sample-confirmation")
    assert html =~ ~s(name="member[credential]" value="sample-magic-token")
    assert html =~ ~s(action="/sign-out")
    assert html =~ ~r/name="_method"[^>]*value="delete"/
    assert length(Regex.scan(~r/name="_csrf_token"/, html)) == 3
  end

  test "one-time code entries keep leading zeros and clear submitted codes after an error" do
    assigns = %{form: to_form(%{"otp" => "001234"}, as: :user)}

    html =
      rendered_to_string(~H"""
      <Auth.code_form
        id="verify-code"
        form={@form}
        code_field={:otp}
        error="The code has expired."
        phx-submit="verify"
      />
      """)

    assert html =~ ~s(type="text")
    assert html =~ ~s(name="user[otp]")
    assert html =~ ~s(inputmode="numeric")
    assert html =~ ~s(autocomplete="one-time-code")
    assert html =~ ~s(role="alert")
    assert html =~ "The code has expired."
    refute html =~ "001234"
  end
end
