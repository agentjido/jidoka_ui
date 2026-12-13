defmodule JidokaUIStorybook.ThemeMatrixStory do
  use PhoenixStorybook.Story, :example
  alias Jidoka.UI.{Badge, Button, Feedback, Field, Theme}
  alias JidokaUIStorybook.Demo.Appearance

  def doc, do: "Compare both densities in light and dark mode. Tab to a control to check focus."

  @impl Phoenix.LiveView
  def render(assigns) do
    themes = Enum.map(Theme.palettes(), &{&1, nil}) ++ [{"studio", Appearance.studio()}]

    samples =
      for {name, custom} <- themes,
          mode <- ~w(light dark),
          density <- ~w(default compact),
          do: %{
            id: "#{name}-#{mode}-#{density}",
            name: name,
            custom: custom,
            mode: mode,
            density: density
          }

    assigns = assign(assigns, samples: samples)

    ~H"""
    <main class="jidoka-stack">
      <h1>Theme comparison</h1>
      <p>Each sample uses the same controls. Studio is a custom copy of Plum.</p>
      <div class="jidoka-studio-grid">
        <Theme.scope
          :for={sample <- @samples}
          id={sample.id}
          mode={sample.mode}
          density={sample.density}
          palette={if sample.custom, do: "plum", else: sample.name}
          custom={sample.custom}
          class="jidoka-studio-sample jidoka-stack"
        >
          <h2>{sample.name} · {sample.mode} · {sample.density}</h2>
          <Badge.badge tone="success">Ready</Badge.badge>
          <Field.input
            id={"name-" <> sample.id}
            name={"name-" <> sample.id}
            label="Room name"
            value="Release review"
          />
          <div class="jidoka-actions">
            <Button.button variant="primary">Save</Button.button>
            <Button.button variant="secondary">Cancel</Button.button>
            <Button.button variant="danger">Remove</Button.button>
          </div>
          <Button.button variant="filter" aria-pressed="true">Include history</Button.button>
          <Feedback.alert tone="warning" id={"alert-" <> sample.id} urgency="polite">
            One change needs review.
          </Feedback.alert>
        </Theme.scope>
      </div>
    </main>
    """
  end
end
