defmodule JidokaUIStorybook.Marketing.FaqStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Native disclosures for answers that work in server-rendered pages."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.faq title="Frequently asked questions">
        <:question title="Can I use it on a private project?">
          Yes. The host app controls access.
        </:question>
        <:question title="Who approves a release?">A user with permission in the app.</:question>
      </UI.Marketing.faq>
    </div>
    """
  end
end
