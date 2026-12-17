# Translations

Cuore's chooser and its installer questions can be translated (DECISIONS.md D153).
They are in English today; every message is in `cuore.pot`, made by
`tools/po-update` from the scripts and the catalog. The ISO's own installer
screens have a template of their own in the `cuore-iso` repository.

To start a translation, for example Italian:

```sh
msginit -i po/cuore.pot -o po/it.po --locale=it_IT.UTF-8
```

Translate the `msgstr` lines in `po/it.po` and open a pull request. Keep `%s`
placeholders in the same order, and keep the meaning plain and neutral, as the
English is. When the English changes, `tools/po-update` merges the new template
into every `.po` file. Package builds compile each `.po` into
`/usr/share/locale/<language>/LC_MESSAGES/cuore.mo`.
