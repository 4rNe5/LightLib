package dev.arne5.lightlib.eink.epub;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.IdentityHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * A section's XHTML as what a page shows: blocks of text (paragraphs,
 * headings) with their inline styles and ruby, and pictures. Every
 * character shown remembers the text node and offset it came from, so a
 * page's first character gives a CFI (see {@link Cfi}) and a CFI gives a
 * character. Only the browser's defaults are followed (no stylesheets):
 * spaces collapse, block elements break lines, rt goes over its base.
 */
public final class Flow {
    public static final int BOLD = 1;
    public static final int ITALIC = 2;
    public static final int SMALL = 4;
    public static final int SUP = 8;
    public static final int SUB = 16;
    public static final int EMPHASIS = 32;

    /** A styled stretch of a block's text. */
    public static final class Run {
        public final int start;
        public final int end;
        public final int style;
        /** Ruby over [start, end), or null. */
        public final String ruby;
        /** A picture set in the line (a glyph the font lacks), or null. */
        public final String image;

        Run(int start, int end, int style, String ruby, String image) {
            this.start = start;
            this.end = end;
            this.style = style;
            this.ruby = ruby;
            this.image = image;
        }
    }

    public abstract static class Block {
        /** The element this block comes from. */
        public Dom.Element element;
    }

    public static final class TextBlock extends Block {
        public final StringBuilder text = new StringBuilder();
        public final List<Run> runs = new ArrayList<>();
        /** For each character: the text node it is from (null: made here, a line break or a glyph). */
        Dom.Node[] nodes = new Dom.Node[64];
        int[] offsets = new int[64];
        /** 1-6 for h1-h6, else 0. */
        public int heading;
        /** 0 start, 1 centre, 2 end. */
        public int align;
        public boolean pre;

        public Dom.Node nodeAt(int i) {
            return i >= 0 && i < text.length() ? nodes[i] : null;
        }

        public int offsetAt(int i) {
            return i >= 0 && i < text.length() ? offsets[i] : 0;
        }

        void append(char c, Dom.Node node, int offset) {
            int i = text.length();
            if (i >= nodes.length) {
                Dom.Node[] n = new Dom.Node[nodes.length * 2];
                System.arraycopy(nodes, 0, n, 0, nodes.length);
                nodes = n;
                int[] o = new int[offsets.length * 2];
                System.arraycopy(offsets, 0, o, 0, offsets.length);
                offsets = o;
            }
            text.append(c);
            nodes[i] = node;
            offsets[i] = offset;
        }

        void trimEnd() {
            while (text.length() > 0 && text.charAt(text.length() - 1) == ' ') {
                text.setLength(text.length() - 1);
            }
            List<Run> fixed = new ArrayList<>();
            for (Run r : runs) {
                int end = Math.min(r.end, text.length());
                if (r.start < end) fixed.add(new Run(r.start, end, r.style, r.ruby, r.image));
            }
            runs.clear();
            runs.addAll(fixed);
        }
    }

    public static final class ImageBlock extends Block {
        public final String path;
        public final String alt;

        ImageBlock(String path, String alt) {
            this.path = path;
            this.alt = alt;
        }
    }

    /** Where something is in the flow: a block and a character in it. */
    public static final class Pos {
        public final int block;
        public final int offset;

        public Pos(int block, int offset) {
            this.block = block;
            this.offset = offset;
        }

        @Override
        public String toString() {
            return block + ":" + offset;
        }
    }

    public final List<Block> blocks = new ArrayList<>();
    private final Map<Dom.Node, Pos> starts = new IdentityHashMap<>();
    private final Map<String, Dom.Element> ids = new HashMap<>();
    public final Dom.Element root;
    private final String path;

    private TextBlock open;
    private int style;

    private static final Set<String> BLOCKS = new HashSet<>();
    private static final Set<String> SKIPPED = new HashSet<>();

    static {
        for (String s : new String[] {"p", "div", "h1", "h2", "h3", "h4", "h5", "h6", "li", "dt", "dd",
                "blockquote", "section", "article", "aside", "header", "footer", "nav", "figure",
                "figcaption", "table", "tr", "td", "th", "ul", "ol", "dl", "hr", "center", "address",
                "main", "body", "html", "pre", "caption", "tbody", "thead", "tfoot", "hgroup"}) {
            BLOCKS.add(s);
        }
        for (String s : new String[] {"head", "script", "style", "title", "noscript", "template", "rp", "link",
                "meta", "audio", "video", "object", "iframe", "math", "button", "input", "select", "textarea"}) {
            SKIPPED.add(s);
        }
    }

    private static final Pattern MARKS_ONLY = Pattern.compile("^[^\\p{L}\\p{N}\\s]{1,6}$");
    private static final Pattern VOICED = Pattern.compile("^(.)(半?)濁点$");

    /** The section at [path] in its zip (pictures are found from there). */
    public Flow(Dom.Element root, String path) {
        this.root = root;
        this.path = path;
        Dom.Element body = root.first("body");
        walk(body == null ? root : body);
        close();
        for (Dom.Element e : root.all(null)) {
            String id = e.id();
            if (id != null && !ids.containsKey(id)) ids.put(id, e);
        }
    }

    // --- building ----------------------------------------------------------

    private TextBlock textBlock(Dom.Element from) {
        if (open == null) {
            open = new TextBlock();
            open.element = from;
            Dom.Element h = headingOf(from);
            if (h != null) open.heading = h.name.charAt(1) - '0';
            open.align = alignOf(from);
            open.pre = within(from, "pre");
        }
        return open;
    }

    private void close() {
        if (open != null) {
            open.trimEnd();
            if (open.text.length() > 0 || isEmptyParagraph(open.element)) {
                // An empty paragraph is a blank line in a novel (a scene break).
                blocks.add(open);
            }
            open = null;
        }
    }

    private static boolean isEmptyParagraph(Dom.Element e) {
        return e != null && (e.name.equals("p") || e.name.equals("div")) && e.all("img").isEmpty()
                && e.all("image").isEmpty();
    }

    private Pos here() {
        if (open != null) return new Pos(blocks.size(), open.text.length());
        return new Pos(blocks.size(), 0);
    }

    private void walk(Dom.Element e) {
        if (SKIPPED.contains(e.name)) return;
        if (e.name.equals("rt")) return;
        starts.put(e, here());
        boolean block = BLOCKS.contains(e.name);
        if (block) close();
        if (e.name.equals("hr")) {
            TextBlock rule = textBlock(e);
            rule.align = 1;
            rule.append('―', null, 0);
            rule.append('―', null, 0);
            rule.append('―', null, 0);
            close();
            return;
        }
        if (e.name.equals("br")) {
            TextBlock t = textBlock(e.parent == null ? e : nearestBlock(e));
            t.append('\n', null, 0);
            return;
        }
        if (e.name.equals("img") || e.name.equals("image")) {
            picture(e);
            return;
        }
        if (e.name.equals("svg")) {
            List<Dom.Element> images = e.all("image");
            if (!images.isEmpty()) {
                close();
                for (Dom.Element img : images) picture(img);
            }
            return;
        }
        if (e.name.equals("ruby")) {
            ruby(e);
            return;
        }
        int saved = style;
        style |= styleOf(e);
        for (Dom.Node n : e.children) {
            if (n instanceof Dom.Text) text((Dom.Text) n, e);
            else walk((Dom.Element) n);
        }
        style = saved;
        if (block) close();
    }

    private void ruby(Dom.Element e) {
        TextBlock t = textBlock(nearestBlock(e));
        int baseStart = t.text.length();
        starts.put(e, here());
        for (Dom.Node n : e.children) {
            if (n instanceof Dom.Text) {
                text((Dom.Text) n, e);
            } else {
                Dom.Element c = (Dom.Element) n;
                if (c.name.equals("rt")) {
                    String reading = c.text().trim();
                    int end = t.text.length();
                    if (end > baseStart && !reading.isEmpty()) {
                        t.runs.add(new Run(baseStart, end, style, reading, null));
                    }
                    baseStart = end;
                } else if (!c.name.equals("rp")) {
                    walk(c);
                }
            }
        }
    }

    private void picture(Dom.Element img) {
        String src = img.attr("src");
        if (src == null) src = img.attr("href");
        String file = src == null ? null : Book.resolve(path, src);
        String glyph = glyphOf(img);
        if (glyph != null) {
            TextBlock t = textBlock(nearestBlock(img));
            int start = t.text.length();
            if (glyph.isEmpty()) {
                // The picture itself, at the size of the text.
                t.append('￼', img, 0);
                t.runs.add(new Run(start, start + 1, style, null, file));
            } else {
                for (int i = 0; i < glyph.length(); i++) t.append(glyph.charAt(i), img, 0);
            }
            return;
        }
        if (file == null) return;
        close();
        ImageBlock b = new ImageBlock(file, img.attr("alt"));
        b.element = img;
        starts.put(img, new Pos(blocks.size(), 0));
        blocks.add(b);
    }

    /** The app's rule (paragraph_text.dart glyphOf): what a picture in a line stands for, or null. */
    static String glyphOf(Dom.Element img) {
        if (!img.name.equals("img")) return null;
        String alt = img.attr("alt") == null ? "" : img.attr("alt").trim();
        if (MARKS_ONLY.matcher(alt).matches()) return alt;
        String cls = img.attr("class") == null ? "" : img.attr("class");
        boolean named = false;
        for (String c : cls.split("\\s+")) if (c.startsWith("gaiji")) named = true;
        if (!named) return null;
        Matcher m = VOICED.matcher(alt);
        if (m.matches()) return m.group(1) + (m.group(2).isEmpty() ? "゙" : "゚");
        return alt.codePointCount(0, alt.length()) == 1 ? alt : "";
    }

    private void text(Dom.Text node, Dom.Element parent) {
        starts.put(node, here());
        String s = node.value.toString();
        TextBlock t = null;
        boolean pre = open != null ? open.pre : within(parent, "pre");
        int start = -1;
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            boolean space = c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '\f';
            if (space && !pre) {
                if (t == null && open == null) continue; // nothing to separate yet
                if (t == null) t = open;
                int len = t.text.length();
                if (len == 0 || t.text.charAt(len - 1) == ' ' || t.text.charAt(len - 1) == '\n') continue;
                // A line break between two CJK characters is no space.
                if (c == '\n' && isWide(t.text.charAt(len - 1)) && isWide(nextNonSpace(s, i))) continue;
                if (start < 0) start = len;
                t.append(' ', node, i);
                continue;
            }
            if (t == null) t = textBlock(nearestBlock(parent));
            if (start < 0) start = t.text.length();
            t.append(c, node, i);
        }
        if (t != null && start >= 0 && style != 0 && t.text.length() > start) {
            t.runs.add(new Run(start, t.text.length(), style, null, null));
        }
    }

    private static char nextNonSpace(String s, int i) {
        for (int j = i; j < s.length(); j++) {
            char c = s.charAt(j);
            if (!(c == ' ' || c == '\t' || c == '\n' || c == '\r')) return c;
        }
        return 'a';
    }

    static boolean isWide(char c) {
        return (c >= 0x3000 && c <= 0x9FFF) || (c >= 0xF900 && c <= 0xFAFF) || (c >= 0xFF00 && c <= 0xFF60)
                || Character.isHighSurrogate(c) || Character.isLowSurrogate(c);
    }

    private static Dom.Element nearestBlock(Dom.Element e) {
        for (Dom.Element x = e; x != null; x = x.parent) if (BLOCKS.contains(x.name)) return x;
        return e;
    }

    private static Dom.Element headingOf(Dom.Element e) {
        for (Dom.Element x = e; x != null; x = x.parent) {
            if (x.name.length() == 2 && x.name.charAt(0) == 'h' && x.name.charAt(1) >= '1' && x.name.charAt(1) <= '6') return x;
            if (x.name.equals("body")) break;
        }
        return null;
    }

    private static boolean within(Dom.Element e, String name) {
        for (Dom.Element x = e; x != null; x = x.parent) if (x.name.equals(name)) return true;
        return false;
    }

    private static final Set<String> CENTRE = new HashSet<>();
    private static final Set<String> END = new HashSet<>();

    static {
        for (String c : new String[] {"center", "centre", "align-center", "align-c", "tac", "txt-c", "text-center", "t-center"}) {
            CENTRE.add(c);
        }
        for (String c : new String[] {"right", "align-right", "align-r", "align-end", "align-e", "tar", "txt-r", "text-right", "t-right"}) {
            END.add(c);
        }
    }

    /** The alignment the nearest element that says one gives (style, or a class the Japanese publishers use). */
    private static int alignOf(Dom.Element e) {
        for (Dom.Element x = e; x != null; x = x.parent) {
            if (x.name.equals("body")) break;
            if (x.name.equals("center")) return 1;
            String st = x.attr("style");
            if (st != null) {
                String s = st.replace(" ", "").toLowerCase(java.util.Locale.ROOT);
                if (s.contains("text-align:center")) return 1;
                if (s.contains("text-align:right") || s.contains("text-align:end")) return 2;
                if (s.contains("text-align:left") || s.contains("text-align:start")) return 0;
            }
            String cls = x.attr("class");
            if (cls != null) {
                for (String c : cls.toLowerCase(java.util.Locale.ROOT).split("\\s+")) {
                    if (CENTRE.contains(c)) return 1;
                    if (END.contains(c)) return 2;
                }
            }
        }
        return 0;
    }

    private static int styleOf(Dom.Element e) {
        switch (e.name) {
            case "b":
            case "strong":
                return BOLD;
            case "i":
            case "em":
            case "cite":
            case "var":
                return ITALIC;
            case "small":
                return SMALL;
            case "sup":
                return SUP;
            case "sub":
                return SUB;
            default:
                break;
        }
        String cls = e.attr("class");
        if (cls != null) {
            String c = cls.toLowerCase(java.util.Locale.ROOT);
            // The Japanese publishers' classes for emphasis dots (傍点) and bold.
            if (c.contains("em-sesame") || c.contains("em-dot") || c.contains("boten") || c.contains("bouten")) return EMPHASIS;
            if (c.contains("bold") || c.contains("gfont")) return BOLD;
        }
        return 0;
    }

    // --- positions -----------------------------------------------------------

    /** The first character from a source text at or after [pos], walking forward. */
    public Pos firstSourced(Pos pos) {
        for (int b = pos.block; b < blocks.size(); b++) {
            Block block = blocks.get(b);
            if (!(block instanceof TextBlock)) return new Pos(b, 0);
            TextBlock t = (TextBlock) block;
            for (int i = b == pos.block ? pos.offset : 0; i < t.text.length(); i++) {
                if (t.nodes[i] != null) return new Pos(b, i);
            }
            if (t.text.length() == 0) return new Pos(b, 0);
        }
        return null;
    }

    /**
     * The CFI of the place [pos] shows, in the section whose own CFI is
     * [sectionCfi]: the text node and offset of its first sourced
     * character, or the element of a block that has none (a picture, a
     * blank line).
     */
    public String cfiAt(String sectionCfi, Pos pos) {
        Pos p = firstSourced(pos);
        if (p == null) {
            Dom.Element body = root.first("body");
            return Cfi.of(sectionCfi, body == null ? root : body, 0);
        }
        Block block = blocks.get(p.block);
        if (block instanceof TextBlock) {
            TextBlock t = (TextBlock) block;
            if (p.offset < t.text.length() && t.nodes[p.offset] != null) {
                Dom.Node n = t.nodes[p.offset];
                return Cfi.of(sectionCfi, n, n instanceof Dom.Text ? t.offsets[p.offset] : 0);
            }
        }
        return Cfi.of(sectionCfi, block.element, 0);
    }

    /** Where a CFI's point is in this flow (from {@link Cfi#resolveLocal}). */
    public Pos posOf(Cfi.Point point) {
        if (point == null) return new Pos(0, 0);
        Dom.Node node = point.node;
        if (point.after && node instanceof Dom.Element) {
            Dom.Node next = nextAfter(node);
            if (next != null) node = next;
        }
        if (node instanceof Dom.Text) {
            Dom.Text text = (Dom.Text) node;
            Pos first = shown().get(text);
            if (first != null) {
                // The character from this node at or after the offset (a node is in one block).
                TextBlock t = (TextBlock) blocks.get(first.block);
                Pos best = null;
                for (int i = first.offset; i < t.text.length(); i++) {
                    if (t.nodes[i] == text) {
                        if (t.offsets[i] >= point.offset) return new Pos(first.block, i);
                        best = new Pos(first.block, i);
                    }
                }
                // The offset is past what is shown of the node (collapsed space).
                if (best != null) return new Pos(best.block, Math.min(best.offset + 1, t.text.length()));
            }
        }
        Pos at = starts.get(node);
        if (at == null && node instanceof Dom.Element) {
            // A node that shows nothing: the next one that does.
            Dom.Node next = nextAfter(node);
            while (next != null && starts.get(next) == null) next = nextAfter(next);
            at = next == null ? null : starts.get(next);
        }
        if (at == null) return new Pos(0, 0);
        return clamp(at);
    }

    private Map<Dom.Node, Pos> shown;

    /** Where each text node's first shown character is. */
    private Map<Dom.Node, Pos> shown() {
        if (shown == null) {
            shown = new IdentityHashMap<>();
            for (int b = 0; b < blocks.size(); b++) {
                if (!(blocks.get(b) instanceof TextBlock)) continue;
                TextBlock t = (TextBlock) blocks.get(b);
                for (int i = 0; i < t.text.length(); i++) {
                    Dom.Node n = t.nodes[i];
                    if (n instanceof Dom.Text && !shown.containsKey(n)) shown.put(n, new Pos(b, i));
                }
            }
        }
        return shown;
    }

    private Pos clamp(Pos p) {
        if (blocks.isEmpty()) return new Pos(0, 0);
        if (p.block >= blocks.size()) return new Pos(blocks.size() - 1, 0);
        Block b = blocks.get(p.block);
        int len = b instanceof TextBlock ? ((TextBlock) b).text.length() : 0;
        return new Pos(p.block, Math.min(p.offset, Math.max(0, len)));
    }

    private static Dom.Node nextAfter(Dom.Node node) {
        Dom.Node n = node;
        while (n != null && n.parent != null) {
            List<Dom.Node> sib = n.parent.children;
            int i = sib.indexOf(n);
            if (i >= 0 && i + 1 < sib.size()) return sib.get(i + 1);
            n = n.parent;
        }
        return null;
    }

    /** Where an element named by its id starts (a table of contents' fragment). */
    public Pos posOfId(String id) {
        Dom.Element e = id == null ? null : ids.get(id);
        if (e == null) return new Pos(0, 0);
        return posOf(new Cfi.Point(e, 0, false, false));
    }

    /** How many characters are shown before [pos] (a share of the section). */
    public int charsBefore(Pos pos) {
        int n = 0;
        for (int b = 0; b < pos.block && b < blocks.size(); b++) n += weight(blocks.get(b));
        return n + pos.offset;
    }

    public int totalChars() {
        int n = 0;
        for (Block b : blocks) n += weight(b);
        return n;
    }

    private static int weight(Block b) {
        return b instanceof TextBlock ? Math.max(1, ((TextBlock) b).text.length()) : 200;
    }
}
