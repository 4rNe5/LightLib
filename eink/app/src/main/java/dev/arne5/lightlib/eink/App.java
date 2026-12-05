package dev.arne5.lightlib.eink;

import android.app.Application;
import android.graphics.Typeface;

import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

import dev.arne5.lightlib.eink.net.Http;

/** Starts the TLS of today (Conscrypt) before anything goes on the network. */
public final class App extends Application {
    /** Network and files, one thing at a time (an old device has little to spare). */
    public static final ExecutorService IO = Executors.newSingleThreadExecutor();
    /** Opening and laying out books, beside the network. */
    public static final ExecutorService WORK = Executors.newSingleThreadExecutor();

    private static Typeface serif;

    @Override
    public void onCreate() {
        super.onCreate();
        Http.init(this);
    }

    /** Noto Serif JP with the Hangul of Noto Serif KR (eink/make_font.py): Android 4.4 has next to no Hangul, and its Japanese fonts vary by maker. */
    public static synchronized Typeface serif(android.content.Context context) {
        if (serif == null) {
            try {
                serif = Typeface.createFromAsset(context.getAssets(), "fonts/LightLibSerif.ttf");
            } catch (RuntimeException e) {
                serif = Typeface.SERIF;
            }
        }
        return serif;
    }
}
