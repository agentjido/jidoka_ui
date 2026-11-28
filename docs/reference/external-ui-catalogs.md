---
title: External component and block catalogs
status: current
last-reviewed: 2026-11-27
---

# External component and block catalogs

Use this reference to find public UI components and ready-made sections when
planning Jidoka UI components, patterns, and Storybook recipes. A block is an
assembly of components for a task or page section, such as choosing a plan,
filtering a table, or signing in.

| Catalog | Coverage |
| --- | --- |
| [Petal Components](petal-components.md) | All 77 catalog pages, the one API-only entry linked by the catalog, and 191 public component functions from HexDocs. |
| [Flowbite components](flowbite-components.md) | All 68 documentation pages under Components, Forms, Typography, and Plugins. |
| [Flowbite Blocks](flowbite-blocks.md) | All 78 families and 458 publicly named blocks. Flowbite advertises 459. |
| [Mishka Chelekom](chelekom-components.md) | 74 styled Phoenix, 92 headless Phoenix, and 73 native Mob component pages. |

## Scope and evidence

- Petal links use the public catalog and its page contents. Its HexDocs API index
  supplies function names. The catalog gives a count of 213 components without
  listing 213 individual names in its directory. The function index has its own
  count and includes the public API entries that meet the stated selection rules.
  [Petal catalog](https://petal.build/components) · [Petal API reference](https://petal-components.hexdocs.pm/api-reference.html)
- Flowbite component families follow the full documentation menu and link to
  its named sections. Flowbite block names and access labels come from the public
  data for each family. The CRUD Layouts page names five blocks and the Blocks
  index counts six for that family.
  [Flowbite components](https://flowbite.com/#components) · [Flowbite documentation](https://flowbite.com/docs/getting-started/introduction/) · [Flowbite Blocks](https://flowbite.com/blocks/) · [CRUD Layouts](https://flowbite.com/blocks/application/crud/)
- Chelekom lists use the styled and headless collections on the public site,
  with the documentation menu as a second source. The menu also has an Icon page.
  [Chelekom components](https://mishka.tools/chelekom#components) · [Chelekom documentation](https://mishka.tools/chelekom/docs) · [Headless collection](https://mishka.tools/chelekom/docs/headless)

The public indexes and their linked families define the search scope. The
reference uses catalog labels and links. The [generator](../../scripts/generate)
lists the Chelekom components that the package generates today.
