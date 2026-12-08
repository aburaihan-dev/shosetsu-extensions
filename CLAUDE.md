# Shosetsu extensions

Public repo that the owner's phone installs from:
`https://raw.githubusercontent.com/aburaihan-dev/shosetsu-extensions/main`.
A push to `main` is a release, so test first. Never commit local paths, logs or private details.

## Layout
- `src/en/DragonsHeaven.lua`: the extension (id 730421).
- `index.json`: what the app reads to find versions. Edited by hand.
- `README.md`: install steps and a version table.

## Updating an extension
1. Reproduce first. Fetch the live page and check the selector or URL that broke.
2. Fix the `.lua` file (keep LF line endings).
3. Raise `ver` in **three** places: line 1 of the `.lua`, `index.json`, the table in `README.md`.
   Without a higher version the app does not offer the update.
4. Set `md5` in `index.json` to the **SHA-256** of the `.lua` file (the field name is misleading):

   ```
   python -c "import hashlib;print(hashlib.sha256(open('src/en/DragonsHeaven.lua','rb').read()).hexdigest())"
   ```

5. Test (below), then commit, push, and tell the owner to refresh the repository in the app.
   GitHub may serve the old file for about five minutes.

## Testing
Needs Java 21+ and the official `extension-tester.jar`; the download URL is in
[dev-setup.sh](https://gitlab.com/shosetsuorg/extensions/-/blob/dev/dev-setup.sh).
Keep the jar and any portable Java outside this repo.

```
# one novel: details, chapter list, one chapter
java -Dfile.encoding=UTF-8 -jar <path>/extension-tester.jar --print-novel-stats --target-novel=/novel/the-northern-grand-duke-s-crazy-son-in-law --target-chapter=12 src/en/DragonsHeaven.lua
# catalog and search (skipped when --target-novel is given)
java -Dfile.encoding=UTF-8 -jar <path>/extension-tester.jar --print-list-stats --print-novel-stats --target-query=northern src/en/DragonsHeaven.lua
```

- Add `--print-novels` to see the description, tags and chapters actually parsed. Stats alone do not show them.
- If your environment refuses to run the jar, do not work around it: give the owner the command to run.
  Their Windows shell is PowerShell.

## Dragons Heaven site notes
- Server-rendered HTML; free chapters need no sign-in. Do not try to unlock coin chapters.
- Catalog: `/catalog`, `/catalog/page/N`. Search `/catalog?q=` is one page.
- `search` must return `{}` for page > 1, or the app shows duplicates.
- Description and tags are only on `/novel/<slug>?tab=overview`.
- Chapters: 100 per page, `/novel/<slug>` then `/novel/<slug>/chapters/N`. Page 1 has no pager element,
  so match the next-page link anywhere. Check a novel with more than 100 chapters.
- Chapter text is in `#reader-body`.
