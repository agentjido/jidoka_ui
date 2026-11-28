defmodule JidokaUIStorybook.StartHereStory do
  use PhoenixStorybook.Story, :page

  alias Jidoka.UI

  def doc, do: "Find an example to start a Phoenix LiveView workbench."

  def render(assigns) do
    ~H"""
    <div class="jidoka-catalog-guide">
      <UI.Navigation.link patch={"/storybook/component_review?theme=#{@theme}"}>Review all components</UI.Navigation.link>
      <dl>
        <div>
          <dt>Review a case</dt>
          <dd>
            Filter and select cases, inspect their evidence, and review the effect of a decision.
            <div class="jidoka-actions">
              <UI.Navigation.link patch={"/storybook/templates/browse_and_inspect?theme=#{@theme}"}>Browse and inspect</UI.Navigation.link>
              <UI.Navigation.link patch={"/storybook/templates/cases_workbench?theme=#{@theme}"}>Cases workbench</UI.Navigation.link>
              <UI.Navigation.link patch={"/storybook/templates/agent_run_review?theme=#{@theme}"}>Agent run review</UI.Navigation.link>
            </div>
          </dd>
        </div>
        <div>
          <dt>Build an agent chat</dt>
          <dd>
            Operations room shows evidence and permissions in a conversation.
            Advanced chat shows prompt shortcuts, voice controls, and a handoff brief.
            <div class="jidoka-actions">
              <UI.Navigation.link patch={"/storybook/templates/operations_room?theme=#{@theme}"}>Operations room</UI.Navigation.link>
              <UI.Navigation.link patch={"/storybook/templates/advanced_chat?theme=#{@theme}"}>Advanced chat</UI.Navigation.link>
              <UI.Navigation.link patch={"/storybook/components/chat/composer?theme=#{@theme}"}>Chat composer</UI.Navigation.link>
            </div>
          </dd>
        </div>
        <div>
          <dt>Set up a form</dt>
          <dd>
            Use switches and searchable fields, keep form values when validation fails,
            and link each error to its field.
            <div class="jidoka-actions">
              <UI.Navigation.link patch={"/storybook/templates/inference?theme=#{@theme}"}>Inference settings</UI.Navigation.link>
              <UI.Navigation.link patch={"/storybook/templates/settings_controls?theme=#{@theme}"}>Settings controls</UI.Navigation.link>
            </div>
          </dd>
        </div>
        <div>
          <dt>Build account access</dt>
          <dd>
            Preview sign-in, registration, and account recovery forms.
            <div class="jidoka-actions">
              <UI.Navigation.link patch={"/storybook/templates/authentication?theme=#{@theme}"}>Authentication</UI.Navigation.link>
            </div>
          </dd>
        </div>
      </dl>
      <UI.Navigation.link patch={"/storybook/components/chelekom/tabs?theme=#{@theme}"}>Chelekom components</UI.Navigation.link>
      <UI.Navigation.link patch={"/storybook/templates/appearance?theme=#{@theme}"}>Compare palettes and density</UI.Navigation.link>
      <UI.Navigation.link patch={"/storybook/templates/marketing?theme=#{@theme}"}>Marketing landing page</UI.Navigation.link>
      <UI.Navigation.link patch={"/storybook/templates/release_journal?theme=#{@theme}"}>Release journal</UI.Navigation.link>
    </div>
    """
  end
end
