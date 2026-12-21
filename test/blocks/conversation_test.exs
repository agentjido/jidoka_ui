defmodule Jidoka.UI.ConversationTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  import Phoenix.LiveViewTest, only: [render_component: 2, rendered_to_string: 1]
  alias Jidoka.UI.Chat

  test "a room exposes its members, unread divider and reply target without losing the cancel action" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Chat.room label="Review room">
        <:header>
          <Chat.participants id="members">
            <:trigger>Members</:trigger>
            <:person kind="person" name="Lee" initials="L" presence="Online" />
            <:person kind="agent" name="Editor" initials="E" description="Checks text" />
          </Chat.participants>
        </:header>
        <Chat.divider label="Unread" unread />
        <Chat.message id="m7" author="Lee" text="Review the draft" role="person" />
        <:composer>
          <Chat.reply_context
            label="Reply to Lee"
            href="#m7"
            preview="Review the draft"
            on_cancel="clear-reply"
          />
        </:composer>
      </Chat.room>
      """)

    assert html =~ ~s(aria-label="Review room")
    assert html =~ "Online"
    assert html =~ "Checks text"
    assert html =~ "Unread"
    assert html =~ ~s(href="#m7")
    assert html =~ ~s(aria-label="Cancel reply")
    assert html =~ ~s(phx-click="clear-reply")
  end

  test "message actions and interactive reactions carry the selected ID" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Chat.action_menu id="options" label="Message actions">
        <:item label="Reply" click="reply" value="m7" />
        <:submenu label="More" items={[%{label: "Hide", click: "hide", value: "m7"}]} />
      </Chat.action_menu>
      <Chat.reactions>
        <:item emoji="+" label="Agree" count={2} click="react" value="agree" selected />
        <:item emoji="?" label="Question" count={1} />
      </Chat.reactions>
      """)

    assert html =~ ~s(phx-click="hide")
    assert length(Regex.scan(~r/phx-value-id="m7"/, html)) == 2
    assert html =~ ~s(aria-label="Agree, 2")
    assert html =~ ~s(aria-pressed="true")
    assert html =~ ~s(phx-value-id="agree")
    assert html =~ "Question"
    assert length(Regex.scan(~r/phx-click="react"/, html)) == 1
  end

  test "opening the source panel connects the close control and escapes code" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Chat.panel id="details" title="Sources" final_focus="#open" open>
        <:trigger>Inspect</:trigger>
        <Chat.disclosure title="Files" kind="sources" open>
          <Chat.rich_content>
            <Chat.code_sample id="xml" language="XML" text="<doc />" />
          </Chat.rich_content>
        </Chat.disclosure>
      </Chat.panel>
      """)

    assert html =~ ~s(aria-label="Close Sources")
    assert html =~ "#details-close"
    assert html =~ "#open"
    assert html =~ ~s(id="xml-copy")
    assert html =~ "&lt;doc /&gt;"
    refute html =~ "<doc />"
  end

  test "a link preview has one navigation action even if a click callback is supplied" do
    opts = [
      title: "Spec",
      kind: "image",
      image: "/file.png",
      image_alt: "Diagram",
      click: "inspect",
      value: "id"
    ]

    link = render_component(&Chat.preview_card/1, [href: "/spec"] ++ opts)
    assert link =~ ~s(href="/spec")
    assert link =~ ~s(alt="Diagram")
    refute link =~ "phx-click"
    button = render_component(&Chat.preview_card/1, opts)
    assert button =~ ~s(phx-click="inspect")
    assert button =~ ~s(phx-value-id="id")

    for kind <- ~w(link image file) do
      plain = render_component(&Chat.preview_card/1, title: "Preview", kind: kind)
      refute plain =~ "<button"
      refute plain =~ "<a "
      assert plain =~ ~s(aria-hidden="true")
    end
  end

  test "a host can distinguish removing a draft source, cancelling a queued message and retrying" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Chat.context_scope scope="Selected files">
        <:source label="Spec" on_remove="remove-file" />
        <:source label="Policy" />
      </Chat.context_scope>
      <Chat.queue message="Check sources">
        <:actions><button phx-click="cancel">Cancel</button></:actions>
      </Chat.queue>
      <Chat.recovery description="Lost connection">
        <:actions><button phx-click="retry">Retry</button></:actions>
      </Chat.recovery>
      """)

    assert html =~ ~s(aria-label="Remove Spec")
    refute html =~ "Remove Policy"
    assert html =~ "Check sources"
    assert html =~ "Lost connection"
    for event <- ~w(remove-file cancel retry), do: assert(html =~ ~s(phx-click="#{event}"))
  end
end
