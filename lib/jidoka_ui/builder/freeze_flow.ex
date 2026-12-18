defmodule Jidoka.UI.Builder.FreezeFlow do
  @moduledoc "Freezes and stores one valid Release in one Agent turn."

  alias Jidoka.UI.Builder.{Lifecycle, State}

  use Jido.Flow,
    name: "jido_ui_builder_freeze",
    schema: Lifecycle.freeze_schema(),
    output_schema: State.schema()

  flow do
    step "freeze", [metadata <- input(:metadata), ctx <- context()] do
      Lifecycle.freeze_release(metadata, ctx)
    end

    step "store", [state <- result("freeze", :state), ctx <- context()] do
      Lifecycle.store_release(state, ctx)
    end

    output(result("store", :state))
  end
end
