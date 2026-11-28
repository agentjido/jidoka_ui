defmodule JidokaUIStorybook.ChatCodeSampleStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.code_sample/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :elixir,
        attributes: %{language: "Elixir", text: "Enum.count([:passed, :passed, :pending])"}
      },
      %Variation{
        id: :shell_output,
        attributes: %{language: "Test output", text: "10 tests, 0 failures"}
      }
    ]
  end
end
