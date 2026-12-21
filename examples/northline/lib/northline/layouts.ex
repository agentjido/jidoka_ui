defmodule Northline.Layouts do
  use Phoenix.Component

  def root(assigns) do
    assigns = Map.put_new(assigns, :interactive?, true)

    ~H"""
    <!DOCTYPE html>
    <html lang="en">
      <head>
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <meta :if={@interactive?} name="csrf-token" content={Plug.CSRFProtection.get_csrf_token()} />
        <title>{assigns[:page_title] || "Overview"} · Northline</title>
        <link rel="stylesheet" href="/ui/jidoka_ui.css" />
        <link rel="stylesheet" href="/assets/app.css" />
        <link rel="stylesheet" href="/assets/advanced.css" />
        <script :if={@interactive?} type="module" src="/assets/app.js">
        </script>
      </head>
      <body>
        {@inner_content}
      </body>
    </html>
    """
  end
end
