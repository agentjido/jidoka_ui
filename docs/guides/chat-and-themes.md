---
title: Add a theme and a conversation
status: current
last-reviewed: 2026-12-21
---

# Add a theme and a conversation

Use [Jidoka UI v0.7.0](../../README.md#add-the-git-dependency) to add a
theme and a conversation to a Phoenix LiveView. Keep the package, CSS
and [hooks](../../priv/static/jidoka_ui/hooks.js) at the same revision.
Register the hooks once in the host LiveSocket.

Run [Storybook](../../README.md) and open the
[Block Library](http://localhost:4013/storybook/block_library).
Select **Small Chat Room** to try history, a failed send and a retry.
See [Block Examples](http://localhost:4013/storybook/block_examples)
for file attachments, threads and search.
Use the [Component Library](http://localhost:4013/storybook/component_library#Chat.message)
to inspect a single chat function. Filter by module or status. Search by
name, purpose or event. Select **Open story** for the complete example.

## Choose a theme

A preset needs only its name. The default is Mineral. Use `Theme.default_palette/0`
to get its name. Slate and Paper share the same controls. Use `palette="standard"`
to keep the previous blue colors. See the [upgrade notes](../reference/migration-log.md#mineral-defaults).
Use `palette="slate-graphite"` for Slate colors in light mode and charcoal
surfaces with blue actions in dark mode. Use the header, canvas, work plane
and floating tokens for navigation, page backgrounds, inset content and
panels. The preset reserves the ID `slate-graphite`. Rename a custom
palette with that ID before upgrading.

Mode, density and typography are independent. System mode follows the browser.
The new `typography` option requires the checkout that contains this change.
Use `typography="compact"` to set body text to `--jidoka-type-control`.
With a 16px root size, this changes body text from 14px to 13px. Headings,
labels, controls and spacing keep their sizes. Set `density="compact"`
separately to change spacing. Each nested scope starts with its own defaults.

~~~heex
<Jidoka.UI.Theme.scope palette="ocean" mode="system" typography="compact">
  <p>Review the remaining check before release.</p>
  <Jidoka.UI.Button.button>Save</Jidoka.UI.Button.button>
</Jidoka.UI.Theme.scope>
~~~

Call `Jidoka.UI.Theme.palettes/0` for the available names. To ship a custom
theme with an app, validate a map at build time. To import JSON, pass the
original string to `validate/1` so that duplicate keys remain detectable.

~~~elixir
alias Jidoka.UI.Theme

{:ok, studio} = Theme.validate(%{
  "version" => 1, "id" => "studio", "base" => "plum",
  "light" => %{"accent" => "#005F58", "accent-hover" => "#004B45"},
  "dark" => %{"accent" => "#007E72", "accent-hover" => "#006459"}
})
~~~

Assign the result to `@studio` and use
`<Jidoka.UI.Theme.scope palette="plum" custom={@studio}>…</Jidoka.UI.Theme.scope>`.
An invalid custom value falls back to the specified preset. A missing or
invalid preset falls back to Mineral. Each scope sets its own values.

- Supply both mode objects. Each inherits omitted colors from the base.
  Editable roles are `accent`, `accent-hover`, `on-accent`, `accent-ink`
  and `focus`. Use six-digit hex values. The JSON limit is 4,096 bytes.
- Start the ID with a lowercase letter. Use lowercase letters, digits
  and single hyphens. The maximum length is 48. Preset IDs are reserved.
  Check uniqueness among the host's saved themes before writing.
- Check the [validation rules](../../lib/jidoka_ui/theme/palette.ex) again
  on load and after a token update. The high-contrast base retains its
  stricter text requirement. Invalid edits return an error.
- The custom scope uses an inline style. For hosts with a restrictive
  style policy, call `Theme.declarations/1` and put the validated declarations
  in an allowed stylesheet under a host-controlled selector. Use the base
  preset on the scope. Keep dialogs within the scope or apply the same
  settings to a separate overlay root.

## Connect the editor

[Appearance editor](../../storybook/stories/blocks/application/appearance_editor.story.exs)
has a live example with import, export, cancel, reset, a draft and a picker.
Its storage hook keeps one copy in this browser. A second tab can change
that copy. This example cannot enforce server-side permissions or atomic writes.

~~~heex
<Jidoka.UI.Theme.editor id="profile-theme" draft={@draft}
  on_change="preview" on_save="save" error={@error} />
~~~

1. Initialize the draft, preview and saved value with the same valid map.
2. For either event, pass `params["theme"]` and the previous draft to
   `Theme.edit(previous, fields)`. A change of base resets the colors.
3. Keep the edited draft. Pass it to `Theme.validate/1`. On error, show
   the reason and keep the last valid preview.
4. On Save, check ownership, permission and revision in the host.
   Confirm the saved state only after storage succeeds. On conflict,
   retain the draft and offer a reload. Cancel restores the saved value.
5. Keep mode, density, typography and palette preferences separate. Check the
   [typography and palette samples](../../storybook/stories/foundations/theme_matrix.story.exs)
   with the [keyboard checks](../reference/keyboard-contracts.md).

## Assemble a room

Start with the [two-room example](../../storybook/stories/blocks/chat/small_room.story.exs).
It uses the same components for a plain field and a rich composer. Each
room has its own form, transcript, stream IDs, turn and retry key. Supply
only the slots you need. Keep stream updates inside the transcript.

| Task | Shared UI | Host responsibility |
| --- | --- | --- |
| Read and reply | `room`, `room_header`, `transcript`, `message`, `composer` | Supply stream rows and author identity. Send once. Keep the retry key and draft on failure. |
| Add tools | `draft_items`, `preview_card`, composer suggestions | Scope the input selector to one composer. Check files, consent and links before use. |
| Stop a reply | `activity_status`, `recovery` | Check the turn and agent. Ignore a late completion after a stop. |
| Open a thread | `thread_link`, `panel` | Choose a patch, native link, button event or static count. Preserve the mount prefix. |
| Find a message | [Conversations](../../storybook/stories/blocks/chat/conversations.story.exs) | Limit results to the current membership, room and query. Ignore stale replies. |
| Inspect work | [Operations room](../../storybook/stories/templates/operations_room.story.exs) | Select safe evidence. Keep execution, revision checks and approvals in the host. |

The examples use local data and timers. Production delivery, uploads and
agent calls stay in the host. Pass plain text while an answer streams.
Sanitize complete rich content before you supply a slot.

### Show a choice

~~~heex
<Jidoka.UI.Chat.choice_card
  id={"room-choice-#{@row.id}"} message_id={@row.id}
  title="Which version should I prepare?"
  options={[{"Short summary", "short"}, {"Full list", "full"}]}
  can_respond={@allowed} on_response="respond-to-card"
  selected={@confirmed_label} pending={@pending} error={@error} />
~~~

Use a distinct DOM ID for each view of the same message. The event sends
`message` and `option` strings. Check both IDs, access and prior responses.
Return the confirmed label to all views. Set `kind="result"` for a summary.
Use a separate approval workflow when a decision grants permission.
See the [choice example](../../storybook/stories/blocks/chat/choice_card.story.exs)
and the [event tests](../../storybook/test/blocks_test.exs).

The choice card and editor are alpha. Keep other compositions as recipes
until a second application proves it needs the same interface.
See the [local verification record](../plans/2026-12-12-implementation.md).
