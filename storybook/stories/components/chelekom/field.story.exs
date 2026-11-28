defmodule JidokaUIStorybook.Chelekom.FieldStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Field, as: Example

  def doc, do: "Connect a control to its label, help, and validation error."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.field
        :let={field}
        id="example-field"
        name="project"
        label="Project name"
        errors={["Enter a project name."]}
      >
        <input
          class="jidoka-input"
          id={field.id}
          name={field.name}
          aria-describedby={field.describedby}
          aria-invalid={field.invalid && "true"}
        />
        <:description>Use the name that appears in the case list.</:description>
      </Example.field>
    </div>
    """
  end
end
