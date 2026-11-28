defmodule JidokaUIStorybook.Demo.Approval do
  @moduledoc false

  # A real host obtains allowed? from an authorization check when it commits
  # the action. Compare the exact scope again in that same operation.
  def confirm(current, reviewed, params, allowed?, outcome) do
    cond do
      !allowed? -> :forbidden
      current != reviewed -> :stale
      params["id"] != reviewed.id -> :stale
      params["revision"] != to_string(reviewed.revision) -> :stale
      true -> outcome
    end
  end

  def result(:stale),
    do: %{
      tone: "warning",
      message: "This revision changed. Open the approval to review the current revision."
    }

  def result(:forbidden),
    do: %{
      tone: "warning",
      message: "The required permission changed. The action was not applied."
    }

  def result(:failed),
    do: %{
      tone: "danger",
      message: "The release service is unavailable. Retry to review the action again."
    }

  def result(:retry), do: %{tone: "info", message: "Ready to review the action again."}
  def result(:ready), do: nil
end
