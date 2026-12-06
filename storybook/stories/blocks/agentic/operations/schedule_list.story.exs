defmodule JidokaUIStorybook.Agentic.Operations.ScheduleListStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Operations.schedule_list/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :default,
        description:
          "O4. Scheduled work with the next run, the last result, and a pause switch. `on_pause` receives `id` and `paused`.",
        attributes: %{
          id: "jobs",
          on_pause: "pause_job",
          on_run: "run_job",
          jobs: [
            %{
              id: "j1",
              name: "Nightly evaluation",
              schedule: "0 2 * * *",
              next_run: "Tonight 02:00",
              last_result: "complete",
              last_run: "yesterday"
            },
            %{
              id: "j2",
              name: "Index sources",
              schedule: "*/30 * * * *",
              next_run: "In 12 minutes",
              last_result: "failed",
              last_run: "18 minutes ago"
            },
            %{
              id: "j3",
              name: "Weekly digest",
              schedule: "0 9 * * 1",
              next_run: "Monday 09:00",
              paused: true
            }
          ]
        }
      }
    ]
  end
end
