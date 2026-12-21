defmodule Jidoka.UI.Recipes do
  @moduledoc "Ready-to-use layouts for the opt-in block catalog. The host chooses which to expose."
  alias Jidoka.UI.Recipes

  @doc "Lists the built-in recipes. Never resolve a module from an authored string."
  @spec all() :: [module()]
  def all,
    do: [
      Recipes.SmallChatRoom,
      Recipes.DecisionLog,
      Recipes.ApprovalReview,
      Recipes.RecordWorkbench,
      Recipes.InferenceSettings
    ]
end
