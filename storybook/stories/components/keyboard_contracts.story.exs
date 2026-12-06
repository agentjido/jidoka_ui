defmodule JidokaUIStorybook.KeyboardContractsStory do
  use PhoenixStorybook.Story, :page

  @source Path.expand("../../../docs/reference/keyboard-contracts.md", __DIR__)
  @external_resource @source

  def doc, do: "Keys, roles, and focus for each interactive component. Each row is one test."

  def render(assigns) do
    body =
      @source
      |> File.read!()
      |> String.replace(~r/\A---.*?---\n/s, "")
      |> String.replace(~r/\A\s*# [^\n]*\n/, "")
      |> MDEx.to_html!(extension: [table: true], render: [unsafe: false])

    assigns = assign(assigns, :body, Phoenix.HTML.raw(body))

    ~H"""
    <div class="jidoka-key-contract psb-prose">{@body}</div>
    """
  end
end
