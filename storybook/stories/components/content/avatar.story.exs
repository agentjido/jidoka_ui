defmodule JidokaUIStorybook.AvatarStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Data.avatar/1
  def render_source, do: :function

  def variations do
    [
      %Variation{id: :beside_name, attributes: %{initials: "MR"}},
      %Variation{id: :standalone, attributes: %{initials: "RA", label: "Release agent"}}
    ]
  end
end
