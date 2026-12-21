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

  test "a rich composer keeps the host field as a fallback and adds an editing surface" do
    assigns = %{form: to_form(%{"body" => "Draft **text**"}, as: :chat)}

    html =
      rendered_to_string(~H"""
      <.form for={@form} phx-submit="send">
        <Chat.composer id="rich-composer" field={@form[:body]} label="Message room" rich>
          <:actions><UI.Button.button type="submit" data-chat-send>Send</UI.Button.button></:actions>
        </Chat.composer>
      </.form>
      """)

    assert html =~ ~s(data-rich="true")
    assert html =~ ~s(id="rich-composer-editor")
    assert html =~ ~s(phx-update="ignore")
    assert html =~ ~s(name="chat[body]")
    assert html =~ "Draft **text**"
    assert html =~ "data-chat-field"
    assert html =~ ~s(contenteditable="true")
    assert html =~ ~s(role="textbox")
    assert html =~ ~s(aria-label="Message room")
    assert html =~ ~s(data-chat-format-command="bold")
    assert html =~ ~s(data-chat-format-command="italic")
    refute html =~ ~s(phx-hook="Autosize")
    refute html =~ "data-chat-suggestions"
    refute html =~ "data-dictation-mic"
  end

  test "a composer links its field to a host description in both modes" do
    assigns = %{form: to_form(%{"body" => ""}, as: :chat)}

    plain =
      rendered_to_string(~H"""
      <Chat.composer id="plain" field={@form[:body]} describedby="field-hint">
        <:actions><UI.Button.button>Send</UI.Button.button></:actions>
      </Chat.composer>
      """)

    rich =
      rendered_to_string(~H"""
      <Chat.composer id="rich" field={@form[:body]} describedby="field-hint" rich>
        <:actions><UI.Button.button>Send</UI.Button.button></:actions>
      </Chat.composer>
      """)

    assert plain =~ ~s(aria-describedby="field-hint")
    assert length(String.split(rich, ~s(aria-describedby="field-hint"))) == 3
    assert rich =~ ~s(data-describedby="field-hint")
  end

  test "a room header can use a page heading level" do
    assigns = %{}

    html = rendered_to_string(~H|<Chat.room_header title="Operations" title_level="h1" />|)
    default = rendered_to_string(~H|<Chat.room_header title="Operations" />|)

    assert html =~ "<h1>Operations</h1>"
    assert default =~ "<h2>Operations</h2>"
  end

  test "a disabled rich composer renders the plain textarea" do
    assigns = %{form: to_form(%{"body" => ""}, as: :chat)}

    html =
      rendered_to_string(~H"""
      <Chat.composer id="locked" field={@form[:body]} rich disabled>
        <:actions><UI.Button.button disabled>Send</UI.Button.button></:actions>
      </Chat.composer>
      """)

    refute html =~ "data-rich"
    refute html =~ "data-chat-surface"
    assert html =~ ~s(phx-hook="Autosize")
  end

  test "rich suggestions render grouped options with their insert, field, and control" do
    assigns = %{
      form: to_form(%{"body" => ""}, as: :chat),
      suggestions: [
        %{
          trigger: "@",
          title: "Room Agents",
          field: "chat[mention]",
          items: [%{label: "Operator", value: "operator", aliases: ["op"]}]
        },
        %{
          trigger: "/",
          title: "Commands",
          items: [%{label: "attach", description: "Attach files", control: "[data-attach]"}]
        },
        %{trigger: "$", title: "Skills", items: [%{label: "summarize", insert: "$summarize "}]}
      ]
    }

    html =
      rendered_to_string(~H"""
      <Chat.composer id="suggest" field={@form[:body]} rich suggestions={@suggestions}>
        <:actions><UI.Button.button type="submit" data-chat-send>Send</UI.Button.button></:actions>
      </Chat.composer>
      """)

    assert html =~ ~s(id="suggest-suggestions")
    assert html =~ ~s(role="listbox")
    assert html =~ ~s(data-suggestion-group="@")
    assert html =~ ~s(data-suggestion-field="chat[mention]")
    assert html =~ ~s(data-suggestion-match="operator op")
    assert html =~ ~s(data-suggestion-value="operator")
    assert html =~ ~s(data-suggestion-control="[data-attach]")
    assert html =~ ~s(data-suggestion-insert="$summarize ")
    assert html =~ ~s(id="suggest-suggestion-0-0")
    assert html =~ ~s(aria-labelledby="suggest-suggestions-0-title")
    assert html =~ "Room Agents"
    assert html =~ "Attach files"
  end

  test "rich dictation renders the microphone, recording controls, and consent notice" do
    assigns = %{
      form: to_form(%{"body" => ""}, as: :chat),
      dictation: %{
        provider: "OpenAI",
        model: "whisper-1",
        duration_ms: 120_000,
        max_bytes: 10_000_000,
        upload: "dictation",
        draft: "draft-1"
      }
    }

    html =
      rendered_to_string(~H"""
      <Chat.composer id="dictate" field={@form[:body]} rich dictation={@dictation}>
        <:actions><UI.Button.button type="submit" data-chat-send>Send</UI.Button.button></:actions>
      </Chat.composer>
      """)

    assert html =~ ~s(id="dictate-dictation")
    assert html =~ ~s(aria-label="Start dictation")
    assert html =~ ~s(data-provider="OpenAI")
    assert html =~ ~s(data-model="whisper-1")
    assert html =~ ~s(data-duration-ms="120000")
    assert html =~ ~s(data-max-bytes="10000000")
    assert html =~ ~s(data-upload="dictation")
    assert html =~ ~s(data-draft="draft-1")
    assert html =~ ~s(data-begin-event="begin-dictation")
    assert html =~ ~s(data-cancel-event="cancel-dictation")
    assert html =~ ~s(id="dictate-dictation-controls")
    assert html =~ "data-dictation-stop"
    assert html =~ "data-dictation-meter"
    assert html =~ ~s(id="dictate-dictation-notice")
    assert html =~ "data-dictation-confirm"
  end
end
