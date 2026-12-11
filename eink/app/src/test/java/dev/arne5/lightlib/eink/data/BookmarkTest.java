package dev.arne5.lightlib.eink.data;

import static org.junit.Assert.assertEquals;

import org.json.JSONObject;
import org.junit.Test;

/** A bookmark is kept as JSON and read back the same; an old or broken one reads as empty. */
public class BookmarkTest {
    @Test
    public void roundTrip() throws Exception {
        Store.Bookmark b = new Store.Bookmark();
        b.cfi = "epubcfi(/6/14!/4/2/1:0)";
        b.fraction = 0.4213;
        b.label = "第二章";
        b.at = 1765400000000L;
        Store.Bookmark back = Store.Bookmark.fromJson(new JSONObject(b.toJson().toString()));
        assertEquals(b.cfi, back.cfi);
        assertEquals(b.fraction, back.fraction, 0);
        assertEquals(b.label, back.label);
        assertEquals(b.at, back.at);
    }

    @Test
    public void missingFields() throws Exception {
        Store.Bookmark back = Store.Bookmark.fromJson(new JSONObject("{}"));
        assertEquals("", back.cfi);
        assertEquals(0, back.fraction, 0);
        assertEquals("", back.label);
    }
}
