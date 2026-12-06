defmodule JidokaUIStorybook.BlockRecipesStory do
  use PhoenixStorybook.Story, :page

  alias JidokaUIStorybook.Recipe

  def doc,
    do: "Copy a block: see it live, take its source, and write the host events it sends."

  def render(assigns) do
    assigns =
      assign(assigns, :recipes, Enum.map(Recipe.paths() -- ["blocks/recipes"], &Recipe.build/1))

    ~H"""
    <div class="jidoka-recipes">
      <nav class="jidoka-recipes__index" aria-label="Block recipes">
        <a :for={recipe <- @recipes} href={"#recipe-" <> recipe.id}>{recipe.name}</a>
      </nav>
      <Recipe.recipe :for={recipe <- @recipes} recipe={recipe} theme={@theme} />
    </div>
    """
  end
end
