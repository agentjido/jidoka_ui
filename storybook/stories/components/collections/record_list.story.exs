defmodule JidokaUIStorybook.RecordListStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Data.record_list/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :two_records,
        slots: [
          "<Jidoka.UI.Data.record_row><:title>Package audit</:title><:meta>09:12</:meta></Jidoka.UI.Data.record_row>",
          "<Jidoka.UI.Data.record_row><:title>Dependency scan</:title><:meta>08:27</:meta></Jidoka.UI.Data.record_row>"
        ]
      }
    ]
  end
end
