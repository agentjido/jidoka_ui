defmodule Jidoka.UI.ChatBlocksTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  alias Jidoka.UI.Chat
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  defp question(overrides) do
    assigns =
      Map.merge(%{status: "decision", selected: nil, allowed: true, pending: false}, overrides)

    rendered_to_string(~H"""
    <Chat.choice_card
      id="question"
      title="Format"
      message_id="m1"
      options={[{"Short", "s"}, {"Long", "l"}]}
      facts={[{"Audience", "Team"}]}
      kind={@status}
      can_respond={@allowed}
      pending={@pending}
      selected={@selected}
      on_response="respond-to-card"
    >
      Choose a format.
    </Chat.choice_card>
    """)
  end

  test "an open question sends the opaque message and option, never a permission grant" do
    html = question(%{})
    assert html =~ ~s(phx-hook="JidokaChatChoice")
    assert html =~ ~s(aria-label="Reply options")
    assert html =~ ~s(phx-click="respond-to-card")
    assert html =~ ~s(phx-value-message="m1")
    assert html =~ ~s(phx-value-option="s")
    assert html =~ "Audience"
    refute html =~ "Approve"
    assert question(%{pending: true}) =~ "disabled"

    for state <- [%{allowed: false}, %{selected: "Long"}, %{status: "result"}] do
      refute question(state) =~ "respond-to-card"
    end

    assert question(%{selected: "Long"}) =~ ~s(id="question-selected")
  end

  test "thread navigation preserves the native link, static label and existing event" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Chat.thread_link count={0} patch="/app/room?thread=m" empty_label="Open thread" />
      <Chat.thread_link count={1} href="/m" />
      <Chat.thread_link count={2} click="open" value="m" />
      <Chat.thread_link count={3} />
      """)

    assert html =~ ~s(href="/app/room?thread=m")
    assert html =~ ~s(data-phx-link="patch")
    assert html =~ "Open thread"
    assert html =~ ~s(href="/m")
    assert html =~ "1 reply"
    assert html =~ "2 replies"
    assert html =~ ~s(phx-value-id="m")
    assert html =~ "3 replies"
    assert length(String.split(html, "<button")) == 2
  end
end
