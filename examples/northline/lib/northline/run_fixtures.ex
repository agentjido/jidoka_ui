defmodule Northline.RunFixtures do
  @moduledoc false

  def all do
    [
      run(
        "RUN-1048",
        "Review winter backorders",
        "Fulfillment",
        :queued,
        "9:32 AM",
        "Find winter equipment orders that will miss the carrier cutoff.",
        hosted()
      ),
      run(
        "RUN-1047",
        "Draft a weekly reorder report",
        "Inventory",
        :running,
        "9:28 AM",
        "Compare available stock with the reorder points for packs and lanterns.",
        local(),
        started_at: "9:29 AM",
        stages: [
          {"Read catalog", :completed, "Checked 24 catalog items."},
          {"Compare stock", :running, "Comparing counts with warehouse thresholds."},
          {"Write report", :queued, "Waiting for the stock comparison."}
        ],
        logs: [
          {"9:29:01 AM", "Info", "Loaded the Chicago and Denver stock counts."},
          {"9:29:08 AM", "Info", "Three products fell below their reorder points."}
        ]
      ),
      run(
        "RUN-1046",
        "Review the support queue",
        "Support",
        :completed,
        "9:18 AM",
        "Group open support requests by issue and find cases that need a reply.",
        cli(),
        started_at: "9:18 AM",
        finished_at: "9:19 AM",
        duration: "38 s",
        stages: [
          {"Read open tickets", :completed, "Read 12 tickets in the support queue."},
          {"Group requests", :completed,
           "Found two warranty claims and four delivery questions."},
          {"Save handoff", :completed, "Saved the support queue brief."}
        ],
        logs: [
          {"9:18:21 AM", "Info", "Selected 12 open and waiting tickets."},
          {"9:18:41 AM", "Info", "Flagged ticket SUP-309 for a warranty follow-up."},
          {"9:18:59 AM", "Info", "Wrote support-queue-brief.md."}
        ],
        artifacts: [
          {"support-queue-brief.md", "Support queue brief",
           """
           12 tickets reviewed.
           Prioritize SUP-309 for a warranty follow-up.
           Send delivery updates to the four customers with stalled shipments.
           """}
        ]
      ),
      run(
        "RUN-1045",
        "Inspect fulfillment delays",
        "Fulfillment",
        :failed,
        "9:12 AM",
        "Match open orders to the carrier pickup report for the Chicago warehouse.",
        hosted(),
        started_at: "9:12 AM",
        finished_at: "9:12 AM",
        duration: "17 s",
        stages: [
          {"Read open orders", :completed, "Found six orders awaiting pickup."},
          {"Read carrier report", :failed, "The carrier report is unavailable."},
          {"Summarize delays", :queued, "Waiting for carrier data."}
        ],
        logs: [
          {"9:12:03 AM", "Info", "Read six Chicago orders awaiting pickup."},
          {"9:12:20 AM", "Error", "The sample carrier report could not be read."}
        ]
      ),
      run(
        "RUN-1044",
        "Check low-stock lighting",
        "Inventory",
        :completed,
        "9:03 AM",
        "Find lighting products below their safety stock counts.",
        local(),
        started_at: "9:03 AM",
        finished_at: "9:03 AM",
        duration: "12 s",
        stages: [
          {"Read lighting stock", :completed, "Checked eight lighting products."},
          {"Save stock exceptions", :completed, "Saved two stock exceptions."}
        ],
        logs: [
          {"9:03:09 AM", "Info", "Trailhead Lantern has 8 units. Its safety stock is 12."},
          {"9:03:14 AM", "Info", "Wrote lighting-exceptions.csv."}
        ],
        artifacts: [
          {"lighting-exceptions.csv", "Lighting stock exceptions",
           """
           product,on_hand,safety_stock
           Trailhead Lantern,8,12
           Summit Headlamp,4,10
           """}
        ]
      ),
      run(
        "RUN-1043",
        "Prepare dealer order notes",
        "Sales",
        :completed,
        "8:52 AM",
        "Prepare the order handoff for Alpine Trail Outfitters.",
        hosted(),
        started_at: "8:52 AM",
        finished_at: "8:53 AM",
        duration: "45 s",
        stages: [
          {"Read dealer orders", :completed, "Found three orders for Alpine Trail Outfitters."},
          {"Save dealer notes", :completed, "Saved the order handoff."}
        ],
        logs: [
          {"8:52:07 AM", "Info", "Read three orders for the dealer account."},
          {"8:52:52 AM", "Info", "Wrote alpine-trail-handoff.md."}
        ],
        artifacts: [
          {"alpine-trail-handoff.md", "Alpine Trail handoff",
           """
           Two orders are ready for pickup.
           Confirm the ship date for the third order, which includes winter shelters.
           """}
        ]
      ),
      run(
        "RUN-1042",
        "Check the returns backlog",
        "Support",
        :running,
        "8:45 AM",
        "Check return requests that are older than two business days.",
        cli(),
        started_at: "8:46 AM",
        stages: [
          {"Read return requests", :completed, "Found five requests in review."},
          {"Check inspection notes", :running, "Checking the condition of returned equipment."}
        ],
        logs: [{"8:46:04 AM", "Info", "Two returns need photos from the warehouse."}]
      ),
      run(
        "RUN-1041",
        "Check spare buckle counts",
        "Inventory",
        :queued,
        "8:42 AM",
        "Compare the Chicago and Denver spare-parts bins.",
        local()
      ),
      run(
        "RUN-1040",
        "Find duplicate catalog items",
        "Catalog",
        :failed,
        "8:31 AM",
        "Compare names and SKUs in the spring equipment import.",
        local(),
        started_at: "8:31 AM",
        finished_at: "8:31 AM",
        duration: "6 s",
        stages: [{"Read import file", :failed, "The sample import is missing its SKU column."}],
        logs: [{"8:31:17 AM", "Error", "Could not find the SKU column in spring-equipment.csv."}]
      )
    ]
  end

  def chat_run(id, query, snapshot, outcome) do
    {status, stage, level, detail} =
      case outcome do
        {:ok, _reply} -> {:completed, :completed, "Info", "The sample agent returned a reply."}
        {:error, reason} -> {:failed, :failed, "Error", reason}
      end

    run(id, "AI Chat reply", "Workspace", status, "Just now", query, snapshot,
      started_at: "Just now",
      finished_at: "Just now",
      duration: "<1 s",
      stages: [{"Prepare the sample reply", stage, detail}],
      logs: [{"Just now", level, detail}]
    )
  end

  defp run(id, name, area, status, queued_at, description, snapshot, details \\ []) do
    Enum.into(details, %{
      id: id,
      name: name,
      area: area,
      status: status,
      queued_at: queued_at,
      started_at: nil,
      finished_at: nil,
      duration: nil,
      description: description,
      snapshot: snapshot,
      stages: [],
      logs: [],
      artifacts: []
    })
  end

  defp hosted, do: {"OpenAI", "GPT-5.4 mini", "gpt-5.4-mini", "Low"}
  defp local, do: {"Warehouse Ollama", "Qwen3 8B", "qwen3:8b", "Source default"}
  defp cli, do: {"Claude Code", "Sonnet", "sonnet", "Source default"}
end
