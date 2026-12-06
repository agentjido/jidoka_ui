defmodule JidokaUIStorybook.TableStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Table.table/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :regular,
        attributes: %{label: "Release checks"},
        slots: [
          "<thead><tr><th scope=\"col\">Check</th><th scope=\"col\">Result</th></tr></thead>",
          "<tbody><tr><th scope=\"row\">Dependencies</th><td>Current</td></tr><tr><th scope=\"row\">Release notes</th><td>Needs review</td></tr></tbody>"
        ]
      },
      %Variation{
        id: :numbers_and_status,
        description: "Number columns align at the end with tabular figures.",
        attributes: %{label: "Release check results"},
        slots: [
          "<thead><tr><th scope=\"col\">Check</th><th scope=\"col\" data-type=\"number\">Duration (s)</th><th scope=\"col\" data-type=\"number\">Findings</th><th scope=\"col\">Status</th></tr></thead>",
          "<tbody><tr><th scope=\"row\">Dependency scan</th><td data-type=\"number\">42</td><td data-type=\"number\">0</td><td><Jidoka.UI.Feedback.status_indicator state=\"current\" /></td></tr><tr><th scope=\"row\">License review</th><td data-type=\"number\">318</td><td data-type=\"number\">3</td><td><Jidoka.UI.Feedback.status_indicator state=\"stale\" /></td></tr><tr><th scope=\"row\">Changelog diff</th><td data-type=\"number\">7</td><td data-type=\"number\">12</td><td><Jidoka.UI.Feedback.status_indicator state=\"incomplete\" /></td></tr><tr><th scope=\"row\">Signature check</th><td data-type=\"number\">1,204</td><td data-type=\"number\">1</td><td><Jidoka.UI.Feedback.status_indicator state=\"failed\" label=\"Scan failed\" /></td></tr></tbody>"
        ]
      },
      %Variation{
        id: :compact,
        description: "Compact rows are 2rem. Relaxed rows are 3rem.",
        attributes: %{label: "Release checks, compact", density: "compact"},
        slots: [
          "<thead><tr><th scope=\"col\">Check</th><th scope=\"col\">Result</th></tr></thead>",
          "<tbody><tr><th scope=\"row\">Dependencies</th><td>Current</td></tr><tr><th scope=\"row\">Release notes</th><td>Needs review</td></tr></tbody>"
        ]
      },
      %Variation{
        id: :empty,
        attributes: %{label: "Release checks"},
        slots: [
          "<thead><tr><th scope=\"col\">Check</th><th scope=\"col\">Result</th></tr></thead>",
          "<tbody><tr><td colspan=\"2\">No checks match.</td></tr></tbody>"
        ]
      }
    ]
  end
end
