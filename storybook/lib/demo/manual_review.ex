defmodule JidokaUIStorybook.Demo.ManualReview do
  @moduledoc false
  use Phoenix.Component
  alias Jidoka.UI.{Button, Data, Feedback, Field, Layout}

  def panel(assigns) do
    ~H"""
    <div class="jidoka-stack jidoka-node-stack">
      <h2 class="jidoka-node-heading">{@data["title"]}</h2>
      <p class="jidoka-node-text" data-tone="muted">Check the evidence before you continue.</p>
      <Data.facts>
        <:item label="Owner">Mira</:item>
        <:item label="Case">D-42</:item>
      </Data.facts>
      <fieldset class="jidoka-node-choices" disabled={@busy}>
        <legend>Show</legend>
        <Field.input
          type="radio"
          id="manual-summary"
          name="manual-scope"
          label="Summary"
          value="summary"
          checked={@selected == "summary"}
        />
        <Field.input
          type="radio"
          id="manual-all"
          name="manual-scope"
          label="Full report"
          value="all"
          checked={@selected == "all"}
        />
      </fieldset>
      <Feedback.alert
        id="manual-notice"
        tone={@data["tone"]}
        urgency={if @data["tone"] == "danger", do: "assertive", else: "polite"}
      >
        {@data["message"]}
      </Feedback.alert>
      <Layout.toolbar role="group" aria-label="Actions">
        <Button.button
          disabled={@busy}
          phx-click={unless @busy, do: "inspect"}
          phx-value-revision={@revision}
        >Inspect</Button.button>
      </Layout.toolbar>
    </div>
    """
  end
end
