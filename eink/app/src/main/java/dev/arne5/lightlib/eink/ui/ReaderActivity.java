package dev.arne5.lightlib.eink.ui;

import android.app.Activity;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.BatteryManager;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.view.WindowManager;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;

import java.io.File;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import dev.arne5.lightlib.eink.App;
import dev.arne5.lightlib.eink.R;
import dev.arne5.lightlib.eink.data.Store;
import dev.arne5.lightlib.eink.data.Sync;
import dev.arne5.lightlib.eink.epub.Book;
import dev.arne5.lightlib.eink.epub.Cfi;
import dev.arne5.lightlib.eink.epub.Dom;
import dev.arne5.lightlib.eink.epub.Flow;
import dev.arne5.lightlib.eink.net.Account;
import dev.arne5.lightlib.eink.render.PageView;
import dev.arne5.lightlib.eink.render.Pager;

/**
 * A book, a page at a time. Opens where the account says it was read
 * last (a newer place from another device wins), turns with the keys or a
 * tap at either side, and writes each page's place - a CFI the phone and
 * the web read too - to the account a little after the turning stops.
 *
 * Made for a slow e-ink reader (a Crema Carta G: one 1 GHz core): the
 * chapter next to the one read is laid out while the page is read, so a
 * turn into it does not wait; a button held turns to the next chapter
 * instead of turning page after page; the panel can be cleared of ghosts
 * every so many pages.
 */
public final class ReaderActivity extends Activity {
    public static final String MD5 = "md5";
    public static final String TITLE = "title";
    private static final long PUSH_AFTER_MS = 20_000;

    private Store store;
    private String md5;
    private PageView view;
    private LinearLayout menu;
    private final Handler main = new Handler(Looper.getMainLooper());

    private Book book;
    private Dom.Element opf;
    /** The section on screen: its index in book.sections, its flow, its pages. */
    private int sectionAt = -1;
    private Flow flow;
    /** Which section [flow] is of (it may be read before the pages are made). */
    private int flowOf = -1;
    private Pager pager;
    private int page;
    private boolean busy = true;

    /** A section laid out ahead, off the main thread, for the next turn into it. */
    private static final class Laid {
        final int index;
        final Flow flow;
        final Pager pager;
        final int generation;

        Laid(int index, Flow flow, Pager pager, int generation) {
            this.index = index;
            this.flow = flow;
            this.pager = pager;
            this.generation = generation;
        }
    }

    /** Set and read on the layout thread (App.WORK) only. */
    private Laid ahead;
    /** Counts settings changes: a section laid out for older ones is not used. */
    private volatile int generation;
    /** The section being laid out ahead (main thread), -1 for none. */
    private int aheadAsked = -1;
    /** Pages turned since the panel was last cleared. */
    private int turns;

    private final Runnable push = new Runnable() {
        @Override
        public void run() {
            pushNow();
        }
    };

    @Override
    protected void onCreate(Bundle saved) {
        super.onCreate(saved);
        requestWindowFeature(Window.FEATURE_NO_TITLE);
        getWindow().setFlags(WindowManager.LayoutParams.FLAG_FULLSCREEN, WindowManager.LayoutParams.FLAG_FULLSCREEN);
        store = Store.get(this);
        md5 = getIntent().getStringExtra(MD5);

        FrameLayout root = new FrameLayout(this);
        view = new PageView(this);
        root.addView(view, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        menu = buildMenu();
        menu.setVisibility(View.GONE);
        FrameLayout.LayoutParams mlp = new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT, Gravity.TOP);
        root.addView(menu, mlp);
        setContentView(root);
        view.show(null, null, getString(R.string.reader_loading));
        view.setOnTouchListener(new View.OnTouchListener() {
            @Override
            public boolean onTouch(View v, MotionEvent e) {
                if (e.getAction() != MotionEvent.ACTION_UP) return true;
                float x = e.getX() / Math.max(1, v.getWidth());
                int taps = store.taps();
                if (menu.getVisibility() == View.VISIBLE) {
                    menu.setVisibility(View.GONE);
                } else if (taps != Store.TAPS_OFF && x < 0.3f) {
                    turn(taps == Store.TAPS_FORWARD ? 1 : -1);
                } else if (taps != Store.TAPS_OFF && x > 0.7f) {
                    turn(1);
                } else {
                    showMenu();
                }
                return true;
            }
        });
        // The pages need the screen's size.
        view.post(new Runnable() {
            @Override
            public void run() {
                open();
            }
        });
    }

    // --- opening ------------------------------------------------------------

    private void open() {
        final int w = view.getWidth();
        final int h = view.getHeight();
        if (w <= 0 || h <= 0) {
            view.post(new Runnable() {
                @Override
                public void run() {
                    open();
                }
            });
            return;
        }
        App.WORK.execute(new Runnable() {
            @Override
            public void run() {
                boolean moved = false;
                if (Account.get(ReaderActivity.this).linked()) {
                    try {
                        moved = new Sync(ReaderActivity.this).book(md5);
                    } catch (IOException | RuntimeException ignored) {
                        // Offline: this device's place.
                    }
                }
                try {
                    book = new Book(new File(store.bookFile(md5).getPath()));
                    opf = book.packageDocument();
                    Store.Reading r = store.reading(md5);
                    final Target target = target(r);
                    layOut(target.section, w, h);
                    page = target.pos != null ? pager.pageOf(target.pos)
                            : Math.min(pager.pages.size() - 1, (int) Math.floor(target.within * pager.pages.size()));
                    final boolean told = moved;
                    main.post(new Runnable() {
                        @Override
                        public void run() {
                            busy = false;
                            show(false);
                            if (told) Ui.toast(ReaderActivity.this, getString(R.string.reader_newer));
                        }
                    });
                } catch (final Exception e) {
                    main.post(new Runnable() {
                        @Override
                        public void run() {
                            view.show(null, null, getString(R.string.reader_open_failed, String.valueOf(e.getMessage())));
                        }
                    });
                }
            }
        });
    }

    private static final class Target {
        int section;
        Flow.Pos pos;
        double within;
    }

    /** Where to open: the saved CFI, else the saved share of the book, else the first linear section. */
    private Target target(Store.Reading r) throws IOException {
        Target t = new Target();
        if (!r.cfi.isEmpty()) {
            Cfi.Parsed parsed = Cfi.parse(r.cfi);
            Book.Section s = book.sectionOf(parsed, opf);
            if (s != null) {
                t.section = book.indexOf(s);
                Dom.Element doc = book.document(s);
                flow = new Flow(doc, s.item.path);
                flowOf = t.section;
                t.pos = flow.posOf(Cfi.resolveNearest(doc, parsed));
                return t;
            }
        }
        if (r.fraction > 0) {
            double[] at = book.sectionAt(r.fraction);
            t.section = (int) at[0];
            t.within = at[1];
            return t;
        }
        t.section = firstLinear();
        return t;
    }

    private int firstLinear() {
        for (int i = 0; i < book.sections.size(); i++) if (book.sections.get(i).linear) return i;
        return 0;
    }

    private Pager.Settings settings() {
        Pager.Settings s = new Pager.Settings();
        s.typeface = App.serif(this);
        s.textSize = store.fontSize() * getResources().getDisplayMetrics().scaledDensity;
        s.lineSpacing = store.lineSpacing() / 10f;
        s.ruby = store.ruby();
        s.density = getResources().getDisplayMetrics().density;
        s.bold = store.bold();
        s.paragraphGap = Math.round(store.paragraphGap() / 10f * s.textSize * s.lineSpacing);
        return s;
    }

    /** Lays out section [index] (book.sections) for a view of [w] x [h]. Off the main thread. */
    private void layOut(int index, int w, int h) throws IOException {
        long t0 = android.os.SystemClock.uptimeMillis();
        Laid laid = takeAhead(index);
        boolean wasAhead = laid != null;
        if (laid == null) {
            Flow f = flow != null && flowOf == index ? flow : null;
            laid = build(index, f, w, h);
        }
        android.util.Log.i("Reader", "section " + index + ": " + laid.pager.pages.size() + " pages, "
                + (wasAhead ? "laid out ahead" : "laid out now") + " in " + (android.os.SystemClock.uptimeMillis() - t0) + " ms");
        flow = laid.flow;
        flowOf = index;
        pager = laid.pager;
        sectionAt = index;
    }

    /** The section laid out ahead, if it is [index] and for the settings of now. Layout thread. */
    private Laid takeAhead(int index) {
        Laid a = ahead;
        if (a == null || a.index != index || a.generation != generation) return null;
        ahead = null;
        return a;
    }

    /** Section [index] read ([f]: already read) and cut into pages. Layout thread; changes no field but the view's margins. */
    private Laid build(int index, Flow f, int w, int h) throws IOException {
        int gen = generation;
        Book.Section s = book.sections.get(index);
        if (f == null) f = new Flow(book.document(s), s.item.path);
        Pager.Settings settings = settings();
        int mx = Math.round(store.margin() * settings.density);
        int top = Math.round(Math.max(12, store.margin() * 0.6f) * settings.density);
        if (store.statusLine()) top += view.headerHeight();
        int rubyRoom = settings.ruby ? Math.round(settings.textSize * 0.55f) : 0;
        view.setMargins(mx, top, rubyRoom);
        int height = h - top - view.footerHeight();
        Pager p = new Pager(f, book, getResources(), Math.max(50, w - 2 * mx), Math.max(50, height), settings);
        return new Laid(index, f, p, gen);
    }

    /**
     * Near a section's end (or its start), the section after it (before
     * it) is laid out on the layout thread while this page is read: one
     * core takes seconds over a long chapter, and the turn into it would
     * wait for all of it.
     */
    private void layOutAhead() {
        if (busy || pager == null) return;
        int dir = page >= pager.pages.size() - 3 ? 1 : page <= 1 ? -1 : 0;
        if (dir == 0) return;
        final int index = adjacentLinear(sectionAt, dir);
        if (index < 0 || index == aheadAsked) return;
        aheadAsked = index;
        final int w = view.getWidth();
        final int h = view.getHeight();
        App.WORK.execute(new Runnable() {
            @Override
            public void run() {
                Laid a = ahead;
                if (a != null && a.index == index && a.generation == generation) return;
                try {
                    long t0 = android.os.SystemClock.uptimeMillis();
                    ahead = build(index, null, w, h);
                    android.util.Log.i("Reader", "section " + index + " laid out ahead in "
                            + (android.os.SystemClock.uptimeMillis() - t0) + " ms");
                } catch (Exception | OutOfMemoryError e) {
                    // Laid out when it is turned to, as before.
                    ahead = null;
                }
            }
        });
    }

    /** The settings changed: nothing laid out before is used. */
    private void forgetAhead() {
        generation++;
        aheadAsked = -1;
    }

    // --- turning --------------------------------------------------------------

    private int adjacentLinear(int from, int dir) {
        for (int i = from + dir; i >= 0 && i < book.sections.size(); i += dir) {
            if (book.sections.get(i).linear) return i;
        }
        return -1;
    }

    private void turn(final int dir) {
        if (busy || pager == null) return;
        int next = page + dir;
        if (next >= 0 && next < pager.pages.size()) {
            page = next;
            show(true);
            clearPanelSometimes();
            return;
        }
        final int section = adjacentLinear(sectionAt, dir);
        if (section < 0) return;
        busy = true;
        final int w = view.getWidth();
        final int h = view.getHeight();
        App.WORK.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    layOut(section, w, h);
                    page = dir > 0 ? 0 : pager.pages.size() - 1;
                } catch (final Exception e) {
                    main.post(new Runnable() {
                        @Override
                        public void run() {
                            busy = false;
                            Ui.toast(ReaderActivity.this, String.valueOf(e.getMessage()));
                        }
                    });
                    return;
                }
                main.post(new Runnable() {
                    @Override
                    public void run() {
                        busy = false;
                        aheadAsked = -1;
                        show(true);
                        clearPanelSometimes();
                    }
                });
            }
        });
    }

    /** Every [Store.refreshEvery] turns, the panel is cleared of what earlier pages left. */
    private void clearPanelSometimes() {
        int every = store.refreshEvery();
        if (every <= 0) return;
        if (++turns >= every) {
            turns = 0;
            view.flash();
        }
    }

    /**
     * A button held: on to the next chapter's start, or back to this
     * chapter's start (the one before when already there).
     */
    private void chapter(int dir) {
        if (busy || pager == null) return;
        if (dir < 0 && page > 0) {
            page = 0;
            show(true);
            return;
        }
        int section = adjacentLinear(sectionAt, dir);
        if (section < 0) return;
        goSection(section, 0, null);
    }

    /** Opens section [index] at [within] of it, or at [pos] when given. */
    private void goSection(final int index, final double within, final Flow.Pos pos) {
        if (busy) return;
        busy = true;
        final int w = view.getWidth();
        final int h = view.getHeight();
        App.WORK.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    layOut(index, w, h);
                    page = pos != null ? pager.pageOf(pos)
                            : Math.min(pager.pages.size() - 1, (int) Math.floor(within * pager.pages.size()));
                } catch (IOException | RuntimeException ignored) {
                    // Stays where it was.
                }
                main.post(new Runnable() {
                    @Override
                    public void run() {
                        busy = false;
                        aheadAsked = -1;
                        show(true);
                    }
                });
            }
        });
    }

    /** The page on screen; [record]: its place is written down (and goes up later). */
    private void show(boolean record) {
        if (pager == null || pager.pages.isEmpty()) return;
        page = Math.max(0, Math.min(page, pager.pages.size() - 1));
        Book.Section s = book.sections.get(sectionAt);
        Pager.Page p = pager.pages.get(page);
        double fraction = book.fraction(s, (page + 1) / (double) pager.pages.size());
        String foot = getString(R.string.reader_page, page + 1, pager.pages.size()) + "  ·  " + Math.round(fraction * 100) + "%";
        int chapter = chapterAt(sectionAt);
        status();
        view.show(book, p, chapter < 0 ? null : tocEntries().get(chapter).title, foot);
        layOutAhead();
        boolean last = adjacentLinear(sectionAt, 1) < 0 && page == pager.pages.size() - 1;
        String cfi = flow.cfiAt(s.cfi, p.start);
        if (record || last) {
            Sync.read(store, md5, cfi, fraction, last || fraction >= 0.995);
            main.removeCallbacks(push);
            main.postDelayed(push, PUSH_AFTER_MS);
        }
    }

    /**
     * The time and the battery over the page, as of this page: set when a
     * page is drawn and never on their own - a clock that ticked would
     * redraw the panel every minute.
     */
    private void status() {
        if (!store.statusLine()) {
            view.setStatus(null, null);
            return;
        }
        String time = android.text.format.DateFormat.getTimeFormat(this).format(new Date());
        String battery = "";
        Intent b = registerReceiver(null, new IntentFilter(Intent.ACTION_BATTERY_CHANGED));
        if (b != null) {
            int level = b.getIntExtra(BatteryManager.EXTRA_LEVEL, -1);
            int scale = b.getIntExtra(BatteryManager.EXTRA_SCALE, 100);
            int state = b.getIntExtra(BatteryManager.EXTRA_STATUS, -1);
            if (level >= 0 && scale > 0) {
                boolean charging = state == BatteryManager.BATTERY_STATUS_CHARGING;
                battery = getString(charging ? R.string.reader_charging : R.string.reader_battery, level * 100 / scale);
            }
        }
        view.setStatus(time, battery);
    }

    private void pushNow() {
        if (!Account.get(this).linked()) return;
        App.IO.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    new Sync(ReaderActivity.this).pushDirty();
                } catch (IOException | RuntimeException ignored) {
                    // Goes up at the next sync.
                }
            }
        });
    }

    @Override
    protected void onPause() {
        super.onPause();
        main.removeCallbacks(push);
        pushNow();
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        final Book b = book;
        if (b != null) {
            App.WORK.execute(new Runnable() {
                @Override
                public void run() {
                    try {
                        b.close();
                    } catch (IOException ignored) {
                        // Closed with the process anyway.
                    }
                }
            });
        }
    }

    /** +1 for a key that turns on, -1 back, 0 for others; the reader may swap the two. */
    private int keyDirection(int keyCode) {
        int dir;
        switch (keyCode) {
            case KeyEvent.KEYCODE_VOLUME_DOWN:
            case KeyEvent.KEYCODE_PAGE_DOWN:
            case KeyEvent.KEYCODE_DPAD_RIGHT:
            case KeyEvent.KEYCODE_DPAD_DOWN:
            case KeyEvent.KEYCODE_SPACE:
                dir = 1;
                break;
            case KeyEvent.KEYCODE_VOLUME_UP:
            case KeyEvent.KEYCODE_PAGE_UP:
            case KeyEvent.KEYCODE_DPAD_LEFT:
            case KeyEvent.KEYCODE_DPAD_UP:
                dir = -1;
                break;
            default:
                return 0;
        }
        // Only the side buttons: a keyboard's arrows keep their way.
        boolean side = keyCode == KeyEvent.KEYCODE_PAGE_DOWN || keyCode == KeyEvent.KEYCODE_PAGE_UP
                || keyCode == KeyEvent.KEYCODE_VOLUME_DOWN || keyCode == KeyEvent.KEYCODE_VOLUME_UP;
        return side && store.keysSwapped() ? -dir : dir;
    }

    /**
     * A page button turns when it is let go; held, it goes to the next
     * chapter (or this one's start) once. Before, a held button turned
     * page after page, each drawn in full on the panel.
     */
    @Override
    public boolean onKeyDown(int keyCode, KeyEvent event) {
        if (keyCode == KeyEvent.KEYCODE_MENU) {
            if (menu.getVisibility() == View.VISIBLE) menu.setVisibility(View.GONE);
            else showMenu();
            return true;
        }
        if (keyDirection(keyCode) == 0) return super.onKeyDown(keyCode, event);
        if (event.getRepeatCount() == 0) event.startTracking();
        return true;
    }

    @Override
    public boolean onKeyLongPress(int keyCode, KeyEvent event) {
        int dir = keyDirection(keyCode);
        if (dir == 0) return super.onKeyLongPress(keyCode, event);
        chapter(dir);
        return true;
    }

    @Override
    public boolean onKeyUp(int keyCode, KeyEvent event) {
        int dir = keyDirection(keyCode);
        if (dir == 0) return super.onKeyUp(keyCode, event);
        // (After a long press the release is marked canceled.)
        if (event.isTracking() && !event.isCanceled()) turn(dir);
        return true;
    }

    // --- the menu ---------------------------------------------------------------

    private TextView menuSize;
    private final List<Button> menuToggles = new ArrayList<>();
    private List<ReaderOptions.Option> toggles;

    /**
     * The panel over the page's top: back to the shelf, the title,
     * bookmarks, a place by its percent, the table of contents; under them
     * how the page is set, each button saying what it is at now and
     * stepping on to the next value when pressed.
     */
    private LinearLayout buildMenu() {
        LinearLayout box = new LinearLayout(this);
        box.setOrientation(LinearLayout.VERTICAL);
        box.setBackgroundColor(Ui.PAPER);
        int pad = Ui.dp(this, 14);
        box.setPadding(pad, pad, pad, pad);

        LinearLayout top = new LinearLayout(this);
        top.setGravity(android.view.Gravity.CENTER_VERTICAL);
        top.addView(Ui.pill(this, "‹  " + getString(R.string.reader_back), false, new Runnable() {
            @Override
            public void run() {
                finish();
            }
        }));
        String title = getIntent().getStringExtra(TITLE);
        TextView name = Ui.oneLine(Ui.text(this, title == null ? "" : title, 17, true));
        name.setPadding(Ui.dp(this, 10), 0, Ui.dp(this, 10), 0);
        top.addView(name, Ui.weight(1));
        top.addView(Ui.pill(this, getString(R.string.reader_bookmarks), false, new Runnable() {
            @Override
            public void run() {
                bookmarks();
            }
        }), Ui.margins(new LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT), this, 0, 0, 6, 0));
        top.addView(Ui.pill(this, getString(R.string.reader_jump), false, new Runnable() {
            @Override
            public void run() {
                jump();
            }
        }), Ui.margins(new LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT), this, 0, 0, 6, 0));
        top.addView(Ui.pill(this, getString(R.string.reader_toc), true, new Runnable() {
            @Override
            public void run() {
                toc();
            }
        }));
        box.addView(top);

        // 글자 크기   [가−]  20  [가+]
        LinearLayout size = new LinearLayout(this);
        size.setGravity(android.view.Gravity.CENTER_VERTICAL);
        size.addView(Ui.note(this, getString(R.string.reader_size), 15), Ui.weight(1));
        size.addView(Ui.pill(this, getString(R.string.reader_smaller), false, new Runnable() {
            @Override
            public void run() {
                store.setFontSize(store.fontSize() - 2);
                relayout();
            }
        }));
        menuSize = Ui.text(this, "", 18, true);
        menuSize.setGravity(android.view.Gravity.CENTER);
        size.addView(menuSize, new LinearLayout.LayoutParams(Ui.dp(this, 52), ViewGroup.LayoutParams.WRAP_CONTENT));
        size.addView(Ui.pill(this, getString(R.string.reader_larger), false, new Runnable() {
            @Override
            public void run() {
                store.setFontSize(store.fontSize() + 2);
                relayout();
            }
        }));
        box.addView(size, Ui.margins(Ui.fill(), this, 0, 14, 0, 0));

        // How the page is set, how the reader turns (the settings page has the same).
        toggles = ReaderOptions.all(this, store);

        // Three to a row.
        LinearLayout row = null;
        for (int i = 0; i < toggles.size(); i++) {
            final ReaderOptions.Option t = toggles.get(i);
            if (i % 3 == 0) {
                row = new LinearLayout(this);
                box.addView(row, Ui.margins(Ui.fill(), this, 0, 10, 0, 0));
            }
            int column = i % 3;
            Button b = Ui.pill(this, "", false, new Runnable() {
                @Override
                public void run() {
                    t.next();
                    if (t.relays()) relayout();
                    else refreshMenu();
                }
            });
            b.setSingleLine(true);
            b.setEllipsize(android.text.TextUtils.TruncateAt.END);
            menuToggles.add(b);
            row.addView(b, Ui.margins(Ui.weight(1), this, column == 0 ? 0 : 4, 0, column == 2 ? 0 : 4, 0));
        }
        TextView hint = Ui.note(this, getString(R.string.reader_keys_hint), 13);
        box.addView(hint, Ui.margins(Ui.fill(), this, 2, 12, 0, 0));
        refreshMenu();

        View rule = new View(this);
        rule.setBackgroundColor(Ui.INK);
        LinearLayout outer = new LinearLayout(this);
        outer.setOrientation(LinearLayout.VERTICAL);
        outer.addView(box);
        outer.addView(rule, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, Ui.dp(this, 2)));
        return outer;
    }

    private void showMenu() {
        // (The settings page may have changed them: the menu says what they are now.)
        refreshMenu();
        menu.setVisibility(View.VISIBLE);
    }

    /** Each setting's button says what it is at. */
    private void refreshMenu() {
        if (menuSize == null) return;
        menuSize.setText(String.valueOf(store.fontSize()));
        for (int i = 0; i < toggles.size(); i++) menuToggles.get(i).setText(toggles.get(i).label());
    }

    /**
     * Where the reader was when the settings began to change: kept while
     * they change, for the page shown after a new layout seldom starts
     * where the old one did - each change would go back a little more.
     * Good while [anchorSection]/[anchorPage] are the page on screen.
     */
    private Flow.Pos anchor;
    private int anchorSection = -1;
    private int anchorPage = -1;

    /** Lays the section out again (new settings) and keeps the place shown. */
    private void relayout() {
        refreshMenu();
        forgetAhead();
        if (busy || pager == null) return;
        busy = true;
        if (anchor == null || anchorSection != sectionAt || anchorPage != page) anchor = pager.pages.get(page).start;
        final Flow.Pos at = anchor;
        final int w = view.getWidth();
        final int h = view.getHeight();
        App.WORK.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    layOut(sectionAt, w, h);
                    page = pager.pageOf(at);
                } catch (IOException ignored) {
                    // As it was.
                }
                main.post(new Runnable() {
                    @Override
                    public void run() {
                        busy = false;
                        anchorSection = sectionAt;
                        anchorPage = page;
                        show(false);
                    }
                });
            }
        });
    }

    // --- bookmarks and places -----------------------------------------------------

    /** Where the page on screen starts, as a CFI. */
    private String cfiHere() {
        Book.Section s = book.sections.get(sectionAt);
        return flow.cfiAt(s.cfi, pager.pages.get(page).start);
    }

    private double fractionHere() {
        return book.fraction(book.sections.get(sectionAt), (page + 1) / (double) pager.pages.size());
    }

    /** The page of this section that [cfi] falls on, -1 when it is in another section or not found. */
    private int pageOfCfi(String cfi) {
        try {
            Cfi.Parsed parsed = Cfi.parse(cfi);
            Book.Section s = book.sectionOf(parsed, opf);
            if (s == null || book.indexOf(s) != sectionAt) return -1;
            return pager.pageOf(flow.posOf(Cfi.resolveNearest(flow.root, parsed)));
        } catch (RuntimeException e) {
            return -1;
        }
    }

    /**
     * The book's bookmarks, the first line marking this page (or taking
     * its mark away). Kept on this device.
     */
    private void bookmarks() {
        if (book == null || pager == null || busy) return;
        final List<Store.Bookmark> marks = store.bookmarks(md5);
        final List<Store.Bookmark> here = new ArrayList<>();
        for (Store.Bookmark m : marks) if (pageOfCfi(m.cfi) == page) here.add(m);
        List<String> labels = new ArrayList<>();
        List<Integer> depths = new ArrayList<>();
        labels.add(getString(here.isEmpty() ? R.string.reader_bookmark_add : R.string.reader_bookmark_remove));
        depths.add(0);
        if (marks.isEmpty()) {
            labels.add(getString(R.string.reader_bookmarks_none));
            depths.add(1);
        }
        for (Store.Bookmark m : marks) {
            String label = m.label.isEmpty() ? "…" : m.label;
            labels.add(label + "  ·  " + Math.round(m.fraction * 100) + "%");
            depths.add(1);
        }
        Ui.choose(this, getString(R.string.reader_bookmarks), labels, depths, -1, new Ui.ChooseListener() {
            @Override
            public void chose(int which) {
                if (which == 0) {
                    if (here.isEmpty()) {
                        Store.Bookmark b = new Store.Bookmark();
                        b.cfi = cfiHere();
                        b.fraction = fractionHere();
                        int chapter = chapterAt(sectionAt);
                        b.label = chapter < 0 ? "" : tocEntries().get(chapter).title;
                        b.at = System.currentTimeMillis();
                        marks.add(b);
                    } else {
                        marks.removeAll(here);
                    }
                    store.setBookmarks(md5, marks);
                    Ui.toast(ReaderActivity.this, getString(here.isEmpty() ? R.string.reader_bookmark_added : R.string.reader_bookmark_removed));
                    return;
                }
                if (marks.isEmpty()) return;
                menu.setVisibility(View.GONE);
                goCfi(marks.get(which - 1).cfi);
            }
        });
    }

    /** Opens the page a CFI names. */
    private void goCfi(final String cfi) {
        if (busy) return;
        busy = true;
        final int w = view.getWidth();
        final int h = view.getHeight();
        App.WORK.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    Cfi.Parsed parsed = Cfi.parse(cfi);
                    Book.Section s = book.sectionOf(parsed, opf);
                    if (s != null) {
                        int index = book.indexOf(s);
                        layOut(index, w, h);
                        page = pager.pageOf(flow.posOf(Cfi.resolveNearest(flow.root, parsed)));
                    }
                } catch (IOException | RuntimeException ignored) {
                    // Stays where it was.
                }
                main.post(new Runnable() {
                    @Override
                    public void run() {
                        busy = false;
                        aheadAsked = -1;
                        show(true);
                    }
                });
            }
        });
    }

    /** A place by its share of the book: the start, then every tenth. */
    private void jump() {
        if (book == null || pager == null || busy) return;
        List<String> labels = new ArrayList<>();
        List<Integer> depths = new ArrayList<>();
        for (int i = 0; i < 10; i++) {
            labels.add(i == 0 ? getString(R.string.reader_jump_start) : (i * 10) + "%");
            depths.add(0);
        }
        int current = Math.min(9, (int) Math.floor(fractionHere() * 10));
        Ui.choose(this, getString(R.string.reader_jump), labels, depths, current, new Ui.ChooseListener() {
            @Override
            public void chose(int which) {
                menu.setVisibility(View.GONE);
                if (which == 0) {
                    goSection(firstLinear(), 0, null);
                    return;
                }
                double[] at = book.sectionAt(which / 10.0);
                goSection((int) at[0], at[1], null);
            }
        });
    }

    private List<Book.TocEntry> tocEntries;
    /** The table's entries that name a section, and each one's index in book.sections. */
    private final List<Integer> tocSections = new ArrayList<>();

    private List<Book.TocEntry> tocEntries() {
        if (tocEntries == null) {
            tocEntries = new ArrayList<>();
            tocSections.clear();
            for (Book.TocEntry e : book.toc()) {
                if (e.section < 0) continue;
                try {
                    tocSections.add(book.indexOf(book.section(e.section)));
                } catch (RuntimeException ex) {
                    continue;
                }
                tocEntries.add(e);
            }
        }
        return tocEntries;
    }

    /** The entry the section on screen falls under: the last one at or before it, -1 for none. */
    private int chapterAt(int section) {
        if (book == null || section < 0) return -1;
        List<Book.TocEntry> entries = tocEntries();
        int best = -1;
        for (int i = 0; i < entries.size(); i++) {
            int s = tocSections.get(i);
            if (s <= section && (best < 0 || s >= tocSections.get(best))) best = i;
        }
        return best;
    }

    private void toc() {
        if (book == null) return;
        final List<Book.TocEntry> entries = tocEntries();
        List<String> names = new ArrayList<>();
        List<Integer> depths = new ArrayList<>();
        for (Book.TocEntry e : entries) {
            names.add(e.title.isEmpty() ? "…" : e.title);
            depths.add(Math.min(e.depth, 4));
        }
        if (entries.isEmpty()) return;
        Ui.choose(this, getString(R.string.reader_toc), names, depths, chapterAt(sectionAt), new Ui.ChooseListener() {
            @Override
            public void chose(int which) {
                menu.setVisibility(View.GONE);
                go(entries.get(which));
            }
        });
    }

    private void go(final Book.TocEntry e) {
        if (busy) return;
        busy = true;
        final int w = view.getWidth();
        final int h = view.getHeight();
        App.WORK.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    Book.Section s = book.section(e.section);
                    int index = book.indexOf(s);
                    layOut(index, w, h);
                    page = e.fragment == null ? 0 : pager.pageOf(flow.posOfId(e.fragment));
                } catch (IOException ignored) {
                    // Stays where it was.
                }
                main.post(new Runnable() {
                    @Override
                    public void run() {
                        busy = false;
                        aheadAsked = -1;
                        show(true);
                    }
                });
            }
        });
    }
}
