defmodule JidokaUIStorybook.ComposerStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Content.composer/1
  def aliases, do: [Jidoka.UI.Button]
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :reply,
        attributes: %{
          field: {:eval, ~s|Phoenix.Component.to_form(%{"body" => ""}, as: :reply)[:body]|},
          label: "Reply"
        },
        slots: ["<:actions><Button.button>Post reply</Button.button></:actions>"]
      },
      %Variation{
        id: :disabled,
        attributes: %{
          field:
            {:eval, ~s|Phoenix.Component.to_form(%{"body" => ""}, as: :locked_reply)[:body]|},
          disabled: true
        },
        slots: ["<:actions><Button.button disabled>Post reply</Button.button></:actions>"]
      }
    ]
  end
end
