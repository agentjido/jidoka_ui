defmodule Jidoka.UI.Recipes.RecordWorkbench do
  @moduledoc "Browse a filtered page and edit its records. The host supplies the filter and results."
  import Jidoka.UI.Recipe

  block :record_workbench do
    stack do
      heading("Records")
      record_list(:list)
      record_form(:form)
    end
  end
end
