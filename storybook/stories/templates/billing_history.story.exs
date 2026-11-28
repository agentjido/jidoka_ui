defmodule JidokaUIStorybook.BillingHistoryStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.{
    Activity,
    Billing,
    Button,
    Data,
    Feedback,
    Field,
    Layout,
    Marketing,
    Navigation,
    Table
  }

  alias Jidoka.UI.Chelekom.{Dialog, Drawer, Tabs}

  def doc, do: "Review a sample account, invoice, credit, and support request."

  @account %{"name" => "North Record", "email" => "review@example.com", "plan" => "Team"}
  @invoices [
    %{
      id: "RD-102",
      title: "November invoice",
      total: "$29.00",
      date: ~D[2026-11-15],
      label: "Paid",
      state: "complete"
    },
    %{
      id: "RD-101",
      title: "October invoice",
      total: "$29.00",
      date: ~D[2026-10-15],
      label: "Open",
      state: "warning"
    },
    %{
      id: "RD-100",
      title: "September invoice",
      total: "$29.00",
      date: ~D[2026-09-15],
      label: "Credited",
      state: "complete"
    }
  ]
  @credits [
    %{
      id: "CR-06",
      title: "September service credit",
      total: "$29.00",
      date: ~D[2026-09-20],
      label: "Applied",
      state: "complete"
    },
    %{
      id: "CR-07",
      title: "Workshop credit",
      total: "$9.00",
      date: ~D[2026-11-21],
      label: "Reviewing",
      state: "running"
    }
  ]

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       tab: "account",
       account: @account,
       account_form: to_form(@account, as: :billing),
       editable?: true,
       account_open?: false,
       account_saved?: false,
       overview?: false,
       invoice: hd(@invoices),
       credit: hd(@credits),
       invoice_view: "table",
       credit_view: "list",
       detail: "timeline",
       receipt?: false,
       credit_detail: "compact",
       support?: false,
       support_layout: "inline",
       support_draft: "",
       support_result: nil
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("billing-tab", %{"value" => tab}, socket)
      when tab in ~w(account invoices credits support),
      do: {:noreply, assign(socket, :tab, tab)}

  def handle_event("billing-permission", _, socket),
    do: {:noreply, assign(socket, editable?: !socket.assigns.editable?, account_open?: false)}

  def handle_event("account-open", %{"open" => open?}, socket),
    do: {:noreply, assign(socket, :account_open?, open? && socket.assigns.editable?)}

  def handle_event("overview-open", %{"open" => open?}, socket),
    do: {:noreply, assign(socket, :overview?, open?)}

  def handle_event("receipt-open", %{"open" => open?}, socket),
    do: {:noreply, assign(socket, :receipt?, open?)}

  def handle_event("support-open", %{"open" => open?}, socket),
    do: {:noreply, assign(socket, :support?, open?)}

  def handle_event(
        "account-save",
        %{"billing" => %{"name" => name, "email" => email, "plan" => plan} = fields},
        %{assigns: %{editable?: true}} = socket
      )
      when plan in ~w(Developer Team Enterprise) do
    values = %{fields | "name" => String.trim(name), "email" => String.trim(email)}

    errors =
      for {field, valid?, message} <- [
            {:name, values["name"] != "", "Enter the account name."},
            {:email, Regex.match?(~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/, values["email"]),
             "Enter a valid email address."}
          ],
          !valid?,
          do: {field, {message, []}}

    form = to_form(values, as: :billing, errors: errors, action: :validate)

    socket =
      if errors == [],
        do:
          assign(socket,
            account: values,
            account_form: form,
            account_open?: false,
            account_saved?: true
          ),
        else: assign(socket, :account_form, form)

    {:noreply, socket}
  end

  def handle_event("invoice-select", %{"id" => id}, socket),
    do: {:noreply, select_record(socket, :invoice, @invoices, id)}

  def handle_event("credit-select", %{"id" => id}, socket),
    do: {:noreply, select_record(socket, :credit, @credits, id)}

  def handle_event("invoice-layout", %{"layout" => layout}, socket) when layout in ~w(table list),
    do: {:noreply, assign(socket, :invoice_view, layout)}

  def handle_event("credit-layout", %{"layout" => layout}, socket) when layout in ~w(table list),
    do: {:noreply, assign(socket, :credit_view, layout)}

  def handle_event("invoice-detail", %{"detail" => detail}, socket)
      when detail in ~w(compact timeline drawer),
      do: {:noreply, assign(socket, detail: detail, receipt?: false)}

  def handle_event("credit-detail", %{"detail" => detail}, socket)
      when detail in ~w(compact timeline), do: {:noreply, assign(socket, :credit_detail, detail)}

  def handle_event("support-layout", %{"layout" => layout}, socket)
      when layout in ~w(inline drawer faq),
      do: {:noreply, assign(socket, support_layout: layout, support?: false)}

  def handle_event("support-draft", %{"message" => message}, socket),
    do: {:noreply, assign(socket, :support_draft, message)}

  def handle_event("support-send", %{"message" => message}, socket) do
    if String.length(String.trim(message)) < 16 do
      {:noreply,
       assign(socket,
         support_result: {"danger", "Enter at least 16 characters."},
         support_draft: message
       )}
    else
      {:noreply,
       assign(socket,
         support_result: {"success", "Sample request SR-18 was recorded."},
         support_draft: ""
       )}
    end
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  defp select_record(socket, type, records, id) do
    case Enum.find(records, &(&1.id == id)) do
      nil -> socket
      record -> assign(socket, type, record)
    end
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns = assign(assigns, invoices: @invoices, credits: @credits)

    ~H"""
    <div id="billing-history-example" class="jidoka-preview">
      <Layout.shell>
        <:brand><strong>Release Desk</strong></:brand>
        <:actions>
          <Navigation.link href="/storybook/templates/marketing_pricing" variant="quiet">Compare plans</Navigation.link>
        </:actions>
        <Layout.page_header
          title="Billing and service history"
          description="Review a sample account, invoice, and service credit."
        />
        <Tabs.tabs
          id="billing-tabs"
          value={@tab}
          on_change="billing-tab"
          list_class="billing-section-tabs"
        >
          <:tab value="account">Account</:tab>
          <:tab value="invoices">Invoices</:tab>
          <:tab value="credits">Service credits</:tab>
          <:tab value="support">Support</:tab>
          <:panel value="account">
            <div class="jidoka-stack">
              <.account_summary account={@account} />
              <Feedback.alert
                :if={@account_saved?}
                id="billing-account-saved"
                tone="success"
                urgency="polite"
              >
                Sample account saved.
              </Feedback.alert>
              <div class="jidoka-actions">
                <Button.button
                  variant="quiet"
                  phx-click="billing-permission"
                  aria-pressed={to_string(!@editable?)}
                >Read-only account</Button.button>
                <Dialog.dialog
                  id="billing-overview"
                  class="jidoka-chat-panel"
                  data-side="center"
                  open={@overview?}
                  on_open_change="overview-open"
                  trigger_class="jidoka-button"
                >
                  <:trigger>Open account overview</:trigger>
                  <:title>Account overview</:title>
                  <.account_summary account={@account} />
                  <:close>
                    <Button.button variant="secondary" data-close>Close overview</Button.button>
                  </:close>
                </Dialog.dialog>
                <Button.button :if={!@editable?} disabled>Edit billing details</Button.button>
                <Drawer.drawer
                  :if={@editable?}
                  id="billing-edit"
                  side="right"
                  open={@account_open?}
                  on_open_change="account-open"
                  trigger_class="jidoka-button"
                >
                  <:trigger>Edit billing details</:trigger>
                  <:title>Edit billing details</:title>
                  <.form
                    for={@account_form}
                    id="billing-detail-form"
                    phx-submit="account-save"
                    class="jidoka-stack"
                  >
                    <Field.input field={@account_form[:name]} label="Billing name" required />
                    <Field.input
                      field={@account_form[:email]}
                      label="Billing email"
                      type="email"
                      required
                    />
                    <Field.input
                      field={@account_form[:plan]}
                      label="Plan"
                      type="select"
                      options={~w(Developer Team Enterprise)}
                    />
                    <Button.button type="submit">Save billing details</Button.button>
                  </.form>
                  <:close>
                    <Button.button variant="secondary" data-close>Cancel edit</Button.button>
                  </:close>
                </Drawer.drawer>
              </div>
            </div>
          </:panel>
          <:panel value="invoices">
            <Layout.split rail_label="Invoice detail">
              <Layout.panel title="Invoice history">
                <div class="jidoka-stack">
                  <.history_controls
                    id="invoice"
                    layout={@invoice_view}
                    view_event="invoice-layout"
                    detail={@detail}
                    detail_event="invoice-detail"
                    modes={[
                      {"Compact", "compact"},
                      {"Timeline and stages", "timeline"},
                      {"Receipt drawer", "drawer"}
                    ]}
                  />
                  <.history
                    records={@invoices}
                    mode={@invoice_view}
                    current={@invoice.id}
                    event="invoice-select"
                    label="Invoices"
                  />
                </div>
              </Layout.panel>
              <:rail>
                <.invoice_detail
                  :if={@detail != "drawer"}
                  id="invoice-inline"
                  invoice={@invoice}
                  timeline={@detail == "timeline"}
                />
                <Drawer.drawer
                  :if={@detail == "drawer"}
                  id="billing-receipt"
                  side="right"
                  open={@receipt?}
                  on_open_change="receipt-open"
                  trigger_class="jidoka-button"
                >
                  <:trigger>Open receipt drawer</:trigger>
                  <:title>Receipt detail</:title>
                  <.invoice_detail id="invoice-drawer" invoice={@invoice} timeline />
                  <:close>
                    <Button.button variant="secondary" data-close>Close receipt</Button.button>
                  </:close>
                </Drawer.drawer>
              </:rail>
            </Layout.split>
          </:panel>
          <:panel value="credits">
            <Layout.split rail_label="Credit detail">
              <Layout.panel title="Service credit history">
                <div class="jidoka-stack">
                  <.history_controls
                    id="credit"
                    layout={@credit_view}
                    view_event="credit-layout"
                    detail={@credit_detail}
                    detail_event="credit-detail"
                    modes={[{"Compact", "compact"}, {"Timeline and cards", "timeline"}]}
                  />
                  <.history
                    records={@credits}
                    mode={@credit_view}
                    current={@credit.id}
                    event="credit-select"
                    label="Credits"
                  />
                </div>
              </Layout.panel>
              <:rail>
                <Billing.summary
                  title={@credit.title}
                  label="Credit"
                  reference={@credit.id}
                  amount={@credit.total}
                  state={@credit.state}
                  state_label={@credit.label}
                  surface="well"
                >
                  <:details>
                    <Activity.timeline :if={@credit_detail == "timeline"} label="Credit timeline">
                      <Activity.audit_event
                        title="Credit requested"
                        time={Date.to_iso8601(@credit.date)}
                        datetime={Date.to_iso8601(@credit.date)}
                      />
                      <Activity.audit_event
                        title={
                          if @credit.label == "Applied",
                            do: "Credit applied to the invoice",
                            else: "Billing review in progress"
                        }
                        time="Current status"
                      />
                    </Activity.timeline>
                  </:details>
                </Billing.summary>
              </:rail>
            </Layout.split>
          </:panel>
          <:panel value="support">
            <Layout.panel title="Billing help center">
              <div class="jidoka-stack">
                <form phx-change="support-layout">
                  <Field.input
                    id="billing-support-layout"
                    label="Support layout"
                    name="layout"
                    type="select"
                    value={@support_layout}
                    options={[
                      {"Request form", "inline"},
                      {"Support drawer", "drawer"},
                      {"Questions", "faq"}
                    ]}
                  />
                </form>
                <.support_form
                  :if={@support_layout == "inline"}
                  id="billing-inline-support"
                  draft={@support_draft}
                  result={@support_result}
                />
                <Drawer.drawer
                  :if={@support_layout == "drawer"}
                  id="billing-support-drawer"
                  side="right"
                  open={@support?}
                  on_open_change="support-open"
                  trigger_class="jidoka-button"
                >
                  <:trigger>Open support drawer</:trigger>
                  <:title>Request billing help</:title>
                  <.support_form
                    id="billing-drawer-support"
                    draft={@support_draft}
                    result={@support_result}
                  />
                  <:close>
                    <Button.button variant="secondary" data-close>Close support</Button.button>
                  </:close>
                </Drawer.drawer>
                <Marketing.faq
                  :if={@support_layout == "faq"}
                  title="Billing questions"
                  variant="accordion"
                  accordion_id="billing-questions"
                >
                  <:question title="Where is the receipt?">
                    Open Invoices and select a paid record to download its receipt.
                  </:question>
                  <:question title="Where is the credit?">
                    Open Service credits to check whether a service credit was applied.
                  </:question>
                </Marketing.faq>
                <Navigation.link href="/storybook/templates/marketing_about#about-help">More help</Navigation.link>
              </div>
            </Layout.panel>
          </:panel>
        </Tabs.tabs>
      </Layout.shell>
    </div>
    """
  end

  defp account_summary(assigns) do
    ~H"""
    <Billing.summary title={@account["name"]} label="Account" reference="WS-17" state_label="Active">
      <:details>
        <Data.facts>
          <:item label="Billing email">{@account["email"]}</:item>
          <:item label="Current plan">{@account["plan"]}</:item>
          <:item label="Payment method">Card ending in 0027</:item>
        </Data.facts>
      </:details>
    </Billing.summary>
    """
  end

  defp history_controls(assigns) do
    ~H"""
    <div class="jidoka-marketing-actions">
      <form phx-change={@view_event}>
        <Field.input
          id={@id <> "-view"}
          label="History layout"
          type="select"
          name="layout"
          value={@layout}
          options={[{"Table", "table"}, {"List", "list"}]}
        />
      </form>
      <form phx-change={@detail_event}>
        <Field.input
          id={@id <> "-detail"}
          label="Detail layout"
          type="select"
          name="detail"
          value={@detail}
          options={@modes}
        />
      </form>
    </div>
    """
  end

  defp history(assigns) do
    ~H"""
    <Table.table :if={@mode == "table"} label={@label}>
      <thead>
        <tr>
          <th scope="col">Record</th><th scope="col">Total</th><th scope="col">Status</th>
        </tr>
      </thead>
      <tbody>
        <tr :for={item <- @records}>
          <th scope="row"><.record_button item={item} event={@event} current={@current} /></th>
          <td>{item.total}</td><td>
            <Feedback.status_indicator state={item.state} label={item.label} />
          </td>
        </tr>
      </tbody>
    </Table.table>
    <Data.record_list :if={@mode == "list"} aria-label={@label}>
      <Data.record_row :for={item <- @records}>
        <:title><.record_button item={item} event={@event} current={@current} /></:title>
        <:meta>{item.total} · {Date.to_iso8601(item.date)}</:meta>
        <Feedback.status_indicator state={item.state} label={item.label} />
      </Data.record_row>
    </Data.record_list>
    """
  end

  defp record_button(assigns) do
    ~H"""
    <Button.button
      variant="filter"
      aria-pressed={to_string(@item.id == @current)}
      phx-click={@event}
      phx-value-id={@item.id}
    >{@item.title}</Button.button>
    """
  end

  defp invoice_detail(assigns) do
    ~H"""
    <Billing.summary
      id={@id}
      title={if @invoice.label == "Paid", do: "Receipt confirmed", else: "Invoice summary"}
      label="Invoice"
      reference={@invoice.id}
      amount={@invoice.total}
      state={@invoice.state}
      state_label={@invoice.label}
    >
      <:details>
        <p>
          Issued <time datetime={Date.to_iso8601(@invoice.date)}>{Date.to_iso8601(@invoice.date)}</time>.
        </p>
        <Activity.stage_progress :if={@timeline} label="Invoice stages">
          <:stage label="Issued" state="complete" />
          <:stage label={@invoice.label} state={@invoice.state} current />
        </Activity.stage_progress>
        <Activity.timeline :if={@timeline} label="Invoice status history">
          <Activity.audit_event
            title="Invoice issued"
            time={Date.to_iso8601(@invoice.date)}
            datetime={Date.to_iso8601(@invoice.date)}
          />
          <Activity.audit_event title={@invoice.label} time="Current status" />
        </Activity.timeline>
      </:details>
      <:actions :if={@invoice.label == "Paid"}>
        <Navigation.link
          href="/preview/receipt-rd-102.txt"
          download={@invoice.id <> ".txt"}
          variant="secondary"
        >Download sample receipt</Navigation.link>
      </:actions>
    </Billing.summary>
    """
  end

  defp support_form(assigns) do
    ~H"""
    <form id={@id} phx-change="support-draft" phx-submit="support-send" class="jidoka-stack">
      <Field.input
        id={@id <> "-message"}
        name="message"
        label="Support request"
        type="textarea"
        rows="4"
        value={@draft}
        required
      />
      <Button.button type="submit">Send support request</Button.button>
      <Feedback.alert :if={@result} id={@id <> "-result"} tone={elem(@result, 0)} urgency="polite">
        {elem(@result, 1)}
      </Feedback.alert>
    </form>
    """
  end
end
