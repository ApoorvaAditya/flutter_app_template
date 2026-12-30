# 21. Text for people is never a literal

Status: accepted

## Context

Every visible or spoken string is meant to be an ARB key (rule 14). The footgun test only caught `Text('...')` and a `Semantics` label written as a literal, and only in some folders, and the pseudo-localization test catches untranslated text only on the screens it renders. A tooltip, a hint or a semantics label written in English slipped through, and screen readers read it out in English in every language.

## Decision

`test/architecture/hardcoded_text_test.dart` scans every file that imports a Flutter UI library, in the app and in the packages, and fails on a string literal with a letter in it given to `Text`, `SelectableText` or `TextSpan`, or to a parameter that is shown or spoken (`tooltip`, `label`, `semanticsLabel`, `hintText`, `message`, `title`, `text`, ...). A literal made only of interpolations and punctuation passes, since its words are localized. It replaces the narrower rule of the footgun test. It is a self-contained file, so an app can copy it.

## Consequences

Text for people goes through `context.l10n` (or a package's texts value) from the first line, and translators see all of it. Log messages and assertion texts stay as they are: they are for developers and are not passed to these widgets or parameters.
