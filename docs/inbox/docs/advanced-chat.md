# Advanced chat

Open **Templates → Advanced chat** in Storybook. The Operator desk has two
chats. Each keeps its own draft, selected sources, reply mode, queue, and brief.

## Reference patterns

| Reference | Pattern | In the Operator desk |
| --- | --- | --- |
| Jidoka Pi | Enter sends or queues. Shift+Enter adds a line break. Stop stays available during a reply. Room drafts and active replies survive a room switch. | The composer keeps Stop separate from submit. LiveView changes the active message in place and restores each room's draft. See `jidoka_pi/src/app.ts`. |
| Codex | Queue saves the next instruction. Steer changes the work in progress. | Queue is the default. Select Steer to add guidance to the active reply. A stopped run leaves its queued message ready to edit or send. [Codex interaction guide](https://developers.openai.com/blog/mastering-codex-remote-for-engineering) |
| ChatGPT | Dictation and voice have separate entry points. Voice has a mute control and an explicit exit. | Dictation puts a reviewed phrase in the draft. Voice keeps the transcript in the current chat and exposes Mute and End voice. [ChatGPT Voice](https://help.openai.com/en/articles/20001274-chatgpt-voice) |
| Claude | Voice offers hands-free and push-to-talk modes. Artifacts open beside the conversation. | Voice has both sample input modes, captions, and playback speed. The brief opens beside the chat at wide widths and in a dialog at narrow widths. Each finished run adds a version for review. [Claude voice](https://support.claude.com/en/articles/11101966-use-voice-mode), [Claude artifacts](https://support.claude.com/en/articles/17153992-what-are-artifacts-and-how-do-i-use-them) |

## Try the controls

1. Type `/` in the composer and use the arrow keys and Enter to select a
   prompt. Type `@` to select a source. Edit the prompt before you send it.
2. After you send, enter one follow-up to queue it. Select Steer and send
   new guidance while the first reply is active. You can stop the reply and
   keep, edit, or send the queued message.
3. Review the new brief, record a decision, and open Previous versions.
   Switch chats to compare the drafts and briefs.
4. Select Dictate, load the sample phrase, and insert it into the draft.
   Select Voice conversation to try mute, captions, push to talk, and
   playback speed. Select Read aloud on a reply to use an installed local
   English voice if the browser exposes one.

## Phoenix implementation

- A LiveView stream gives each message a stable DOM ID. A timer updates
  only the active reply row. The room state keeps replies and drafts when
  the transcript changes rooms. A run token discards late timer events
  after Stop. [Phoenix LiveView streams](https://hexdocs.pm/phoenix_live_view/Phoenix.LiveView.html#stream/4)
- The composer hook reads the caret locally and inserts the selected
  prompt or source. Arrow keys, Enter, and Escape work before form submit.
  Shift+Enter and input method composition keep their native behavior.
  The hook sends only the selected source to LiveView as a separate event.
  [Phoenix JavaScript hooks](https://hexdocs.pm/phoenix_live_view/js-interop.html)
- The playback hook owns browser speech and cancels it on room change,
  voice exit, or disconnect. The demo simulates microphone input and model
  output. It never starts a microphone. The reply can be played through an
  installed local voice.
- CSS container queries adapt the brief to the preview width and keep
  chat, composer, and artifact layouts on the shared Jidoka UI tokens.
