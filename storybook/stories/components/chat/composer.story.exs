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
