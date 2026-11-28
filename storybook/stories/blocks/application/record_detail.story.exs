defmodule JidokaUIStorybook.Application.RecordDetailStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.RecordDetail.details/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :run,
        attributes: %{
          title: "Release check",
          description: "The runner saved the result for review.",
          status: "Ready",
          tone: "success"
        },
        slots: [
          ~s(<:fact label="Reference">RUN-81</:fact>),
          ~s(<:fact label="Repository">review-tools</:fact>),
          ~s(<:media><Jidoka.UI.Content.code_block text="check=passed" /></:media>)
        ]
      },
      %Variation{
        id: :user,
        attributes: %{title: "Sam Lee", initials: "SL", status: "Active", tone: "info"},
        slots: [
          ~s(<:fact label="Role">Reviewer</:fact>),
          ~s(<:fact label="Reference">USR-13</:fact>)
        ]
      },
      %Variation{
        id: :event,
        attributes: %{title: "Review handoff", status: "Scheduled"},
        slots: [
          ~s(<:fact label="Location">Review desk</:fact>),
          ~s(<:fact label="Reference">EVT-15</:fact>)
        ]
      }
    ]
  end
end
