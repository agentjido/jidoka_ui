defmodule JidokaUIStorybook.SearchableInputsStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.{Autocomplete, TagsInput}
  alias Phoenix.LiveView.JS

  @repositories [
    {"tooling", "Tooling", "Platform"},
    {"rules", "Review rules", "Platform"},
    {"docs", "Documentation", "Product"}
  ]

  @runners [
    {"virginia", "North Virginia", "Americas"},
    {"london", "London North", "Europe"},
    {"frankfurt", "Frankfurt North", "Europe"},
    {"sydney", "Sydney", "Asia Pacific"}
  ]

  def doc, do: "Choose repositories, add tags, and test slow runner searches."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       repositories: @repositories,
       selected: ["tooling"],
       tags: ["release"],
       tag_version: 0,
       runner: nil,
       results: @runners,
       request: nil,
       query: "",
       searching: false
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("search-runners", %{"runner_query" => value}, socket) when is_binary(value) do
    query = String.trim(value)
    request = make_ref()
    delay = if String.downcase(query) == "north", do: 800, else: 120
    Process.send_after(self(), {:runner_results, request, find_runners(query)}, delay)
    {:noreply, assign(socket, request: request, query: query, searching: true)}
  end

  def handle_event("select-runner", %{"value" => value}, socket) do
    runner =
      Enum.find(socket.assigns.results, socket.assigns.runner, fn {id, _, _} -> id == value end)

    {:noreply, assign(socket, :runner, runner)}
  end

  def handle_event("select-repositories", %{"value" => values}, socket) when is_list(values) do
    selected = for {id, _, _} <- socket.assigns.repositories, id in values, do: id
    {:noreply, assign(socket, :selected, selected)}
  end

  def handle_event("add-repository", %{"value" => value}, socket) when is_binary(value) do
    label = value |> String.trim() |> String.slice(0, 48)
    id = "custom:" <> String.downcase(label)

    if label != "" and not Enum.any?(socket.assigns.repositories, &(elem(&1, 0) == id)) do
      {:noreply,
       socket
       |> update(:repositories, &(&1 ++ [{id, label, "New"}]))
       |> update(:selected, &(&1 ++ [id]))}
    else
      {:noreply, socket}
    end
  end

  def handle_event("add-tag", %{"value" => value}, socket) when is_binary(value) do
    tag = value |> String.trim() |> String.downcase() |> String.slice(0, 32)

    if tag == "" do
      {:noreply, socket}
    else
      {:noreply,
       socket
       |> update(:tags, &Enum.take(Enum.uniq(&1 ++ [tag]), 8))
       |> update(:tag_version, &(&1 + 1))}
    end
  end

  def handle_event("remove-tag", %{"tag" => tag}, socket),
    do: {:noreply, update(socket, :tags, &List.delete(&1, tag))}

  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def handle_info({:runner_results, request, results}, %{assigns: %{request: request}} = socket),
    do: {:noreply, assign(socket, results: results, searching: false)}

  def handle_info({:runner_results, _, _}, socket), do: {:noreply, socket}

  defp find_runners(query) do
    terms = query |> String.downcase() |> String.split()

    Enum.filter(@runners, fn {_id, name, region} ->
      text = String.downcase(name <> " " <> region)
      Enum.all?(terms, &String.contains?(text, &1))
    end)
  end

  defp runner_options(results, nil), do: results

  defp runner_options(results, {id, name, _region}) do
    if Enum.any?(results, &(elem(&1, 0) == id)),
      do: results,
      else: results ++ [{id, name, "Current choice"}]
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <section class="jidoka-preview jidoka-stack" id="searchable-inputs">
      <UI.Layout.page_header
        title="Searchable inputs"
        description="Choose repositories and a runner, then attach review tags."
      />
      <UI.Layout.panel title="Repositories and tags">
        <div class="jidoka-stack">
          <UI.Controls.combobox
            id="searchable-repositories"
            name="repositories"
            label="Repositories"
            value={@selected}
            multiple
            creatable
            on_create="add-repository"
            on_change="select-repositories"
            description="Type a repository name. Press Enter to select or create it."
          >
            <:option :for={{id, label, group} <- @repositories} value={id} group={group}>
              {label}
            </:option>
          </UI.Controls.combobox>
          <p class="jidoka-field__help" role="status">{length(@selected)} selected</p>
          <div class="jidoka-field">
            <label for={"searchable-tags-#{@tag_version}-input"}>Review tags</label>
            <TagsInput.tags_input
              id={"searchable-tags-#{@tag_version}"}
              tags={@tags}
              on_add="add-tag"
              on_remove={
                JS.push("remove-tag") |> JS.focus(to: "#searchable-tags-#{@tag_version}-input")
              }
              placeholder="Type a tag, then press Enter"
              phx-mounted={
                if @tag_version > 0, do: JS.focus(to: "#searchable-tags-#{@tag_version}-input")
              }
            />
          </div>
        </div>
      </UI.Layout.panel>
      <UI.Layout.panel title="Find a runner">
        <div class="jidoka-stack">
          <form id="runner-search" phx-change="search-runners" phx-submit="search-runners">
            <UI.Field.input
              id="runner-query"
              name="runner_query"
              value={@query}
              label="Search runner directory"
              type="search"
              placeholder="Try north, then north Europe"
            />
          </form>
          <p id="runner-result-count" class="jidoka-field__help" role="status">
            <%= cond do %>
              <% @searching -> %>
                Searching for {@query}…
              <% @results == [] -> %>
                No matching runners.
              <% true -> %>
                {length(@results)} runners found.
            <% end %>
          </p>
          <div :if={@results != [] || @runner} class="jidoka-field">
            <label id="runner-picker-label" for="runner-picker-input">Runner</label>
            <Autocomplete.autocomplete
              id="runner-picker"
              name="runner"
              value={@runner && elem(@runner, 0)}
              data-on-change="select-runner"
              data-jidoka-label="runner-picker-label"
              input_class="jidoka-input"
              placeholder="Choose a runner"
              auto_highlight
            >
              <:option
                :for={{id, name, group} <- runner_options(@results, @runner)}
                value={id}
                label={name}
                group={group}
              >
                {name}
              </:option>
              <:empty>No matching runners.</:empty>
            </Autocomplete.autocomplete>
          </div>
          <p :if={@runner} id="runner-selection" class="jidoka-field__help">
            Selected runner: {elem(@runner, 1)}
          </p>
        </div>
      </UI.Layout.panel>
    </section>
    """
  end
end
