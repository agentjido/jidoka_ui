defmodule Northline.ErrorHTML do
  def render("404.html", _assigns), do: Northline.ServiceNotice.document(:not_found, nil)
  def render("500.html", _assigns), do: Northline.ServiceNotice.document(:server_error, nil)

  def render(template, _assigns) do
    Phoenix.Controller.status_message_from_template(template)
  end
end
