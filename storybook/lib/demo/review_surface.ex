defmodule JidokaUIStorybook.Demo.ReviewSurface do
  @moduledoc false
  use Jidoka.UI, name: "review", catalog: Jidoka.UI.SurfaceCatalog.Basic

  ui do
    root("root")
    node("root", "stack", children: ~w(title note facts choices notice actions))
    node("title", "heading", props: %{"text" => bind("/title"), "level" => 2})

    node("note", "text",
      props: %{"text" => "Check the evidence before you continue.", "tone" => "muted"}
    )

    node("facts", "key_value",
      props: %{
        "entries" => [
          %{"label" => "Owner", "value" => "Mira"},
          %{"label" => "Case", "value" => "D-42"}
        ]
      }
    )

    node("choices", "choice_group",
      props: %{
        "legend" => "Show",
        "name" => "scope",
        "options" => [
          %{"label" => "Summary", "value" => "summary"},
          %{"label" => "Full report", "value" => "all"}
        ]
      }
    )

    node("notice", "notice", props: %{"text" => bind("/message"), "tone" => bind("/tone")})
    node("actions", "action_bar", children: ["inspect"])

    node("inspect", "button",
      props: %{"label" => "Inspect", "variant" => "primary"},
      events: %{"activate" => "inspect"}
    )

    intent("inspect", capability: "ui.inspect")
  end
end
