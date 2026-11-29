defmodule Northline.Integrations do
  @moduledoc false
  use Phoenix.Component

  import Phoenix.LiveView, only: [clear_flash: 2, put_flash: 3]

  alias Jidoka.UI
  alias Northline.Settings

  def fixtures do
    [
      %{
        id: "warehouse",
        name: "Warehouse feed",
        description: "Imports stock counts from Chicago and Denver.",
        account: "Northline warehouses",
        status: :connected,
        checked: "Nov 27, 10:06 AM CT",
        related: {"View products", "/products"}
      },
      %{
        id: "carrier",
        name: "Carrier tracking",
        description: "Updates fulfillment as parcels move between carrier checkpoints.",
        account: "Northline ground shipping",
        status: :issue,
        checked: "Nov 27, 10:20 AM CT",
        related: {"View the Cedar Trail order", "/orders/NL-2048"}
      },
      %{
        id: "support",
        name: "Support inbox",
        description: "Imports customer messages into the support queue.",
        account: "",
        status: :disconnected,
        checked: nil,
        related: {"View support tickets", "/support"}
      }
    ]
  end

  def event(socket, event, params) do
    case Enum.find(socket.assigns.integrations, &(&1.id == socket.assigns.operation_id)) do
      nil -> socket
      item -> update_connection(socket, item, event, params)
    end
  end

  defp update_connection(socket, %{status: status} = item, "integration-connect", %{
         "connection" => %{"account" => account}
       })
       when is_binary(account) and status in [:disconnected, :issue] do
    account = String.trim(account)

    if String.length(account) in 1..80 do
      socket
      |> save(%{item | account: account, status: :connected, checked: "This session"})
      |> put_flash(:info, "Sample connection saved")
    else
      assign(socket, :integration_error, "Enter an account label with 1 to 80 characters.")
    end
  end

  defp update_connection(socket, %{status: :connected} = item, "integration-test", _) do
    socket
    |> save(%{item | checked: "This session"})
    |> put_flash(:info, "Sample connection check passed")
  end

  defp update_connection(socket, %{status: :issue} = item, "integration-test", _) do
    socket
    |> save(%{item | checked: "This session"})
    |> clear_flash(:info)
    |> put_flash(:error, "The sample connection expired. Reconnect it and check again.")
  end

  defp update_connection(socket, %{status: status} = item, "integration-disconnect", _)
       when status in [:connected, :issue] do
    socket
    |> save(%{item | status: :disconnected, checked: nil})
    |> put_flash(:info, "Sample connection disconnected")
  end

  defp update_connection(socket, _, _, _), do: socket

  defp save(socket, item) do
    items = Enum.map(socket.assigns.integrations, &if(&1.id == item.id, do: item, else: &1))

    socket
    |> assign(integrations: items, integration_error: nil)
    |> clear_flash(:error)
  end

  attr :items, :list, required: true

  def page(assigns) do
    ~H"""
    <UI.Layout.page_header
      title="Integrations"
      description="See which sample systems supply stock, shipping, and support data."
    >
      <:actions>
        <UI.Navigation.link patch="/settings/access#api-keys" variant="secondary">API keys</UI.Navigation.link>
      </:actions>
    </UI.Layout.page_header>
    <div class="integration-grid">
      <UI.Layout.panel :for={item <- @items} title={item.name}>
        <div class="integration-card-body">
          <div><.status value={item.status} /></div>
          <p class="record-empty">{item.description}</p>
          <UI.Navigation.link patch={"/integrations/" <> item.id} aria-label={"Manage " <> item.name}>
            Manage connection
          </UI.Navigation.link>
        </div>
      </UI.Layout.panel>
    </div>
    """
  end

  attr :item, :map, required: true
  attr :error, :string, default: nil

  def detail(%{item: nil} = assigns) do
    ~H"""
    <UI.Layout.page_header title="Integration unavailable">
      <:back>
        <UI.Navigation.link patch="/integrations" variant="quiet">All integrations</UI.Navigation.link>
      </:back>
    </UI.Layout.page_header>
    """
  end

  def detail(assigns) do
    ~H"""
    <UI.Layout.page_header title={@item.name} description={@item.description}>
      <:back>
        <UI.Navigation.link patch="/integrations" variant="quiet">All integrations</UI.Navigation.link>
      </:back>
      <:meta><.status value={@item.status} /></:meta>
    </UI.Layout.page_header>
    <UI.Layout.split rail_label="Connection details" class="record-workspace">
      <UI.Layout.panel title="Connection">
        <UI.Feedback.alert :if={@item.status == :issue} id="integration-expired" tone="warning">
          The tracking connection expired. Save the account label again to reconnect it.
        </UI.Feedback.alert>
        <.form
          :let={form}
          :if={@item.status != :connected}
          for={to_form(%{"account" => @item.account}, as: :connection)}
          id="integration-connection-form"
          phx-submit="integration-connect"
          class="northline-advanced-stack"
        >
          <UI.Field.input
            field={form[:account]}
            label="Account label"
            maxlength="80"
            errors={if(@error, do: [@error], else: [])}
          />
          <p class="record-empty">Use a sample account label to connect.</p>
          <div>
            <UI.Button.button type="submit">{if(@item.status == :issue,
              do: "Reconnect",
              else: "Connect"
            )}</UI.Button.button>
          </div>
        </.form>
        <div :if={@item.status != :disconnected} class="jidoka-actions">
          <UI.Button.button variant="secondary" phx-click="integration-test">Check connection</UI.Button.button>
          <UI.Button.button variant="quiet" phx-click="integration-disconnect">Disconnect</UI.Button.button>
        </div>
      </UI.Layout.panel>
      <:rail>
        <UI.Layout.panel title="Details">
          <Settings.facts facts={[
            {"Account", if(@item.status != :disconnected, do: @item.account, else: "Disconnected")},
            {"Last check", @item.checked || "No checks yet"}
          ]} />
          <UI.Navigation.link patch={elem(@item.related, 1)}>{elem(@item.related, 0)}</UI.Navigation.link>
        </UI.Layout.panel>
      </:rail>
    </UI.Layout.split>
    """
  end

  attr :value, :atom, required: true

  defp status(assigns) do
    {title, tone} =
      case assigns.value do
        :connected -> {"Connected", "success"}
        :issue -> {"Needs attention", "warning"}
        :disconnected -> {"Disconnected", "neutral"}
      end

    assigns = assign(assigns, title: title, tone: tone)
    ~H"<UI.Badge.badge tone={@tone}>{@title}</UI.Badge.badge>"
  end
end
