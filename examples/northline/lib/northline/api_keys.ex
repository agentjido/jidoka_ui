defmodule Northline.APIKeys do
  @moduledoc false
  use Phoenix.Component

  import Phoenix.LiveView, only: [put_flash: 3]

  alias Jidoka.UI

  @scopes ["Read orders", "Read stock", "Read runs"]

  def fixtures do
    [
      %{id: "sample-101", name: "Warehouse report", scope: "Read stock", enabled: true},
      %{id: "sample-102", name: "Run archive", scope: "Read runs", enabled: false}
    ]
  end

  def event(socket, "api-key-create", %{"key" => %{"name" => name, "scope" => scope}})
      when is_binary(name) do
    name = String.trim(name)
    keys = socket.assigns.api_keys

    errors =
      cond do
        String.length(name) not in 1..60 ->
          [name: {"Enter a label with 1 to 60 characters.", []}]

        Enum.any?(keys, &(String.downcase(&1.name) == String.downcase(name))) ->
          [name: {"Use a label that differs from the existing keys.", []}]

        scope not in @scopes ->
          [scope: {"Select a scope.", []}]

        true ->
          []
      end

    if errors == [] do
      key = %{id: "sample-#{101 + length(keys)}", name: name, scope: scope, enabled: true}

      socket
      |> assign(api_keys: keys ++ [key], api_key_draft: %{}, api_key_errors: [])
      |> put_flash(:info, "Sample API key added")
    else
      assign(socket, api_key_draft: %{"name" => name, "scope" => scope}, api_key_errors: errors)
    end
  end

  def event(socket, "api-key-state", %{"id" => id, "state" => state}) when state in ~w(on off) do
    enabled = state == "on"

    update(socket, :api_keys, fn keys ->
      Enum.map(keys, &if(&1.id == id, do: %{&1 | enabled: enabled}, else: &1))
    end)
  end

  def event(socket, _, _), do: socket

  attr :keys, :list, required: true
  attr :draft, :map, required: true
  attr :errors, :list, required: true

  def pane(assigns) do
    assigns =
      assign(assigns,
        form: to_form(assigns.draft, as: :key, errors: assigns.errors),
        scopes: @scopes
      )

    ~H"""
    <UI.Layout.panel title="API keys" id="api-keys">
      <p class="record-empty">These labels and identifiers show how Northline manages sample keys.</p>
      <UI.Data.record_list aria-label="Sample API keys">
        <UI.Data.record_row :for={key <- @keys}>
          <:title>{key.name}</:title>
          <:meta>{key.id} · {key.scope}</:meta>
          <div>
            <UI.Badge.badge tone={if(key.enabled, do: "success", else: "neutral")}>
              {if(key.enabled, do: "Active", else: "Disabled")}
            </UI.Badge.badge>
          </div>
          <:actions>
            <UI.Button.button
              variant="quiet"
              phx-click="api-key-state"
              phx-value-id={key.id}
              phx-value-state={if(key.enabled, do: "off", else: "on")}
              aria-label={if(key.enabled, do: "Disable ", else: "Enable ") <> key.name}
            >
              {if(key.enabled, do: "Disable", else: "Enable")}
            </UI.Button.button>
          </:actions>
        </UI.Data.record_row>
      </UI.Data.record_list>
      <.form
        for={@form}
        id="api-key-form"
        phx-submit="api-key-create"
        class="northline-advanced-stack"
      >
        <div class="northline-form-grid">
          <UI.Field.input field={@form[:name]} label="Key label" maxlength="60" />
          <UI.Field.input
            field={@form[:scope]}
            type="select"
            label="Scope"
            options={@scopes}
            prompt="Select a scope"
          />
        </div>
        <div>
          <UI.Button.button type="submit" variant="secondary">Add sample key</UI.Button.button>
        </div>
      </.form>
      <UI.Navigation.link patch="/integrations">View integrations</UI.Navigation.link>
    </UI.Layout.panel>
    """
  end
end
