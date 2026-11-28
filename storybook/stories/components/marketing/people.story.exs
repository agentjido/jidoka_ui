defmodule JidokaUIStorybook.Marketing.PeopleStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Marketing.people/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :contributors,
        attributes: %{title: "Meet the contributors"},
        slots: [
          ~s(<:person name="Devon Soto" role="Release reviewer" initials="DS">Reviews changes to release records.</:person>),
          ~s(<:person name="Sam Lee" role="Tool maintenance" initials="SL" />)
        ]
      }
    ]
  end
end
