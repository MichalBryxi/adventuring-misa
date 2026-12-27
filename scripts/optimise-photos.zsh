#!/bin/zsh
# Photos to AVIF, still covering 1600×1200, keeping only GPS and capture time.
# The originals go to the Trash; links in the post's Markdown follow.
# macOS only (ImageIO). Usage: scripts/optimise-photos.zsh <folder or photo>...
# The same script is the Finder Quick Action "Adventuring Misa images optimiser".

# Folders: every photo inside them, subfolders too.
files=()
for p in "$@"; do
  if [[ -d $p ]]; then
    files+=("${(@f)$(find "$p" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.gif' -o -iname '*.heic' -o -iname '*.heif' \) -not -name '.*')}")
  else
    files+=("$p")
  fi
done
files=(${files:#})
(( ${#files} )) || { echo "No photos found"; exit 0; }
osascript -l JavaScript - "${files[@]}" <<'JXA'
// Adventuring Misa images optimiser: photos become AVIF, no smaller than 1600×1200.
// Native macOS only (ImageIO via JavaScript for Automation).
// Usage: osascript -l JavaScript optimise.js <file>...
ObjC.import('ImageIO');
ObjC.import('Foundation');

const LONG = 1600, SHORT = 1200; // the smallest a photo gets: still covers 1600×1200
const QUALITY = 0.6;             // a bit better than JPEG 82, the blog's old photos

function run(argv) {
  const fm = $.NSFileManager.defaultManager;
  const app = Application.currentApplication();
  app.includeStandardAdditions = true;
  const report = [];
  let before = 0, after = 0;

  for (const path of argv) {
    const ext = path.split('.').pop().toLowerCase();
    if (!['jpg', 'jpeg', 'png', 'gif', 'heic', 'heif'].includes(ext)) continue;
    const name = path.split('/').pop();
    const source = $.CGImageSourceCreateWithURL($.NSURL.fileURLWithPath(path), null);
    if (!source || $.CGImageSourceGetCount(source) === 0) { report.push(`${name}: not an image, skipped`); continue; }
    if (ext === 'gif' && $.CGImageSourceGetCount(source) > 1) { report.push(`${name}: animated GIF, skipped`); continue; }

    const props = ObjC.deepUnwrap(ObjC.castRefToObject($.CGImageSourceCopyPropertiesAtIndex(source, 0, null))) || {};
    if (!props.PixelWidth) { report.push(`${name}: size unknown, skipped`); continue; }
    const long = Math.max(props.PixelWidth, props.PixelHeight), short = Math.min(props.PixelWidth, props.PixelHeight);
    const scale = Math.min(1, Math.max(LONG / long, SHORT / short)); // never upscale
    const newName = name.replace(/\.[^.]+$/, '.avif');
    const outPath = path.replace(/[^/]+$/, newName);
    if (fm.fileExistsAtPath(outPath)) { report.push(`${name}: ${newName} is already there, skipped`); continue; }

    const image = $.CGImageSourceCreateThumbnailAtIndex(source, 0, $.NSDictionary.dictionaryWithDictionary({
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true, // apply the camera's rotation
      kCGImageSourceThumbnailMaxPixelSize: Math.round(long * scale),
    }));
    if (!image) { report.push(`${name}: could not read, left as it is`); continue; }

    const tmp = outPath + '.optimising';
    const dest = $.CGImageDestinationCreateWithURL($.NSURL.fileURLWithPath(tmp), $('public.avif'), 1, null);
    // Only what the blog reads (cowtent-core lib/gallery.mjs) is kept: where
    // and when it was taken, for the pins on the route map and the order.
    // Camera, lens and the rest are dropped; the rotation is already applied.
    const exif = props['{Exif}'] || {};
    const kept = { kCGImageDestinationLossyCompressionQuality: QUALITY };
    if (props['{GPS}']) kept['{GPS}'] = props['{GPS}'];
    const when = {};
    for (const key of ['DateTimeOriginal', 'OffsetTimeOriginal']) if (exif[key]) when[key] = exif[key];
    if (Object.keys(when).length) kept['{Exif}'] = when;
    $.CGImageDestinationAddImage(dest, image, $.NSDictionary.dictionaryWithDictionary(kept));
    const oldSize = size(fm, path);
    const ok = $.CGImageDestinationFinalize(dest);
    const newSize = ok ? size(fm, tmp) : 0;
    if (!(newSize > 0) || newSize >= oldSize) {
      fm.removeItemAtPathError(tmp, null);
      report.push(`${name}: ${newSize ? 'already smaller than AVIF' : 'could not write'}, left as it is`);
      continue;
    }

    // The original goes to the Trash, so it can be restored.
    app.doShellScript(`/usr/bin/trash ${quoted(path)}`);
    fm.moveItemAtPathToPathError(tmp, outPath, null);
    relink(fm, path.replace(/\/[^/]+$/, ''), name, newName);
    before += oldSize; after += newSize;
    report.push(`${name} → AVIF ${Math.round(long * scale)} px, ${kb(oldSize)} → ${kb(newSize)}`);
  }
  if (before) report.unshift(`${kb(before)} → ${kb(after)}`);
  return report.join('\n') || 'No photos found';
}

// Markdown next to the photo that shows it (`](./01.jpg)`) now points at the AVIF.
function relink(fm, dir, name, newName) {
  const files = ObjC.deepUnwrap(fm.contentsOfDirectoryAtPathError(dir, null)) || [];
  for (const file of files.filter((f) => f.endsWith('.md'))) {
    const p = `${dir}/${file}`;
    const text = ObjC.unwrap($.NSString.stringWithContentsOfFileEncodingError(p, $.NSUTF8StringEncoding, null));
    const linked = [name, encodeURI(name)].reduce(
      (t, n) => t.split(`](./${n})`).join(`](./${newName})`).split(`](${n})`).join(`](${newName})`), text);
    if (linked !== text) $(linked).writeToFileAtomicallyEncodingError(p, true, $.NSUTF8StringEncoding, null);
  }
}

function size(fm, p) { return Number(ObjC.unwrap(fm.attributesOfItemAtPathError(p, null).fileSize)) || 0; }
function kb(n) { return n > 1048576 ? `${(n / 1048576).toFixed(1)} MB` : `${Math.round(n / 1024)} KB`; }
function quoted(s) { return "'" + s.replace(/'/g, "'\\''") + "'"; }
JXA
