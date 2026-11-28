defmodule JidokaUIStorybook.Forms.PasswordInputStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Field

  def doc, do: "Start with a masked password field and give the reveal button a clear label."

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns = assign(assigns, :form, to_form(%{}, as: :preview))

    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Field.password_input
        field={@form[:password]}
        label="Sample password"
        autocomplete="new-password"
      />
    </div>
    """
  end
end
