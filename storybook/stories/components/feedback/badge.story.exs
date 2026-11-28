defmodule JidokaUIStorybook.BadgeStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Badge.badge/1

  def variations do
    [
      %Variation{id: :neutral, slots: ["Draft"]},
      %Variation{id: :category, attributes: %{dot: false}, slots: ["Watch only"]},
      %Variation{id: :info, attributes: %{tone: "info"}, slots: ["In progress"]},
      %Variation{id: :success, attributes: %{tone: "success"}, slots: ["Complete"]},
      %Variation{id: :warning, attributes: %{tone: "warning"}, slots: ["Needs review"]},
      %Variation{id: :danger, attributes: %{tone: "danger"}, slots: ["Blocked"]}
    ]
  end
end
