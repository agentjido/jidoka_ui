defmodule JidokaUIStorybook.CodeBlockStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Content.code_block/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :log,
        attributes: %{text: "[09:12] Found 4 repositories\n[09:13] Scan in progress"}
      },
      %Variation{
        id: :escaped_markup,
        attributes: %{text: "<source id=\"run-42\">Current</source>"}
      }
    ]
  end
end
