defmodule JidokaUIStorybook.RecordRowStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Data.record_row/1
  def render_source, do: :function

  def template do
    """
    <ul class="jidoka-record-list"><.psb-variation /></ul>
    """
  end

  def variations do
    [
      %Variation{id: :plain, slots: ["<:title>Verify release notes</:title>"]},
      %Variation{
        id: :with_metadata_and_action,
        slots: [
          "<:title>Package audit</:title>",
          "<:meta>example/tooling</:meta>",
          "<:actions><Jidoka.UI.Button.button variant=\"secondary\">Inspect</Jidoka.UI.Button.button></:actions>"
        ]
      }
    ]
  end
end
