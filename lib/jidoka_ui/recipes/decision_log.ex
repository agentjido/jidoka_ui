defmodule Jidoka.UI.Recipes.DecisionLog do
  @moduledoc "Browse decisions and save a new entry. Keep decisions, list and form as the saved IDs."
  import Jidoka.UI.Recipe

  block :decisions do
    stack do
      record_list(:list)
      record_form(:form)
    end
  end
end
