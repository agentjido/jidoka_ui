defmodule JidokaUIStorybook.Chelekom.OtpFieldStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.OtpField, as: Example

  def doc, do: "Enter a one-time code or paste all six digits."

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, :message, nil)}

  @impl Phoenix.LiveView
  def handle_event("verify", %{"code" => code}, socket) do
    message =
      if code == "123456", do: "Sample code verified.", else: "Enter the sample code 123456."

    {:noreply, assign(socket, :message, message)}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <form id="example-code-form" phx-submit="verify">
        <Example.otp_field id="example-code" name="code" length={6} group={3} separator="·" />
        <button type="submit" class="jidoka-button">Verify code</button>
        <p role="status">{@message}</p>
      </form>
    </div>
    """
  end
end
