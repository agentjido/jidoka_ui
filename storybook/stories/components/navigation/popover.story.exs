defmodule JidokaUIStorybook.PopoverStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Navigation.popover/1
  def aliases, do: [Jidoka.UI.Data, Jidoka.UI.Navigation]

  def variations do
    [
      %Variation{
        id: :evidence,
        attributes: %{
          title: "Portfolio evidence",
          trigger_attrs: %{"data-variant": "secondary"}
        },
        slots: [
          "<:trigger>Evidence · 1h</:trigger>",
          """
          <Data.facts>
            <:item label="Coverage">Partial</:item>
            <:item label="Updated">1 hour ago</:item>
          </Data.facts>
          <Navigation.link href="/storybook/templates/review_console">Open Review console</Navigation.link>
          """
        ]
      }
    ]
  end
end
