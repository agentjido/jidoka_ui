defmodule JidokaUIStorybook.Demo.AdvancedChat do
  @moduledoc false

  @rooms [
    {"release", "Release handoff"},
    {"docs", "Documentation"}
  ]
  @sources %{"checklist" => "Release checklist", "ci" => "CI summary", "notes" => "Release notes"}
  @voice_sample "What could still block this release?"

  def rooms, do: @rooms
  def sources, do: @sources
  def voice_sample, do: @voice_sample

  def source_records do
    %{
      "checklist" => %{
        id: "checklist",
        label: @sources["checklist"],
        kind: "Checklist",
        path: "review/checklist.md"
      },
      "ci" => %{id: "ci", label: @sources["ci"], kind: "Run report", path: "runs/ci-summary.md"},
      "notes" => %{
        id: "notes",
        label: @sources["notes"],
        kind: "Document",
        path: "docs/release-notes.md"
      }
    }
  end

  def new_rooms do
    Map.new(@rooms, fn {id, label} ->
      seed =
        case id do
          "release" ->
            "The release brief is ready for review. CI passed. The smoke test on the upgrade path still needs an owner."

          "docs" ->
            "I can review the release notes for upgrade steps and missing links."
        end

      room = %{
        title: label,
        draft: "",
        sources: [],
        mode: "balanced",
        follow: "queue",
        following: true,
        unread: 0,
        queue: nil,
        run: nil,
        messages: [message("welcome-#{id}", "agent", seed)],
        briefs: [brief(id, 1, nil)],
        activity: []
      }

      {id, room}
    end)
  end

  def prompt(room, text), do: %{text: text, sources: room.sources, mode: room.mode}
  def message(id, role, text), do: %{id: id, role: role, text: text, state: "ready", sources: []}

  def segments("release", prompt, steer) do
    source = source_summary(prompt)

    [
      release_opening(prompt.text),
      " Keep the release paused until someone takes the upgrade smoke test.",
      if(prompt.mode == "thorough",
        do:
          " Assign an owner, record the target version, and attach the test result before approval.",
        else: " Record the test result in the handoff brief."
      ),
      source,
      if(steer, do: " Your guidance for this run was: #{steer}", else: "")
    ]
    |> Enum.reject(&(&1 == ""))
  end

  def segments("docs", prompt, steer) do
    [
      "The release notes describe the change and provide a rollback link.",
      " Add the supported upgrade versions and a short verification step.",
      if(prompt.mode == "thorough",
        do:
          " Check the links from the published preview and ask a second person to follow the steps.",
        else: ""
      ),
      source_summary(prompt),
      if(steer, do: " Your guidance for this run was: #{steer}", else: "")
    ]
    |> Enum.reject(&(&1 == ""))
  end

  defp release_opening(text) do
    text = String.downcase(text)

    cond do
      String.contains?(text, ["risk", "block"]) ->
        "The unresolved risk is the upgrade smoke test. CI passed and the rollback steps are recorded."

      String.contains?(text, ["verify", "verification"]) ->
        "Start with an upgrade from the last supported version. CI passed for the current build."

      true ->
        "The release can move to review. CI passed and the rollback steps are recorded."
    end
  end

  defp source_summary(%{sources: []}), do: ""

  defp source_summary(%{sources: sources}) do
    " Sources for this run: #{Enum.map_join(sources, ", ", &Map.fetch!(@sources, &1))}."
  end

  def brief("release", version, prompt) do
    %{
      version: version,
      title: "Release handoff",
      summary:
        if(version == 1,
          do: "The release is ready for review.",
          else: "Hold the release until the upgrade smoke test passes."
        ),
      items: [
        {"CI checks", "Passed", "complete"},
        {"Rollback steps", "Recorded", "ready"},
        {"Upgrade smoke test", "Owner needed", "warning"}
      ],
      prompt: prompt,
      approval: if(version > 1, do: "pending")
    }
  end

  def brief("docs", version, prompt) do
    %{
      version: version,
      title: "Release notes",
      summary:
        if(version == 1,
          do: "The draft is ready for review.",
          else: "Add the upgrade steps before publication."
        ),
      items: [
        {"Change summary", "Written", "complete"},
        {"Rollback link", "Ready to verify", "ready"},
        {"Upgrade steps", "Missing", "warning"}
      ],
      prompt: prompt,
      approval: if(version > 1, do: "pending")
    }
  end
end
