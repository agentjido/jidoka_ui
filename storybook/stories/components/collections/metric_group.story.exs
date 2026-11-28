defmodule JidokaUIStorybook.MetricGroupStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Data.metric_group/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :review_summary,
        attributes: %{label: "Portfolio summary"},
        template: """
        <div style="width: min(100%, 50rem)">
          <.psb-variation />
        </div>
        """,
        slots: [
          """
          <Jidoka.UI.Data.metric
            label="Decisions due"
            value={3}
            variant="compact"
            href="/storybook/templates/cases_workbench"
          />
          """,
          """
          <Jidoka.UI.Data.metric
            label="Changes in 24 hours"
            value={267}
            variant="compact"
          />
          """,
          """
          <Jidoka.UI.Data.metric
            label="Evidence gaps"
            value="—"
            description="Coverage is unavailable"
            variant="compact"
          />
          """
        ]
      }
    ]
  end
end
