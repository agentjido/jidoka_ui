defmodule JidokaUIStorybook.Demo.ReleaseTask do
  @moduledoc false
  use Ash.Resource,
    domain: JidokaUIStorybook.Demo.Releases,
    data_layer: Ash.DataLayer.Ets,
    extensions: [MishkaGervaz.Resource]

  import Phoenix.Component, only: [sigil_H: 2]

  actions do
    defaults [:read, create: [:title, :status], update: [:title, :status]]
  end

  attributes do
    uuid_primary_key :id
    attribute :title, :string, allow_nil?: false, public?: true

    attribute :status, :atom,
      allow_nil?: false,
      public?: true,
      default: :needs_review,
      constraints: [one_of: [:needs_review, :in_progress, :complete]]
  end

  mishka_gervaz do
    table do
      identity do
        name :release_tasks
        route "/storybook/templates/declarative_table"
      end

      source do
        actions do
          read :read
        end
      end

      columns do
        column :title do
          sortable true

          ui do
            label "Task"
          end
        end

        column :status do
          render &__MODULE__.render_status/1

          ui do
            label "Status"
          end
        end
      end

      filters do
        filter :search, :text do
          fields [:title]

          ui do
            label "Search tasks"
          end
        end
      end

      row_actions do
        action :inspect_task do
          type :event
          event "inspect_task"

          ui do
            label "Inspect"
          end
        end
      end

      presentation do
        template JidokaUIStorybook.Demo.ReleaseTable
        ui_adapter JidokaUIStorybook.Demo.Gervaz
      end
    end

    form do
      identity do
        name :release_task_form
      end

      source do
        actions do
          create :create
          update :update
          read :read
        end
      end

      fields do
        field :title, :text do
          required true

          ui do
            label "Task title"
            description "Use a short title that states the work."
          end
        end
      end

      groups do
        group :task do
          fields [:title]

          ui do
            label "Release task"
          end
        end
      end

      presentation do
        ui_adapter JidokaUIStorybook.Demo.Gervaz
      end
    end
  end

  def render_status(status) do
    {label, tone} =
      case status do
        :needs_review -> {"Needs review", "warning"}
        :in_progress -> {"In progress", "info"}
        :complete -> {"Complete", "success"}
      end

    assigns = %{label: label, tone: tone}

    ~H"""
    <JidokaUIStorybook.Demo.Gervaz.badge label={@label} tone={@tone} />
    """
  end

  def seed! do
    Ash.Seed.seed!(__MODULE__, [
      %{title: "Verify release notes", status: :needs_review},
      %{title: "Run the preflight checks", status: :in_progress},
      %{title: "Prepare the release branch", status: :complete}
    ])
  end
end
