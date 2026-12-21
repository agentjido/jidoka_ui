defmodule Northline.StatusScreen do
  @moduledoc false
  use Phoenix.Component

  alias Jidoka.UI
  alias Northline.ServiceNotice

  @checked_at ~N[2026-11-27 09:40:00]
  @days 30
  @last_day Date.add(NaiveDateTime.to_date(@checked_at), -1)
  @first_day Date.add(@last_day, 1 - @days)

  @services [
    {:workspace, "Workspace", "Sign-in and navigation"},
    {:catalog, "Catalog API", "Product and stock updates"},
    {:orders, "Order processing", "Order and shipment jobs"},
    {:notifications, "Notifications", "Email and shipment notices"},
    {:inference, "Inference gateway", "Connections to model providers"}
  ]

  @incidents [
    %{
      title: "Shipment updates delayed",
      date: ~D[2026-11-19],
      impact: "Order processing and Notifications",
      services: [:orders, :notifications],
      minutes: 18,
      updates: [
        {"10:06 AM", "Shipment jobs stopped sending tracking updates."},
        {"10:24 AM", "The queue cleared and tracking notices resumed."}
      ]
    },
    %{
      title: "Catalog requests failed",
      date: ~D[2026-11-10],
      impact: "Catalog API",
      services: [:catalog],
      minutes: 7,
      updates: [
        {"8:11 AM", "Product searches and stock updates began to fail."},
        {"8:18 AM", "Service restarted and product requests recovered."}
      ]
    },
    %{
      title: "Model requests timed out",
      date: ~D[2026-11-04],
      impact: "Inference gateway",
      services: [:inference],
      minutes: 29,
      updates: [
        {"2:09 PM", "Requests to a model provider began to time out."},
        {"2:38 PM", "The provider recovered and new requests completed."}
      ]
    }
  ]

  def render(assigns) do
    assigns =
      assigns
      |> assign_new(:mode, fn -> "system" end)
      |> assign(
        services: Enum.map(@services, &with_history/1),
        incidents: @incidents,
        days: @days,
        first_day: @first_day,
        last_day: @last_day,
        checked_at: @checked_at,
        maintenance: ServiceNotice.maintenance()
      )

    ~H"""
    <UI.Layout.page_header
      title="System status"
      description="Service availability and incident updates for Northline Equipment."
    />

    <UI.Feedback.alert id="service-health" title="All services operational" tone="success">
      <span class="status-check-time">
        <span>Sample data</span>
        <time datetime={NaiveDateTime.to_iso8601(@checked_at) <> "-06:00"}>
          Checked {Calendar.strftime(@checked_at, "%b %-d at %-I:%M %p")} CT
        </time>
      </span>
    </UI.Feedback.alert>

    <div class="status-grid">
      <UI.Layout.panel class="status-services">
        <div class="panel-heading status-panel-heading">
          <div>
            <h2>Service availability</h2>
            <p>
              {@days}-day uptime · {Calendar.strftime(@first_day, "%b %-d")}–{Calendar.strftime(
                @last_day,
                "%b %-d"
              )}
            </p>
          </div>
          <p class="status-legend">
            <span data-impact="true" aria-hidden="true"></span> Incident day
          </p>
        </div>

        <ul class="status-service-list" role="list">
          <li :for={service <- @services} class="status-service">
            <div class="status-service__header">
              <div>
                <h3>{service.name}</h3>
                <p>{service.description}</p>
              </div>
              <UI.Feedback.status_indicator state="ready" label="Operational" />
            </div>
            <div class="status-service__data">
              <div
                class="status-history"
                role="img"
                aria-label={service.history_label}
                style={"--status-days: #{@days}"}
              >
                <span
                  :for={day <- service.history}
                  data-impact={MapSet.member?(service.incident_days, day)}
                  aria-hidden="true"
                ></span>
              </div>
              <strong>{service.uptime}<span class="jidoka-visually-hidden"> uptime</span></strong>
            </div>
          </li>
        </ul>
      </UI.Layout.panel>

      <div class="status-events">
        <UI.Layout.panel title="Scheduled maintenance" class="status-event-panel">
          <div class="status-maintenance">
            <div>
              <h3>{@maintenance.title}</h3>
              <p><time datetime={@maintenance.starts_at}>{@maintenance.window}</time></p>
            </div>
            <p>{@maintenance.impact}</p>
            <p class="status-maintenance-link">
              <UI.Navigation.link href={ServiceNotice.path(:maintenance, @mode)}>View maintenance notice</UI.Navigation.link>
            </p>
          </div>
        </UI.Layout.panel>

        <UI.Layout.panel title="Incident history" class="status-event-panel">
          <UI.Navigation.disclosure
            :for={incident <- @incidents}
            variant="section"
            class="status-incident"
          >
            <:summary>
              <span class="status-incident__summary">
                <strong>{incident.title}</strong>
                <span>
                  <time datetime={Date.to_iso8601(incident.date)}>
                    {Calendar.strftime(incident.date, "%b %-d")}
                  </time>
                  · Resolved · {incident.minutes} min
                </span>
              </span>
            </:summary>
            <p>{incident.impact} · Central time</p>
            <ol class="status-incident__updates">
              <li :for={{time, update} <- incident.updates}>
                <strong>{time}</strong> {update}
              </li>
            </ol>
          </UI.Navigation.disclosure>
        </UI.Layout.panel>
      </div>
    </div>
    <UI.Layout.panel title="Sample error screens">
      <UI.Layout.toolbar>
        <UI.Navigation.link href={ServiceNotice.path(:not_found, @mode)}>Page not found (404)</UI.Navigation.link>
        <UI.Navigation.link href={ServiceNotice.path(:server_error, @mode)}>Server error (500)</UI.Navigation.link>
      </UI.Layout.toolbar>
    </UI.Layout.panel>
    """
  end

  defp with_history({id, name, description}) do
    history = Date.range(@first_day, @last_day)
    incidents = Enum.filter(@incidents, &(id in &1.services and &1.date in history))
    minutes_down = Enum.sum_by(incidents, & &1.minutes)
    total_minutes = @days * 24 * 60
    uptime = :erlang.float_to_binary(100 * (1 - minutes_down / total_minutes), decimals: 2)
    dates = incidents |> Enum.map(& &1.date) |> Enum.uniq() |> Enum.sort(Date)

    history_label =
      case dates do
        [] -> "No incidents during the reporting period"
        dates -> "Incident days: " <> Enum.map_join(dates, ", ", &Calendar.strftime(&1, "%B %-d"))
      end

    %{
      name: name,
      description: description,
      uptime: uptime <> "%",
      history: history,
      incident_days: MapSet.new(dates),
      history_label: history_label
    }
  end
end
