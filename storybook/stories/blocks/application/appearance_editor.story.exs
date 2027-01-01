defmodule JidokaUIStorybook.AppearanceEditorStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.{Button, Chat, Field, Theme}

  @default %{"version" => 1, "base" => "plum", "id" => "my-theme", "light" => %{}, "dark" => %{}}
  @studio JidokaUIStorybook.Demo.Appearance.studio()

  def doc,
    do: "Make a copy of a preset. Test it in a chat and a model picker. Save it in this browser."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       draft: @default,
       preview: @default,
       saved: @default,
       error: nil,
       mode: "light",
       density: "default",
       typography: "default",
       notice: nil,
       revision: nil,
       input: "",
       sample: "",
       show_picker: false
     )}
  end

  @impl Phoenix.LiveView
  def handle_event(action, %{"theme" => fields}, socket) when action in ["preview", "save"] do
    with {:ok, draft} <- Theme.edit(socket.assigns.draft, fields) do
      socket = assign(socket, draft: draft, notice: nil)

      case Theme.validate(draft) do
        {:ok, theme} ->
          socket = assign(socket, preview: theme, error: nil)

          if action == "save" do
            {:noreply,
             push_event(socket, "save-palette", %{
               json: Jason.encode!(theme),
               revision: socket.assigns.revision
             })}
          else
            {:noreply, socket}
          end

        {:error, error} ->
          {:noreply, assign(socket, error: error)}
      end
    else
      {:error, error} -> {:noreply, assign(socket, error: error)}
    end
  end

  def handle_event("load", %{"json" => json, "state" => state}, socket) do
    case if(is_nil(json), do: {:ok, @default}, else: Theme.validate(json)) do
      {:ok, doc} ->
        changed = socket.assigns.draft != socket.assigns.saved
        socket = assign(socket, saved: doc, revision: json)

        cond do
          state == "saved" ->
            {:noreply, assign(socket, notice: "Theme saved in this browser.")}

          state == "conflict" or changed ->
            {:noreply,
             assign(socket,
               notice: "The saved theme changed. Cancel to load it or save again to replace it."
             )}

          true ->
            {:noreply, replace(socket, doc)}
        end

      {:error, _} ->
        {:noreply,
         assign(socket,
           revision: json,
           notice: "The saved theme is invalid. Select a preset and save a new copy."
         )}
    end
  end

  def handle_event("storage-error", _, socket),
    do:
      {:noreply,
       assign(socket,
         notice: "Browser storage is unavailable. Copy the theme JSON to keep your work."
       )}

  def handle_event("import", %{"json" => json}, socket) do
    case Theme.validate(json) do
      {:ok, doc} -> {:noreply, replace(socket, doc)}
      {:error, message} -> {:noreply, assign(socket, input: json, notice: message)}
    end
  end

  def handle_event(
        "view",
        %{"mode" => mode, "density" => density, "typography" => typography},
        socket
      )
      when mode in ~w(light dark system) and density in ~w(default compact) and
             typography in ~w(default compact),
      do: {:noreply, assign(socket, mode: mode, density: density, typography: typography)}

  def handle_event("reset", _, %{assigns: %{draft: doc}} = socket),
    do: {:noreply, replace(socket, %{@default | "base" => doc["base"]})}

  def handle_event("cancel", _, socket), do: {:noreply, replace(socket, socket.assigns.saved)}
  def handle_event("studio", _, socket), do: {:noreply, replace(socket, @studio)}

  def handle_event("draft", %{"draft" => text}, socket) when is_binary(text),
    do: {:noreply, assign(socket, sample: text)}

  def handle_event("clear-draft", _, socket), do: {:noreply, assign(socket, sample: "")}
  def handle_event("picker", _, socket), do: {:noreply, update(socket, :show_picker, &(!&1))}
  def handle_event(_, _, socket), do: {:noreply, socket}

  defp replace(socket, doc),
    do: assign(socket, draft: doc, preview: doc, error: nil, notice: nil, input: "")

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div id="appearance-editor" class="jidoka-stack" phx-hook="ThemeStorage">
      <header>
        <h1>Appearance</h1>
        <p>Edit a copy of a preset. Only this preview changes. Save keeps a copy in this browser.</p>
      </header>
      <div class="jidoka-studio-grid">
        <div class="jidoka-stack">
          <Theme.editor
            id="theme-editor"
            draft={@draft}
            on_change="preview"
            on_save="save"
            error={@error}
          >
            <:actions>
              <Button.button variant="secondary" phx-click="studio">Try Studio</Button.button>
              <Button.button variant="quiet" phx-click="reset">Reset colors</Button.button>
              <Button.button variant="quiet" phx-click="cancel">Cancel</Button.button>
            </:actions>
          </Theme.editor>
          <p role="status">{@notice}</p>
          <details>
            <summary>Import or export JSON</summary>
            <form id="theme-import" phx-submit="import" class="jidoka-stack">
              <Field.input
                id="theme-export"
                type="textarea"
                rows="6"
                label="Last valid theme"
                value={Jason.encode!(@preview, pretty: true)}
                readonly
              />
              <Field.input
                id="theme-json"
                name="json"
                label="Paste a theme"
                type="textarea"
                value={@input}
                maxlength="4096"
                rows="4"
              />
              <Button.button type="submit" variant="secondary">Import theme</Button.button>
            </form>
          </details>
        </div>
        <div class="jidoka-stack">
          <form id="preview-settings" phx-change="view" class="jidoka-actions">
            <Field.input
              id="preview-mode"
              name="mode"
              value={@mode}
              type="select"
              label="Preview mode"
              options={[{"Light", "light"}, {"Dark", "dark"}, {"System", "system"}]}
            />
            <Field.input
              id="preview-density"
              name="density"
              value={@density}
              type="select"
              label="Density"
              options={[{"Default", "default"}, {"Compact", "compact"}]}
            />
            <Field.input
              id="preview-typography"
              name="typography"
              value={@typography}
              type="select"
              label="Typography"
              options={[{"Default", "default"}, {"Compact", "compact"}]}
            />
          </form>
          <p role="status">
            {if @error,
              do: "Preview uses the last valid colors.",
              else: "Required contrast checks passed in both modes."}
          </p>
          <Theme.scope
            id="custom-preview"
            class="jidoka-studio-sample jidoka-stack"
            mode={@mode}
            density={@density}
            typography={@typography}
            custom={@preview}
          >
            <Chat.room_header
              title="Release review"
              description={"#{@preview["id"]} · #{@preview["base"]}"}
            />
            <Chat.message
              id="theme-agent"
              author="Release agent"
              text="The checks passed. The notes are ready."
            />
            <Chat.message id="theme-person" author="You" role="self" text="Show the short version." />
            <form id="theme-sample-form" class="jidoka-stack" phx-change="draft" phx-submit="draft">
              <Field.input
                id="theme-draft"
                name="draft"
                value={@sample}
                label="Message"
                placeholder="Try the focus ring"
              />
              <div class="jidoka-actions">
                <Button.button phx-click="picker" aria-expanded={to_string(@show_picker)}>{if @show_picker,
                  do: "Hide picker",
                  else: "Show picker"}</Button.button>
                <Button.button variant="danger" type="button" phx-click="clear-draft">Clear draft</Button.button>
              </div>
            </form>
            <.live_component
              :if={@show_picker}
              module={JidokaUIStorybook.Demo.InferencePicker}
              id="theme-picker"
              title="Model selection"
              form_name="preview_model"
              show_heading={false}
            />
          </Theme.scope>
        </div>
      </div>
    </div>
    """
  end
end
