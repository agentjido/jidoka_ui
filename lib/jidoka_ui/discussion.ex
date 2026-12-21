defmodule Jidoka.UI.Discussion do
  @moduledoc "Discussion lists with host-owned replies, votes, and moderation."
  use Phoenix.Component

  alias Jidoka.UI.Content

  @doc """
  Renders comments in reading order, with nested replies. Supply maps with
  `id`, `author`, and `body`, plus optional `at` and `replies` fields. IDs
  must be unique in each thread. The actions slot receives the comment map.
  """
  attr(:id, :string, required: true)
  attr(:title, :string, default: "Discussion")
  attr(:comments, :list, required: true)
  attr(:surface, :string, values: ~w(plain well), default: "plain")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:actions)
  slot(:reply)

  @spec thread(map()) :: Phoenix.LiveView.Rendered.t()
  def thread(assigns) do
    ~H"""
    <section
      id={@id}
      aria-labelledby={@id <> "-title"}
      class={["jidoka-discussion jidoka-stack", @class]}
      data-surface={@surface}
      {@rest}
    >
      <h2 id={@id <> "-title"}>{@title}</h2>
      <.comments id={@id} comments={@comments} actions={@actions} />
      {render_slot(@reply)}
    </section>
    """
  end

  attr(:id, :string, required: true)
  attr(:comments, :list, required: true)
  attr(:actions, :list, required: true)

  defp comments(assigns) do
    ~H"""
    <ul :if={@comments != []} class="jidoka-discussion__comments" role="list">
      <li :for={comment <- @comments} id={@id <> "-comment-#{comment.id}"}>
        <article aria-labelledby={@id <> "-author-#{comment.id}"}>
          <div class="jidoka-discussion__identity">
            <strong id={@id <> "-author-#{comment.id}"}>{comment.author}</strong>
            <Content.local_time
              :if={comment[:at]}
              id={@id <> "-time-#{comment.id}"}
              value={comment.at}
              class="jidoka-operator-meta"
            />
          </div>
          <p>{comment.body}</p>
          <div :if={@actions != []} class="jidoka-actions">{render_slot(@actions, comment)}</div>
        </article>
        <.comments id={@id} comments={Map.get(comment, :replies, [])} actions={@actions} />
      </li>
    </ul>
    """
  end
end
