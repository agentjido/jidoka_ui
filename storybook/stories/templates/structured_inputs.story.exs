defmodule JidokaUIStorybook.StructuredInputsStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.{JsonInput, MaskInput, Pill, PillsInput}
  alias Phoenix.LiveView.JS

  @sample_rules ~s({"scope":"release","require_approval":true})

  def doc, do: "Check JSON, enter a formatted review ID, and manage a list of labels."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       form: to_form(%{"rules" => @sample_rules, "review_id" => "QA-381"}, as: :structured),
       labels: ["smoke"],
       label_version: 1,
       errors: %{},
       result: nil
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("add-label", %{"value" => value}, socket) when is_binary(value) do
    label = value |> String.trim() |> String.downcase()

    if label == "" do
      {:noreply, socket}
    else
      {:noreply,
       socket
       |> update(:labels, &(Enum.uniq(&1 ++ [label]) |> Enum.take(8)))
       |> update(:label_version, &(&1 + 1))}
    end
  end

  def handle_event("remove-label", %{"label" => label}, socket),
    do: {:noreply, update(socket, :labels, &List.delete(&1, label))}

  def handle_event(
        "save-settings",
        %{"structured" => %{"rules" => rules, "review_id" => id} = values},
        socket
      )
      when is_binary(rules) and is_binary(id) do
    errors =
      [
        rules: rule_error(rules),
        review_id:
          if(!Regex.match?(~r/\A[A-Za-z]{2}-[0-9]{3}\z/, id),
            do: "Enter a review ID such as QA-381."
          )
      ]
      |> Enum.reject(fn {_, error} -> is_nil(error) end)
      |> Map.new()

    result = if map_size(errors) == 0, do: %{review_id: id, labels: socket.assigns.labels}

    {:noreply,
     assign(socket, form: to_form(values, as: :structured), errors: errors, result: result)}
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  defp rule_error(text) do
    case Phoenix.json_library().decode(text) do
      {:ok, value} when is_map(value) -> nil
      _ -> "Enter a JSON object with keys and values."
    end
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <section class="jidoka-preview jidoka-stack" id="structured-settings">
      <UI.Layout.page_header
        title="Structured settings"
        description="Set review rules, an ID, and labels."
      />
      <UI.Layout.panel title="Review settings">
        <.form
          for={@form}
          id="structured-settings-form"
          phx-submit="save-settings"
          class="jidoka-stack"
        >
          <div class="jidoka-field">
            <label for={@form[:rules].id}>Review rules</label>
            <JsonInput.json_input
              id={@form[:rules].id}
              name={@form[:rules].name}
              value={@form[:rules].value}
              invalid={Map.has_key?(@errors, :rules)}
              aria-describedby={@errors[:rules] && "structured-rules-error"}
              class="jidoka-input"
            />
            <p :if={@errors[:rules]} id="structured-rules-error" class="jidoka-field__errors">
              {@errors.rules}
            </p>
          </div>
          <div class="jidoka-field">
            <label for={@form[:review_id].id}>Review ID</label>
            <MaskInput.mask_input
              id={@form[:review_id].id}
              name={@form[:review_id].name}
              value={@form[:review_id].value}
              mask="aa-999"
              aria-invalid={Map.has_key?(@errors, :review_id)}
              aria-describedby={
                if @errors[:review_id],
                  do: "structured-id-help structured-id-error",
                  else: "structured-id-help"
              }
              class="jidoka-input"
            />
            <p id="structured-id-help" class="jidoka-field__help">
              Use two letters and three digits.
            </p>
            <p :if={@errors[:review_id]} id="structured-id-error" class="jidoka-field__errors">
              {@errors.review_id}
            </p>
          </div>
          <div><UI.Button.button type="submit">Save settings</UI.Button.button></div>
          <UI.Feedback.alert
            :if={@result}
            id="structured-settings-result"
            tone="success"
            urgency="polite"
          >
            Saved review {@result.review_id} with {length(@result.labels)} {if length(@result.labels) ==
                                                                                 1,
                                                                               do: "label",
                                                                               else: "labels"}.
          </UI.Feedback.alert>
        </.form>

        <div class="jidoka-field">
          <label for={"structured-labels-#{@label_version}-input"}>Review labels</label>
          <PillsInput.pills_input
            id={"structured-labels-#{@label_version}"}
            on_add="add-label"
            placeholder="Type a label, then press Enter"
            phx-mounted={
              if @label_version > 1, do: JS.focus(to: "#structured-labels-#{@label_version}-input")
            }
          >
            <:pills>
              <Pill.pill
                :for={label <- @labels}
                with_remove
                on_remove={
                  JS.push("remove-label", value: %{label: label})
                  |> JS.focus(to: "#structured-labels-#{@label_version}-input")
                }
                remove_label={"Remove #{label}"}
              >
                {label}
              </Pill.pill>
            </:pills>
          </PillsInput.pills_input>
        </div>
      </UI.Layout.panel>
    </section>
    """
  end
end
