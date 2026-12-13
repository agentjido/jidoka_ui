defmodule Jidoka.UI.Recipes.InferenceSettings do
  @moduledoc "Choose, test and save an inference source with host-approved models."
  import Jidoka.UI.Recipe

  block :inference_settings do
    stack do
      heading("Inference settings")
      text("Choose a source for model requests.")
      inference_selector(:picker)
    end
  end
end
