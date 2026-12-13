defmodule Jidoka.UI.Examples.Workspace do
  @moduledoc "Seven opt-in blocks. The host supplies each displayed value."
  use Jidoka.UI, name: "workspace", catalog: Jidoka.UI.Blocks

  ui do
    root("root")
    node("root", "stack", children: ~w(scope evidence list form messages draft picker))

    node("scope", "review.scope",
      props: %{"data" => bind("/review/scope")},
      events: %{"inspect" => "inspect"}
    )

    node("evidence", "review.evidence", props: %{"data" => bind("/review/evidence")})

    node("list", "record.list",
      props: %{"data" => bind("/record/list")},
      events: %{"next" => "next", "previous" => "previous", "edit" => "edit"}
    )

    node("form", "record.form",
      props: %{"data" => bind("/record/form")},
      events: %{"create" => "create", "update" => "update"}
    )

    node("messages", "chat.transcript",
      props: %{"data" => bind("/chat/transcript")},
      events: %{"history" => "older"}
    )

    node("draft", "chat.composer",
      props: %{"data" => bind("/chat/composer")},
      events: %{"send" => "send"}
    )

    node("picker", "inference.selector",
      props: %{"data" => bind("/inference/selector")},
      events: %{"change" => "change", "test" => "test", "save" => "save"}
    )

    intent("inspect", capability: "ui.inspect")
    intent("next", capability: "records.next")
    intent("previous", capability: "records.previous")
    intent("edit", capability: "records.edit")
    intent("create", capability: "records.create")
    intent("update", capability: "records.update")
    intent("older", capability: "chat.history")
    intent("send", capability: "chat.send")
    intent("change", capability: "inference.change")
    intent("test", capability: "inference.test")
    intent("save", capability: "inference.save")
  end
end
