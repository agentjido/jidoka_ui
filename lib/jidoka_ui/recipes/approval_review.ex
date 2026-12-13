defmodule Jidoka.UI.Recipes.ApprovalReview do
  @moduledoc "Inspect what a request would change. The owner decides whether to grant it."
  import Jidoka.UI.Recipe

  block :approval_review do
    stack do
      heading("Review request")
      review_scope(:scope)
      review_evidence(:evidence)
    end
  end
end
