defmodule Jidoka.UI.ChatComponentTest do
  use ExUnit.Case, async: true
  use Phoenix.Component

  alias Jidoka.UI
  alias Jidoka.UI.Chat

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "activity steps support both labels alone and optional controls" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Chat.steps>
        <:step title="Review payload" state="complete" />
        <:step title="Retry delivery" state="failed">
          <UI.Button.button phx-click="retry">Retry</UI.Button.button>
        </:step>
      </Chat.steps>
      """)

    assert html =~ "Review payload"
    assert html =~ ~s(data-state="complete")
    assert html =~ "Retry delivery"
    assert html =~ ~s(phx-click="retry")
  end

  test "a composer gives the headless textarea the host form field and accessible label" do
    assigns = %{form: to_form(%{"body" => "A follow-up"}, as: :chat)}

    html =
      rendered_to_string(~H"""
      <.form for={@form} phx-submit="send">
        <Chat.composer id="chat-composer" field={@form[:body]} label="Message room">
          <:actions><UI.Button.button type="submit" data-chat-send>Send</UI.Button.button></:actions>
        </Chat.composer>
      </.form>
      """)

    assert html =~ ~s(for="chat_body")
    assert html =~ "Message room"
    assert html =~ ~s(id="chat_body")
    assert html =~ ~s(name="chat[body]")
    assert html =~ "A follow-up"
    assert html =~ ~s(phx-hook="Autosize")
    assert html =~ ~s(phx-hook="JidokaChatComposer")
    assert html =~ "data-chat-send"
  end
end
