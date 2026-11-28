defmodule JidokaUIStorybook.Marketing.SignupStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Marketing

  def doc, do: "A host-owned email signup. This story uses a local fixture response."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok, assign(socket, form: to_form(%{"email" => ""}, as: :signup), submitted: false)}
  end

  @impl Phoenix.LiveView
  def handle_event("subscribe", %{"signup" => %{"email" => email}}, socket)
      when is_binary(email) and email != "" do
    {:noreply, assign(socket, :submitted, true)}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Marketing.signup
        id="example-signup"
        title="Get release notes"
        description="Receive a summary when a new release is available."
        form={@form}
        on_submit="subscribe"
      >
        <:after_form>
          <p role="status">
            {if @submitted, do: "Subscription recorded for this example.", else: "Example form."}
          </p>
        </:after_form>
      </Marketing.signup>
    </div>
    """
  end
end
