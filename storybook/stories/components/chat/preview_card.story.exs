defmodule JidokaUIStorybook.ChatPreviewCardStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.preview_card/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :file,
        attributes: %{title: "release-notes.md", detail: "Markdown · 14 KB"}
      },
      %Variation{
        id: :image,
        attributes: %{
          title: "mailbox-replay-flow.png",
          detail: "PNG · 640 × 280",
          image: "/preview/mailbox-replay-flow.png",
          kind: "image"
        }
      },
      %Variation{
        id: :link,
        attributes: %{
          title: "Evidence thread",
          kind: "link",
          detail: "Review the scan output",
          href: "/storybook/templates/evidence_content"
        }
      }
    ]
  end
end
