defmodule Northline.Screens do
  @moduledoc false
  use Phoenix.Component

  alias Jidoka.UI
  alias Northline.Fixtures

  def initials(name) do
    name |> String.split() |> Enum.take(2) |> Enum.map_join(&String.first/1) |> String.upcase()
  end

  attr :pages, :list, required: true
  attr :active, :atom, required: true
  attr :name, :string, required: true

  def sidebar(assigns) do
    ~H"""
    <UI.Navigation.sidebar label="Workspace navigation" class="northline-sidebar">
      <:header>
        <UI.Navigation.link patch="/" class="workspace-brand">
          <span class="northline-mark" aria-hidden="true"></span>
          <span><strong>Northline</strong><small>Equipment Co.</small></span>
        </UI.Navigation.link>
      </:header>
      <:item
        :for={{group, page, path, name, icon} <- @pages}
        group={group}
        label={name}
        patch={path}
        icon={icon}
        current={@active == page}
      />
      <:footer>
        <div class="sidebar-account">
          <span class="avatar-link" aria-hidden="true">{initials(@name)}</span>
          <span><strong>{@name}</strong><small>Workspace owner</small></span>
          <UI.Navigation.link patch="/sign-in" aria-label="Open sample sign in" class="sidebar-exit">↗</UI.Navigation.link>
        </div>
      </:footer>
    </UI.Navigation.sidebar>
    """
  end

  attr :page, :atom, required: true
  attr :report, :map, required: true
  attr :period, :string, required: true
  attr :products, :list, required: true
  attr :orders, :list, required: true
  attr :activity, :list, required: true

  def dashboard(assigns) do
    assigns = assign(assigns, :overview?, assigns.page == :overview)

    ~H"""
    <UI.Layout.page_header
      title={if @overview?, do: "Operations overview", else: "Sales analytics"}
      description={
        if @overview?,
          do: "Track sales, stock, and orders across your workspace.",
          else: "Compare revenue and sales channels by reporting period."
      }
    >
      <:actions>
        <.form for={%{}} id="report-range" phx-change="period">
          <UI.Field.input
            id="period"
            name="period"
            type="select"
            label="Reporting period"
            value={@period}
            options={[{"Last 7 days", "7"}, {"Last 30 days", "30"}, {"Last 90 days", "90"}]}
          />
        </.form>
      </:actions>
    </UI.Layout.page_header>
    <UI.Data.metric_group label="Sales summary" class="summary-grid">
      <UI.Data.metric
        label="Net revenue"
        value={@report.revenue}
        description="After returns and discounts"
        patch="/analytics"
        class="metric-revenue"
      />
      <UI.Data.metric
        label="Orders placed"
        value={@report.orders}
        description="Across all sales channels"
        patch="/orders"
      />
      <UI.Data.metric
        label="Average order"
        value={@report.average}
        description="Net revenue per order"
      />
      <UI.Data.metric
        label="Returning customers"
        value={@report.returning}
        description="Share of customers"
      />
    </UI.Data.metric_group>
    <div class="dashboard-grid">
      <UI.Layout.panel class="revenue-panel" surface={if @overview?, do: "inline", else: "work-plane"}>
        <div class="panel-heading">
          <div>
            <h2>Revenue trend</h2><p>Net sales in USD</p>
          </div>
          <UI.Navigation.link :if={@overview?} patch="/analytics" variant="quiet">Sales analytics
          <span aria-hidden="true">↗</span></UI.Navigation.link>
        </div>
        <UI.Chart.line_chart
          title="Revenue by period"
          points={@report.points}
          value_heading="Revenue (USD)"
          class="revenue-chart"
        />
      </UI.Layout.panel>
      <UI.Layout.panel
        class="channels-panel"
        surface={if @overview?, do: "inline", else: "work-plane"}
      >
        <div class="panel-heading">
          <div>
            <h2>Sales channels</h2><p>Share of net revenue</p>
          </div>
        </div>
        <UI.Chart.distribution_chart
          title="Revenue share"
          format_value={fn value -> "#{value}%" end}
          class="channel-distribution"
        >
          <:segment
            :for={{{label, value}, tone} <- Enum.zip(@report.channels, ["accent", "info", "success"])}
            label={label}
            value={value}
            tone={tone}
          />
        </UI.Chart.distribution_chart>
      </UI.Layout.panel>
    </div>
    <div :if={@overview?} class="dashboard-grid dashboard-bottom">
      <UI.Layout.panel class="recent-orders" surface="inline">
        <div class="panel-heading">
          <div>
            <h2>Recent orders</h2><p>Latest sample transactions</p>
          </div>
          <UI.Navigation.link patch="/orders" variant="secondary">View orders</UI.Navigation.link>
        </div>
        <UI.Table.table label="Recent orders" surface="inline">
          <thead>
            <tr>
              <th scope="col">Order</th><th scope="col" class="recent-order-customer">Customer</th><th scope="col">
                Total
              </th><th scope="col">
                Status
              </th>
            </tr>
          </thead>
          <tbody>
            <tr :for={order <- Enum.take(@orders, 4)}>
              <th scope="row">
                <UI.Navigation.link patch={"/orders/" <> order.id} class="tabular">{order.id}</UI.Navigation.link><small class="recent-order-buyer">{order.customer}</small>
              </th>
              <td class="recent-order-customer">{order.customer}</td><td class="tabular">
                {Fixtures.money(order.price)}
              </td><td><.status_badge value={order.status} /></td>
            </tr>
          </tbody>
        </UI.Table.table>
      </UI.Layout.panel>
      <UI.Layout.panel class="stock-panel" surface="inline">
        <div class="panel-heading">
          <div>
            <h2>Stock alerts</h2><p>Items that need a reorder</p>
          </div>
        </div>
        <UI.Data.record_list aria-label="Stock alerts">
          <UI.Data.record_row :for={
            product <- Enum.filter(@products, &(&1.status in ["Low stock", "Out of stock"]))
          }>
            <:title>{product.name}</:title>
            <:meta>{product.id} · {product.category}</:meta>
            <:actions><.status_badge value={product.status} /></:actions>
          </UI.Data.record_row>
        </UI.Data.record_list>
        <UI.Navigation.link patch="/products" variant="quiet">Manage products
        <span aria-hidden="true">→</span></UI.Navigation.link>
      </UI.Layout.panel>
      <UI.Layout.panel title="Latest activity" class="overview-activity" surface="inline">
        <UI.Data.record_list aria-label="Latest activity">
          <UI.Data.record_row :for={item <- Enum.take(@activity, 3)}>
            <:title>{item.title}</:title><:meta>{item.detail}</:meta><:actions>
              <span class="muted">{item.time}</span>
            </:actions>
          </UI.Data.record_row>
        </UI.Data.record_list>
        <UI.Navigation.link patch="/activity" variant="quiet">View activity
        <span aria-hidden="true">→</span></UI.Navigation.link>
      </UI.Layout.panel>
    </div>
    <UI.Layout.panel :if={!@overview?} title="Revenue by channel">
      <UI.Table.table label="Revenue by channel" surface="inline">
        <thead>
          <tr>
            <th scope="col">Channel</th><th scope="col">Revenue share</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={{channel, share} <- @report.channels}>
            <th scope="row">{channel}</th><td>{share}%</td>
          </tr>
        </tbody>
      </UI.Table.table>
    </UI.Layout.panel>
    """
  end

  attr :page, :atom, required: true
  attr :name, :string, required: true
  attr :columns, :list, required: true
  attr :rows, :list, required: true
  attr :count, :integer, required: true
  attr :total, :integer, required: true
  attr :number, :integer, required: true
  attr :lookup, :map, required: true
  attr :statuses, :list, required: true
  attr :sort, :any, required: true
  attr :selection, :any, required: true
  attr :detail, :map, default: nil
  attr :editor, :map, default: nil
  attr :product_categories, :list, required: true
  attr :confirm_archive, :boolean, required: true

  def collection(assigns) do
    visible_ids = assigns.rows |> Enum.reject(&(&1.status == "Archived")) |> MapSet.new(& &1.id)
    selected_visible = MapSet.intersection(visible_ids, assigns.selection)

    assigns =
      assign(assigns,
        selected: MapSet.size(assigns.selection),
        visible: MapSet.size(visible_ids),
        all_visible?:
          MapSet.size(visible_ids) > 0 && MapSet.subset?(visible_ids, assigns.selection),
        some_visible?:
          MapSet.size(selected_visible) > 0 &&
            MapSet.size(selected_visible) < MapSet.size(visible_ids),
        products?: assigns.page == :products
      )

    ~H"""
    <UI.Layout.page_header title={@name} description={collection_description(@page)}>
      <:actions :if={@products?}>
        <UI.Button.button id="add-product" phx-click="add-product"><:start_icon><span aria-hidden="true">+</span></:start_icon>Add product</UI.Button.button>
      </:actions>
    </UI.Layout.page_header>
    <UI.Layout.panel
      class="collection-panel"
      surface={if @products?, do: "inline", else: "work-plane"}
    >
      <.form :let={filter} for={to_form(@lookup, as: :filter)} id="record-filters" phx-change="filter">
        <UI.Collection.filter_bar
          label={"Filter " <> String.downcase(@name)}
          surface="inline"
          class="collection-filters"
        >
          <UI.Field.input
            field={filter[:query]}
            type="search"
            label="Search"
            placeholder={"Search " <> String.downcase(@name)}
            phx-debounce="200"
            class="search-field"
          />
          <UI.Field.input
            field={filter[:status]}
            label="Status"
            type="select"
            options={@statuses}
            class="status-field"
          />
          <UI.Button.button :if={@rows != []} variant="quiet" phx-click="clear-filter">Reset filters</UI.Button.button>
        </UI.Collection.filter_bar>
      </.form>
      <UI.Collection.bulk_action_bar :if={@selected > 0} count={@selected} visible={@visible}>
        <UI.Button.button variant="danger-outline" phx-click="confirm-archive">Archive selected</UI.Button.button>
        <UI.Button.button variant="quiet" phx-click="clear-selection">Clear selection</UI.Button.button>
      </UI.Collection.bulk_action_bar>
      <UI.Feedback.empty_state
        :if={@rows == []}
        title="No matching records"
        description="Return to the default view."
        variant="inline"
      >
        <:actions>
          <UI.Button.button variant="secondary" phx-click="clear-filter">Reset filters</UI.Button.button>
        </:actions>
      </UI.Feedback.empty_state>
      <p :if={@rows != []} class="collection-scroll-note">Scroll for more columns.</p>
      <UI.Table.table :if={@rows != []} label={@name} surface="inline">
        <thead>
          <tr>
            <th :if={@products?} scope="col" class="check-cell">
              <UI.Table.selection_checkbox
                id="select-visible"
                label="Select visible products"
                checked={@all_visible?}
                mixed={@some_visible?}
                disabled={@visible == 0}
                phx-click="choose-visible"
              />
            </th>
            <UI.Table.sort_header
              :for={{label, key} <- @columns}
              on_sort="sort"
              sort_key={key}
              direction={sort_direction(@sort, key)}
            >
              {label}
            </UI.Table.sort_header>
            <th :if={@products?} scope="col" class="row-actions">Actions</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={row <- @rows} id={"record-" <> row.id}>
            <td :if={@products?} class="check-cell">
              <UI.Table.selection_checkbox
                id={"choose-" <> row.id}
                label={"Select " <> row.name}
                checked={MapSet.member?(@selection, row.id)}
                disabled={row.status == "Archived"}
                phx-click="choose"
                phx-value-id={row.id}
              />
            </td>
            <th scope="row"><.row_label page={@page} row={row} /></th>
            <td :for={{_label, key} <- tl(@columns)} class={key in [:stock, :price] && "tabular"}>
              <.cell row={row} field={key} />
            </td>
            <td :if={@products?} class="row-actions">
              <UI.Button.button
                id={"edit-" <> row.id}
                variant="quiet"
                aria-label={"Edit " <> row.name}
                phx-click="edit-product"
                phx-value-id={row.id}
              >Edit</UI.Button.button>
            </td>
          </tr>
        </tbody>
      </UI.Table.table>
      <div class="collection-footer">
        <span role="status">{@count} {if @count == 1, do: "record", else: "records"}</span><UI.Navigation.pagination
          page={@number}
          total={@total}
          on_select="page"
        />
      </div>
    </UI.Layout.panel>
    <.record_detail :if={@detail && @page in [:products, :team]} page={@page} row={@detail} />
    <.product_editor :if={@editor} editor={@editor} categories={@product_categories} />
    <.dialog
      :if={@confirm_archive}
      id="archive-dialog"
      title="Archive products?"
      close="cancel-archive"
    >
      <p>{@selected} selected. You can restore these products from the Archived filter.</p>
      <div class="dialog-actions">
        <UI.Button.button variant="secondary" phx-click="cancel-archive" autofocus>Cancel</UI.Button.button>
        <UI.Button.button variant="danger" phx-click="archive-products">Archive products</UI.Button.button>
      </div>
    </.dialog>
    """
  end

  defp collection_description(:products), do: "Maintain your catalog, prices, and stock counts."
  defp collection_description(:orders), do: "Inspect transactions and check fulfillment."
  defp collection_description(:team), do: "Review workspace members and their access."
  defp collection_description(:support), do: "Read customer requests and reply from the queue."

  defp sort_direction({key, :asc}, key), do: "ascending"
  defp sort_direction({key, :desc}, key), do: "descending"
  defp sort_direction(_sort, _key), do: nil

  defp row_label(assigns) do
    ~H"""
    <span class="record-label">
      <UI.Navigation.link
        :if={@page in [:orders, :support]}
        id={"view-" <> @row.id}
        patch={"/#{@page}/#{@row.id}"}
        aria-label={"View " <> @row.name}
      >{@row.name}</UI.Navigation.link>
      <UI.Button.button
        :if={@page in [:products, :team]}
        id={"view-" <> @row.id}
        variant="quiet"
        class="record-trigger"
        aria-label={"View " <> @row.name}
        phx-click="detail"
        phx-value-id={@row.id}
      >{@row.name}</UI.Button.button>
      <small :if={@page in [:products, :support]}>{@row.id}</small>
    </span>
    """
  end

  defp cell(%{field: :status} = assigns), do: ~H"<.status_badge value={@row.status} />"
  defp cell(%{field: :price} = assigns), do: ~H"{Fixtures.money(@row.price)}"
  defp cell(assigns), do: ~H"{Map.fetch!(@row, @field)}"

  attr :value, :string, required: true

  def status_badge(assigns) do
    ~H"""
    <UI.Badge.badge tone={badge_tone(@value)}>{@value}</UI.Badge.badge>
    """
  end

  defp badge_tone(status)
       when status in ["In stock", "Delivered", "Active", "Resolved", "Paid", "Operational"],
       do: "success"

  defp badge_tone(status) when status in ["Low stock", "Processing", "Waiting", "Invited"],
    do: "warning"

  defp badge_tone(status) when status in ["Out of stock", "Overdue"], do: "danger"
  defp badge_tone(status) when status in ["Shipped", "Open"], do: "info"
  defp badge_tone(_status), do: "neutral"

  attr :page, :atom, required: true
  attr :row, :map, required: true

  defp record_detail(assigns) do
    ~H"""
    <.dialog id="detail-dialog" title={@row.name} close="close-detail">
      <div class="detail-status"><.status_badge value={@row.status} /></div>
      <dl class="definition-grid">
        <div :for={{label, value} <- record_facts(@page, @row)}>
          <dt>{label}</dt><dd>{value}</dd>
        </div>
      </dl>
      <div :if={@page == :products && @row.status == "Archived"} class="dialog-actions">
        <UI.Button.button phx-click="restore-product" phx-value-id={@row.id}>Restore product</UI.Button.button>
      </div>
      <div :if={@page == :team && @row.status == "Invited"} class="dialog-actions">
        <UI.Navigation.link patch={"/invitations/" <> @row.id}>Open sample invitation</UI.Navigation.link>
      </div>
    </.dialog>
    """
  end

  defp record_facts(:products, row),
    do: [
      {"SKU", row.id},
      {"Category", row.category},
      {"In stock", row.stock},
      {"Price", Fixtures.money(row.price)}
    ]

  defp record_facts(:team, row), do: [{"Email", row.email}, {"Role", row.role}]

  attr :editor, :map, required: true
  attr :categories, :list, required: true

  defp product_editor(assigns) do
    ~H"""
    <.dialog
      id="product-editor"
      title={if @editor.id, do: "Edit product", else: "Add product"}
      close="close-editor"
    >
      <UI.Feedback.alert
        :if={@editor.form.errors != []}
        id="product-error"
        tone="danger"
        urgency="assertive"
      >
        Check the highlighted fields.
      </UI.Feedback.alert>
      <.form
        :let={product}
        for={@editor.form}
        id="product-form"
        class="admin-form"
        phx-submit="save-product"
      >
        <UI.Field.input
          field={product[:name]}
          label="Product name"
          required
          maxlength="80"
          data-dialog-focus
        />
        <UI.Field.input
          field={product[:category]}
          label="Category"
          type="select"
          options={@categories}
          required
        />
        <div class="two-fields">
          <UI.Field.input
            field={product[:stock]}
            label="Stock count"
            type="number"
            min="0"
            max="999999"
            step="1"
            required
          />
          <UI.Field.input
            field={product[:price]}
            label="Price (USD)"
            type="number"
            min="0"
            max="99999.99"
            step="0.01"
            required
          />
        </div>
        <div class="dialog-actions">
          <UI.Button.button variant="secondary" phx-click="close-editor">Cancel</UI.Button.button><UI.Button.button type="submit">Save product</UI.Button.button>
        </div>
      </.form>
    </.dialog>
    """
  end

  attr :id, :string, required: true
  attr :title, :string, required: true
  attr :close, :string, required: true
  slot :inner_block, required: true

  defp dialog(assigns) do
    ~H"""
    <dialog
      id={@id}
      class="admin-dialog"
      aria-labelledby={@id <> "-title"}
      phx-hook="AdminDialog"
      data-close-event={@close}
    >
      <div class="dialog-inner">
        <div class="dialog-header">
          <h2 id={@id <> "-title"}>{@title}</h2>
          <UI.Button.button variant="quiet" aria-label="Close dialog" phx-click={@close}>×</UI.Button.button>
        </div>
        {render_slot(@inner_block)}
      </div>
    </dialog>
    """
  end

  attr :entries, :list, required: true
  attr :filter, :string, required: true
  attr :unread, :integer, required: true

  def activity(assigns) do
    entries =
      if assigns.filter == "unread",
        do: Enum.reject(assigns.entries, & &1.read),
        else: assigns.entries

    assigns = assign(assigns, :visible, entries)

    ~H"""
    <UI.Layout.page_header title="Activity" description="Review workspace events and recent changes.">
      <:actions>
        <UI.Button.button variant="secondary" disabled={@unread == 0} phx-click="read-all">Mark all read</UI.Button.button>
      </:actions>
    </UI.Layout.page_header>
    <UI.Layout.panel class="activity-panel">
      <UI.Button.group label="Activity filter">
        <UI.Button.button
          :for={{label, value} <- [{"All activity", "all"}, {"Unread (#{@unread})", "unread"}]}
          id={"activity-filter-" <> value}
          variant="filter"
          aria-pressed={to_string(@filter == value)}
          phx-click="activity-filter"
          phx-value-filter={value}
        >{label}</UI.Button.button>
      </UI.Button.group>
      <UI.Feedback.empty_state
        :if={@visible == []}
        title="You’re up to date"
        description="New workspace events will appear here."
        variant="inline"
      />
      <UI.Data.record_list :if={@visible != []} aria-label="Workspace activity">
        <UI.Data.record_row :for={entry <- @visible}>
          <:title>
            {entry.title}
            <UI.Badge.badge :if={!entry.read} tone="info">New</UI.Badge.badge>
          </:title>
          <:meta>{entry.detail}</:meta>
          <:actions>
            <span class="muted">{entry.time}</span>
            <UI.Button.button
              :if={!entry.read}
              id={"read-activity-" <> entry.id}
              variant="quiet"
              phx-click="read-activity"
              phx-value-id={entry.id}
              aria-label={"Mark read: " <> entry.title}
            >Mark read</UI.Button.button>
          </:actions>
        </UI.Data.record_row>
      </UI.Data.record_list>
    </UI.Layout.panel>
    """
  end

  def billing(assigns) do
    assigns =
      assign(assigns, :invoices, [
        {"INV-026", "Nov 1, 2026", "$89.00"},
        {"INV-025", "Oct 1, 2026", "$89.00"},
        {"INV-024", "Sep 1, 2026", "$89.00"}
      ])

    ~H"""
    <UI.Layout.page_header
      title="Billing"
      description="Review the workspace plan and sample invoices."
    />
    <div class="dashboard-grid">
      <UI.Layout.panel title="Current plan" class="plan-panel">
        <div class="plan-name">
          <strong>Operations</strong><UI.Badge.badge tone="success">Active</UI.Badge.badge>
        </div>
        <p><strong>$89</strong><span class="muted"> / month</span></p>
        <dl class="definition-grid">
          <div>
            <dt>Next renewal</dt><dd>December 1, 2026</dd>
          </div>
          <div>
            <dt>Team seats</dt><dd>5 of 10 used</dd>
          </div>
        </dl>
      </UI.Layout.panel>
      <UI.Layout.panel title="Billing contact">
        <p>Northline Equipment Co.</p>
        <p class="muted">billing@example.test</p>
        <p class="muted">Sample card ending in 4821</p>
      </UI.Layout.panel>
    </div>
    <UI.Layout.panel title="Invoices" class="activity-panel">
      <UI.Navigation.disclosure :for={{number, date, amount} <- @invoices} variant="section">
        <:summary>
          <span class="invoice-summary"><strong>{number}</strong><span>{date}</span><span>{amount}</span><.status_badge value="Paid" /></span>
        </:summary>
        <dl class="definition-grid">
          <div>
            <dt>Description</dt><dd>Northline Operations · monthly subscription</dd>
          </div>
          <div>
            <dt>Amount paid</dt><dd>{amount}</dd>
          </div>
        </dl>
      </UI.Navigation.disclosure>
    </UI.Layout.panel>
    """
  end

  defdelegate status(assigns), to: Northline.StatusScreen, as: :render
end
