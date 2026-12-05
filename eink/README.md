# LightLib E-ink

LightLib's library and reader for Android 4.4 (API 19) e-ink readers.
Reading only: no translation, glossary, search, downloads from catalogs.
Java and the platform's own views (Flutter needs API 21).

| What | How |
|---|---|
| Sign-in | A one-time code: phone or web → Settings → Sync → "Link an e-ink reader" (`supabase/functions/device-link`), typed here. The device gets a session of its own. |
| Library | The account's `books` rows and small covers; a book's file is fetched on first open. |
| Reading place | `progress` / `put_reading`, newest wins, `foliate:` + a CFI written and read exactly as foliate-js does (`epub/Cfi.java`, checked against foliate itself). |
| TLS | Conscrypt in the app, Mozilla's roots of today (`assets/certs/roots.pem`, certifi), then the system's. |
| Font | `assets/fonts/LightLibSerif.ttf`: Noto Serif JP (Japanese subset) with the Hangul of Noto Serif KR (`make_font.py`). Every word of the UI uses it: 4.4 has next to no Hangul. |
| Pages | `epub/Flow.java` (XHTML to blocks, each character mapped to its source) and `render/Pager.java` (StaticLayout, ruby over the line). Horizontal only. |

```bash
export ANDROID_HOME=/opt/android-sdk
./gradlew :app:testDebugUnitTest            # CFI and pages against foliate (public test books)
./gradlew :app:testDebugUnitTest -Dparity.dir=DIR   # + DIR/books/*.epub, DIR/json/*.json (tool/foliate_cfis.mjs)
./gradlew :app:assembleRelease              # signed with android/key.properties when present, else the debug key
```
