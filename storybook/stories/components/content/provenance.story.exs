defmodule JidokaUIStorybook.ProvenanceStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Content.provenance/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    facts = [
      "<:fact label=\"Inference\">Default profile</:fact>",
      "<:fact label=\"Tools\"><code>dependency_scan</code>, <code>license_diff</code></:fact>",
      "<:fact label=\"Sources\">1 scan output, 1 lockfile</:fact>",
      "<:fact label=\"Run\">09:11, 42 s</:fact>"
    ]

    [
      %Variation{
        id: :not_reviewed,
        attributes: %{open: true},
        slots:
          facts ++
            [
              "<:actions><Jidoka.UI.Button.button variant=\"quiet\" phx-click=\"review\">Mark reviewed</Jidoka.UI.Button.button></:actions>"
            ]
      },
      %Variation{id: :reviewed, attributes: %{reviewed_by: "Mike H."}, slots: facts}
    ]
  end
end
