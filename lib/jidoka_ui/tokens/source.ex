defmodule Jidoka.UI.Tokens.Source do
  @moduledoc """
  The design token source and its generated outputs.

  `priv/tokens/source.json` is the one source of truth for the base tokens.
  `mix jidoka_ui.tokens` writes three files from it:

    * `priv/static/jidoka_ui/tokens.css`, the CSS custom properties
    * `priv/static/jidoka_ui/tokens.json`, literal values for each palette and mode
    * `docs/reference/design-tokens.html`, the design system token page

  The first palette supplies the CSS and Theme.scope defaults. Standard
  remains the fallback for color roles shared by several presets.
  The source has two token lists. `color` entries give a literal light and dark
  value for each palette, or an `expr` that the generator evaluates for
  each palette. `tokens` entries are other values, such as sizes, motion,
  and masks, written as they are.
  """

  alias Jidoka.UI.Tokens.{Color, Stylesheet}

  @source "priv/tokens/source.json"
  @css "priv/static/jidoka_ui/tokens.css"
  @json "priv/static/jidoka_ui/tokens.json"
  @html "docs/reference/design-tokens.html"

  def paths(root \\ File.cwd!()),
    do: %{
      source: Path.join(root, @source),
      css: Path.join(root, @css),
      json: Path.join(root, @json),
      html: Path.join(root, @html)
    }

  @doc "Loads the source file."
  def load(path \\ default_source()), do: path |> File.read!() |> Jason.decode!()

  defp default_source do
    local = paths().source
    if File.exists?(local), do: local, else: Application.app_dir(:jidoka_ui, @source)
  end

  @doc "Builds a source from token blocks in a stylesheet text."
  def bootstrap(css) do
    tokens = Stylesheet.tokens(css)

    base_rules =
      for {selector, body} <- Stylesheet.rules(css),
          Stylesheet.classify(selector) == :base,
          do: body

    ordered =
      base_rules
      |> Enum.flat_map(&Stylesheet.declarations/1)
      |> Enum.map(&elem(&1, 0))
      |> Enum.concat(tokens |> Map.values() |> Enum.flat_map(&Map.keys/1) |> Enum.sort())
      |> Enum.uniq()

    {colors, others} = Enum.split_with(ordered, &color?(tokens, &1))
    base = Map.fetch!(tokens, "standard")

    %{
      "version" => 1,
      "palettes" => Stylesheet.palettes(),
      "color" => Enum.map(colors, &color_entry(tokens, &1)),
      "tokens" =>
        for name <- others, Map.has_key?(base, name) do
          %{"name" => name, "group" => group(name), "value" => base[name]}
        end
    }
  end

  defp color?(tokens, name) do
    Enum.all?(Stylesheet.palettes(), fn palette ->
      Map.has_key?(tokens[palette], name) and
        match?({:ok, _}, safe_resolve(tokens, palette, name))
    end)
  end

  defp safe_resolve(tokens, palette, name) do
    {:ok, Stylesheet.resolve(tokens, palette, name, :light)}
  rescue
    _ -> :error
  end

  defp color_entry(tokens, name) do
    values =
      Map.new(Stylesheet.palettes(), fn palette ->
        {palette,
         %{
           "light" => tokens |> Stylesheet.resolve(palette, name, :light) |> Color.to_hex(),
           "dark" => tokens |> Stylesheet.resolve(palette, name, :dark) |> Color.to_hex()
         }}
      end)

    %{"name" => name, "group" => group(name), "values" => values}
  end

  @doc "The documentation group for a token name."
  def group("--jidoka-" <> rest) do
    cond do
      String.starts_with?(rest, ["shape-"]) ->
        "status shape"

      String.starts_with?(rest, ["icon-"]) ->
        "icon"

      String.starts_with?(rest, ["elevation-", "shadow"]) ->
        "elevation"

      String.starts_with?(rest, ["type-", "font", "mono"]) ->
        "type"

      String.starts_with?(rest, ["space", "panel-padding", "cell-padding", "shell-"]) ->
        "space"

      String.starts_with?(rest, ["duration-", "ease-", "motion-"]) ->
        "motion"

      String.starts_with?(rest, ["size-", "control-height", "touch-target", "tag-height"]) ->
        "size"

      String.starts_with?(rest, ["focus-"]) ->
        "focus"

      String.starts_with?(rest, ["bp-", "container-"]) ->
        "layout"

      String.starts_with?(rest, ["surface-"]) ->
        "surface"

      String.starts_with?(rest, ["data-"]) ->
        "data visualization"

      String.starts_with?(rest, ["object-"]) ->
        "object"

      String.starts_with?(rest, ["info", "success", "warning", "danger"]) ->
        "status"

      String.starts_with?(rest, ["radius", "surface-radius", "rule"]) ->
        "shape"

      true ->
        "color"
    end
  end

  @doc "Resolves every color for every palette and mode. Returns `%{palette => %{mode => %{name => value}}}`."
  def resolve(source) do
    palettes = source["palettes"]

    Map.new(palettes, fn palette ->
      {palette,
       Map.new(~w(light dark), fn mode ->
         {mode, resolve_mode(source, palette, String.to_atom(mode))}
       end)}
    end)
  end

  defp resolve_mode(source, palette, mode) do
    Enum.reduce(source["color"], %{}, fn entry, acc ->
      value =
        case entry do
          %{"values" => values} ->
            values |> Map.get(palette, values["standard"]) |> Map.fetch!(Atom.to_string(mode))

          %{"expr" => expr} ->
            exprs = Map.get(entry, "palettes", %{})
            expr = Map.get(exprs, palette, expr)
            {:ok, color} = expr |> Stylesheet.substitute(acc) |> Color.eval(mode)
            Color.to_hex(color)
        end

      Map.put(acc, entry["name"], value)
    end)
  end

  @doc "Writes the CSS custom properties."
  def to_css(source) do
    resolved = resolve(source)
    [default | alternatives] = source["palettes"]
    defaults = Map.fetch!(resolved, default)
    names = Enum.map(source["color"], & &1["name"])

    base =
      Enum.map(names, &decl(&1, defaults)) ++
        Enum.map(source["tokens"], &"  #{&1["name"]}: #{&1["value"]};")

    palettes =
      for palette <- alternatives do
        values = resolved[palette]

        diff =
          for name <- names, pair(values, name) != pair(defaults, name), do: decl(name, values)

        ":root.jidoka-palette-#{palette}, .jidoka-ui[data-jidoka-palette=\"#{palette}\"] {\n" <>
          Enum.join(diff, "\n") <> "\n}\n"
      end

    """
    /* Generated by `mix jidoka_ui.tokens` from priv/tokens/source.json. Do not edit. */
    /* Color tokens can also skin the host application outside component scopes. */
    :where(:root), .jidoka-ui {
    #{Enum.join(base, "\n")}
    }

    #{Enum.join(palettes, "\n")}\
    """
  end

  defp pair(values, name), do: {values["light"][name], values["dark"][name]}

  defp decl(name, values) do
    case pair(values, name) do
      {same, same} -> "  #{name}: #{same};"
      {light, dark} -> "  #{name}: light-dark(#{light}, #{dark});"
    end
  end

  @doc "Writes literal values for agents, design tools, and the token page."
  def to_json(source) do
    %{
      "generated_from" => @source,
      "palettes" => resolve(source),
      "tokens" => Map.new(source["tokens"], &{&1["name"], &1["value"]}),
      "groups" =>
        (source["color"] ++ source["tokens"])
        |> Enum.group_by(& &1["group"], & &1["name"])
    }
    |> Jason.encode!(pretty: true)
    |> Kernel.<>("\n")
  end

  @doc "Writes the design system token page."
  def to_html(source) do
    resolved = resolve(source)

    rows =
      for entry <- source["color"] do
        cells =
          for palette <- source["palettes"], mode <- ~w(light dark) do
            value = resolved[palette][mode][entry["name"]]
            ~s(<td><span class="sw" style="background:#{value}"></span><code>#{value}</code></td>)
          end

        "<tr><th scope=\"row\"><code>#{entry["name"]}</code><br><small>#{entry["group"]}</small></th>#{Enum.join(cells)}</tr>"
      end

    heads =
      for palette <- source["palettes"],
          mode <- ~w(light dark),
          do: "<th scope=\"col\">#{palette}<br><small>#{mode}</small></th>"

    others =
      for entry <- source["tokens"], entry["group"] not in ["status shape", "icon"] do
        "<tr><th scope=\"row\"><code>#{entry["name"]}</code></th><td>#{entry["group"]}</td><td><code>#{html_escape(entry["value"])}</code></td></tr>"
      end

    """
    <!DOCTYPE html>
    <html lang="en">
    <head>
    <meta charset="utf-8">
    <title>Jidoka UI design tokens</title>
    <style>
    body{font:14px/1.5 Inter,system-ui,sans-serif;margin:2rem;color:#242930}
    table{border-collapse:collapse;font-size:12px}th,td{border:1px solid #cfd5da;padding:4px 6px;text-align:start;vertical-align:top}
    .sw{display:inline-block;width:14px;height:14px;border:1px solid #515a63;margin-inline-end:4px;vertical-align:middle}
    .wrap{overflow-x:auto}
    </style>
    </head>
    <body>
    <h1>Jidoka UI design tokens</h1>
    <p>Generated by <code>mix jidoka_ui.tokens</code> from <code>priv/tokens/source.json</code>. Do not edit.</p>
    <h2>Color tokens for each palette and mode</h2>
    <div class="wrap"><table><thead><tr><th scope="col">Token</th>#{Enum.join(heads)}</tr></thead>
    <tbody>#{Enum.join(rows, "\n")}</tbody></table></div>
    <h2>Other tokens</h2>
    <table><thead><tr><th scope="col">Token</th><th scope="col">Group</th><th scope="col">Value</th></tr></thead>
    <tbody>#{Enum.join(others, "\n")}</tbody></table>
    </body>
    </html>
    """
  end

  defp html_escape(text),
    do:
      text
      |> String.replace("&", "&amp;")
      |> String.replace("<", "&lt;")
      |> String.replace(">", "&gt;")

  @doc "Returns `{path, content}` for each output."
  def outputs(source, root \\ File.cwd!()) do
    p = paths(root)
    [{p.css, to_css(source)}, {p.json, to_json(source)}, {p.html, to_html(source)}]
  end
end
