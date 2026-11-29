defmodule Northline.WorkItems do
  @moduledoc false

  @statuses [
    {:ready, "To do", "neutral"},
    {:in_progress, "In progress", "info"},
    {:done, "Done", "success"}
  ]

  def statuses, do: @statuses

  def fixtures do
    [
      {"WK-21", "Review support queue", ~D[2026-11-27], ~T[09:18:00], "mara", :done,
       {"Support review run", "/runs/RUN-1046"}},
      {"WK-22", "Count Chicago stock", ~D[2026-11-27], ~T[11:00:00], "iris", :in_progress,
       {"Open products", "/products"}},
      {"WK-23", "Cedar Trail carrier cutoff", ~D[2026-11-27], ~T[15:30:00], "theo", :ready,
       {"Order NL-2048", "/orders/NL-2048"}},
      {"WK-24", "Send Cedar Trail a delivery update", ~D[2026-11-30], ~T[10:30:00], "iris",
       :ready, {"Ticket TK-081", "/support/TK-081"}},
      {"WK-25", "Review Denver backorders", ~D[2026-12-01], ~T[09:30:00], "theo", :ready,
       {"Winter backorders run", "/runs/RUN-1048"}},
      {"WK-26", "Check lantern reorder report", ~D[2026-12-02], ~T[10:00:00], nil, :ready,
       {"Reorder report run", "/runs/RUN-1047"}}
    ]
    |> Enum.map(fn {id, title, date, time, assignee, status, link} ->
      %{
        id: id,
        title: title,
        date: date,
        time: time,
        assignee: assignee,
        status: status,
        link: link
      }
    end)
  end

  def status(key) do
    {_key, label, tone} = List.keyfind(@statuses, key, 0)
    {label, tone}
  end

  def scheduled(items),
    do: Enum.sort_by(items, &NaiveDateTime.new!(&1.date, &1.time), NaiveDateTime)

  def assignee_name(team, id) do
    case Enum.find(team, &(&1.id == id)) do
      nil -> "Unassigned"
      member -> member.name
    end
  end

  def date_label(date), do: Calendar.strftime(date, "%A, %B %-d")
  def time_label(time), do: Calendar.strftime(time, "%-I:%M %p")
end
