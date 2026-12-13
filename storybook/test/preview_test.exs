defmodule JidokaUIStorybook.PreviewTest do
  use ExUnit.Case, async: true

  alias JidokaUIStorybook.{Catalog, ComponentRegistry}
  alias PhoenixStorybook.Rendering.{ComponentRenderer, RenderingContext}

  # These are component renders. Browser interaction checks are separate.
  test "every registry target renders and each direct story names the right function" do
    for {path, rows} <- Enum.group_by(ComponentRegistry.entries(), & &1.path) do
      assert {:ok, story} = Catalog.load_story(String.trim_leading(path, "/"))

      case story.storybook_type() do
        :component ->
          info = Function.info(Function.capture(story, :function, 0).())
          assert [entry] = rows
          assert "Jidoka.UI." <> entry.name == "#{inspect(info[:module])}.#{info[:name]}"

          variations =
            Enum.flat_map(
              Function.capture(story, :variations, 0).(),
              &Map.get(&1, :variations, [&1])
            )

          assert variations != []

          for variation <- variations do
            html =
              Catalog
              |> RenderingContext.build(story, variation, %{}, format: false)
              |> ComponentRenderer.render()
              |> Phoenix.LiveViewTest.rendered_to_string()

            assert String.trim(html) != "", "#{path} / #{variation.id}"
          end

        :example ->
          socket = preview_socket()

          assigns =
            if function_exported?(story, :mount, 3),
              do: elem(Function.capture(story, :mount, 3).(%{}, %{}, socket), 1).assigns,
              else: socket.assigns

          assert String.trim(
                   Phoenix.LiveViewTest.rendered_to_string(
                     Function.capture(story, :render, 1).(assigns)
                   )
                 ) != "",
                 path
      end
    end
  end

  test "example controls update their own rendered state" do
    for {path, event, params, before_text, after_text} <- [
          {"blocks/components/code_view", "set_wrap", %{"wrap" => "true"},
           ~s(phx-value-wrap="true"), ~s(phx-value-wrap="false")},
          {"components/review/release_review", "follow", %{"following" => "false"},
           "Pause following", "Resume following"},
          {"blocks/components/badge_variants", "remove_label", %{"value" => "prod"}, "env: prod",
           "Remove eval"}
        ] do
      assert {:ok, story} = Catalog.load_story(path)
      assert {:ok, socket} = Function.capture(story, :mount, 3).(%{}, %{}, preview_socket())

      assert Phoenix.LiveViewTest.rendered_to_string(
               Function.capture(story, :render, 1).(socket.assigns)
             ) =~ before_text

      assert {:noreply, socket} =
               Function.capture(story, :handle_event, 3).(event, params, socket)

      html =
        Phoenix.LiveViewTest.rendered_to_string(
          Function.capture(story, :render, 1).(socket.assigns)
        )

      refute html =~ before_text
      assert html =~ after_text
    end
  end

  defp preview_socket do
    %Phoenix.LiveView.Socket{
      assigns: %{__changed__: %{}, flash: %{}, theme: "standard"},
      private: %{live_temp: %{}, lifecycle: %Phoenix.LiveView.Lifecycle{}}
    }
  end
end
