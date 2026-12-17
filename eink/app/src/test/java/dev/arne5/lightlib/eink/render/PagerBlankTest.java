package dev.arne5.lightlib.eink.render;

import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

import org.junit.Test;

/** Which paragraphs get no added space after them: the book's own empty lines. */
public class PagerBlankTest {
    @Test
    public void emptyLinesAreBlank() {
        assertTrue(Pager.blank(""));
        assertTrue(Pager.blank(" "));
        assertTrue(Pager.blank("　"));
        assertTrue(Pager.blank(" \n"));
    }

    @Test
    public void textIsNot() {
        assertFalse(Pager.blank("　「はい」"));
        assertFalse(Pager.blank("a"));
        assertFalse(Pager.blank("……"));
    }
}
