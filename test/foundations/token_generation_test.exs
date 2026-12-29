defmodule Jidoka.UI.TokenGenerationTest do
  # File.cd!/2 changes the working directory of the whole VM.
  use ExUnit.Case, async: false
  import ExUnit.CaptureIO

  alias Jidoka.UI.Tokens.Source
  alias Mix.Tasks.JidokaUi.Tokens

  @tag :tmp_dir
  test "the token task rebuilds stale files from the local source", %{tmp_dir: dir} do
    on_exit(fn -> File.rm_rf!(dir) end)
    paths = Source.paths(dir)

    File.cd!(dir, fn ->
      File.mkdir_p!("priv/static")

      File.write!("priv/static/jidoka_ui.css", """
      :where(:root), .jidoka-ui {
        --jidoka-text: light-dark(#111111, #eeeeee);
        --jidoka-space: 1rem;
      }
      """)

      capture_io(fn ->
        Tokens.run(["--bootstrap"])
        Tokens.run([])
      end)

      json = paths.json |> File.read!() |> Jason.decode!()
      assert json["tokens"]["--jidoka-space"] == "1rem"
      assert json["palettes"]["standard"]["dark"]["--jidoka-text"] == "#eeeeee"
      assert File.read!(paths.html) =~ "--jidoka-space"
      original = File.read!(paths.css)
      assert original =~ "--jidoka-text"
      File.write!(paths.css, "stale")

      assert capture_io(:stderr, fn ->
               assert catch_exit(Tokens.run(["--check"])) == {:shutdown, 1}
             end) =~ "tokens.css"

      assert File.read!(paths.css) == "stale"
      capture_io(fn -> Tokens.run([]) end)
      assert File.read!(paths.css) == original
      assert capture_io(fn -> Tokens.run(["--check"]) end) =~ "current"
    end)
  end
end
