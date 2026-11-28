defmodule JidokaUIStorybook.RecordIdentityStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Data.record_identity/1
  def render_source, do: :function
  def template, do: ~s(<div style="max-inline-size: 18rem"><.psb-variation /></div>)

  def variations do
    [
      %Variation{
        id: :plain,
        slots: ["<:title>Verify the release</:title>", "<:meta>example/runner · Current</:meta>"]
      },
      %Variation{
        id: :with_trailing_control,
        slots: [
          ~s(<:title><Jidoka.UI.Navigation.link href="#record-identity">Check the default-branch test results for the release</Jidoka.UI.Navigation.link></:title>),
          "<:meta>example/tooling · Stale</:meta>",
          ~s(<:actions><Jidoka.UI.Button.button variant="quiet" type="button">Refresh</Jidoka.UI.Button.button></:actions>)
        ]
      }
    ]
  end
end
