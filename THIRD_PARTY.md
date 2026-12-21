# Third-party source

The source in `lib/jidoka_ui_web/components/` comes from Mishka Chelekom
v0.0.10. The generator emits headless components and the styled badge and icon.
`scripts/generate` lists the generated modules. It also copies the upstream
JavaScript hooks into `priv/static/jidoka_ui/chelekom/` and scopes the upstream
functional CSS in `priv/static/jidoka_ui/chelekom.css`. The generator records
the package's local markup, chart and dialog hook patches. Jidoka UI provides the
public wrappers, theme, and additional hook adaptations.

Petal's public catalog informed component coverage. The implementation uses
Chelekom-generated source and original Jidoka UI code.

See the [upstream source] and the [Apache 2.0 license](LICENSE-CHELEKOM).

[upstream source]: https://github.com/mishka-group/mishka_chelekom/tree/649a962d15d9de0ebabef4b02f8dceec0367d09f/priv

## Jido UI

The programmable API in `lib/jidoka_ui.ex`, the surface and authoring modules
in `lib/jidoka_ui/`, the v1 fixtures, tests and lifecycle example derive from
[Jido UI](https://github.com/agentjido/jido_ui/tree/a52b74078169962818c36450a19af48abebf812b).
See the [Apache 2.0 notice](LICENSE-JIDO-UI). This package adds authoring
checks and support for Jidoka UI configuration.

## Fonts

The package includes Latin subsets of two fonts. Each font uses the
SIL Open Font License 1.1. Keep the corresponding notice with the font files.

- [Inter](priv/static/jidoka_ui/fonts/inter-LICENSE.txt), copyright 2016 The Inter Project Authors.
- [JetBrains Mono](priv/static/jidoka_ui/fonts/jetbrains-mono-LICENSE.txt), copyright 2020 The JetBrains Mono Project Authors.
