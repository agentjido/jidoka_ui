defmodule JidokaUIStorybook.Foundations.TypeStory do
  use PhoenixStorybook.Story, :example

  def doc,
    do:
      "F5. Caption and display styles. Numbers use tabular figures. IDs also use the ss01 alternates."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-component-preview">
      <p class="jidoka-display jidoka-numeric">$1,204.18</p>
      <p class="jidoka-caption">Cost for 30 days, all agents</p>
      <p>
        Run <span class="jidoka-id">run_01HV8Q1I0O</span>
        used <span class="jidoka-numeric">118,402</span>
        tokens.
      </p>
      <ul class="jidoka-caption">
        <li><code>.jidoka-display</code>, <code>.jidoka-caption</code></li>
        <li><code>.jidoka-numeric</code> sets <code>--jidoka-numeric-features</code></li>
        <li><code>.jidoka-id</code> sets <code>--jidoka-id-features</code></li>
      </ul>
    </div>
    """
  end
end
