defmodule Northline.Settings do
  @moduledoc false
  use Phoenix.Component

  alias Jidoka.UI
  alias Northline.{APIKeys, InferenceSettings, Screens}

  @sections [
    {"profile", "Profile"},
    {"workspace", "Workspace"},
    {"notifications", "Notifications"},
    {"appearance", "Appearance"},
    {"access", "Access"},
    {"inference", "Inference"}
  ]
  @timezones [
    {"Central", "America/Chicago"},
    {"Eastern", "America/New_York"},
    {"Pacific", "America/Los_Angeles"},
    {"UTC", "Etc/UTC"}
  ]
  @locales [
    {"English (US)", "en-US"},
    {"English (Canada)", "en-CA"},
    {"French (Canada)", "fr-CA"}
  ]
  @regions [{"United States", "us"}, {"Canada", "ca"}, {"United States and Canada", "us-ca"}]
  @notifications [
    {"orders", "Orders", "Shipping delays and fulfillment exceptions"},
    {"inventory", "Inventory", "Low stock and reorder thresholds"},
    {"support", "Support", "Urgent tickets and new replies"},
    {"runs", "Agent runs", "Completed reports and failed runs"}
  ]

  def defaults do
    %{
      "profile" => %{
        "name" => "Mara Ellis",
        "email" => "mara@example.test",
        "title" => "Operations director",
        "locale" => "en-US",
        "timezone" => "America/Chicago"
      },
      "workspace" => %{
        "name" => "Northline Equipment Co.",
        "region" => "us-ca",
        "timezone" => "America/Chicago"
      },
      "notifications" => %{
        "orders_app" => "true",
        "orders_email" => "false",
        "inventory_app" => "true",
        "inventory_email" => "true",
        "support_app" => "true",
        "support_email" => "false",
        "runs_app" => "true",
        "runs_email" => "true",
        "digest" => "true"
      }
    }
  end

  def draft(values, section, params), do: Map.take(params, Map.keys(Map.fetch!(values, section)))

  def validate("profile", params) do
    params = trim_fields(params, ~w(name email title))

    validate_fields(params,
      name: {String.length(params["name"]) in 1..80, "Enter a name with 1 to 80 characters."},
      email:
        {String.length(params["email"]) <= 120 &&
           Regex.match?(~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/, params["email"]),
         "Enter a valid email address."},
      title:
        {String.length(params["title"]) in 1..80, "Enter a job title with 1 to 80 characters."},
      locale: {valid_option?(@locales, params["locale"]), "Select a locale."},
      timezone: {valid_option?(@timezones, params["timezone"]), "Select a time zone."}
    )
  end

  def validate("workspace", params) do
    params = trim_fields(params, ["name"])

    validate_fields(params,
      name:
        {String.length(params["name"]) in 1..80,
         "Enter a workspace name with 1 to 80 characters."},
      region: {valid_option?(@regions, params["region"]), "Select an operating region."},
      timezone: {valid_option?(@timezones, params["timezone"]), "Select a time zone."}
    )
  end

  def validate("notifications", params) do
    keys = Map.keys(defaults()["notifications"])
    {:ok, Map.new(keys, &{&1, to_string(params[&1] == "true")})}
  end

  defp trim_fields(params, fields) do
    Enum.reduce(fields, params, &Map.update(&2, &1, "", fn value -> String.trim(value) end))
  end

  defp valid_option?(options, value), do: List.keymember?(options, value, 1)

  defp validate_fields(params, checks) do
    errors = for {field, {false, message}} <- checks, do: {field, {message, []}}
    if errors == [], do: {:ok, params}, else: {:error, errors}
  end

  def page(assigns) do
    assigns = assign(assigns, sections: @sections)

    ~H"""
    <div class="northline-advanced">
      <UI.Layout.page_header
        title="Settings"
        description="Manage your account, workspace preferences, and inference settings."
      />
      <div class="northline-settings-layout">
        <nav class="northline-settings-nav" aria-label="Settings sections">
          <UI.Navigation.link
            :for={{key, name} <- @sections}
            patch={"/settings/" <> key}
            variant="nav"
            current={@section == key}
          >
            {name}
          </UI.Navigation.link>
        </nav>
        <div class="northline-advanced-stack">
          <.pane {assigns} />
        </div>
      </div>
    </div>
    """
  end

  defp pane(%{section: "profile"} = assigns) do
    assigns =
      assign(assigns,
        form: settings_form(assigns, :profile),
        timezones: @timezones,
        locales: @locales
      )

    ~H"""
    <UI.Layout.panel title="Profile">
      <div class="northline-profile">
        <span class="avatar-link" aria-hidden="true">{Screens.initials(@values["profile"]["name"])}</span>
        <div>
          <strong>{@values["profile"]["name"]}</strong><p>Workspace owner</p>
        </div>
      </div>
      <.save_form :let={form} form={@form} section={@section} message={@message} label="Save profile">
        <div class="northline-form-grid">
          <UI.Field.input field={form[:name]} label="Full name" maxlength="80" />
          <UI.Field.input field={form[:email]} label="Email address" type="email" maxlength="120" />
          <UI.Field.input field={form[:title]} label="Job title" maxlength="80" />
          <UI.Field.input field={form[:locale]} label="Locale" type="select" options={@locales} />
          <UI.Field.input
            field={form[:timezone]}
            label="Time zone"
            type="select"
            options={@timezones}
          />
        </div>
      </.save_form>
    </UI.Layout.panel>
    """
  end

  defp pane(%{section: "workspace"} = assigns) do
    assigns =
      assign(assigns,
        form: settings_form(assigns, :workspace),
        timezones: @timezones,
        regions: @regions
      )

    ~H"""
    <UI.Layout.panel title="Workspace">
      <.save_form
        :let={form}
        form={@form}
        section={@section}
        message={@message}
        label="Save workspace"
      >
        <div class="northline-form-grid">
          <UI.Field.input field={form[:name]} label="Workspace name" maxlength="80" />
          <UI.Field.input
            field={form[:region]}
            label="Operating region"
            type="select"
            options={@regions}
          />
          <UI.Field.input
            field={form[:timezone]}
            label="Default time zone"
            type="select"
            options={@timezones}
          />
        </div>
      </.save_form>
    </UI.Layout.panel>
    <UI.Layout.panel title="Workspace details">
      <.facts facts={[
        {"Plan", "Operations Pro"},
        {"Owner", @values["profile"]["name"]},
        {"Team size", "#{@team_size} members"}
      ]} />
    </UI.Layout.panel>
    """
  end

  defp pane(%{section: "notifications"} = assigns) do
    assigns =
      assign(assigns,
        form: settings_form(assigns, :notifications),
        groups: @notifications
      )

    ~H"""
    <UI.Layout.panel title="Notifications">
      <p class="muted">Choose which alerts appear in the app or go to your email.</p>
      <.save_form
        :let={form}
        form={@form}
        section={@section}
        message={@message}
        label="Save notifications"
      >
        <fieldset :for={{key, title, description} <- @groups} class="northline-notification-group">
          <legend>{title}</legend>
          <p>{description}</p>
          <div class="northline-inline">
            <UI.Field.input field={form[key <> "_app"]} type="checkbox" label={"#{title} in app"} />
            <UI.Field.input field={form[key <> "_email"]} type="checkbox" label={"#{title} by email"} />
          </div>
        </fieldset>
        <UI.Field.input field={form[:digest]} label="Weekly activity digest" type="checkbox" />
      </.save_form>
    </UI.Layout.panel>
    """
  end

  defp pane(%{section: "appearance"} = assigns) do
    ~H"""
    <UI.Layout.panel title="Appearance">
      <.form
        :let={theme}
        for={to_form(@appearance, as: :appearance)}
        id="appearance-form"
        phx-change="appearance"
        class="admin-form"
      >
        <UI.Theme.mode_switch
          id="northline-mode"
          name={theme[:mode].name}
          value={@appearance["mode"]}
        />
        <div class="northline-form-grid">
          <UI.Field.input
            field={theme[:palette]}
            label="Palette"
            type="select"
            options={
              for name <- ~w(standard ocean forest amethyst ember rosewood),
                  do: {String.capitalize(name), name}
            }
          />
          <UI.Field.input
            field={theme[:density]}
            label="Density"
            type="select"
            options={[{"Default", "default"}, {"Compact", "compact"}]}
          />
        </div>
        <p class="muted" role="status">
          {String.capitalize(@appearance["mode"])} mode · {String.capitalize(@appearance["palette"])} palette · {String.capitalize(
            @appearance["density"]
          )} density
        </p>
      </.form>
    </UI.Layout.panel>
    <UI.Layout.panel title="Appearance preview">
      <div class="northline-appearance-rows">
        <div>
          <strong>Ridgeline 32L Pack</strong>
          <UI.Badge.badge tone="success">In stock</UI.Badge.badge>
        </div>
        <div>
          <strong>Trailhead Lantern</strong>
          <UI.Badge.badge tone="warning">Low stock</UI.Badge.badge>
        </div>
      </div>
      <UI.Navigation.link patch="/products" class="northline-panel-link">Open Products</UI.Navigation.link>
    </UI.Layout.panel>
    """
  end

  defp pane(%{section: "access"} = assigns) do
    ~H"""
    <UI.Layout.panel title="Access">
      <.facts facts={[
        {"Account", @values["profile"]["email"]},
        {"Role", "Workspace owner"},
        {"Sign-in method", "Company single sign-on"},
        {"Permissions", "Manage members, billing, and workspace settings"}
      ]} />
      <UI.Navigation.link patch="/team" class="northline-panel-link">View team members</UI.Navigation.link>
    </UI.Layout.panel>
    <APIKeys.pane keys={@api_keys} draft={@api_key_draft} errors={@api_key_errors} />
    <UI.Layout.panel title="Recent sessions">
      <ul class="northline-detail-list">
        <li><strong>Chrome on macOS</strong><span>Chicago, IL · Current session</span></li>
        <li>
          <strong>Safari on iPhone</strong><span>Madison, WI · Nov 26, 2026 at 4:21 PM CT</span>
        </li>
        <li>
          <strong>Chrome on Windows</strong><span>Denver, CO · Nov 24, 2026 at 9:05 AM CT</span>
        </li>
      </ul>
    </UI.Layout.panel>
    """
  end

  defp pane(%{section: "inference"} = assigns) do
    ~H"""
    <InferenceSettings.pane state={@inference} />
    """
  end

  defp pane(assigns) do
    ~H"""
    <UI.Layout.panel title="Settings section unavailable">
      <UI.Navigation.link patch="/settings/profile">Open Profile</UI.Navigation.link>
    </UI.Layout.panel>
    """
  end

  defp settings_form(assigns, name) do
    values = Map.get(assigns.drafts, assigns.section, assigns.values[assigns.section])
    errors = Map.get(assigns.errors, assigns.section, [])
    to_form(values, as: name, errors: errors, action: :validate)
  end

  attr :form, Phoenix.HTML.Form, required: true
  attr :section, :string, required: true
  attr :label, :string, required: true
  attr :message, :string, default: nil
  slot :inner_block, required: true

  defp save_form(assigns) do
    ~H"""
    <.form
      for={@form}
      id={@section <> "-form"}
      phx-change="draft-setting"
      phx-submit="save-setting"
      class="admin-form"
      novalidate
    >
      {render_slot(@inner_block, @form)}
      <div class="northline-inline northline-form-actions">
        <UI.Button.button type="submit">{@label}</UI.Button.button>
        <p :if={@message} class="northline-save-result" role="status">{@message}</p>
      </div>
    </.form>
    """
  end

  attr :facts, :list, required: true

  def facts(assigns) do
    ~H"""
    <dl class="northline-facts">
      <div :for={{label, value} <- @facts}>
        <dt>{label}</dt><dd>{value}</dd>
      </div>
    </dl>
    """
  end
end
