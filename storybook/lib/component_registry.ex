defmodule JidokaUIStorybook.ComponentRegistry do
  @moduledoc false

  @reference Path.expand("../../docs/reference", __DIR__)

  def entries do
    guidance =
      for ["", name, use, avoid, ""] <-
            @reference
            |> Path.join("do-and-dont.md")
            |> File.stream!()
            |> Stream.map(&String.split(String.trim(&1), "|")),
          into: %{} do
        {String.trim(name) |> String.trim("`"), String.trim(use) <> " " <> String.trim(avoid)}
      end

    %{"components" => entries} =
      @reference |> Path.join("component-index.json") |> File.read!() |> Jason.decode!()

    for entry <- entries do
      [family, _] = String.split(entry["name"], ".")

      %{
        name: entry["name"],
        family: family,
        status: entry["status"],
        description:
          entry["purpose"]
          |> String.split("##", parts: 2)
          |> hd()
          |> String.trim()
          |> String.replace(~r/^[A-Z]\d+\.\s+/, ""),
        attributes: entry["attributes"],
        slots: entry["slots"],
        function: entry["function"],
        guidance: Map.get(guidance, family),
        events: Enum.map_join(entry["events"], ", ", & &1["attribute"]),
        path: "/" <> entry["story"]
      }
    end
  end
end
