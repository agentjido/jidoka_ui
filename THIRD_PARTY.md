# Third-party source

The source in `lib/jidoka_ui_web/components/` comes from Mishka Chelekom
v0.0.10. The generator emits headless components and the styled badge and icon.
`scripts/generate` lists the generated modules. It also copies the upstream
JavaScript hooks into `priv/static/jidoka_ui/chelekom/` and scopes the upstream
functional CSS in `priv/static/jidoka_ui/chelekom.css`. The generator records
the package's local markup and dialog hook patches. Jidoka UI provides the
public wrappers, theme, and additional hook adaptations.

Petal's public catalog informed component coverage. The implementation uses
Chelekom-generated source and original Jidoka UI code.

See the [upstream source] and the [Apache 2.0 license](LICENSE-CHELEKOM).

[upstream source]: https://github.com/mishka-group/mishka_chelekom/tree/649a962d15d9de0ebabef4b02f8dceec0367d09f/priv
