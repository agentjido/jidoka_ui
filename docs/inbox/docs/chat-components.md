# AI Chat components

The Operations room mockup maps to the components below. Each function has
a story under **Components → Chat**. Open **Templates → Operations room** to
use the components together.

| Story group | Jidoka UI components | States and actions |
| --- | --- | --- |
| Room and history | `Chat.room`, `room_header`, `participants`, `transcript`, `divider` | Room identity, member presence, search, date and unread separators, older messages, jump to latest |
| Messages and replies | `Chat.message`, `receipt`, `action_menu`, `reactions`, `reply_context`, `thread_link` | Agent, participant, and outgoing messages, streaming, edited text, delivery failure and retry, reply, edit, delete, react, retry or continue a response |
| Evidence and agent work | `Chat.rich_content`, `code_sample`, `preview_card`, `disclosure`, `steps`, `activity_status` | Formatted text, code and copy, sources, file and image previews, links, tool work, typing, failed or canceled steps |
| Tool results and decisions | `Chat.request_card` with `Review.permission_scope` | Result card, target and permission details, allow once, deny, approve, keep paused, decision feedback |
| Composer | `Chat.composer`, `draft_items`, `queue` | Growing text input, reply and edit context, uploads, agent mentions, send, stop, queue, edit or remove a queued message |
| Threads and workspace | `Chat.panel` with the message, composer, and evidence components | Thread replies, thread summary, resolution, workspace, attachment preview, room search |

## Shared behavior and appearance

Chelekom v0.0.10 provides the dialog, menu, popover, textarea, pill, and
separator. Chat also uses the existing Jidoka UI buttons, code and copy,
avatars, citations, disclosures, file input, status, and approval scope.
The chat styles use Jidoka UI surface, accent, density, and object color
tokens. Use the `rosewood` palette for a warmer accent or the host app's
existing palette.

Load the stylesheet and register the hooks as shown in the [README](../../../README.md).
Set a height on the room when the transcript must scroll within it. Give every
message a stable, unique DOM ID. For a LiveView stream, put the stream
container inside the transcript's default slot. Use the history and footer
slots for content outside that stream. Pass the unread count and use
`on_follow_change` to record when the reader reaches or leaves the end.
Use `on_jump` for a separate event when the reader selects the jump control.

Put the composer inside the host form. Add `data-chat-send` to its submit
button to make Enter send. Shift+Enter inserts a line break. Set
`enter_to_send={false}` to use native textarea keyboard behavior.
Cmd+Enter or Ctrl+Enter always sends.

Set `rich` for a formatted editing surface. The surface writes Markdown to the
host field, so the form still submits text. Select text to make it bold or
italic. Pass `suggestions` to open a list when a word starts with a trigger
character, such as `@` for Agents, `/` for commands, or `$` for skills. A
suggestion can insert text, set a form field, or click a composer control.
Pass `dictation` to add a microphone. The host handles the `begin` event,
receives the upload, and pushes `jidoka:chat:dictation` with the transcript.
To replace the draft from the server, push `jidoka:chat:draft`. See the
`Chat.composer` documentation for the keys.

Pass plain text or sanitized rich content to message slots. The application
owns Markdown rendering, attachment access, message history, model requests,
queue policy, and approval checks. Check the target and permission on the
server before an approved action runs. The Operations room story uses an
in-memory transcript, local sample uploads, and simulated responses.
