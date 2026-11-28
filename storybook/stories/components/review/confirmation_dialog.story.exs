defmodule JidokaUIStorybook.ConfirmationDialogStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Review.confirmation_dialog/1
  def aliases, do: [Jidoka.UI.Button]
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :preview,
        attributes: %{
          title: "Review package update",
          description: "Check the target before you record a decision."
        },
        slots: [
          "<:trigger>Review update</:trigger>",
          "<p>Target repository: example/tooling</p>",
          ~s|<:actions><Button.button variant="secondary" data-close>Cancel</Button.button></:actions>|
        ]
      },
      %Variation{
        id: :disconnect,
        attributes: %{
          title: "Disconnect GitHub?",
          description: "This removes the local connection for the example account.",
          trigger_attrs: %{"data-variant": "danger-outline"}
        },
        slots: [
          "<:trigger>Disconnect GitHub</:trigger>",
          """
          <:actions>
            <Button.button variant="secondary" data-close>Cancel</Button.button>
            <Button.button variant="danger" data-close>Disconnect</Button.button>
          </:actions>
          """
        ]
      },
      %Variation{
        id: :unavailable,
        attributes: %{
          title: "Review package update",
          description: "Wait for the source evidence to finish loading.",
          disabled: true
        },
        slots: [
          "<:trigger>Review update</:trigger>",
          ~s|<:actions><Button.button variant="secondary" data-close>Cancel</Button.button></:actions>|
        ]
      }
    ]
  end
end
