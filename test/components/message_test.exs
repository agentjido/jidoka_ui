defmodule Jidoka.UI.MessageTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]
  alias Jidoka.UI.Content

  test "a message preserves its source, attachment and machine-readable time" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Content.message author="Alex" time="Noon" datetime="2026-08-01T12:00:00Z">
        Press
        <Content.kbd>Enter</Content.kbd>
        <:sources>
          <Content.citation href="/guide">Guide</Content.citation>
        </:sources>
        <:attachments><a href="/data">Download</a></:attachments>
      </Content.message>
      <Content.local_time id="sent" value={~U[2026-08-01 12:00:00Z]} format="date" />
      """)

    assert html =~ ~s(datetime="2026-08-01T12:00:00Z">Noon)
    assert html =~ ~r/<kbd[^>]*>Enter<\/kbd>/
    assert html =~ ~s(href="/guide")
    assert html =~ ~s(href="/data")
    assert html =~ "2026-08-01 UTC"
  end

  test "a composer can post a native attachment under the host form" do
    assigns = %{form: to_form(%{"body" => "Draft"}, as: "message")}

    html =
      rendered_to_string(~H"""
      <Content.composer field={@form[:body]}>
        <:actions>
          <Content.file_input
            id="upload"
            label="File"
            name="message[file]"
            accept=".png"
            description="PNG only"
            errors={["Too large"]}
          />
          <button>Send</button>
        </:actions>
      </Content.composer>
      """)

    assert html =~ ~s(name="message[body]")
    assert html =~ "Draft"
    assert html =~ ~s(for="upload")
    assert html =~ ~s(name="message[file]")
    assert html =~ ~s(aria-describedby="upload-help upload-errors")
    assert html =~ ~s(aria-invalid="true")
    assert html =~ "Too large"
  end
end
