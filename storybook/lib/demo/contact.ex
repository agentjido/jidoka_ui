defmodule JidokaUIStorybook.Demo.Contact do
  @moduledoc false
  use Phoenix.LiveComponent

  alias Jidoka.UI.Marketing

  @impl true
  def mount(socket), do: {:ok, assign(socket, form: to_form(%{}, as: :contact), success: nil)}

  @impl true
  def handle_event(
        "send-contact",
        %{"contact" => %{"name" => name, "email" => email, "message" => message} = params},
        socket
      )
      when is_binary(name) and is_binary(email) and is_binary(message) do
    errors =
      for {field, invalid?, reason} <- [
            {:name, String.trim(name) == "", "Enter your name."},
            {:email, !Regex.match?(~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/, email),
             "Enter a valid email address."},
            {:message, String.length(String.trim(message)) < 20, "Enter at least 20 characters."}
          ],
          invalid?,
          do: {field, {reason, []}}

    socket =
      if errors == [] do
        # A real host delivers the validated message before it shows success.
        assign(socket, :success, "Your sample message was accepted.")
      else
        assign(socket, :form, to_form(params, as: :contact, errors: errors, action: :validate))
      end

    {:noreply, socket}
  end

  def handle_event("send-contact", _, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    ~H"""
    <div>
      <Marketing.contact_panel
        id={@id}
        title="Ask about Release Desk"
        description="Tell us about the release workflow you want to set up."
        form={@form}
        on_submit="send-contact"
        target={@myself}
        success_message={@success}
      />
    </div>
    """
  end
end
