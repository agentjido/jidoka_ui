defmodule JidokaUIStorybook.Billing.SummaryStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Billing.summary/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :receipt,
        attributes: %{
          title: "November receipt",
          label: "Invoice",
          reference: "RD-102",
          amount: "$29.00",
          state: "complete",
          state_label: "Paid"
        }
      }
    ]
  end
end
