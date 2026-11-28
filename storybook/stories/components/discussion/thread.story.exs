defmodule JidokaUIStorybook.Discussion.ThreadStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Discussion.thread/1
  def render_source, do: :function

  def variations do
    comments = [
      %{
        id: "sam",
        author: "Sam Lee",
        body: "The run includes two verified sources.",
        replies: [
          %{
            id: "devon",
            author: "Devon Soto",
            body: "I checked the report and its recorded revision."
          }
        ]
      }
    ]

    [
      %Variation{
        id: :nested,
        attributes: %{title: "Release discussion", comments: comments, surface: "well"}
      }
    ]
  end
end
