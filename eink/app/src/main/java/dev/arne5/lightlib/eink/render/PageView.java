package dev.arne5.lightlib.eink.render;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Rect;
import android.text.TextPaint;
import android.view.View;

import dev.arne5.lightlib.eink.epub.Book;

/**
 * One page, drawn still: black on white, no animation (an e-ink screen
 * shows every frame), the page's place in the book along the foot.
 */
public final class PageView extends View {
    private Pager.Page page;
    private Book book;
    private String footer = "";
    private String footerLeft = "";
    private int marginX;
    private int marginTop;
    private int rubyRoom;
    private final TextPaint footPaint = new TextPaint(Paint.ANTI_ALIAS_FLAG);
    private final Paint imagePaint = new Paint(Paint.FILTER_BITMAP_FLAG | Paint.DITHER_FLAG);
    private final Rect target = new Rect();
    private Bitmap cached;
    private String cachedPath;
    /** Over the page: the time on the left, the battery on the right ("" for no line). */
    private String statusLeft = "";
    private String statusRight = "";
    /** The panel shows black for a moment: what was left of earlier pages goes with it. */
    private boolean flashing;
    /** How long the black stays: long enough for the panel to draw it, not to be read. */
    private static final long FLASH_MS = 260;

    public PageView(Context context) {
        super(context);
        setBackgroundColor(0xFFFFFFFF);
        // The phone reader's foot: the chapter on the left, where one is on the right, grey and small.
        footPaint.setColor(0xFF555555);
        footPaint.setTextSize(13 * context.getResources().getDisplayMetrics().scaledDensity);
        footPaint.setTypeface(dev.arne5.lightlib.eink.App.serif(context));
    }

    /** [rubyRoom]: how far over a slice its first line's ruby reaches (the line gap above it). */
    public void setMargins(int x, int top, int rubyRoom) {
        marginX = x;
        marginTop = top;
        this.rubyRoom = rubyRoom;
    }

    /** The line over the page: [left] (the time) and [right] (the battery); both empty, none. */
    public void setStatus(String left, String right) {
        statusLeft = left == null ? "" : left;
        statusRight = right == null ? "" : right;
    }

    /** The height of the line over the page (the same as the foot's). */
    public int headerHeight() {
        return footerHeight();
    }

    /**
     * Clears the panel: the whole screen black, then the page again. A
     * panel updated a little at a time keeps traces of earlier pages; a
     * change of every pixel makes the controller redraw all of it, which
     * is what the reader's own "refresh" does on most of these devices.
     */
    public void flash() {
        flashing = true;
        invalidate();
        postDelayed(new Runnable() {
            @Override
            public void run() {
                flashing = false;
                invalidate();
            }
        }, FLASH_MS);
    }

    /** The height of the line at the foot (kept out of the pages). */
    public int footerHeight() {
        Paint.FontMetrics m = footPaint.getFontMetrics();
        return Math.round((m.descent - m.ascent) * 2f);
    }

    public void show(Book book, Pager.Page page, String footer) {
        show(book, page, null, footer);
    }

    /** A page, with [left] (the chapter) and [right] (the page, the percent) at its foot. */
    public void show(Book book, Pager.Page page, String left, String right) {
        this.book = book;
        this.page = page;
        this.footerLeft = left == null ? "" : left;
        this.footer = right == null ? "" : right;
        invalidate();
    }

    @Override
    protected void onDraw(Canvas canvas) {
        if (flashing) {
            canvas.drawColor(0xFF000000);
            return;
        }
        canvas.drawColor(0xFFFFFFFF);
        if (!statusLeft.isEmpty() || !statusRight.isEmpty()) {
            Paint.FontMetrics m = footPaint.getFontMetrics();
            float y = headerHeight() / 2f + (-m.ascent - m.descent) / 2;
            int x = Math.max(marginX, Math.round(16 * getResources().getDisplayMetrics().density));
            if (!statusLeft.isEmpty()) canvas.drawText(statusLeft, x, y, footPaint);
            if (!statusRight.isEmpty()) {
                canvas.drawText(statusRight, getWidth() - x - footPaint.measureText(statusRight), y, footPaint);
            }
        }
        if (page != null) {
            for (Pager.Slice s : page.slices) {
                if (s.layout != null) {
                    int from = s.layout.getLineTop(s.firstLine);
                    int to = s.layout.getLineBottom(s.endLine - 1);
                    canvas.save();
                    canvas.translate(marginX, marginTop + s.y - from);
                    // Ruby of the first line reaches into the gap over the slice
                    // (and no further: the lines before it are another page's).
                    canvas.clipRect(0, from - rubyRoom, s.layout.getWidth(), to);
                    s.layout.draw(canvas);
                    canvas.restore();
                } else if (s.image != null) {
                    Bitmap bm = bitmap(s.image.path, s.width, s.height);
                    if (bm != null) {
                        int x = marginX + (getWidth() - 2 * marginX - s.width) / 2;
                        target.set(x, marginTop + s.y, x + s.width, marginTop + s.y + s.height);
                        canvas.drawBitmap(bm, null, target, imagePaint);
                    }
                }
            }
        }
        if (!footer.isEmpty()) {
            Paint.FontMetrics m = footPaint.getFontMetrics();
            float y = getHeight() - footerHeight() / 2f + (-m.ascent - m.descent) / 2;
            float w = footPaint.measureText(footer);
            if (footerLeft.isEmpty()) {
                canvas.drawText(footer, (getWidth() - w) / 2, y, footPaint);
            } else {
                int x = Math.max(marginX, Math.round(16 * getResources().getDisplayMetrics().density));
                canvas.drawText(footer, getWidth() - x - w, y, footPaint);
                float room = getWidth() - 2 * x - w - footPaint.getTextSize() * 2;
                if (room > 0) {
                    CharSequence left = android.text.TextUtils.ellipsize(footerLeft, footPaint, room, android.text.TextUtils.TruncateAt.END);
                    canvas.drawText(left, 0, left.length(), x, y, footPaint);
                }
            }
        }
    }

    private Bitmap bitmap(String path, int w, int h) {
        if (path.equals(cachedPath) && cached != null) return cached;
        try {
            byte[] bytes = book.bytes(path);
            BitmapFactory.Options o = new BitmapFactory.Options();
            o.inJustDecodeBounds = true;
            BitmapFactory.decodeByteArray(bytes, 0, bytes.length, o);
            int sample = 1;
            while (o.outWidth / (sample * 2) >= w && o.outHeight / (sample * 2) >= h) sample *= 2;
            BitmapFactory.Options d = new BitmapFactory.Options();
            d.inSampleSize = sample;
            Bitmap bm = BitmapFactory.decodeByteArray(bytes, 0, bytes.length, d);
            if (cached != null && cached != bm) cached.recycle();
            cached = bm;
            cachedPath = path;
            return bm;
        } catch (Exception | OutOfMemoryError e) {
            return null;
        }
    }
}
