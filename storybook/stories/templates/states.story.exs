defmodule JidokaUIStorybook.StatesStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Evidence warnings, an empty queue, and progress states."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-stack">
      <UI.Feedback.alert id="sample-warning" tone="warning" title="Evidence is incomplete" dismissible>
        Refresh the repository snapshot before using it for a decision.
      </UI.Feedback.alert>
      <UI.Feedback.empty_state
        title="No cases match"
        description="Change the filters to see more cases."
      >
        <:actions>
          <UI.Navigation.link href="/storybook/templates/declarative_table" variant="secondary">View cases</UI.Navigation.link>
        </:actions>
      </UI.Feedback.empty_state>
      <UI.Layout.panel id="sample-progress" title="Background work">
        <div class="jidoka-stack">
          <UI.Feedback.progress
            id="collect-progress"
            label="Collecting evidence"
            value={8}
            max={12}
            value_text="8 of 12 repositories"
          />
          <UI.Feedback.progress id="refresh-progress" label="Refreshing activity" />
        </div>
      </UI.Layout.panel>
      <UI.Navigation.nav label="Location" variant="breadcrumbs">
        <:item>
          <UI.Navigation.link href="/storybook/templates/review_console">Review</UI.Navigation.link>
        </:item>
        <:item>
          <UI.Navigation.link href="/storybook/templates/declarative_table">Cases</UI.Navigation.link>
        </:item>
        <:item>Activity</:item>
      </UI.Navigation.nav>
      <UI.Navigation.nav label="Case views" variant="tabs">
        <:item>
          <UI.Navigation.link href="/storybook/templates/states" variant="nav" current>Activity</UI.Navigation.link>
        </:item>
        <:item>
          <UI.Navigation.link href="/storybook/templates/declarative_table" variant="nav">Results</UI.Navigation.link>
        </:item>
      </UI.Navigation.nav>
      <UI.Navigation.nav label="More examples" variant="pagination">
        <:item>
          <UI.Navigation.link href="/storybook/templates/forms" variant="secondary">Previous</UI.Navigation.link>
        </:item>
        <:item>
          <UI.Navigation.link href="/storybook/templates/declarative_table" variant="secondary">Next</UI.Navigation.link>
        </:item>
      </UI.Navigation.nav>
    </div>
    """
  end
end
