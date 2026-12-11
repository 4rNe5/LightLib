package dev.arne5.lightlib.eink.render;

import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Typeface;
import android.graphics.drawable.BitmapDrawable;
import android.content.res.Resources;
import android.text.Layout;
import android.text.SpannableStringBuilder;
import android.text.Spanned;
import android.text.StaticLayout;
import android.text.TextPaint;
import android.text.style.AlignmentSpan;
import android.text.style.ImageSpan;
import android.text.style.RelativeSizeSpan;
import android.text.style.StyleSpan;
import android.text.style.SubscriptSpan;
import android.text.style.SuperscriptSpan;

import java.util.ArrayList;
import java.util.List;

import dev.arne5.lightlib.eink.epub.Book;
import dev.arne5.lightlib.eink.epub.Flow;

/**
 * A section's flow cut into pages of the screen's size: paragraphs laid
 * out by StaticLayout (line breaking by the platform, CJK rules included)
 * and split between pages at line boundaries; a picture scaled to fit,
 * on a page of its own when it is a full-page illustration.
 */
public final class Pager {
    public static final class Settings {
        public Typeface typeface;
        public float textSize;
        public float lineSpacing;
        public boolean ruby;
        public float density;
        /** Text drawn heavier (a thin serif is faint on a panel). */
        public boolean bold;
        /** Space after a paragraph, in pixels (0: none of the reader's own). */
        public int paragraphGap;
    }

    /** What a page shows: slices of laid-out blocks, top to bottom. */
    public static final class Slice {
        public final Layout layout;
        public final int firstLine;
        public final int endLine;
        public final Flow.ImageBlock image;
        public final int width;
        public final int height;
        /** Where the slice's top is on the page. */
        public final int y;

        Slice(Layout layout, int firstLine, int endLine, int y, int height) {
            this.layout = layout;
            this.firstLine = firstLine;
            this.endLine = endLine;
            this.image = null;
            this.width = layout.getWidth();
            this.height = height;
            this.y = y;
        }

        Slice(Flow.ImageBlock image, int width, int height, int y) {
            this.layout = null;
            this.firstLine = 0;
            this.endLine = 0;
            this.image = image;
            this.width = width;
            this.height = height;
            this.y = y;
        }
    }

    public static final class Page {
        public final List<Slice> slices = new ArrayList<>();
        /** The flow position its first line shows. */
        public final Flow.Pos start;

        Page(Flow.Pos start) {
            this.start = start;
        }
    }

    public final List<Page> pages = new ArrayList<>();
    private final int width;
    private final int height;
    private final Settings settings;
    private final Book book;
    private final Resources resources;

    private Page page;
    private int y;

    public Pager(Flow flow, Book book, Resources resources, int width, int height, Settings settings) {
        this.width = width;
        this.height = height;
        this.settings = settings;
        this.book = book;
        this.resources = resources;
        TextPaint paint = new TextPaint(TextPaint.ANTI_ALIAS_FLAG | TextPaint.SUBPIXEL_TEXT_FLAG);
        paint.setColor(0xFF000000);
        paint.setTypeface(settings.typeface);
        paint.setTextSize(settings.textSize);
        paint.setFakeBoldText(settings.bold);
        float lineHeight = settings.textSize * settings.lineSpacing;
        // Room over the first line of a page for its ruby.
        int top = settings.ruby ? Math.round(settings.textSize * 0.55f) : 0;

        page = new Page(new Flow.Pos(0, 0));
        y = top;
        for (int b = 0; b < flow.blocks.size(); b++) {
            Flow.Block block = flow.blocks.get(b);
            if (block instanceof Flow.ImageBlock) {
                image(b, (Flow.ImageBlock) block, top);
                continue;
            }
            Flow.TextBlock t = (Flow.TextBlock) block;
            Layout layout = layout(t, paint);
            if (t.heading > 0 && y > top) y += Math.round(lineHeight * 0.8f);
            int line = 0;
            int count = layout.getLineCount();
            while (line < count) {
                int from = layout.getLineTop(line);
                int end = line;
                while (end < count && layout.getLineBottom(end) - from <= height - y) end++;
                if (end == line) {
                    if (y > top) {
                        newPage(new Flow.Pos(b, layout.getLineStart(line)), top);
                        continue;
                    }
                    end = line + 1; // a line taller than the page: on a page of its own
                }
                int h = layout.getLineBottom(end - 1) - from;
                page.slices.add(new Slice(layout, line, end, y, h));
                y += h;
                line = end;
                if (line < count) newPage(new Flow.Pos(b, layout.getLineStart(line)), top);
            }
            if (t.heading > 0) y += Math.round(lineHeight * 0.4f);
            // (A blank paragraph is the book's own space: none added to it.)
            else if (settings.paragraphGap > 0 && !blank(t.text) && y > top) y += settings.paragraphGap;
        }
        if (!page.slices.isEmpty() || pages.isEmpty()) pages.add(page);
    }

    /** Nothing but spaces (the ideographic one too): a paragraph kept as an empty line. */
    static boolean blank(CharSequence text) {
        for (int i = 0; i < text.length(); i++) {
            char c = text.charAt(i);
            if (!Character.isWhitespace(c) && c != '\u3000' && c != '\u00A0') return false;
        }
        return true;
    }

    private void newPage(Flow.Pos start, int top) {
        pages.add(page);
        page = new Page(start);
        y = top;
    }

    private void image(int b, Flow.ImageBlock block, int top) {
        int[] size = imageSize(block.path);
        int w = size[0];
        int h = size[1];
        if (w <= 0 || h <= 0) return;
        float scale = Math.min(1f * width / w, 1f * (height - top) / h);
        // Small pictures are not blown up past twice their size.
        scale = Math.min(scale, 2f * settings.density);
        int sw = Math.max(1, Math.round(w * scale));
        int sh = Math.max(1, Math.round(h * scale));
        boolean full = sh > height * 0.6f;
        if ((y > top && sh > height - y) || (full && y > top)) newPage(new Flow.Pos(b, 0), top);
        page.slices.add(new Slice(block, sw, sh, y));
        y += sh;
        if (full) newPage(new Flow.Pos(b + 1, 0), top);
    }

    private int[] imageSize(String path) {
        try {
            byte[] bytes = book.bytes(path);
            BitmapFactory.Options o = new BitmapFactory.Options();
            o.inJustDecodeBounds = true;
            BitmapFactory.decodeByteArray(bytes, 0, bytes.length, o);
            return new int[] {o.outWidth, o.outHeight};
        } catch (Exception e) {
            return new int[] {0, 0};
        }
    }

    private Layout layout(Flow.TextBlock t, TextPaint paint) {
        SpannableStringBuilder sb = new SpannableStringBuilder(t.text);
        int n = sb.length();
        for (Flow.Run r : t.runs) {
            if (r.start >= n) continue;
            int end = Math.min(r.end, n);
            if (r.ruby != null && settings.ruby) {
                sb.setSpan(new RubySpan(r.ruby), r.start, end, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
            }
            if (r.image != null) {
                ImageSpan glyph = glyph(r.image);
                if (glyph != null) sb.setSpan(glyph, r.start, end, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
            }
            if ((r.style & (Flow.BOLD | Flow.EMPHASIS)) != 0) {
                sb.setSpan(new StyleSpan(Typeface.BOLD), r.start, end, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
            }
            if ((r.style & Flow.ITALIC) != 0) {
                sb.setSpan(new StyleSpan(Typeface.ITALIC), r.start, end, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
            }
            if ((r.style & Flow.SMALL) != 0) {
                sb.setSpan(new RelativeSizeSpan(0.83f), r.start, end, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
            }
            if ((r.style & Flow.SUP) != 0) {
                sb.setSpan(new SuperscriptSpan(), r.start, end, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
                sb.setSpan(new RelativeSizeSpan(0.7f), r.start, end, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
            }
            if ((r.style & Flow.SUB) != 0) {
                sb.setSpan(new SubscriptSpan(), r.start, end, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
                sb.setSpan(new RelativeSizeSpan(0.7f), r.start, end, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
            }
        }
        if (t.heading > 0 && n > 0) {
            float size = t.heading <= 1 ? 1.4f : t.heading == 2 ? 1.25f : 1.1f;
            sb.setSpan(new RelativeSizeSpan(size), 0, n, Spanned.SPAN_INCLUSIVE_INCLUSIVE);
            sb.setSpan(new StyleSpan(Typeface.BOLD), 0, n, Spanned.SPAN_INCLUSIVE_INCLUSIVE);
        }
        Layout.Alignment align = t.align == 1 ? Layout.Alignment.ALIGN_CENTER
                : t.align == 2 ? Layout.Alignment.ALIGN_OPPOSITE : Layout.Alignment.ALIGN_NORMAL;
        if (n > 0 && t.align != 0) sb.setSpan(new AlignmentSpan.Standard(align), 0, n, Spanned.SPAN_INCLUSIVE_INCLUSIVE);
        // A blank line keeps one line's height.
        CharSequence text = n == 0 ? " " : sb;
        return new StaticLayout(text, paint, width, Layout.Alignment.ALIGN_NORMAL, settings.lineSpacing, 0f, false);
    }

    private ImageSpan glyph(String path) {
        try {
            byte[] bytes = book.bytes(path);
            Bitmap bm = BitmapFactory.decodeByteArray(bytes, 0, bytes.length);
            if (bm == null) return null;
            BitmapDrawable d = new BitmapDrawable(resources, bm);
            int h = Math.round(settings.textSize);
            int w = Math.max(1, Math.round(h * bm.getWidth() / (float) Math.max(1, bm.getHeight())));
            d.setBounds(0, 0, w, h);
            return new ImageSpan(d, ImageSpan.ALIGN_BASELINE);
        } catch (Exception e) {
            return null;
        }
    }

    /** The page that shows [pos]. */
    public int pageOf(Flow.Pos pos) {
        int found = 0;
        for (int i = 0; i < pages.size(); i++) {
            Flow.Pos s = pages.get(i).start;
            if (s.block < pos.block || (s.block == pos.block && s.offset <= pos.offset)) found = i;
            else break;
        }
        return found;
    }
}
