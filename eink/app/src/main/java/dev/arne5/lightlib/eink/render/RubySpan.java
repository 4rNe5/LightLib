package dev.arne5.lightlib.eink.render;

import android.graphics.Canvas;
import android.graphics.Paint;
import android.text.style.ReplacementSpan;

/**
 * Ruby (furigana) over its base: the base drawn as text, the reading half
 * its size in the line gap above, the wider of the two setting the width.
 * The base is one piece: a line does not break inside it.
 */
final class RubySpan extends ReplacementSpan {
    private final String ruby;
    static final float SCALE = 0.5f;

    RubySpan(String ruby) {
        this.ruby = ruby;
    }

    @Override
    public int getSize(Paint paint, CharSequence text, int start, int end, Paint.FontMetricsInt fm) {
        float base = paint.measureText(text, start, end);
        float size = paint.getTextSize();
        paint.setTextSize(size * SCALE);
        float top = paint.measureText(ruby);
        paint.setTextSize(size);
        if (fm != null) {
            Paint.FontMetricsInt m = paint.getFontMetricsInt();
            fm.ascent = m.ascent;
            fm.descent = m.descent;
            fm.top = m.top;
            fm.bottom = m.bottom;
            fm.leading = m.leading;
        }
        return (int) Math.ceil(Math.max(base, top));
    }

    @Override
    public void draw(Canvas canvas, CharSequence text, int start, int end, float x, int top, int y, int bottom,
            Paint paint) {
        float base = paint.measureText(text, start, end);
        float size = paint.getTextSize();
        paint.setTextSize(size * SCALE);
        float rubyWidth = paint.measureText(ruby);
        paint.setTextSize(size);
        float width = Math.max(base, rubyWidth);
        canvas.drawText(text, start, end, x + (width - base) / 2, y, paint);
        Paint.FontMetrics m = paint.getFontMetrics();
        boolean bold = paint.isFakeBoldText();
        paint.setFakeBoldText(false);
        paint.setTextSize(size * SCALE);
        Paint.FontMetrics r = paint.getFontMetrics();
        // Just over the base's glyphs (its ascent), in the gap of the line above.
        float rubyBase = y + m.ascent * 0.92f - r.descent;
        if (ruby.length() > 1 && rubyWidth < base) {
            // Spread over a wider base, as Japanese books set it.
            float step = base / ruby.length();
            float glyph = rubyWidth / ruby.length();
            for (int i = 0; i < ruby.length(); i++) {
                canvas.drawText(ruby, i, i + 1, x + (width - base) / 2 + step * i + (step - glyph) / 2, rubyBase, paint);
            }
        } else {
            canvas.drawText(ruby, x + (width - rubyWidth) / 2, rubyBase, paint);
        }
        paint.setTextSize(size);
        paint.setFakeBoldText(bold);
    }
}
