defmodule JidokaUIStorybook.ChatComposerStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.composer/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :reply,
        attributes: %{
          field:
            {:eval, ~s|Phoenix.Component.to_form(%{"body" => ""}, as: :chat_preview)[:body]|},
          placeholder: "Write a message"
        },
        slots: [
          "<:actions><Jidoka.UI.Button.button type=\"button\">Send</Jidoka.UI.Button.button></:actions>"
        ]
      },
      %Variation{
        id: :rich,
        description:
          "Rich editing writes Markdown to the field. Type @, /, or $ for suggestions. Select text to format it.",
        attributes: %{
          field: {:eval, ~s|Phoenix.Component.to_form(%{"body" => ""}, as: :chat_rich)[:body]|},
          placeholder: "Write a message. Type @ to mention an Agent.",
          rich: true,
          suggestions: [
            %{
              trigger: "@",
              title: "Room Agents",
              items: [
                %{label: "Operator", value: "operator", aliases: ["op"]},
                %{label: "Release reviewer", value: "release-reviewer"}
              ]
            },
            %{
              trigger: "/",
              title: "Chat commands",
              items: [
                %{
                  label: "dictate",
                  description: "Start dictation",
                  control: "[data-dictation-mic]"
                }
              ]
            },
            %{
              trigger: "$",
              title: "Skills",
              items: [
                %{label: "summarize", description: "Summarize the thread", insert: "$summarize "},
                %{label: "triage", description: "Sort open requests", insert: "$triage "}
              ]
            }
          ],
          dictation: %{
            provider: "OpenAI",
            model: "gpt-4o-mini-transcribe",
            duration_ms: 120_000,
            max_bytes: 10_000_000,
            upload: "dictation"
          }
        },
        slots: [
          "<:actions><Jidoka.UI.Button.button type=\"button\" variant=\"primary\" data-chat-send>Send</Jidoka.UI.Button.button></:actions>"
        ]
      },
      %Variation{
        id: :disabled,
        attributes: %{
          field: {:eval, ~s|Phoenix.Component.to_form(%{"body" => ""}, as: :chat_locked)[:body]|},
          disabled: true
        },
        slots: [
          "<:actions><Jidoka.UI.Button.button disabled>Send</Jidoka.UI.Button.button></:actions>"
        ]
      }
    ]
  end
end
