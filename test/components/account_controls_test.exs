defmodule Jidoka.UI.AccountControlsTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1, render_component: 2]
  alias Jidoka.UI.{Auth, Field}

  test "a recovery screen links its heading, names the identity field and preserves provider links" do
    assigns = %{form: to_form(%{"email" => "demo@example.org"}, as: :account)}

    html =
      rendered_to_string(~H"""
      <Auth.screen id="recover" title="Recover account">
        <Auth.request_form id="request" form={@form} action="/send" submit="Send link" />
        <Auth.providers>
          <:provider href="/auth/sso" attrs={%{"data-provider" => "work"}}>Work account</:provider>
        </Auth.providers>
        <:aside>Check your inbox</:aside>
      </Auth.screen>
      """)

    assert html =~ ~s(aria-labelledby="recover-heading")
    assert html =~ ~s(id="recover-heading")
    assert html =~ ~s(action="/send")
    assert html =~ ~s(name="account[email]")
    assert html =~ ~s(href="/auth/sso")
    assert html =~ ~s(data-provider="work")
    assert html =~ "Check your inbox"
  end

  test "a new code version resets the slots and preserves the hint and error references" do
    opts = [
      id: "verify",
      form: to_form(%{}, as: :account),
      segmented?: true,
      description: "Six digits",
      error: "Expired"
    ]

    for version <- ["a", "b"] do
      html = render_component(&Auth.code_form/1, [code_version: version] ++ opts)
      assert html =~ ~s(id="verify-digits-#{version}")
      assert html =~ ~s(name="account[code]")
      assert html =~ ~s(aria-describedby="verify-hint verify-code-error")
      assert html =~ ~s(id="verify-code-error")
      assert html =~ "Expired"
    end
  end

  test "a password toggle controls only its own field and does not echo the submitted value" do
    form = to_form(%{"secret" => "prior-value"}, as: :account)

    html =
      render_component(&Field.password_input/1,
        field: form[:secret],
        id: "new-password",
        label: "New password"
      )

    refute html =~ "prior-value"
    assert html =~ ~s(aria-controls="new-password")
    assert html =~ ~s(aria-label="Show new password")
    assert html =~ ~s(aria-pressed="false")
    assert html =~ ~s(name="account[secret]")
  end

  test "the locale selector marks option languages and the clear action points to its field" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Field.locale_select id="language" name="locale" value="de" form="settings">
        <:locale tag="en" label="English" />
        <:locale tag="de" label="Deutsch" />
        <:locale tag="fr" label="Français" disabled />
      </Field.locale_select>
      <Field.clear_button id="reset" input="language" />
      """)

    assert html =~ ~s(form="settings")
    assert html =~ ~r/<option(?=[^>]*lang="de")(?=[^>]*selected)/
    assert html =~ ~r/<option(?=[^>]*lang="fr")(?=[^>]*disabled)/
    assert html =~ ~s(aria-controls="language")
    assert html =~ ~s(phx-hook="JidokaClearField")
  end
end
