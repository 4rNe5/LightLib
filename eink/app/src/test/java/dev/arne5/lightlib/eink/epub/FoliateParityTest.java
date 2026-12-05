package dev.arne5.lightlib.eink.epub;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertTrue;

import java.io.File;
import java.nio.charset.Charset;
import java.nio.file.Files;
import java.util.ArrayList;
import java.util.IdentityHashMap;
import java.util.List;
import java.util.Map;

import org.json.JSONArray;
import org.json.JSONObject;
import org.junit.Test;

/**
 * The port against foliate-js itself: CFIs that foliate's epubcfi.js
 * (the phone's and the web's reader) wrote for sample points of real
 * books (in jsdom, the same XML parsing as a browser's), and what Java
 * writes and reads for the same points. Every section's own CFI, every
 * point's CFI, and every CFI read back to its point must agree.
 *
 * Committed: books of the public EPUB test set in third_party/epubx
 * (src/test/resources/parity). More books: -Dparity.dir=DIR with
 * DIR/books/NAME.epub and DIR/json/NAME.json (tool: eink/tool/foliate_cfis.mjs).
 */
public class FoliateParityTest {
    private static final Charset UTF8 = Charset.forName("UTF-8");

    @Test
    public void publicBooks() throws Exception {
        File fixtures = new File("src/test/resources/parity");
        File books = new File("../../third_party/epubx/test/res/std");
        int samples = 0;
        File[] all = fixtures.listFiles();
        assertTrue("no fixtures", all != null && all.length > 0);
        for (File json : all) {
            String name = json.getName().replace(".json", "");
            samples += check(new File(books, name + ".epub"), json);
        }
        assertTrue(samples > 500);
    }

    @Test
    public void moreBooks() throws Exception {
        String dir = System.getProperty("parity.dir");
        if (dir == null || dir.isEmpty()) return;
        File[] all = new File(dir, "json").listFiles();
        if (all == null) return;
        int samples = 0;
        for (File json : all) {
            String name = json.getName().replace(".json", "");
            File epub = new File(new File(dir, "books"), name + ".epub");
            if (epub.exists()) samples += check(epub, json);
        }
        System.out.println("parity: " + samples + " samples agree");
    }

    /**
     * On the same books: every character a page shows comes back from the
     * CFI written for it, and a page made from a foliate CFI starts where
     * foliate's point is.
     */
    @Test
    public void flowsRoundTrip() throws Exception {
        String dir = System.getProperty("parity.dir");
        List<File> epubs = new ArrayList<>();
        File[] pub = new File("../../third_party/epubx/test/res/std").listFiles();
        if (pub != null) for (File f : pub) if (f.getName().endsWith(".epub")) epubs.add(f);
        if (dir != null && !dir.isEmpty()) {
            File[] own = new File(dir, "books").listFiles();
            if (own != null) for (File f : own) if (f.getName().endsWith(".epub")) epubs.add(f);
        }
        int chars = 0;
        int sections = 0;
        for (File epub : epubs) {
            Book book;
            try {
                book = new Book(epub);
            } catch (Exception e) {
                continue; // not a book this reader opens (a broken zip)
            }
            try {
                Dom.Element opf = book.packageDocument();
                for (Book.Section s : book.sections) {
                    String type = s.item.mediaType == null ? "" : s.item.mediaType;
                    if (!type.contains("html")) continue;
                    Dom.Element doc = book.document(s);
                    Flow flow = new Flow(doc, s.item.path);
                    sections++;
                    for (int b = 0; b < flow.blocks.size(); b++) {
                        if (!(flow.blocks.get(b) instanceof Flow.TextBlock)) continue;
                        Flow.TextBlock t = (Flow.TextBlock) flow.blocks.get(b);
                        for (int i = 0; i < t.text.length(); i++) {
                            if (!(t.nodeAt(i) instanceof Dom.Text)) continue;
                            String cfi = flow.cfiAt(s.cfi, new Flow.Pos(b, i));
                            Flow.Pos back = flow.posOf(Cfi.resolveLocal(doc, Cfi.parse(cfi), false));
                            assertEquals(epub.getName() + " " + s.item.path + " " + cfi, b + ":" + i, back.toString());
                            // And the section it names.
                            assertEquals(s.index, book.sectionOf(Cfi.parse(cfi), opf).index);
                            chars++;
                            // (Every 7th character: the books are long.)
                            i += 6;
                        }
                    }
                }
            } finally {
                book.close();
            }
        }
        System.out.println("flows: " + sections + " sections, " + chars + " characters round-trip");
        assertTrue(chars > 1000);
    }

    private static int check(File epub, File json) throws Exception {
        JSONObject ref = new JSONObject(new String(Files.readAllBytes(json.toPath()), UTF8));
        Book book = new Book(epub);
        int n = 0;
        List<String> misses = new ArrayList<>();
        try {
            JSONArray sections = ref.getJSONArray("sections");
            for (int i = 0; i < sections.length(); i++) {
                JSONObject s = sections.getJSONObject(i);
                Book.Section section = book.section(s.getInt("index"));
                assertEquals(epub.getName() + " section " + s.getInt("index"), s.getString("cfi"), section.cfi);
                if (!s.optBoolean("ok", true)) continue;
                Dom.Element doc = book.document(section);
                List<Dom.Text> texts = new ArrayList<>();
                collect(doc, texts);
                Map<Dom.Text, Integer> at = new IdentityHashMap<>();
                int total = 0;
                for (Dom.Text t : texts) {
                    at.put(t, total);
                    total += t.value.length();
                }
                if (s.has("textLength")) {
                    assertEquals(epub.getName() + " " + section.item.path + " text length", s.getInt("textLength"), total);
                }
                JSONArray points = s.getJSONArray("samples");
                for (int k = 0; k < points.length(); k++) {
                    JSONObject p = points.getJSONObject(k);
                    int g = p.getInt("g");
                    String want = p.getString("cfi");
                    // Java's CFI for the same point.
                    Dom.Text node = null;
                    int off = 0;
                    for (Dom.Text t : texts) {
                        int a = at.get(t);
                        if (g >= a && g < a + t.value.length()) {
                            node = t;
                            off = g - a;
                            break;
                        }
                    }
                    String got = node == null ? "(no node)" : Cfi.of(section.cfi, node, off);
                    // And foliate's CFI read here.
                    Cfi.Point point = Cfi.resolveLocal(doc, Cfi.parse(want), false);
                    int back = point != null && point.node instanceof Dom.Text
                            ? at.get(point.node) + point.offset : -1;
                    if (!want.equals(got) || back != g) {
                        if (misses.size() < 8) misses.add(section.item.path + " g=" + g + " want " + want + " got " + got + " back " + back);
                        else misses.add("");
                    }
                    n++;
                }
            }
        } finally {
            book.close();
        }
        assertEquals(epub.getName() + ": " + misses, 0, misses.size());
        return n;
    }

    private static void collect(Dom.Element e, List<Dom.Text> out) {
        for (Dom.Node c : e.children) {
            if (c instanceof Dom.Text) out.add((Dom.Text) c);
            else collect((Dom.Element) c, out);
        }
    }
}
