defmodule JidokaUIStorybook.ContactFormsStory do
  use PhoenixStorybook.Story, :example
  alias Jidoka.UI

  def doc, do: "Try contact and signup forms. Use sample addresses. No email is sent."

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, result: nil)}

  @impl Phoenix.LiveView
  def handle_event(event, _, socket) when event in ~w(contact subscribe),
    do: {:noreply, assign(socket, result: "Sample received. No email was sent.")}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-stack">
      <UI.Marketing.contact_panel id="contact" form={to_form(%{}, as: :contact)} on_submit="contact" />
      <UI.Marketing.signup_form id="signup" for={to_form(%{}, as: :signup)} on_submit="subscribe" />
      <p role="status">{@result}</p>
    </div>
    """
  end
end
