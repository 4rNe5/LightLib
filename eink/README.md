# LightLib E-ink

LightLib's library and reader for Android 4.4 (API 19) e-ink readers.
Reading only: no translation, glossary, search, downloads from catalogs.
Java and the platform's own views (Flutter needs API 21).

| What | How |
|---|---|
| Sign-in | A one-time code: phone or web → Settings → Sync → "Link an e-ink reader" (`supabase/functions/device-link`), typed here. The device gets a session of its own. |
| Library | The account's `books` rows and small covers; a book's file is fetched on first open. |
| Reading place | `progress` / `put_reading`, newest wins, `foliate:` + a CFI written and read exactly as foliate-js does (`epub/Cfi.java`, checked against foliate itself). |
| Without a network | PC web → Settings → "E-ink reader (USB)" (from the account), or the phone app → Settings → Sync → "E-ink reader (USB)" (from the phone's own books, nothing downloaded; saved in `Download/`), makes `lightlib-eink-<date>.zip` of the books chosen (`lib/services/sync/eink_package.dart`: `LightLib/library.json`, `books/<md5>.epub` stored, `covers/<md5>.jpg`). Copied to the top of the storage or `Download` (or unpacked as `LightLib/`), it is taken in on the next start or with "USB 가져오기" (`data/UsbImport.java`; every package found, oldest first by the time in its name - a copy may keep any file time): books into the app, each place where it is newer than this device's. A book the account has translations of goes as its translated copy under the same MD5 (`translated` in library.json; the original's places find their paragraph there, `Cfi.resolveNearest`). One way: nothing goes back. The link screen's "네트워크 없이 쓰기" uses the app without an account (`Store.offline`). |
| Look | The phone app's, in what a panel draws well (`ui/Ui.java`): 내 서재 with its count, the book read last as a short card (cover, title, bar; off in Settings), chips (전체 / 읽는 중 / 안 읽음 / 완독) and on their right the order (최근순 / 제목순 / 추가순) and how close the books stand (3열 with titles, 4열, 5열 - the default - covers alone with a bar, or 목록), a tap stepping on. On a Carta G (1072×1448 at 300 dpi, a 446 dp shelf) a screen holds 6 / 8 / 15 / about 9 books; covers may be cut from 1.42 to 1.30 of their width (from the foot) when that lets one more row in, the first screen under the card reckoned on its own. The page number opens a list of the shelf's screens. Round corners (`CoverView`, a title card where there is none), thin bars (`BarView`), pill buttons, the one to press filled black. A few greys, no shadows, blur or motion; the shelf turns a screen at a time; covers decoded at the size drawn (RGB_565, an 8 MB cache). |
| Settings (`ui/SettingsActivity.java`) | From the shelf's 설정: four tabs, each one screen - 계정 (linked or not, last sync, sync now, sign out or link; USB), 서재 (view, order, the card), 읽기 (the reader's menu: `ui/ReaderOptions.java`, shared), 정보 (books on the device and their size, free space, version, device). Syncing, USB and signing out go back to the shelf as the result, where they live. |
| TLS | Conscrypt in the app, Mozilla's roots of today (`assets/certs/roots.pem`, certifi), then the system's. |
| Font | `assets/fonts/LightLibSerif.ttf`: Noto Serif JP (Japanese subset) with the Hangul of Noto Serif KR (`make_font.py`). Every word of the UI uses it: 4.4 has next to no Hangul. |
| Pages | `epub/Flow.java` (XHTML to blocks, each character mapped to its source) and `render/Pager.java` (StaticLayout, ruby over the line). Horizontal only. |
| Reader (`ui/ReaderActivity.java`) | Made for a Crema Carta G (one 1 GHz core, 1072×1448): the section next to the one read is laid out while the page is read (`layOutAhead`; a turn into a long chapter took 1.4-1.7 s on an API 19 emulator, 0 ms after), a side button turns on release and held goes to the next chapter (back: this chapter's start), never page after page. Menu: size, line spacing, margins, ruby, bold (`setFakeBoldText`), space after paragraphs (not after the book's empty lines), time and battery over the page (set when a page is drawn, no clock ticking on the panel), taps (back · next / both next / off), buttons swapped, clearing ghosts every N pages (`PageView.flash`: black for 260 ms; whether a panel redraws in full for it is the device's), bookmarks (this device only), a place by tenths. Settings changed one after another keep the place the reader was at (`anchor`): the page start after a new layout is mostly earlier, and each change went back a page. No justification (API 26). |

```bash
export ANDROID_HOME=/opt/android-sdk
./gradlew :app:testDebugUnitTest            # CFI and pages against foliate (public test books)
./gradlew :app:testDebugUnitTest -Dparity.dir=DIR   # + DIR/books/*.epub, DIR/json/*.json (tool/foliate_cfis.mjs)
./gradlew :app:assembleRelease              # signed with android/key.properties when present, else the debug key
```
