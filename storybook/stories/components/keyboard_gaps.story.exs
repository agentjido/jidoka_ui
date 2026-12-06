defmodule JidokaUIStorybook.KeyboardGapsStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.{ContextMenu, Dialog, RadioGroup, Slider, Splitter, Tabs}

  def doc,
    do:
      ~s|Fixtures for the six R9 known gaps. Run `await JidokaContracts.run("r9-gaps")` in this page.|

  @impl Phoenix.LiveView
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-ui" style="display: grid; gap: 1.5rem; padding: 1rem;">
      <ContextMenu.context_menu id="gap-menu" class="jidoka-context-menu">
        <:trigger>
          <div tabindex="0" style="padding: 1rem; border: 1px dashed;">Shift+F10 here</div>
        </:trigger>
        <:item>First</:item>
        <:item>Second</:item>
        <:item>Last</:item>
      </ContextMenu.context_menu>

      <Dialog.dialog id="gap-outer" trigger_class="jidoka-button">
        <:trigger>Open outer</:trigger>
        <:title>Outer</:title>
        <Dialog.dialog id="gap-inner" trigger_class="jidoka-button">
          <:trigger>Open inner</:trigger>
          <:title>Inner</:title>
          <p>Escape closes only this dialog.</p>
        </Dialog.dialog>
      </Dialog.dialog>

      <Jidoka.UI.Overlay.sheet id="gap-sheet">
        <:trigger>Open sheet</:trigger>
        <:title>Sheet</:title>
        <Dialog.dialog id="gap-sheet-dialog" trigger_class="jidoka-button">
          <:trigger>Open dialog over the sheet</:trigger>
          <:title>Dialog over a sheet</:title>
          <p>Escape closes only this dialog. The sheet stays open.</p>
        </Dialog.dialog>
      </Jidoka.UI.Overlay.sheet>

      <Splitter.splitter id="gap-splitter" default_size={0} min={0} max={100} label="Zero split">
        <:first>A</:first>
        <:second>B</:second>
      </Splitter.splitter>

      <Slider.slider id="gap-slider" values={[40, 50]} thumb_collision="swap" label="Swap range" />

      <div dir="rtl" style="display: grid; gap: 1rem;">
        <Tabs.tabs id="gap-tabs-rtl">
          <:tab value="one">One</:tab>
          <:tab value="two">Two</:tab>
          <:tab value="three">Three</:tab>
          <:panel value="one">1</:panel>
          <:panel value="two">2</:panel>
          <:panel value="three">3</:panel>
        </Tabs.tabs>
        <RadioGroup.radio_group id="gap-radio-rtl" value="a">
          <:option value="a">A</:option>
          <:option value="b">B</:option>
          <:option value="c">C</:option>
        </RadioGroup.radio_group>
      </div>

      <UI.Collection.reorder_list id="gap-reorder" label="Steps" on_move="move" on_drop="drop">
        <:item id="a" label="Alpha" />
        <:item id="b" label="Beta" />
      </UI.Collection.reorder_list>
    </div>
    """
  end
end
