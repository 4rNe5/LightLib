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
| Look | The phone app's, in what a panel draws well (`ui/Ui.java`): 내 서재 with its count, the book read last as a card beside the numbers, chips (전체 / 읽는 중 / 안 읽음 / 완독), covers in a grid with round corners (`CoverView`, a title card where there is none) and a thin bar with the percent (`BarView`); pill buttons, the one to press filled black; a reader's foot with the chapter left and page · percent right. A few greys, no shadows, blur or motion; the shelf turns a screen at a time, the card on the first screen only; covers decoded at the size drawn (RGB_565, an 8 MB cache). |
| TLS | Conscrypt in the app, Mozilla's roots of today (`assets/certs/roots.pem`, certifi), then the system's. |
| Font | `assets/fonts/LightLibSerif.ttf`: Noto Serif JP (Japanese subset) with the Hangul of Noto Serif KR (`make_font.py`). Every word of the UI uses it: 4.4 has next to no Hangul. |
| Pages | `epub/Flow.java` (XHTML to blocks, each character mapped to its source) and `render/Pager.java` (StaticLayout, ruby over the line). Horizontal only. |

```bash
export ANDROID_HOME=/opt/android-sdk
./gradlew :app:testDebugUnitTest            # CFI and pages against foliate (public test books)
./gradlew :app:testDebugUnitTest -Dparity.dir=DIR   # + DIR/books/*.epub, DIR/json/*.json (tool/foliate_cfis.mjs)
./gradlew :app:assembleRelease              # signed with android/key.properties when present, else the debug key
```
