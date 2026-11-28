defmodule JidokaUIStorybook.Chelekom.TagsInputStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.TagsInput, as: Example

  def doc, do: "Add a tag with Enter and remove it with its button."

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, :tags, ["release", "review"])}

  @impl Phoenix.LiveView
  def handle_event("add-tag", %{"draft" => draft}, socket) do
    case String.trim(draft) do
      "" -> {:noreply, socket}
      tag -> {:noreply, update(socket, :tags, &Enum.uniq(&1 ++ [tag]))}
    end
  end

  def handle_event("remove-tag", %{"tag" => tag}, socket),
    do: {:noreply, update(socket, :tags, &List.delete(&1, tag))}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <form id="example-tag-form" phx-submit="add-tag">
        <label for="example-tags-input">Review tags</label>
        <Example.tags_input
          id="example-tags"
          tags={@tags}
          name="tags[]"
          input_name="draft"
          on_remove="remove-tag"
          placeholder="Add a tag"
        />
      </form>
    </div>
    """
  end
end
