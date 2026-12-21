defmodule Northline.Fixtures do
  @moduledoc false

  def pages do
    [
      {"Workspace", :overview, "/", "Overview", "◫"},
      {"Workspace", :analytics, "/analytics", "Analytics", "⌁"},
      {"Workspace", :activity, "/activity", "Activity", "◷"},
      {"Workspace", :chat, "/chat", "Chat", "▤"},
      {"Operations", :products, "/products", "Products", "◇"},
      {"Operations", :orders, "/orders", "Orders", "▤"},
      {"Operations", :support, "/support", "Support", "◌"},
      {"Operations", :calendar, "/calendar", "Calendar", "▦"},
      {"Operations", :work_board, "/work-board", "Work board", "◫"},
      {"Operations", :invoices, "/invoices", "Invoices", "▱"},
      {"Agents", :ai_chat, "/ai-chat", "AI Chat", "✧"},
      {"Agents", :runs, "/runs", "Runs", "▷"},
      {"Agents", :sources, "/sources", "Sources", "◈"},
      {"Agents", :files, "/files", "Files", "▱"},
      {"Administration", :team, "/team", "Team", "♧"},
      {"Administration", :billing, "/billing", "Billing", "▱"},
      {"Administration", :settings, "/settings", "Settings", "⚙"},
      {"Administration", :integrations, "/integrations", "Integrations", "↔"},
      {"Administration", :status, "/status", "System status", "⊙"}
    ]
  end

  def collection(:products),
    do:
      {"Products",
       [
         {"Product", :name},
         {"Category", :category},
         {"In stock", :stock},
         {"Price", :price},
         {"Status", :status}
       ]}

  def collection(:orders),
    do:
      {"Orders",
       [
         {"Order", :name},
         {"Customer", :customer},
         {"Date", :date},
         {"Total", :price},
         {"Status", :status}
       ]}

  def collection(:team),
    do: {"Team", [{"Member", :name}, {"Email", :email}, {"Role", :role}, {"Status", :status}]}

  def collection(:support),
    do:
      {"Support",
       [{"Ticket", :name}, {"Customer", :customer}, {"Priority", :priority}, {"Status", :status}]}

  def products do
    [
      {"NL-104", "Ridge 28 Pack", "Packs", 34, 12900},
      {"NL-106", "Stillwater Flask", "Hydration", 82, 3600},
      {"NL-109", "Switchback Shelter", "Shelter", 6, 24800},
      {"NL-112", "Daybreak Headlamp", "Lighting", 0, 5400},
      {"NL-115", "Granite Ground Mat", "Shelter", 18, 4200},
      {"NL-118", "Traverse 45 Pack", "Packs", 9, 18900},
      {"NL-120", "Creekside Filter", "Hydration", 27, 6700},
      {"NL-124", "Ember Camp Lantern", "Lighting", 14, 5900},
      {"NL-126", "Timberline Tarp", "Shelter", 23, 9400},
      {"NL-128", "Summit Bottle", "Hydration", 38, 2800}
    ]
    |> Enum.map(fn {id, name, category, stock, price} ->
      %{
        id: id,
        name: name,
        category: category,
        stock: stock,
        price: price,
        status: stock_status(stock)
      }
    end)
  end

  def orders do
    [
      {"NL-2048", "Cedar Trail Co.", "Nov 27", "Processing", 400,
       [{"NL-104", "Ridge 28 Pack", 5, 12900}]},
      {"NL-2047", "Maya Ortiz", "Nov 27", "Shipped", 0,
       [{"NL-108", "Switchback Shelter", 1, 24800}]},
      {"NL-2046", "Field Notes Supply", "Nov 26", "Delivered", 0,
       [{"NL-106", "Stillwater Flask", 12, 3600}]},
      {"NL-2045", "Jordan Park", "Nov 26", "Delivered", 100,
       [{"NL-112", "Daybreak Headlamp", 1, 4900}, {"NL-115", "Granite Ground Mat", 1, 4600}]},
      {"NL-2044", "West Fork Outfitter", "Nov 25", "Processing", 3600,
       [{"NL-118", "Traverse 45 Pack", 3, 18900}, {"NL-126", "Timberline Tarp", 2, 7600}]},
      {"NL-2043", "Lena Brooks", "Nov 25", "Refunded", 0,
       [{"NL-124", "Ember Camp Lantern", 1, 5900}]},
      {"NL-2042", "Harbor Outfitters", "Nov 24", "Shipped", 0,
       [{"NL-128", "Summit Bottle", 12, 2800}]}
    ]
    |> Enum.map(fn {id, customer, date, status, freight, lines} ->
      subtotal =
        Enum.sum_by(lines, fn {_sku, _name, quantity, unit_price} ->
          quantity * unit_price
        end)

      %{
        id: id,
        name: id,
        customer: customer,
        date: date,
        price: subtotal + freight,
        status: status,
        items:
          Enum.map_join(lines, ", ", fn {_sku, name, quantity, _price} ->
            "#{name} × #{quantity}"
          end),
        lines: lines,
        freight: freight,
        subtotal: subtotal,
        fulfillment: order_fulfillment(id, status, date)
      }
    end)
  end

  defp order_fulfillment("NL-2048", _, date) do
    [
      {"Two packs on backorder", "Nov 27, 11:35 AM", "Denver expects stock on Dec 1."},
      {"Three packs shipped", "Nov 27, 10:20 AM",
       "The carrier picked up the first parcel in Chicago."},
      {"Order received", date, "Northline confirmed payment and sent the order to fulfillment."}
    ]
  end

  defp order_fulfillment(_id, status, date) do
    {title, detail} =
      case status do
        "Processing" -> {"Picking started", "The warehouse is preparing the order."}
        "Shipped" -> {"Carrier picked up the parcel", "The order is in transit."}
        "Delivered" -> {"Order delivered", "The carrier confirmed delivery."}
        "Refunded" -> {"Refund issued", "Northline refunded the full order amount."}
      end

    [{title, date, detail}, {"Order received", date, "Northline recorded the order."}]
  end

  def team do
    [
      %{
        id: "mara",
        name: "Mara Ellis",
        email: "mara@example.test",
        role: "Owner",
        status: "Active"
      },
      %{
        id: "theo",
        name: "Theo Gray",
        email: "theo@example.test",
        role: "Admin",
        status: "Active"
      },
      %{
        id: "iris",
        name: "Iris Chen",
        email: "iris@example.test",
        role: "Operator",
        status: "Active"
      },
      %{
        id: "noah",
        name: "Noah Wells",
        email: "noah@example.test",
        role: "Operator",
        status: "Invited",
        sample_invite: true
      },
      %{
        id: "priya",
        name: "Priya Shah",
        email: "priya@example.test",
        role: "Viewer",
        status: "Active"
      }
    ]
  end

  def support do
    [
      {"TK-081", "NL-2048", "iris", "Delivery date for the Ridge order", "Cedar Trail Co.",
       "High", "Open",
       "Can you confirm when our five packs will arrive? Our group leaves next Friday."},
      {"TK-080", "NL-2043", nil, "Replace a lantern lens", "Lena Brooks", "Normal", "Open",
       "The lens arrived cracked. Is a replacement available?"},
      {"TK-079", "NL-2046", "mara", "Wholesale invoice copy", "Field Notes Supply", "Normal",
       "Waiting", "Please send a copy for our monthly close."},
      {"TK-078", nil, "theo", "Size guide for the Traverse pack", "Jordan Park", "Low",
       "Resolved", "Where can I find the back length guide?"}
    ]
    |> Enum.map(fn {id, order_id, assignee_id, name, customer, priority, status, message} ->
      %{
        id: id,
        order_id: order_id,
        assignee_id: assignee_id,
        name: name,
        customer: customer,
        priority: priority,
        status: status,
        message: message,
        replies: []
      }
    end)
  end

  def activity do
    [
      %{
        id: "seed-3",
        title: "Order NL-2047 shipped",
        detail: "A label was printed for Maya Ortiz.",
        time: "Today, 10:24 AM",
        read: false
      },
      %{
        id: "seed-2",
        title: "Daybreak Headlamp is out of stock",
        detail: "Lighting · NL-112",
        time: "Today, 9:08 AM",
        read: false
      },
      %{
        id: "seed-1",
        title: "Noah Wells was invited",
        detail: "The invitation is for the Operator role.",
        time: "Yesterday, 4:46 PM",
        read: true
      }
    ]
  end

  def report("7") do
    %{
      revenue: "$12,480",
      orders: "128",
      average: "$97.50",
      returning: "29%",
      points: [
        {"Nov 21", 1140},
        {"Nov 22", 1470},
        {"Nov 23", 1280},
        {"Nov 24", 1980},
        {"Nov 25", 2110},
        {"Nov 26", 1930},
        {"Nov 27", 2570}
      ],
      channels: [{"Direct", 51}, {"Wholesale", 35}, {"Retail", 14}]
    }
  end

  def report("30") do
    %{
      revenue: "$48,620",
      orders: "482",
      average: "$100.87",
      returning: "32%",
      points: [
        {"Oct 29", 4400},
        {"Nov 2", 6020},
        {"Nov 6", 5310},
        {"Nov 10", 7100},
        {"Nov 15", 6570},
        {"Nov 21", 8460},
        {"Nov 27", 10760}
      ],
      channels: [{"Direct", 48}, {"Wholesale", 34}, {"Retail", 18}]
    }
  end

  def report("90") do
    %{
      revenue: "$139,840",
      orders: "1,446",
      average: "$96.71",
      returning: "35%",
      points: [
        {"Aug 30", 13800},
        {"Sep 13", 16340},
        {"Sep 27", 15160},
        {"Oct 11", 18540},
        {"Oct 25", 20780},
        {"Nov 8", 24920},
        {"Nov 27", 30300}
      ],
      channels: [{"Direct", 43}, {"Wholesale", 37}, {"Retail", 20}]
    }
  end

  def stock_status(0), do: "Out of stock"
  def stock_status(stock) when stock < 10, do: "Low stock"
  def stock_status(_stock), do: "In stock"

  def money(cents) do
    dollars =
      cents |> div(100) |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+(?!\d))/, ",")

    decimals = cents |> rem(100) |> Integer.to_string() |> String.pad_leading(2, "0")
    "$#{dollars}.#{decimals}"
  end
end
