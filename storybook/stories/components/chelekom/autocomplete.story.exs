defmodule JidokaUIStorybook.Chelekom.AutocompleteStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Autocomplete, as: Component

  def doc, do: "Filter local suggestions as you type."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <div class="jidoka-field">
        <label id="example-autocomplete-label" for="example-autocomplete-input">Runner region</label>
        <Component.autocomplete
          id="example-autocomplete"
          name="runner_region"
          data-jidoka-label="example-autocomplete-label"
          input_class="jidoka-input"
          placeholder="Search regions"
          auto_highlight
        >
          <:option value="iad">Virginia</:option>
          <:option value="lhr">London</:option>
          <:option value="syd">Sydney</:option>
          <:empty>No matching regions</:empty>
        </Component.autocomplete>
      </div>
    </div>
    """
  end
end
