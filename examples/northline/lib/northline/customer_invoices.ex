defmodule Northline.CustomerInvoices do
  @moduledoc false
  use Phoenix.Component

  import Phoenix.LiveView, only: [push_patch: 2, put_flash: 3]

  alias Jidoka.UI
  alias Northline.{Fixtures, RecordPages, Screens, Settings}

  @sample_day ~D[2026-11-27]
  @terms [{"Due on issue", "0"}, {"Net 15", "15"}, {"Net 30", "30"}, {"Net 60", "60"}]
  @statuses ["All statuses", "Draft", "Open", "Overdue", "Paid"]

  def fixtures do
    [
      invoice("INV-1043", "NL-2044", ~D[2026-11-25], 30, "Open", ""),
      invoice("INV-1042", "NL-2046", ~D[2026-11-26], 0, "Paid", "Wholesale order"),
      invoice("INV-1041", "NL-2042", ~D[2026-11-24], 0, "Overdue", "")
    ]
  end

  def draft(order_id) do
    %{
      "order" => order_id || "",
      "issued" => Date.to_iso8601(@sample_day),
      "terms" => "30",
      "memo" => ""
    }
  end

  def event(socket, "invoice-filter", %{"filter" => %{"status" => status}})
      when status in @statuses,
      do: assign(socket, :invoice_status, status)

  def event(socket, "invoice-preview", %{"invoice" => params}) do
    assign(socket, invoice_draft: fields(params), invoice_errors: [])
  end

  def event(socket, "invoice-save", %{"invoice" => params}) do
    params = fields(params)
    %{orders: orders, invoices: invoices} = socket.assigns
    eligible = eligible_orders(orders, invoices)
    order = Enum.find(eligible, &(&1.id == params["order"]))
    date = Date.from_iso8601(params["issued"])
    terms = Enum.find(@terms, fn {_, days} -> days == params["terms"] end)
    memo = String.trim(params["memo"])

    errors =
      [
        {:order, "Choose an order without an invoice.", !order},
        {:issued, "Use an issue date in 2026 or 2027.",
         !match?({:ok, %Date{year: year}} when year in 2026..2027, date)},
        {:terms, "Choose payment terms.", !terms},
        {:memo, "Use 300 characters or fewer.", String.length(memo) > 300}
      ]
      |> Enum.flat_map(fn {field, message, invalid?} ->
        if invalid?, do: [{field, {message, []}}], else: []
      end)

    case errors do
      [] ->
        {:ok, issued} = date
        id = "INV-#{1044 + length(invoices) - length(fixtures())}"
        record = invoice(id, order.id, issued, String.to_integer(params["terms"]), "Draft", memo)

        socket
        |> assign(invoices: [record | invoices], invoice_status: "All statuses")
        |> put_flash(:info, "Invoice draft saved")
        |> push_patch(to: "/invoices/" <> id)

      errors ->
        assign(socket, invoice_draft: params, invoice_errors: errors)
    end
  end

  def event(socket, _, _), do: socket

  defp fields(params) do
    for key <- ~w(order issued terms memo), into: %{} do
      value = Map.get(params, key, "")
      {key, if(is_binary(value), do: value, else: "")}
    end
  end

  defp eligible_orders(orders, invoices) do
    invoiced = MapSet.new(invoices, & &1.order_id)
    Enum.reject(orders, &(&1.status == "Refunded" || MapSet.member?(invoiced, &1.id)))
  end

  defp invoice(id, order_id, issued, terms, status, memo) do
    %{
      id: id,
      order_id: order_id,
      issued: issued,
      due: Date.add(issued, terms),
      terms: terms,
      status: status,
      memo: memo
    }
  end

  attr :invoices, :list, required: true
  attr :orders, :list, required: true
  attr :status, :string, required: true

  def page(assigns) do
    orders = Map.new(assigns.orders, &{&1.id, &1})

    rows =
      for invoice <- assigns.invoices,
          assigns.status == "All statuses" || invoice.status == assigns.status do
        {invoice, Map.fetch!(orders, invoice.order_id)}
      end

    assigns = assign(assigns, rows: rows, statuses: @statuses)

    ~H"""
    <UI.Layout.page_header
      title="Customer invoices"
      description="Review invoices for Northline orders."
    >
      <:actions>
        <UI.Navigation.link patch="/invoices/new" variant="primary">Create invoice</UI.Navigation.link>
      </:actions>
    </UI.Layout.page_header>

    <UI.Layout.panel title="Invoices">
      <.form
        :let={filter}
        for={to_form(%{"status" => @status}, as: :filter)}
        id="invoice-filter"
        phx-change="invoice-filter"
      >
        <UI.Field.input type="select" field={filter[:status]} label="Status" options={@statuses} />
      </.form>
      <UI.Table.table :if={@rows != []} label="Customer invoices" surface="inline">
        <thead>
          <tr>
            <th scope="col">Invoice</th>
            <th scope="col">Customer</th>
            <th scope="col">Due date</th>
            <th scope="col" class="tabular">Total</th>
            <th scope="col">Status</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={{invoice, order} <- @rows}>
            <th scope="row">
              <UI.Navigation.link patch={"/invoices/" <> invoice.id}>{invoice.id}</UI.Navigation.link>
            </th>
            <td>{order.customer}</td>
            <td>{date_label(invoice.due)}</td>
            <td class="tabular">{Fixtures.money(order.price)}</td>
            <td><Screens.status_badge value={invoice.status} /></td>
          </tr>
        </tbody>
      </UI.Table.table>
      <UI.Feedback.empty_state
        :if={@rows == []}
        title="No invoices match this status"
        description="Select another status to see more invoices."
        variant="inline"
      />
    </UI.Layout.panel>
    """
  end

  attr :invoice, :map, required: true
  attr :orders, :list, required: true
  attr :support, :list, required: true

  def detail(%{invoice: nil} = assigns) do
    ~H"""
    <UI.Layout.page_header title="Invoice unavailable">
      <:back>
        <UI.Navigation.link patch="/invoices" variant="quiet">All invoices</UI.Navigation.link>
      </:back>
    </UI.Layout.page_header>
    <UI.Feedback.empty_state
      title="Invoice unavailable"
      description="Open the invoice list to choose an invoice."
    />
    """
  end

  def detail(assigns) do
    invoice = assigns.invoice

    assigns =
      assign(assigns,
        order: Enum.find(assigns.orders, &(&1.id == invoice.order_id)),
        tickets: Enum.filter(assigns.support, &(&1.order_id == invoice.order_id)),
        terms:
          Enum.find_value(@terms, fn {label, days} ->
            if days == to_string(invoice.terms), do: label
          end)
      )

    ~H"""
    <UI.Layout.page_header title={@invoice.id} description={@order.customer}>
      <:back>
        <UI.Navigation.link patch="/invoices" variant="quiet">All invoices</UI.Navigation.link>
      </:back>
      <:meta><Screens.status_badge value={@invoice.status} /></:meta>
    </UI.Layout.page_header>
    <UI.Layout.split rail_label="Invoice details" class="record-workspace">
      <UI.Layout.panel title="Items">
        <RecordPages.order_items
          order={@order}
          table_label="Invoice items"
          total_label="Invoice total"
        />
      </UI.Layout.panel>
      <UI.Layout.panel :if={@invoice.memo != ""} title="Memo">
        <p class="invoice-memo">{@invoice.memo}</p>
      </UI.Layout.panel>
      <:rail>
        <UI.Layout.panel title="Payment details">
          <Settings.facts facts={[
            {"Issued", date_label(@invoice.issued)},
            {"Due", date_label(@invoice.due)},
            {"Terms", @terms},
            {"Balance due", Fixtures.money(if(@invoice.status == "Paid", do: 0, else: @order.price))}
          ]} />
        </UI.Layout.panel>
        <UI.Layout.panel title="Related records">
          <UI.Navigation.link patch={"/orders/" <> @order.id}>Order {@order.id}</UI.Navigation.link>
          <UI.Navigation.link :for={ticket <- @tickets} patch={"/support/" <> ticket.id}>
            {ticket.name} · {ticket.id}
          </UI.Navigation.link>
        </UI.Layout.panel>
      </:rail>
    </UI.Layout.split>
    """
  end

  attr :orders, :list, required: true
  attr :invoices, :list, required: true
  attr :draft, :map, required: true
  attr :errors, :list, required: true

  def new(assigns) do
    eligible = eligible_orders(assigns.orders, assigns.invoices)

    assigns =
      assign(assigns,
        order: Enum.find(eligible, &(&1.id == assigns.draft["order"])),
        options: Enum.map(eligible, &{"#{&1.id} · #{&1.customer}", &1.id}),
        form: to_form(assigns.draft, as: :invoice, errors: assigns.errors),
        terms: @terms
      )

    ~H"""
    <UI.Layout.page_header
      title="Create invoice"
      description="Prepare a customer invoice from an existing order."
    >
      <:back>
        <UI.Navigation.link patch="/invoices" variant="quiet">All invoices</UI.Navigation.link>
      </:back>
    </UI.Layout.page_header>
    <UI.Feedback.empty_state
      :if={@options == []}
      title="No orders available"
      description="All eligible orders already have invoices."
    />
    <UI.Layout.split :if={@options != []} rail_label="Invoice preview" class="record-workspace">
      <UI.Layout.panel title="Invoice details">
        <.form for={@form} id="invoice-draft" phx-change="invoice-preview" phx-submit="invoice-save">
          <UI.Field.input
            type="select"
            field={@form[:order]}
            label="Order"
            prompt="Select an order"
            options={@options}
          />
          <UI.Field.input
            type="date"
            field={@form[:issued]}
            label="Issue date"
            min="2026-01-01"
            max="2027-12-31"
          />
          <UI.Field.input type="select" field={@form[:terms]} label="Payment terms" options={@terms} />
          <UI.Field.input type="textarea" field={@form[:memo]} label="Memo" maxlength="300" />
          <div class="invoice-actions">
            <UI.Button.button type="submit">Save draft</UI.Button.button>
            <UI.Navigation.link patch="/invoices" variant="quiet">Cancel</UI.Navigation.link>
          </div>
        </.form>
      </UI.Layout.panel>
      <:rail>
        <UI.Layout.panel title="Order preview">
          <p :if={!@order} class="record-empty">Choose an order to see the items and total.</p>
          <p :if={@order} class="invoice-memo">{@order.customer}</p>
          <RecordPages.order_items
            :if={@order}
            order={@order}
            table_label="Invoice preview items"
            total_label="Invoice total"
          />
        </UI.Layout.panel>
      </:rail>
    </UI.Layout.split>
    """
  end

  defp date_label(date), do: Calendar.strftime(date, "%b %-d, %Y")
end
