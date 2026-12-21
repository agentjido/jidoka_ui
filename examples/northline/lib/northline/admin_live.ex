defmodule Northline.AdminLive do
  use Phoenix.LiveView

  alias Jidoka.UI

  alias Northline.{
    Account,
    AIChat,
    APIKeys,
    ArtifactLibrary,
    CustomerInvoices,
    Fixtures,
    InferenceInventory,
    InferenceSettings,
    Integrations,
    Operations,
    OperationsCalendar,
    RecordPages,
    RunFixtures,
    Screens,
    Settings,
    StaffChat,
    WorkBoard,
    WorkItems
  }

  alias Phoenix.LiveView.JS

  @collections [:products, :orders, :team, :support]
  @page_size 6
  @product_categories ["Packs", "Hydration", "Shelter", "Lighting"]
  @account_pages [:sign_in, :recover_account, :accept_invite]

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       pages: Fixtures.pages(),
       products: Fixtures.products(),
       orders: Fixtures.orders(),
       team: Fixtures.team(),
       support: Fixtures.support(),
       activity: Fixtures.activity(),
       staff_threads: StaffChat.fixtures(),
       work_items: WorkItems.fixtures(),
       board_filter: "all",
       invoices: CustomerInvoices.fixtures(),
       invoice_status: "All statuses",
       integrations: Integrations.fixtures(),
       artifact_filters: ArtifactLibrary.filter_defaults(),
       api_keys: APIKeys.fixtures(),
       ai_chat: AIChat.initial(),
       settings_values: Settings.defaults(),
       settings_drafts: %{},
       settings_errors: %{},
       settings_messages: %{},
       inference: InferenceSettings.initial_state(),
       runs: RunFixtures.all(),
       run_filters: Operations.filter_defaults(),
       appearance: %{"mode" => "system", "palette" => "standard", "density" => "default"},
       period: "30",
       activity_filter: "all",
       menu_open: false,
       next_product: 130
     )}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    page = socket.assigns.live_action
    section = Map.get(params, "section", "profile")
    id = params["id"]
    calendar_day = if page == :calendar, do: OperationsCalendar.day(params["date"])

    {nav_page, focus_page} =
      case page do
        :settings -> {:settings, "settings/" <> section}
        :run -> {:runs, "runs/" <> id}
        :source -> {:sources, "sources/" <> id}
        :order -> {:orders, "orders/" <> id}
        :ticket -> {:support, "support/" <> id}
        :chat -> {:chat, "chat/" <> (id || "")}
        :calendar -> {:calendar, "calendar/" <> Date.to_iso8601(calendar_day)}
        :invoice -> {:invoices, "invoices/" <> id}
        :invoice_new -> {:invoices, "invoices/new"}
        :integration -> {:integrations, "integrations/" <> id}
        :file -> {:files, "files/" <> id <> "/" <> params["filename"]}
        _ -> {page, to_string(page)}
      end

    title =
      Enum.find_value(Fixtures.pages(), account_title(page), fn {_, key, _, title, _} ->
        if key == nav_page, do: title
      end)

    socket =
      if nav_page == socket.assigns[:nav_page] do
        socket
      else
        assign(socket,
          lookup: %{"query" => "", "status" => default_status(nav_page)},
          sort: nil,
          page_number: 1
        )
      end

    socket = if page == :chat, do: StaffChat.select(socket, id), else: socket

    {:noreply,
     assign(socket,
       page_title: title,
       account: Account.initial(),
       settings_section: section,
       nav_page: nav_page,
       focus_page: focus_page,
       operation_id: id,
       artifact_name: params["filename"],
       calendar_day: calendar_day,
       calendar_editor: nil,
       board_notice: "",
       invoice_draft: CustomerInvoices.draft(params["order"]),
       invoice_errors: [],
       integration_error: nil,
       api_key_draft: %{},
       api_key_errors: [],
       selection: MapSet.new(),
       detail_id: nil,
       reply_error: nil,
       editor: nil,
       confirm_archive: false,
       menu_open: false
     )}
  end

  @impl true
  def handle_event("menu", _params, socket) do
    {:noreply, update(socket, :menu_open, &(!&1))}
  end

  def handle_event("close-menu", _params, socket) do
    {:noreply, assign(socket, :menu_open, false)}
  end

  def handle_event("period", %{"period" => period}, socket) when period in ~w(7 30 90) do
    {:noreply, assign(socket, :period, period)}
  end

  def handle_event(
        "calendar-" <> _ = event,
        params,
        %{assigns: %{live_action: :calendar}} = socket
      ),
      do: {:noreply, OperationsCalendar.event(socket, event, params)}

  def handle_event(
        "board-" <> _ = event,
        params,
        %{assigns: %{live_action: :work_board}} = socket
      ),
      do: {:noreply, WorkBoard.event(socket, event, params)}

  def handle_event(
        "invoice-filter" = event,
        params,
        %{assigns: %{live_action: :invoices}} = socket
      ),
      do: {:noreply, CustomerInvoices.event(socket, event, params)}

  def handle_event(
        "invoice-" <> _ = event,
        params,
        %{assigns: %{live_action: :invoice_new}} = socket
      ),
      do: {:noreply, CustomerInvoices.event(socket, event, params)}

  def handle_event(
        "integration-" <> _ = event,
        params,
        %{assigns: %{live_action: :integration}} = socket
      ),
      do: {:noreply, Integrations.event(socket, event, params)}

  def handle_event(
        "api-key-" <> _ = event,
        params,
        %{assigns: %{live_action: :settings, settings_section: "access"}} = socket
      ),
      do: {:noreply, APIKeys.event(socket, event, params)}

  def handle_event("run-filter", %{"run_filter" => filters}, socket) do
    {:noreply, assign(socket, :run_filters, Operations.filter(filters))}
  end

  def handle_event(
        "artifact-filter",
        %{"files" => filters},
        %{assigns: %{live_action: :files}} = socket
      ) do
    {:noreply,
     assign(socket, :artifact_filters, ArtifactLibrary.filter(filters, socket.assigns.runs))}
  end

  def handle_event("reset-artifact-filter", _, %{assigns: %{live_action: :files}} = socket) do
    {:noreply,
     socket
     |> assign(:artifact_filters, ArtifactLibrary.filter_defaults())
     |> push_event("artifact-focus-search", %{})}
  end

  def handle_event("reset-run-filter", _params, socket) do
    {:noreply, assign(socket, :run_filters, Operations.filter_defaults())}
  end

  def handle_event("filter", %{"filter" => filter}, socket) do
    {:noreply, assign(socket, lookup: filter, page_number: 1, selection: MapSet.new())}
  end

  def handle_event("clear-filter", _params, socket) do
    {:noreply,
     socket
     |> assign(
       lookup: %{"query" => "", "status" => default_status(socket.assigns.live_action)},
       page_number: 1,
       selection: MapSet.new()
     )
     |> push_event("filters-reset", %{})}
  end

  def handle_event("sort", %{"column" => column}, socket) do
    {_title, columns} = Fixtures.collection(socket.assigns.live_action)

    case Enum.find_value(columns, fn {_label, key} -> if to_string(key) == column, do: key end) do
      nil ->
        {:noreply, socket}

      key ->
        direction = if socket.assigns.sort == {key, :asc}, do: :desc, else: :asc
        {:noreply, assign(socket, sort: {key, direction}, page_number: 1)}
    end
  end

  def handle_event("page", %{"page" => page}, socket) when is_integer(page) and page > 0 do
    {:noreply, assign(socket, :page_number, page)}
  end

  def handle_event("detail", %{"id" => id}, socket) do
    {:noreply, assign(socket, detail_id: id, reply_error: nil)}
  end

  def handle_event("close-detail", _params, socket),
    do: {:noreply, assign(socket, :detail_id, nil)}

  def handle_event("choose", %{"id" => id}, socket) do
    case Enum.find(socket.assigns.products, &(&1.id == id && &1.status != "Archived")) do
      nil ->
        {:noreply, socket}

      _ ->
        {:noreply,
         update(socket, :selection, fn selected ->
           if MapSet.member?(selected, id),
             do: MapSet.delete(selected, id),
             else: MapSet.put(selected, id)
         end)}
    end
  end

  def handle_event("choose-visible", _params, socket) do
    {rows, _, _, _} = collection_page(socket.assigns)
    visible = rows |> Enum.reject(&(&1.status == "Archived")) |> MapSet.new(& &1.id)

    {:noreply,
     update(socket, :selection, fn selected ->
       if MapSet.subset?(visible, selected),
         do: MapSet.difference(selected, visible),
         else: MapSet.union(selected, visible)
     end)}
  end

  def handle_event("clear-selection", _params, socket) do
    {:noreply, assign(socket, :selection, MapSet.new())}
  end

  def handle_event("edit-product", %{"id" => id}, socket) do
    case Enum.find(socket.assigns.products, &(&1.id == id)) do
      nil ->
        {:noreply, socket}

      product ->
        params = %{
          "name" => product.name,
          "category" => product.category,
          "stock" => product.stock,
          "price" => Fixtures.money(product.price) |> String.replace(~r/[$,]/, "")
        }

        {:noreply,
         assign(socket, :editor, %{
           id: product.id,
           form: to_form(params, as: :product)
         })}
    end
  end

  def handle_event("add-product", _params, socket) do
    {:noreply,
     assign(socket, :editor, %{
       id: nil,
       form: to_form(%{"category" => "Packs"}, as: :product)
     })}
  end

  def handle_event("close-editor", _params, socket), do: {:noreply, assign(socket, :editor, nil)}

  def handle_event("save-product", %{"product" => params}, %{assigns: %{editor: editor}} = socket)
      when not is_nil(editor) do
    case product_attributes(params) do
      {:ok, attrs} ->
        {:noreply, save_product(socket, editor.id, attrs)}

      {:error, errors} ->
        form = to_form(params, as: :product, errors: errors, action: :validate)

        {:noreply,
         socket
         |> assign(:editor, %{editor | form: form})
         |> push_event("product-invalid", %{})}
    end
  end

  def handle_event("confirm-archive", _params, socket) do
    {:noreply, assign(socket, :confirm_archive, MapSet.size(socket.assigns.selection) > 0)}
  end

  def handle_event("cancel-archive", _params, socket),
    do: {:noreply, assign(socket, :confirm_archive, false)}

  def handle_event("archive-products", _params, %{assigns: %{confirm_archive: true}} = socket) do
    selection = socket.assigns.selection
    count = MapSet.size(selection)
    title = if count == 1, do: "1 product archived", else: "#{count} products archived"

    {:noreply,
     socket
     |> update(:products, fn products ->
       Enum.map(products, fn product ->
         if MapSet.member?(selection, product.id),
           do: %{product | status: "Archived"},
           else: product
       end)
     end)
     |> assign(selection: MapSet.new(), confirm_archive: false, detail_id: nil)
     |> record_activity(title, "Products can be restored from the Archived filter.")}
  end

  def handle_event("restore-product", %{"id" => id}, socket) do
    case Enum.find(socket.assigns.products, &(&1.id == id && &1.status == "Archived")) do
      nil ->
        {:noreply, socket}

      product ->
        {:noreply,
         socket
         |> replace_record(:products, %{product | status: Fixtures.stock_status(product.stock)})
         |> assign(editor: nil, detail_id: nil)
         |> record_activity("Product restored", product.name)}
    end
  end

  def handle_event(
        "reply",
        %{"reply" => %{"body" => body}},
        %{assigns: %{live_action: :ticket}} = socket
      )
      when is_binary(body) do
    ticket = find_ticket(socket.assigns)
    message = body |> String.trim() |> String.slice(0, 1200)

    cond do
      is_nil(ticket) ->
        {:noreply, socket}

      message == "" ->
        {:noreply,
         socket
         |> assign(:reply_error, "Enter a reply before you save.")
         |> push_event("reply-invalid", %{})}

      true ->
        author = socket.assigns.settings_values["profile"]["name"]
        replies = ticket.replies ++ [%{author: author, message: message}]

        {:noreply,
         socket
         |> assign(:reply_error, nil)
         |> replace_record(:support, %{ticket | replies: replies, status: "Waiting"})
         |> record_activity("Ticket reply saved", ticket.name)}
    end
  end

  def handle_event(
        "save-ticket",
        %{"ticket" => %{"assignee" => assignee, "status" => status}},
        %{assigns: %{live_action: :ticket}} = socket
      ) do
    ticket = find_ticket(socket.assigns)

    valid_assignee? =
      assignee == "" ||
        Enum.any?(RecordPages.assignable(socket.assigns.team), &(&1.id == assignee))

    if ticket && status in RecordPages.ticket_statuses() && valid_assignee? do
      updated = %{
        ticket
        | status: status,
          assignee_id: if(assignee == "", do: nil, else: assignee)
      }

      {:noreply,
       socket
       |> replace_record(:support, updated)
       |> record_activity("Ticket details saved", ticket.name)}
    else
      {:noreply, put_flash(socket, :error, "Select a valid status and assignee.")}
    end
  end

  def handle_event(
        event,
        %{"staff" => %{"message" => text}},
        %{assigns: %{live_action: :chat, operation_id: id}} = socket
      )
      when event in ["staff-draft", "staff-send"] and is_binary(id) and is_binary(text) do
    {:noreply, StaffChat.event(socket, event, id, text)}
  end

  def handle_event("activity-filter", %{"filter" => value}, socket)
      when value in ~w(all unread) do
    {:noreply, assign(socket, :activity_filter, value)}
  end

  def handle_event(event, params, %{assigns: %{live_action: :ai_chat}} = socket)
      when event in ~w(ai-model ai-draft ai-send ai-example ai-retry) do
    {:noreply, AIChat.event(socket, event, params)}
  end

  def handle_event("read-activity", %{"id" => id}, socket) do
    activity =
      Enum.map(socket.assigns.activity, fn item ->
        if item.id == id, do: %{item | read: true}, else: item
      end)

    next = Enum.find(activity, &(!&1.read))

    {:noreply,
     socket
     |> assign(:activity, activity)
     |> push_event("activity-read", %{next_id: next && next.id})}
  end

  def handle_event("read-all", _params, socket) do
    {:noreply,
     socket
     |> update(:activity, &Enum.map(&1, fn item -> %{item | read: true} end))
     |> push_event("activity-read", %{})}
  end

  def handle_event(
        event,
        params,
        %{assigns: %{live_action: :settings, settings_section: section}} = socket
      )
      when event in ["draft-setting", "save-setting"] and
             section in ["profile", "workspace", "notifications"] do
    case params do
      %{^section => values} when is_map(values) ->
        draft = Settings.draft(socket.assigns.settings_values, section, values)
        {:noreply, apply_setting(socket, section, draft, event)}

      _ ->
        {:noreply, socket}
    end
  end

  def handle_event(
        event,
        params,
        %{assigns: %{live_action: :settings, settings_section: "inference"}} = socket
      )
      when event in ~w(inference-scenario inference-scan inference-change inference-submit inference-clear limits-change limits-save) do
    {:noreply, InferenceSettings.event(event, params, socket)}
  end

  def handle_event(event, params, %{assigns: %{live_action: :ai_chat}} = socket)
      when event in ~w(inference-scan inference-change inference-submit inference-clear) do
    {:noreply, InferenceSettings.event(event, params, socket)}
  end

  def handle_event(
        "appearance",
        %{"appearance" => %{"mode" => mode, "palette" => palette, "density" => density}},
        socket
      )
      when mode in ~w(light dark system) and
             palette in ~w(standard ocean forest amethyst ember rosewood) and
             density in ~w(default compact) do
    {:noreply,
     assign(socket, :appearance, %{"mode" => mode, "palette" => palette, "density" => density})}
  end

  def handle_event("account-" <> _ = event, params, %{assigns: %{live_action: page}} = socket)
      when page in @account_pages,
      do: {:noreply, Account.event(socket, event, params)}

  @impl true
  def handle_async({:inference, operation}, outcome, socket) do
    {:noreply, InferenceSettings.finish(operation, outcome, socket)}
  end

  def handle_async({:ai_chat, id}, outcome, socket) do
    {:noreply, AIChat.finish(socket, id, outcome)}
  end

  defp apply_setting(socket, section, draft, "draft-setting") do
    socket = store_setting_draft(socket, section, draft)

    if Map.has_key?(socket.assigns.settings_errors, section) do
      case Settings.validate(section, draft) do
        {:ok, _values} -> update(socket, :settings_errors, &Map.delete(&1, section))
        {:error, errors} -> update(socket, :settings_errors, &Map.put(&1, section, errors))
      end
    else
      socket
    end
  end

  defp apply_setting(socket, section, draft, "save-setting") do
    socket = store_setting_draft(socket, section, draft)

    case Settings.validate(section, draft) do
      {:ok, values} ->
        message = String.capitalize(section) <> " saved"

        socket =
          socket
          |> update(:settings_values, &Map.put(&1, section, values))
          |> update(:settings_drafts, &Map.delete(&1, section))
          |> update(:settings_errors, &Map.delete(&1, section))

        if section == "profile",
          do: record_activity(socket, message, values["name"]),
          else: update(socket, :settings_messages, &Map.put(&1, section, message <> "."))

      {:error, errors} ->
        update(socket, :settings_errors, &Map.put(&1, section, errors))
    end
  end

  defp store_setting_draft(socket, section, draft) do
    socket
    |> update(:settings_drafts, &Map.put(&1, section, draft))
    |> update(:settings_messages, &Map.delete(&1, section))
  end

  defp product_attributes(params) do
    name = params |> Map.get("name", "") |> String.trim()
    category = params["category"]
    stock = Integer.parse(Map.get(params, "stock", ""))
    price_input = Map.get(params, "price", "")
    price = Float.parse(price_input)

    checks = [
      name: {String.length(name) in 1..80, "Enter a product name with 1 to 80 characters."},
      category: {category in @product_categories, "Select a product category."},
      stock:
        {match?({value, ""} when value in 0..999_999, stock),
         "Enter a whole number from 0 to 999,999."},
      price:
        {Regex.match?(~r/^\d+(?:\.\d{1,2})?$/, price_input) and
           match?({value, ""} when value <= 99_999.99, price),
         "Enter a price from 0 to 99,999.99 with up to two decimal places."}
    ]

    case for {field, {false, message}} <- checks, do: {field, {message, []}} do
      [] ->
        {stock, ""} = stock
        {price, ""} = price
        {:ok, %{name: name, category: category, stock: stock, price: round(price * 100)}}

      errors ->
        {:error, errors}
    end
  end

  defp save_product(socket, nil, attrs) do
    sequence = socket.assigns.next_product

    product =
      Map.merge(attrs, %{id: "NL-#{sequence}", status: Fixtures.stock_status(attrs.stock)})

    socket
    |> update(:products, &[product | &1])
    |> assign(
      next_product: sequence + 1,
      editor: nil,
      page_number: 1,
      sort: nil,
      lookup: %{"query" => "", "status" => "Current"},
      selection: MapSet.new()
    )
    |> record_activity("Product added", product.name)
  end

  defp save_product(socket, id, attrs) do
    old = Enum.find(socket.assigns.products, &(&1.id == id))
    status = if old.status == "Archived", do: "Archived", else: Fixtures.stock_status(attrs.stock)

    socket
    |> replace_record(:products, Map.merge(old, Map.put(attrs, :status, status)))
    |> assign(:editor, nil)
    |> record_activity("Product updated", attrs.name)
  end

  defp replace_record(socket, key, record) do
    update(
      socket,
      key,
      &Enum.map(&1, fn row -> if row.id == record.id, do: record, else: row end)
    )
  end

  defp record_activity(socket, title, detail) do
    id = System.unique_integer([:positive, :monotonic])

    socket
    |> update(
      :activity,
      &[%{id: "demo-#{id}", title: title, detail: detail, time: "Just now", read: false} | &1]
    )
    |> put_flash(:info, title)
  end

  defp default_status(:products), do: "Current"
  defp default_status(_page), do: "All statuses"

  defp find_ticket(assigns), do: Enum.find(assigns.support, &(&1.id == assigns.operation_id))

  defp collection_page(assigns) do
    %{live_action: page, lookup: lookup, sort: sort, page_number: requested} = assigns
    query = lookup |> Map.get("query", "") |> String.trim() |> String.downcase()
    status = Map.get(lookup, "status", default_status(page))

    rows =
      assigns
      |> Map.fetch!(page)
      |> Enum.filter(fn row ->
        status_matches?(status, row.status) &&
          Enum.any?(
            Map.values(row),
            &(is_binary(&1) && String.contains?(String.downcase(&1), query))
          )
      end)
      |> sort_rows(sort)

    count = length(rows)
    total_pages = max(1, ceil(count / @page_size))
    page_number = min(requested, total_pages)

    {Enum.slice(rows, (page_number - 1) * @page_size, @page_size), count, page_number,
     total_pages}
  end

  defp status_matches?("All statuses", _), do: true
  defp status_matches?("Current", status), do: status != "Archived"
  defp status_matches?(filter, status), do: filter == status

  defp account_title(:recover_account), do: "Recover account"
  defp account_title(:accept_invite), do: "Accept invitation"
  defp account_title(_), do: "Sign in"

  defp sort_rows(rows, nil), do: rows
  defp sort_rows(rows, {key, direction}), do: Enum.sort_by(rows, &Map.fetch!(&1, key), direction)

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        unread: Enum.count(assigns.activity, &(!&1.read)),
        account_page?: assigns.live_action in @account_pages
      )

    ~H"""
    <UI.Theme.scope
      id="northline-workspace"
      mode={@appearance["mode"]}
      palette={@appearance["palette"]}
      density={@appearance["density"]}
      class="northline"
      phx-hook="AdminNavigation"
      data-page={@focus_page}
      data-menu-open={to_string(@menu_open)}
    >
      <Account.page
        :if={@account_page?}
        action={@live_action}
        state={@account}
        team={@team}
        id={@operation_id}
        email={@settings_values["profile"]["email"]}
      />
      <div
        :if={!@account_page?}
        id="admin-shell"
        class="admin-shell"
        phx-window-keydown={@menu_open && "close-menu"}
        phx-key="Escape"
      >
        <a class="skip-link" href="#main-content" inert={@menu_open}>Skip to content</a>
        <div class={["sidebar-frame", @menu_open && "is-open"]} id="workspace-navigation">
          <Screens.sidebar
            pages={@pages}
            active={@nav_page}
            name={@settings_values["profile"]["name"]}
          />
        </div>
        <button
          :if={@menu_open}
          type="button"
          class="menu-backdrop"
          phx-click="menu"
          tabindex="-1"
          aria-hidden="true"
        ></button>
        <div class="admin-body">
          <header class="topbar">
            <div class="topbar-location">
              <UI.Button.button
                id="workspace-menu-button"
                variant="quiet"
                class="mobile-menu"
                aria-label={if @menu_open, do: "Close menu", else: "Open menu"}
                aria-expanded={to_string(@menu_open)}
                aria-controls="workspace-navigation"
                phx-click="menu"
              >☰</UI.Button.button>
              <span class="topbar-workspace">Northline</span><span
                class="topbar-divider"
                aria-hidden="true"
              >/</span><span>{@page_title}</span>
            </div>
            <div class="topbar-actions" inert={@menu_open}>
              <UI.Navigation.link patch="/activity" variant="quiet" class="topbar-activity">Activity
              <span :if={@unread > 0} class="unread-count">{@unread}</span></UI.Navigation.link>
              <UI.Navigation.link patch="/settings" class="avatar-link" aria-label="Account settings">{Screens.initials(
                @settings_values["profile"]["name"]
              )}</UI.Navigation.link>
            </div>
          </header>
          <main id="main-content" class="admin-main" tabindex="-1" inert={@menu_open}>
            <UI.Feedback.alert
              :if={Phoenix.Flash.get(@flash, :info)}
              id="admin-info"
              tone="success"
              urgency="polite"
              dismissible
              on_dismiss={JS.push("lv:clear-flash", value: %{key: "info"})}
            >
              {Phoenix.Flash.get(@flash, :info)}
            </UI.Feedback.alert>
            <UI.Feedback.alert
              :if={Phoenix.Flash.get(@flash, :error)}
              id="admin-error"
              tone="danger"
              urgency="assertive"
              dismissible
              on_dismiss={JS.push("lv:clear-flash", value: %{key: "error"})}
            >
              {Phoenix.Flash.get(@flash, :error)}
            </UI.Feedback.alert>
            <.page_body {assigns} />
          </main>
        </div>
      </div>
    </UI.Theme.scope>
    """
  end

  defp page_body(%{live_action: page} = assigns) when page in @collections do
    {name, columns} = Fixtures.collection(page)
    {rows, count, number, total} = collection_page(assigns)
    records = Map.fetch!(assigns, page)
    statuses = records |> Enum.map(& &1.status) |> Enum.uniq() |> Enum.sort()

    statuses =
      if page == :products,
        do: ["Current", "All statuses" | Enum.uniq(statuses ++ ["Archived"])],
        else: ["All statuses" | statuses]

    assigns =
      assign(assigns,
        name: name,
        columns: columns,
        rows: rows,
        count: count,
        total: total,
        number: number,
        statuses: statuses,
        detail: Enum.find(records, &(&1.id == assigns.detail_id)),
        product_categories: @product_categories
      )

    ~H"""
    <Screens.collection
      page={@live_action}
      name={@name}
      columns={@columns}
      rows={@rows}
      count={@count}
      total={@total}
      number={@number}
      lookup={@lookup}
      statuses={@statuses}
      sort={@sort}
      selection={@selection}
      detail={@detail}
      editor={@editor}
      product_categories={@product_categories}
      confirm_archive={@confirm_archive}
    />
    """
  end

  defp page_body(%{live_action: page} = assigns) when page in [:overview, :analytics] do
    assigns = assign(assigns, :report, Fixtures.report(assigns.period))

    ~H"""
    <Screens.dashboard
      page={@live_action}
      report={@report}
      period={@period}
      products={@products}
      orders={@orders}
      activity={@activity}
    />
    """
  end

  defp page_body(%{live_action: :order} = assigns) do
    ~H"""
    <RecordPages.order
      order={Enum.find(@orders, &(&1.id == @operation_id))}
      tickets={Enum.filter(@support, &(&1.order_id == @operation_id))}
      invoice={Enum.find(@invoices, &(&1.order_id == @operation_id))}
    />
    """
  end

  defp page_body(%{live_action: :ticket} = assigns) do
    ticket = find_ticket(assigns)
    order = ticket && Enum.find(assigns.orders, &(&1.id == ticket.order_id))
    assigns = assign(assigns, ticket: ticket, order: order)

    ~H"""
    <RecordPages.ticket ticket={@ticket} order={@order} team={@team} reply_error={@reply_error} />
    """
  end

  defp page_body(assigns) do
    ~H"""
    <Screens.activity
      :if={@live_action == :activity}
      entries={@activity}
      filter={@activity_filter}
      unread={@unread}
    />
    <Screens.billing :if={@live_action == :billing} />
    <StaffChat.page :if={@live_action == :chat} threads={@staff_threads} thread_id={@operation_id} />
    <OperationsCalendar.page
      :if={@live_action == :calendar}
      day={@calendar_day}
      items={@work_items}
      team={@team}
      editor={@calendar_editor}
    />
    <WorkBoard.page
      :if={@live_action == :work_board}
      items={@work_items}
      team={@team}
      filter={@board_filter}
      notice={@board_notice}
    />
    <CustomerInvoices.page
      :if={@live_action == :invoices}
      invoices={@invoices}
      orders={@orders}
      status={@invoice_status}
    />
    <CustomerInvoices.new
      :if={@live_action == :invoice_new}
      invoices={@invoices}
      orders={@orders}
      draft={@invoice_draft}
      errors={@invoice_errors}
    />
    <CustomerInvoices.detail
      :if={@live_action == :invoice}
      invoice={Enum.find(@invoices, &(&1.id == @operation_id))}
      orders={@orders}
      support={@support}
    />
    <Integrations.page :if={@live_action == :integrations} items={@integrations} />
    <Integrations.detail
      :if={@live_action == :integration}
      item={Enum.find(@integrations, &(&1.id == @operation_id))}
      error={@integration_error}
    />
    <AIChat.page :if={@live_action == :ai_chat} state={@ai_chat} inference={@inference} />
    <Operations.runs
      :if={@live_action == :runs}
      runs={@runs}
      filters={@run_filters}
      inference={@inference}
    />
    <Operations.run_detail
      :if={@live_action == :run}
      run={Enum.find(@runs, &(&1.id == @operation_id))}
    />
    <ArtifactLibrary.page :if={@live_action == :files} runs={@runs} filters={@artifact_filters} />
    <ArtifactLibrary.detail
      :if={@live_action == :file}
      file={ArtifactLibrary.file(@runs, @operation_id, @artifact_name)}
    />
    <Operations.sources :if={@live_action == :sources} sources={@inference.sources} />
    <Operations.source_detail
      :if={@live_action == :source}
      source={InferenceInventory.source(@inference.sources, @operation_id)}
    />
    <Settings.page
      :if={@live_action == :settings}
      section={@settings_section}
      values={@settings_values}
      drafts={@settings_drafts}
      errors={@settings_errors}
      message={@settings_messages[@settings_section]}
      appearance={@appearance}
      inference={@inference}
      team_size={length(@team)}
      api_keys={@api_keys}
      api_key_draft={@api_key_draft}
      api_key_errors={@api_key_errors}
    />
    <Screens.status :if={@live_action == :status} mode={@appearance["mode"]} />
    """
  end
end
