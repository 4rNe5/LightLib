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
    private int marginX;
    private int marginTop;
    private int rubyRoom;
    private final TextPaint footPaint = new TextPaint(Paint.ANTI_ALIAS_FLAG);
    private final Paint imagePaint = new Paint(Paint.FILTER_BITMAP_FLAG | Paint.DITHER_FLAG);
    private final Rect target = new Rect();
    private Bitmap cached;
    private String cachedPath;

    public PageView(Context context) {
        super(context);
        setBackgroundColor(0xFFFFFFFF);
        footPaint.setColor(0xFF000000);
        footPaint.setTextSize(13 * context.getResources().getDisplayMetrics().scaledDensity);
        footPaint.setTypeface(dev.arne5.lightlib.eink.App.serif(context));
    }

    /** [rubyRoom]: how far over a slice its first line's ruby reaches (the line gap above it). */
    public void setMargins(int x, int top, int rubyRoom) {
        marginX = x;
        marginTop = top;
        this.rubyRoom = rubyRoom;
    }

    /** The height of the line at the foot (kept out of the pages). */
    public int footerHeight() {
        Paint.FontMetrics m = footPaint.getFontMetrics();
        return Math.round((m.descent - m.ascent) * 2f);
    }

    public void show(Book book, Pager.Page page, String footer) {
        this.book = book;
        this.page = page;
        this.footer = footer == null ? "" : footer;
        invalidate();
    }

    @Override
    protected void onDraw(Canvas canvas) {
        canvas.drawColor(0xFFFFFFFF);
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
            float w = footPaint.measureText(footer);
            Paint.FontMetrics m = footPaint.getFontMetrics();
            canvas.drawText(footer, (getWidth() - w) / 2, getHeight() - footerHeight() / 2f + (-m.ascent - m.descent) / 2, footPaint);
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
