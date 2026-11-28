defmodule JidokaUIStorybook.Forms.LocaleSelectStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Post a language tag and show labels in each language."

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, :locale, "en")}

  @impl Phoenix.LiveView
  def handle_event("select-language", %{"profile" => %{"locale" => locale}}, socket)
      when locale in ~w(en fr ja) do
    {:noreply, assign(socket, :locale, locale)}
  end

  def handle_event("select-language", _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <form phx-change="select-language">
        <UI.Field.locale_select
          id="language-choice"
          name="profile[locale]"
          value={@locale}
          description="Choose the language for this profile."
        >
          <:locale tag="en" label="English" />
          <:locale tag="fr" label="Français" />
          <:locale tag="ja" label="日本語" />
        </UI.Field.locale_select>
      </form>
      <p role="status">Selected language tag: {@locale}</p>
    </div>
    """
  end
end
