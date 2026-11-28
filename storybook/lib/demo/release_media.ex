defmodule JidokaUIStorybook.Demo.ReleaseMedia do
  @moduledoc false
  use Phoenix.Component

  alias Jidoka.UI

  attr(:stage, :string, default: "before", values: ~w(before dialog after))
  attr(:alt, :string, required: true)
  attr(:fallback?, :boolean, default: false)

  def screenshot(assigns) do
    ~H"""
    <img
      :if={!@fallback?}
      src={"/preview/release-review-#{@stage}.png"}
      alt={@alt}
      width="928"
      height="854"
    />
    <div :if={@fallback?} class="jidoka-preview">
      <p>Image unavailable. Open the review to see the sample evidence.</p>
      <UI.Navigation.link href="/storybook/templates/agent_run_review">Open the review</UI.Navigation.link>
    </div>
    """
  end

  attr(:id, :string, required: true)

  def review_video(assigns) do
    ~H"""
    <UI.Marketing.media_frame caption="A release review from the ready state to a recorded approval.">
      <video
        id={@id}
        aria-label="Release review walkthrough"
        controls
        playsinline
        preload="metadata"
        poster="/preview/release-review-before.png"
      >
        <source src="/preview/release-review.mp4" type="video/mp4" />
        <track kind="captions" src="/preview/release-review.vtt" srclang="en" label="English" default />
        <a href="/preview/release-review.mp4">Open the review video</a>
      </video>
    </UI.Marketing.media_frame>
    """
  end
end
