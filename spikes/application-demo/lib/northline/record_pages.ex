defmodule Northline.RecordPages do
  @moduledoc false
  use Phoenix.Component

  alias Jidoka.UI
  alias Northline.{Fixtures, Screens, Settings}

  def ticket_statuses, do: ["Open", "Waiting", "Resolved"]

  def assignable(team), do: Enum.filter(team, &(&1.status == "Active" && &1.role != "Viewer"))

  attr :order, :map, required: true
  attr :tickets, :list, required: true
  attr :invoice, :map, default: nil

  def order(%{order: nil} = assigns) do
    ~H"""
    <.missing_record title="Order unavailable" path="/orders" collection="Orders" />
    """
  end

  def order(assigns) do
    ~H"""
    <UI.Layout.page_header title={"Order " <> @order.id} description={@order.customer}>
      <:back>
        <UI.Navigation.link patch="/orders" variant="quiet">All orders</UI.Navigation.link>
      </:back>
      <:meta><Screens.status_badge value={@order.status} /></:meta>
    </UI.Layout.page_header>

    <UI.Layout.split rail_label="Order summary" class="record-workspace">
      <UI.Layout.panel title="Items">
        <.order_items order={@order} />
      </UI.Layout.panel>

      <UI.Layout.panel title="Fulfillment history">
        <UI.Activity.timeline label="Order events, newest first">
          <UI.Activity.audit_event
            :for={{title, time, detail} <- @order.fulfillment}
            title={title}
            time={time}
          >
            {detail}
          </UI.Activity.audit_event>
        </UI.Activity.timeline>
      </UI.Layout.panel>

      <:rail>
        <UI.Layout.panel title="Order details">
          <Settings.facts facts={[
            {"Customer", @order.customer},
            {"Order date", @order.date},
            {"Items ordered", Enum.sum_by(@order.lines, &elem(&1, 2))}
          ]} />
        </UI.Layout.panel>
        <UI.Layout.panel title="Customer invoice">
          <UI.Navigation.link :if={@invoice} patch={"/invoices/" <> @invoice.id}>
            {@invoice.id} · {@invoice.status}
          </UI.Navigation.link>
          <p :if={!@invoice && @order.status == "Refunded"} class="record-empty">
            This order was refunded.
          </p>
          <UI.Navigation.link
            :if={!@invoice && @order.status != "Refunded"}
            patch={"/invoices/new?order=" <> @order.id}
          >
            Create invoice draft
          </UI.Navigation.link>
        </UI.Layout.panel>
        <UI.Layout.panel title="Support tickets">
          <p :if={@tickets == []} class="record-empty">No tickets linked to this order.</p>
          <UI.Data.record_list :if={@tickets != []} aria-label="Related support tickets">
            <UI.Data.record_row :for={ticket <- @tickets}>
              <:title>
                <UI.Navigation.link patch={"/support/" <> ticket.id}>{ticket.name}</UI.Navigation.link>
              </:title>
              <:meta>{ticket.id} · {ticket.status}</:meta>
            </UI.Data.record_row>
          </UI.Data.record_list>
        </UI.Layout.panel>
      </:rail>
    </UI.Layout.split>
    """
  end

  attr :order, :map, required: true
  attr :table_label, :string, default: "Order items"
  attr :total_label, :string, default: "Order total"

  def order_items(assigns) do
    ~H"""
    <UI.Table.table label={@table_label} surface="inline">
      <thead>
        <tr>
          <th scope="col">Product</th>
          <th scope="col" class="tabular">Qty</th>
          <th scope="col" class="tabular">Unit price</th>
          <th scope="col" class="tabular">Amount</th>
        </tr>
      </thead>
      <tbody>
        <tr :for={{sku, name, quantity, unit_price} <- @order.lines}>
          <th scope="row">
            <span class="order-line-name">{name}</span><small class="muted">{sku}</small>
          </th>
          <td class="tabular">{quantity}</td>
          <td class="tabular">{Fixtures.money(unit_price)}</td>
          <td class="tabular">{Fixtures.money(unit_price * quantity)}</td>
        </tr>
      </tbody>
    </UI.Table.table>
    <dl class="order-totals">
      <div>
        <dt>Subtotal</dt><dd>{Fixtures.money(@order.subtotal)}</dd>
      </div>
      <div>
        <dt>Freight</dt><dd>{Fixtures.money(@order.freight)}</dd>
      </div>
      <div>
        <dt>{@total_label}</dt><dd>{Fixtures.money(@order.price)}</dd>
      </div>
    </dl>
    """
  end

  attr :ticket, :map, required: true
  attr :order, :map, required: true
  attr :team, :list, required: true
  attr :reply_error, :string, default: nil

  def ticket(%{ticket: nil} = assigns) do
    ~H"""
    <.missing_record title="Ticket unavailable" path="/support" collection="Support" />
    """
  end

  def ticket(assigns) do
    assigns =
      assign(assigns,
        ticket_form:
          to_form(
            %{"assignee" => assigns.ticket.assignee_id || "", "status" => assigns.ticket.status},
            as: :ticket
          ),
        assignees: [{"Unassigned", ""} | Enum.map(assignable(assigns.team), &{&1.name, &1.id})]
      )

    ~H"""
    <UI.Layout.page_header title={@ticket.name} description={@ticket.id <> " · " <> @ticket.customer}>
      <:back>
        <UI.Navigation.link patch="/support" variant="quiet">All tickets</UI.Navigation.link>
      </:back>
      <:meta>
        <Screens.status_badge value={@ticket.status} /><span>{@ticket.priority} priority</span>
      </:meta>
    </UI.Layout.page_header>

    <UI.Layout.split rail_label="Ticket details" class="record-workspace">
      <UI.Layout.panel title="Conversation">
        <div class="record-conversation">
          <article class="ticket-message">
            <strong>{@ticket.customer}</strong><p>{@ticket.message}</p>
          </article>
          <article :for={reply <- @ticket.replies} class="ticket-message">
            <strong>{reply.author}</strong><p>{reply.message}</p>
          </article>
        </div>
        <.form
          :let={reply}
          for={to_form(%{}, as: :reply)}
          id="ticket-reply"
          phx-submit="reply"
          phx-hook="ReplyForm"
          data-replies={length(@ticket.replies)}
        >
          <UI.Field.input
            field={reply[:body]}
            label="Reply"
            type="textarea"
            rows="4"
            maxlength="1200"
            required
            errors={List.wrap(@reply_error)}
          />
          <UI.Button.button type="submit" phx-disable-with="Saving…">Save reply</UI.Button.button>
        </.form>
      </UI.Layout.panel>

      <:rail>
        <UI.Layout.panel title="Assignment and status">
          <.form
            for={@ticket_form}
            id="ticket-details"
            phx-submit="save-ticket"
            class="record-edit-form"
          >
            <UI.Field.input
              field={@ticket_form[:assignee]}
              label="Assignee"
              type="select"
              options={@assignees}
            />
            <UI.Field.input
              field={@ticket_form[:status]}
              label="Status"
              type="select"
              options={ticket_statuses()}
            />
            <UI.Button.button type="submit" variant="secondary" phx-disable-with="Saving…">Save changes</UI.Button.button>
          </.form>
        </UI.Layout.panel>
        <UI.Layout.panel title="Related order">
          <p :if={!@order} class="record-empty">No order linked to this ticket.</p>
          <UI.Data.record_list :if={@order} aria-label="Related order">
            <UI.Data.record_row>
              <:title>
                <UI.Navigation.link patch={"/orders/" <> @order.id}>{@order.id}</UI.Navigation.link>
              </:title>
              <:meta>{@order.date} · {@order.status} · {Fixtures.money(@order.price)}</:meta>
            </UI.Data.record_row>
          </UI.Data.record_list>
        </UI.Layout.panel>
      </:rail>
    </UI.Layout.split>
    """
  end

  attr :title, :string, required: true
  attr :path, :string, required: true
  attr :collection, :string, required: true

  defp missing_record(assigns) do
    ~H"""
    <UI.Layout.page_header title={@title} />
    <UI.Feedback.empty_state title="This record does not exist in the demo.">
      <:actions>
        <UI.Navigation.link patch={@path} variant="secondary">Back to {@collection}</UI.Navigation.link>
      </:actions>
    </UI.Feedback.empty_state>
    """
  end
end
