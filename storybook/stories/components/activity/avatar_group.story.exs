defmodule JidokaUIStorybook.Activity.AvatarGroupStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Data.avatar_group/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :agents,
        attributes: %{label: "Agents on duty"},
        slots: [
          ~s(<:member name="Ledger" initials="LG" />),
          ~s(<:member name="Intake" initials="IN" />),
          ~s(<:member name="Relay" initials="RL" />)
        ]
      }
    ]
  end
end
