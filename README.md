# Shosetsu extensions

An unofficial extension repository for [Shosetsu](https://shosetsu.app), the Android light novel reader.

| Extension | Site | Language | Version |
|---|---|---|---|
| Dragons Heaven | <https://dragonsheaven.com> | English | 1.0.1 |

## Install

1. In Shosetsu, go to **More → Repositories** and tap the add button.
2. Enter any name and this URL:

   ```
   https://raw.githubusercontent.com/aburaihan-dev/shosetsu-extensions/main
   ```

3. Refresh, then open **Browse** and install **Dragons Heaven**.

Keep the official Shosetsu repository too; this one only adds to it. Menu names may differ slightly between app versions.

## Use

- **Browse:** open Dragons Heaven in **Browse** to see the site's catalog.
- **Search:** search by title inside the source.
- **Read:** open a novel, add it to your library, and pick a chapter. Library updates and downloads work as with any other source.

Novels are found through this source directly, not through NovelUpdates.

## Limits

- No sign-in. Early-access chapters that cost coins cannot be read and show an error.
- The extension reads the site's web pages, so a site redesign can break it. Please [open an issue](https://github.com/aburaihan-dev/shosetsu-extensions/issues) with the novel's link and the error message.

## Development

The code is in [`src/en/DragonsHeaven.lua`](src/en/DragonsHeaven.lua).

Test it with the Shosetsu [extension tester](https://gitlab.com/shosetsuorg/extensions/-/blob/dev/dev-setup.sh) (Java 21 or newer), from the repository root:

```
java -jar extension-tester.jar --print-novel-stats --target-novel=/novel/<slug> src/en/DragonsHeaven.lua
```

When you change the extension:

1. Raise `ver` in both the first line of the `.lua` file and `index.json`.
2. Set `md5` in `index.json` to the **SHA-256** of the `.lua` file with LF line endings (the field name is misleading).

## Disclaimer

This project is not affiliated with Dragons Heaven or Shosetsu and hosts no novel content. All works belong to their rights holders; support the authors and translators.
