defmodule JidokaUIStorybook.ThemeMatrixStory do
  use PhoenixStorybook.Story, :example
  alias Jidoka.UI.{Badge, Button, Feedback, Field, Table, Theme}
  alias JidokaUIStorybook.Demo.Appearance

  def doc,
    do: "Compare controls, feedback and table rows. Use Tab to inspect focus in each theme."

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
      <section aria-label="Typography comparison" class="jidoka-studio-grid">
        <Theme.scope
          :for={size <- ~w(default compact)}
          id={"type-" <> size}
          typography={size}
          palette="slate"
          class="jidoka-studio-sample jidoka-stack"
        >
          <h2>{String.capitalize(size)} typography</h2>
          <p>Review the remaining check before the team publishes this release.</p>
          <Badge.badge tone="info">In review</Badge.badge>
        </Theme.scope>
      </section>
      <p>Each sample below shows the same states. Studio uses a custom palette based on Plum.</p>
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
          <h2>{Theme.palette_label(sample.name)} · {sample.mode} · {sample.density}</h2>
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
          <div class="jidoka-actions">
            <Button.button variant="filter" aria-pressed="true">Include history</Button.button>
            <Button.button variant="secondary" loading stable>Saving</Button.button>
            <Button.button variant="quiet" disabled>Undo</Button.button>
          </div>
          <Field.input
            id={"alias-" <> sample.id}
            name={"alias-" <> sample.id}
            label="Room alias"
            value="review"
            errors={["This alias is in use."]}
          />
          <Table.table label="Room summary">
            <thead>
              <tr>
                <th scope="col">Room</th><th scope="col">Status</th>
              </tr>
            </thead>
            <tbody>
              <tr>
                <th scope="row">Release review</th>
                <td>
                  <Badge.badge tone="success">Ready</Badge.badge>
                </td>
              </tr>
            </tbody>
          </Table.table>
          <Feedback.alert tone="warning" id={"alert-" <> sample.id} urgency="polite">
            One change needs review.
          </Feedback.alert>
        </Theme.scope>
      </div>
    </main>
    """
  end
end
