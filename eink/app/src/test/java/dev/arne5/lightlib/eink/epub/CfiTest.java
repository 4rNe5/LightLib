package dev.arne5.lightlib.eink.epub;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertSame;
import static org.junit.Assert.assertTrue;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

import org.junit.Test;

/**
 * The CFI port against what foliate-js writes and reads: the positions
 * below are the shapes the phone saved to the account (range CFIs whose
 * start is the page's first node), and every character of a page made
 * here goes to a CFI and back to itself.
 */
public class CfiTest {
    private static final String DOC = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
            + "<!DOCTYPE html>\n"
            + "<html xmlns=\"http://www.w3.org/1999/xhtml\" xmlns:epub=\"http://www.idpf.org/2007/ops\">\n"
            + "<head><title>t</title></head>\n"
            + "<body>\n"
            + "<div class=\"main\" id=\"toc-s008\">\n"
            + "<p>第一章</p>\n"
            + "<p>　<ruby>純<rt>じゅん</rt></ruby>太郎は<!-- note -->歩いた。</p>\n"
            + "<p><br/></p>\n"
            + "<p>「あ&amp;い」<span class=\"em-sesame\">強</span>く<![CDATA[言]]>った。</p>\n"
            + "</div>\n"
            + "</body>\n"
            + "</html>\n";

    private static List<Dom.Text> texts(Dom.Element e, List<Dom.Text> out) {
        for (Dom.Node n : e.children) {
            if (n instanceof Dom.Text) out.add((Dom.Text) n);
            else texts((Dom.Element) n, out);
        }
        return out;
    }

    @Test
    public void parsesAndWritesFoliatesShapes() {
        for (String cfi : Arrays.asList(
                "epubcfi(/6/52!/4/2/14/1:20)",
                "epubcfi(/6/88!/4/2[toc-s008]/2/2)",
                "epubcfi(/6/2[cover]!/4/2[a^]b]/3:0)")) {
            Cfi.Parsed p = Cfi.parse(cfi);
            assertEquals(cfi, Cfi.toString(p.paths));
        }
        Cfi.Parsed range = Cfi.parse("epubcfi(/6/52!/4,/2,/26/1:20)");
        assertTrue(range.isRange());
        assertEquals("epubcfi(/6/52!/4/2)", Cfi.toString(range.collapse(false)));
        assertEquals("epubcfi(/6/52!/4/26/1:20)", Cfi.toString(range.collapse(true)));
        Cfi.Parsed empty = Cfi.parse("epubcfi(/6/88!/4/2[toc-s008],,/2/2)");
        assertEquals("epubcfi(/6/88!/4/2[toc-s008])", Cfi.toString(empty.collapse(false)));
        assertEquals(88, Cfi.top(empty).get(1).index);
    }

    @Test
    public void numbersChildrenAsFoliate() throws Exception {
        Dom.Element html = Dom.parse(DOC);
        // html: text, head, text, body, text  ->  head 2, body 4.
        Dom.Element body = html.first("body");
        Cfi.Point p = Cfi.partsToNode(html, Cfi.parse("epubcfi(/4)").paths.get(0));
        assertSame(body, p.node);
        // The id assertion wins over the numbers.
        Dom.Element div = body.first("div");
        assertSame(div, Cfi.partsToNode(html, Cfi.parse("epubcfi(/4/99[toc-s008])").paths.get(0)).node);
        // A comment does not split the text: "太郎は" and "歩いた。" are one node.
        Dom.Element p2 = div.elements().get(1);
        Dom.Text after = (Dom.Text) p2.children.get(2);
        assertEquals("太郎は歩いた。", after.toString());
        // CDATA joins its neighbours too.
        Dom.Element p4 = div.elements().get(3);
        assertEquals("く言った。", p4.children.get(2).toString());
        assertEquals("「あ&い」", p4.children.get(0).toString());
    }

    @Test
    public void everyShownCharacterComesBackFromItsCfi() throws Exception {
        Dom.Element html = Dom.parse(DOC);
        Flow flow = new Flow(html, "OEBPS/text/p.xhtml");
        String section = "epubcfi(/6/14)";
        int checked = 0;
        for (int b = 0; b < flow.blocks.size(); b++) {
            Flow.Block block = flow.blocks.get(b);
            if (!(block instanceof Flow.TextBlock)) continue;
            Flow.TextBlock t = (Flow.TextBlock) block;
            for (int i = 0; i < t.text.length(); i++) {
                if (!(t.nodeAt(i) instanceof Dom.Text)) continue;
                String cfi = flow.cfiAt(section, new Flow.Pos(b, i));
                Cfi.Point point = Cfi.resolveLocal(html, Cfi.parse(cfi), false);
                assertNotNull(cfi, point);
                Flow.Pos back = flow.posOf(point);
                assertEquals(cfi, b + ":" + i, back.toString());
                checked++;
            }
        }
        assertTrue(checked > 20);
    }

    @Test
    public void readsWhatThePageShows() throws Exception {
        Flow flow = new Flow(Dom.parse(DOC), "OEBPS/text/p.xhtml");
        List<String> shown = new ArrayList<>();
        for (Flow.Block b : flow.blocks) shown.add(((Flow.TextBlock) b).text.toString());
        assertEquals(Arrays.asList("第一章", "　純太郎は歩いた。", "\n", "「あ&い」強く言った。"), shown);
        Flow.TextBlock second = (Flow.TextBlock) flow.blocks.get(1);
        Flow.Run ruby = second.runs.get(0);
        assertEquals("じゅん", ruby.ruby);
        assertEquals("純", second.text.substring(ruby.start, ruby.end));
        // The page that starts at the heading is the div's first p's text.
        assertEquals("epubcfi(/6/14!/4/2[toc-s008]/2/1:0)", flow.cfiAt("epubcfi(/6/14)", new Flow.Pos(0, 0)));
        // A blank line has no text of its own: the text after it, on the same page.
        assertEquals("epubcfi(/6/14!/4/2[toc-s008]/8/1:0)", flow.cfiAt("epubcfi(/6/14)", new Flow.Pos(2, 0)));
    }

    @Test
    public void glyphPicturesReadAsTheApp() throws Exception {
        Dom.Element img = Dom.parse("<img class=\"gaiji\" alt=\"ア濁点\" src=\"g.png\"/>");
        assertEquals("ア゙", Flow.glyphOf(img));
        assertEquals("!!?", Flow.glyphOf(Dom.parse("<img alt=\"!!?\" src=\"g.png\"/>")));
        assertEquals(null, Flow.glyphOf(Dom.parse("<img alt=\"絵\" src=\"p.jpg\"/>")));
        assertEquals("", Flow.glyphOf(Dom.parse("<img class=\"gaiji-line\" alt=\"\" src=\"g.png\"/>")));
    }

    @Test
    public void aPlaceInTheOriginalFindsItsParagraphInTheTranslatedCopy() throws Exception {
        // The phone's place: in the text after the ruby of the second paragraph.
        Dom.Element original = Dom.parse(DOC);
        Cfi.Parsed place = Cfi.parse("epubcfi(/6/8!/4/2[toc-s008]/4/3:2)");
        Cfi.Point exact = Cfi.resolveNearest(original, place);
        assertTrue(exact.node instanceof Dom.Text);
        assertEquals("太郎は歩いた。", ((Dom.Text) exact.node).value.toString());

        // The copy made for the e-ink reader: that paragraph is one line of Korean.
        Dom.Element copy = Dom.parse(DOC.replace(
                "<p>　<ruby>純<rt>じゅん</rt></ruby>太郎は<!-- note -->歩いた。</p>",
                "<p>준타로는 걸었다.</p>"));
        assertEquals(null, Cfi.resolveLocal(copy, place, false));
        Cfi.Point near = Cfi.resolveNearest(copy, place);
        assertNotNull(near);
        assertEquals("p", ((Dom.Element) near.node).name);
        assertEquals("준타로는 걸었다.", ((Dom.Text) ((Dom.Element) near.node).children.get(0)).value.toString());
    }
}
