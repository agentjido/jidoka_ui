defmodule Jidoka.UI.Recipes.SmallChatRoom do
  @moduledoc "A shared conversation with history and a host-owned message draft."
  import Jidoka.UI.Recipe

  block :small_chat_room do
    stack do
      heading("Discussion")
      chat_transcript(:messages)
      chat_composer(:draft)
    end
  end
end
