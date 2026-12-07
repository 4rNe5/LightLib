package dev.arne5.lightlib.eink.ui;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapShader;
import android.graphics.Canvas;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.Shader;
import android.graphics.Typeface;
import android.text.Layout;
import android.text.StaticLayout;
import android.text.TextPaint;
import android.view.View;

import dev.arne5.lightlib.eink.App;

/**
 * A book's cover with round corners, as the phone app shows them; a book
 * without one gets a plain card with its title, as the app's own made-up
 * covers have. Drawn by a shader: no clipping, nothing kept off screen.
 */
final class CoverView extends View {
    private final Paint image = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG | Paint.DITHER_FLAG);
    private final Paint fill = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint edge = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final TextPaint words = new TextPaint(Paint.ANTI_ALIAS_FLAG);
    private final RectF box = new RectF();
    private final Matrix matrix = new Matrix();
    private final float radius;
    private Bitmap bitmap;
    private String title = "";
    private StaticLayout titleLayout;

    CoverView(Context c, float radiusDp) {
        super(c);
        radius = Ui.dp(c, radiusDp);
        fill.setColor(Ui.CARD);
        edge.setStyle(Paint.Style.STROKE);
        edge.setStrokeWidth(Math.max(1, Ui.dp(c, 1)));
        edge.setColor(Ui.RULE);
        words.setColor(Ui.INK);
        words.setTypeface(Typeface.create(App.serif(c), Typeface.BOLD));
    }

    void set(Bitmap bm, String title) {
        String t = title == null ? "" : title;
        if (bm == bitmap && t.equals(this.title)) return;
        bitmap = bm;
        this.title = t;
        titleLayout = null;
        image.setShader(bm == null ? null : new BitmapShader(bm, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP));
        invalidate();
    }

    @Override
    protected void onDraw(Canvas canvas) {
        int w = getWidth(), h = getHeight();
        if (w == 0 || h == 0) return;
        box.set(0, 0, w, h);
        if (bitmap != null) {
            // Fills the box, cut at the sides or the foot (a cover is taller than wide).
            float scale = Math.max(w / (float) bitmap.getWidth(), h / (float) bitmap.getHeight());
            matrix.setScale(scale, scale);
            matrix.postTranslate((w - bitmap.getWidth() * scale) / 2f, 0);
            image.getShader().setLocalMatrix(matrix);
            canvas.drawRoundRect(box, radius, radius, image);
        } else {
            canvas.drawRoundRect(box, radius, radius, fill);
            if (titleLayout == null || titleLayout.getWidth() != w - 2 * pad()) {
                words.setTextSize(Math.max(Ui.dp(getContext(), 11), Math.min(w / 7f, Ui.dp(getContext(), 20))));
                titleLayout = new StaticLayout(title, words, Math.max(1, w - 2 * pad()), Layout.Alignment.ALIGN_NORMAL, 1.1f, 0, false);
            }
            canvas.save();
            canvas.clipRect(pad(), pad(), w - pad(), h - pad());
            canvas.translate(pad(), pad());
            titleLayout.draw(canvas);
            canvas.restore();
        }
        box.inset(edge.getStrokeWidth() / 2, edge.getStrokeWidth() / 2);
        canvas.drawRoundRect(box, radius, radius, edge);
    }

    private int pad() {
        return Math.round(getWidth() * 0.1f);
    }
}
