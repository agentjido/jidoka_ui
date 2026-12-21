defmodule Northline.ServiceNotice do
  @moduledoc false
  use Phoenix.Component

  alias Jidoka.UI
  alias Northline.Layouts

  @maintenance %{
    title: "Catalog index rebuild",
    starts_at: "2026-12-01T22:00:00-06:00",
    window: "Dec 1, 10:00–10:30 PM CT",
    impact: "Product search may take longer during this period."
  }

  def maintenance, do: @maintenance

  def document(kind, mode) do
    {title, label, body} =
      case kind do
        :not_found ->
          {"Page not found", "Error 404",
           "The page may have moved. Return to Overview to continue."}

        :server_error ->
          {"Server error", "Error 500",
           "Northline could not load this page. Check system status before you try again."}

        :maintenance ->
          {"Scheduled maintenance", "Service notice", @maintenance.impact}
      end

    content =
      notice(%{
        title: title,
        label: label,
        description: body,
        maintenance: if(kind == :maintenance, do: @maintenance),
        mode: if(mode in ["light", "dark"], do: mode, else: "system")
      })

    Layouts.root(%{page_title: title, inner_content: content, interactive?: false})
  end

  def path(kind, mode) do
    base =
      case kind do
        :not_found -> "/errors/404"
        :server_error -> "/errors/500"
        :maintenance -> "/maintenance"
      end

    if mode in ["light", "dark"], do: base <> "?mode=" <> mode, else: base
  end

  defp notice(assigns) do
    ~H"""
    <UI.Theme.scope class="northline" mode={@mode} palette="standard">
      <main class="service-notice-shell">
        <UI.Layout.panel class="service-notice">
          <div class="service-notice-brand">
            <span class="northline-mark" aria-hidden="true"></span>
            <strong>Northline Equipment Co.</strong>
          </div>
          <p class="record-empty">{@label}</p>
          <h1>{@title}</h1>
          <p>{@description}</p>
          <dl :if={@maintenance} class="service-notice-timing">
            <div>
              <dt>Work</dt><dd>{@maintenance.title}</dd>
            </div>
            <div>
              <dt>Window</dt>
              <dd><time datetime={@maintenance.starts_at}>{@maintenance.window}</time></dd>
            </div>
          </dl>
          <UI.Layout.toolbar class="service-notice-actions">
            <UI.Navigation.link href="/status" variant="primary">View system status</UI.Navigation.link>
            <UI.Navigation.link href="/" variant="secondary">Go to Overview</UI.Navigation.link>
          </UI.Layout.toolbar>
        </UI.Layout.panel>
      </main>
    </UI.Theme.scope>
    """
  end
end
