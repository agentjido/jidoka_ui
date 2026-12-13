defmodule Jidoka.UI.Recipes.DecisionLog do
  @moduledoc "The decisions name and list and form IDs keep the original snapshots compatible."
  import Jidoka.UI.Recipe

  block :decisions do
    stack do
      record_list(:list)
      record_form(:form)
    end
  end
end
