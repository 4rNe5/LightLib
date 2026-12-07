package dev.arne5.lightlib.eink.ui;

import android.app.Activity;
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
                if (menu.getVisibility() == View.VISIBLE) {
                    menu.setVisibility(View.GONE);
                } else if (x < 0.3f) {
                    turn(-1);
                } else if (x > 0.7f) {
                    turn(1);
                } else {
                    menu.setVisibility(View.VISIBLE);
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
        return s;
    }

    /** Lays out section [index] (book.sections) for a view of [w] x [h]. Off the main thread. */
    private void layOut(int index, int w, int h) throws IOException {
        Book.Section s = book.sections.get(index);
        if (flow == null || flowOf != index) {
            flow = new Flow(book.document(s), s.item.path);
            flowOf = index;
        }
        Pager.Settings settings = settings();
        int mx = Math.round(store.margin() * settings.density);
        int top = Math.round(Math.max(12, store.margin() * 0.6f) * settings.density);
        int rubyRoom = settings.ruby ? Math.round(settings.textSize * 0.55f) : 0;
        view.setMargins(mx, top, rubyRoom);
        int height = h - top - view.footerHeight();
        pager = new Pager(flow, book, getResources(), Math.max(50, w - 2 * mx), Math.max(50, height), settings);
        sectionAt = index;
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
        view.show(book, p, chapter < 0 ? null : tocEntries().get(chapter).title, foot);
        boolean last = adjacentLinear(sectionAt, 1) < 0 && page == pager.pages.size() - 1;
        String cfi = flow.cfiAt(s.cfi, p.start);
        if (record || last) {
            Sync.read(store, md5, cfi, fraction, last || fraction >= 0.995);
            main.removeCallbacks(push);
            main.postDelayed(push, PUSH_AFTER_MS);
        }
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

    @Override
    public boolean onKeyDown(int keyCode, KeyEvent event) {
        switch (keyCode) {
            case KeyEvent.KEYCODE_VOLUME_DOWN:
            case KeyEvent.KEYCODE_PAGE_DOWN:
            case KeyEvent.KEYCODE_DPAD_RIGHT:
            case KeyEvent.KEYCODE_DPAD_DOWN:
            case KeyEvent.KEYCODE_SPACE:
                turn(1);
                return true;
            case KeyEvent.KEYCODE_VOLUME_UP:
            case KeyEvent.KEYCODE_PAGE_UP:
            case KeyEvent.KEYCODE_DPAD_LEFT:
            case KeyEvent.KEYCODE_DPAD_UP:
                turn(-1);
                return true;
            case KeyEvent.KEYCODE_MENU:
                menu.setVisibility(menu.getVisibility() == View.VISIBLE ? View.GONE : View.VISIBLE);
                return true;
            default:
                return super.onKeyDown(keyCode, event);
        }
    }

    @Override
    public boolean onKeyUp(int keyCode, KeyEvent event) {
        // The volume keys turn pages: no volume panel.
        if (keyCode == KeyEvent.KEYCODE_VOLUME_DOWN || keyCode == KeyEvent.KEYCODE_VOLUME_UP) return true;
        return super.onKeyUp(keyCode, event);
    }

    // --- the menu ---------------------------------------------------------------

    private TextView menuSize;
    private Button menuSpacing;
    private Button menuMargins;
    private Button menuRuby;

    /**
     * The panel over the page's top: back to the shelf, the title, the
     * table of contents; under them how the page is set, each button
     * saying what it is at now.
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
        name.setPadding(Ui.dp(this, 12), 0, Ui.dp(this, 12), 0);
        top.addView(name, Ui.weight(1));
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

        LinearLayout set = new LinearLayout(this);
        menuSpacing = Ui.pill(this, "", false, new Runnable() {
            @Override
            public void run() {
                int s = store.lineSpacing();
                store.setLineSpacing(s >= 22 ? 15 : s + 2);
                relayout();
            }
        });
        set.addView(menuSpacing, Ui.margins(Ui.weight(1), this, 0, 0, 4, 0));
        menuMargins = Ui.pill(this, "", false, new Runnable() {
            @Override
            public void run() {
                int m = store.margin();
                store.setMargin(m >= 48 ? 12 : m + 12);
                relayout();
            }
        });
        set.addView(menuMargins, Ui.margins(Ui.weight(1), this, 4, 0, 4, 0));
        menuRuby = Ui.pill(this, "", false, new Runnable() {
            @Override
            public void run() {
                store.setRuby(!store.ruby());
                relayout();
            }
        });
        set.addView(menuRuby, Ui.margins(Ui.weight(1), this, 4, 0, 0, 0));
        box.addView(set, Ui.margins(Ui.fill(), this, 0, 10, 0, 0));
        refreshMenu();

        View rule = new View(this);
        rule.setBackgroundColor(Ui.INK);
        LinearLayout outer = new LinearLayout(this);
        outer.setOrientation(LinearLayout.VERTICAL);
        outer.addView(box);
        outer.addView(rule, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, Ui.dp(this, 2)));
        return outer;
    }

    /** Each setting's button says what it is at. */
    private void refreshMenu() {
        if (menuSize == null) return;
        menuSize.setText(String.valueOf(store.fontSize()));
        menuSpacing.setText(getString(R.string.reader_spacing) + " " + (store.lineSpacing() / 10) + "." + (store.lineSpacing() % 10));
        menuMargins.setText(getString(R.string.reader_margins) + " " + store.margin());
        menuRuby.setText(getString(R.string.reader_ruby) + " " + getString(store.ruby() ? R.string.reader_on : R.string.reader_off));
    }

    /** Lays the section out again (new settings) and keeps the place shown. */
    private void relayout() {
        refreshMenu();
        if (busy || pager == null) return;
        busy = true;
        final Flow.Pos at = pager.pages.get(page).start;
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
                        show(false);
                    }
                });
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
                        show(true);
                    }
                });
            }
        });
    }
}
