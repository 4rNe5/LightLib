package dev.arne5.lightlib.eink.epub;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * EPUB CFI as foliate-js (reader_web/foliate-js/epubcfi.js) reads and
 * writes it, so a position this reader saves opens in the phone's and the
 * web's reader at the same place, and theirs here. A port, rule for rule:
 * the tokenizer, ranges ("parent,start,end"), indirections ("!"), id
 * assertions, and the child numbering that counts a run of text between
 * two elements as one odd step even where it is missing.
 */
public final class Cfi {
    private Cfi() {}

    /** One step: "/index[id]:offset". */
    public static final class Part {
        public int index;
        public String id;
        public Integer offset;

        Part(int index) {
            this.index = index;
        }

        Part(int index, String id, Integer offset) {
            this.index = index;
            this.id = id;
            this.offset = offset;
        }

        Part copy() {
            return new Part(index, id, offset);
        }
    }

    /**
     * A parsed CFI: its steps split at "!" ([paths]); for a range, the
     * shared [paths] with [start] and [end] after them.
     */
    public static final class Parsed {
        public final List<List<Part>> paths;
        public final List<List<Part>> start;
        public final List<List<Part>> end;

        Parsed(List<List<Part>> paths, List<List<Part>> start, List<List<Part>> end) {
            this.paths = paths;
            this.start = start;
            this.end = end;
        }

        public boolean isRange() {
            return start != null;
        }

        /** The point it starts at (or ends at), as one list of paths. */
        public List<List<Part>> collapse(boolean toEnd) {
            if (!isRange()) return copy(paths);
            return concat(copy(paths), copy(toEnd ? end : start));
        }
    }

    // --- reading ---------------------------------------------------------

    private static final class Token {
        final String type;
        final String text;
        final double number;

        Token(String type, String text, double number) {
            this.type = type;
            this.text = text;
            this.number = number;
        }
    }

    private static boolean digit(char c) {
        return c >= '0' && c <= '9';
    }

    private static String unwrap(String cfi) {
        String s = cfi.trim();
        if (s.startsWith("epubcfi(") && s.endsWith(")")) return s.substring(8, s.length() - 1);
        return s;
    }

    private static List<Token> tokenize(String str) {
        List<Token> tokens = new ArrayList<>();
        String state = null;
        boolean escape = false;
        StringBuilder value = new StringBuilder();
        String s = str.trim();
        int n = s.length();
        // One step past the end, as foliate's loop over the characters and ''.
        for (int i = 0; i <= n; i++) {
            boolean end = i == n;
            char c = end ? '\0' : s.charAt(i);
            if (!end && c == '^' && !escape) {
                escape = true;
                continue;
            }
            if ("!".equals(state)) {
                tokens.add(new Token("!", null, 0));
                state = null;
                value.setLength(0);
            } else if (",".equals(state)) {
                tokens.add(new Token(",", null, 0));
                state = null;
                value.setLength(0);
            } else if ("/".equals(state) || ":".equals(state)) {
                if (!end && digit(c)) {
                    value.append(c);
                    escape = false;
                    continue;
                }
                tokens.add(new Token(state, null, value.length() == 0 ? Double.NaN : Double.parseDouble(value.toString())));
                state = null;
                value.setLength(0);
            } else if ("~".equals(state)) {
                if (!end && (digit(c) || c == '.')) {
                    value.append(c);
                    escape = false;
                    continue;
                }
                tokens.add(new Token("~", null, parseNumber(value)));
                state = null;
                value.setLength(0);
            } else if ("@".equals(state)) {
                if (!end && c == ':') {
                    tokens.add(new Token("@", null, parseNumber(value)));
                    value.setLength(0);
                    state = "@";
                    continue;
                }
                if (!end && (digit(c) || c == '.')) {
                    value.append(c);
                    escape = false;
                    continue;
                }
                tokens.add(new Token("@", null, parseNumber(value)));
                state = null;
                value.setLength(0);
            } else if ("[".equals(state)) {
                if (!end && c == ';' && !escape) {
                    tokens.add(new Token("[", value.toString(), 0));
                    value.setLength(0);
                    state = ";";
                } else if (!end && c == ',' && !escape) {
                    tokens.add(new Token("[", value.toString(), 0));
                    value.setLength(0);
                    state = "[";
                } else if (!end && c == ']' && !escape) {
                    tokens.add(new Token("[", value.toString(), 0));
                    value.setLength(0);
                    state = null;
                } else if (!end) {
                    value.append(c);
                    escape = false;
                }
                continue;
            } else if (state != null && state.startsWith(";")) {
                if (!end && c == '=' && !escape) {
                    state = ";" + value;
                    value.setLength(0);
                } else if (!end && c == ';' && !escape) {
                    tokens.add(new Token(state, value.toString(), 0));
                    value.setLength(0);
                    state = ";";
                } else if (!end && c == ']' && !escape) {
                    tokens.add(new Token(state, value.toString(), 0));
                    value.setLength(0);
                    state = null;
                } else if (!end) {
                    value.append(c);
                    escape = false;
                }
                continue;
            }
            if (!end && (c == '/' || c == ':' || c == '~' || c == '@' || c == '[' || c == '!' || c == ',')) {
                state = String.valueOf(c);
            }
        }
        return tokens;
    }

    private static double parseNumber(StringBuilder v) {
        try {
            return Double.parseDouble(v.toString());
        } catch (NumberFormatException e) {
            return Double.NaN;
        }
    }

    private static List<Part> parser(List<Token> tokens) {
        List<Part> parts = new ArrayList<>();
        String state = null;
        for (Token t : tokens) {
            if ("/".equals(t.type)) {
                parts.add(new Part((int) t.number));
            } else {
                Part last = parts.isEmpty() ? null : parts.get(parts.size() - 1);
                if (last == null) {
                    state = t.type;
                    continue;
                }
                if (":".equals(t.type)) last.offset = (int) t.number;
                else if ("[".equals(t.type)) {
                    if ("/".equals(state) && t.text != null && !t.text.isEmpty()) last.id = t.text;
                    else continue; // a text assertion: not used here
                }
            }
            state = t.type;
        }
        return parts;
    }

    private static List<List<Token>> splitAt(List<Token> tokens, String type) {
        List<List<Token>> out = new ArrayList<>();
        List<Token> cur = new ArrayList<>();
        for (Token t : tokens) {
            if (type.equals(t.type)) {
                out.add(cur);
                cur = new ArrayList<>();
            } else cur.add(t);
        }
        out.add(cur);
        return out;
    }

    private static List<List<Part>> parserIndir(List<Token> tokens) {
        List<List<Part>> out = new ArrayList<>();
        for (List<Token> piece : splitAt(tokens, "!")) out.add(parser(piece));
        return out;
    }

    public static Parsed parse(String cfi) {
        List<Token> tokens = tokenize(unwrap(cfi));
        boolean commas = false;
        for (Token t : tokens) if (",".equals(t.type)) commas = true;
        if (!commas) return new Parsed(parserIndir(tokens), null, null);
        List<List<Token>> pieces = splitAt(tokens, ",");
        List<List<Part>> parent = parserIndir(pieces.get(0));
        List<List<Part>> start = pieces.size() > 1 ? parserIndir(pieces.get(1)) : listOfEmpty();
        List<List<Part>> end = pieces.size() > 2 ? parserIndir(pieces.get(2)) : listOfEmpty();
        return new Parsed(parent, start, end);
    }

    private static List<List<Part>> listOfEmpty() {
        List<List<Part>> l = new ArrayList<>();
        l.add(new ArrayList<Part>());
        return l;
    }

    // --- writing -----------------------------------------------------------

    private static String escape(String s) {
        StringBuilder sb = new StringBuilder();
        for (char c : s.toCharArray()) {
            if ("^[](),;=".indexOf(c) >= 0) sb.append('^');
            sb.append(c);
        }
        return sb.toString();
    }

    static String partToString(Part p) {
        StringBuilder sb = new StringBuilder();
        sb.append('/').append(p.index);
        if (p.id != null && !p.id.isEmpty()) sb.append('[').append(escape(p.id)).append(']');
        if (p.offset != null && p.index % 2 != 0) sb.append(':').append(p.offset);
        return sb.toString();
    }

    public static String toString(List<List<Part>> paths) {
        StringBuilder sb = new StringBuilder("epubcfi(");
        for (int i = 0; i < paths.size(); i++) {
            if (i > 0) sb.append('!');
            for (Part p : paths.get(i)) sb.append(partToString(p));
        }
        return sb.append(')').toString();
    }

    /** "epubcfi(a)" and "epubcfi(b)" as "epubcfi(a!b)". */
    public static String joinIndir(String a, String b) {
        return "epubcfi(" + unwrap(a) + "!" + unwrap(b) + ")";
    }

    // --- the document ------------------------------------------------------

    /** The places of the numbering that no node fills. */
    static final Object BEFORE = new Object();
    static final Object FIRST = new Object();
    static final Object LAST = new Object();
    static final Object AFTER = new Object();

    /**
     * [node]'s children as CFI numbers them: always element, text,
     * element..., a missing run of text counted (null) and the places
     * before and after (index 0 and n+2) virtual.
     */
    static List<Object> indexChildNodes(Dom.Element node) {
        List<Dom.Node> children = node.children;
        List<Object> nodes = new ArrayList<>();
        nodes.add(BEFORE);
        if (!children.isEmpty() && children.get(0) instanceof Dom.Element) nodes.add(FIRST);
        Object last = null;
        boolean any = false;
        for (Dom.Node child : children) {
            if (!any) {
                nodes.add(child);
                any = true;
            } else if (child instanceof Dom.Text) {
                // (Dom has merged neighbouring text: no chunk of two here.)
                nodes.add(child);
            } else {
                if (last instanceof Dom.Element) nodes.add(null);
                nodes.add(child);
            }
            last = nodes.get(nodes.size() - 1);
        }
        if (!children.isEmpty() && children.get(children.size() - 1) instanceof Dom.Element) nodes.add(LAST);
        nodes.add(AFTER);
        return nodes;
    }

    /** Where a CFI points: a node and an offset in it, or before/after a node. */
    public static final class Point {
        public final Dom.Node node;
        public final int offset;
        public final boolean before;
        public final boolean after;

        Point(Dom.Node node, int offset, boolean before, boolean after) {
            this.node = node;
            this.offset = offset;
            this.before = before;
            this.after = after;
        }
    }

    private static Dom.Element byId(Dom.Element root, String id) {
        if (id.equals(root.id())) return root;
        for (Dom.Element e : root.all(null)) if (id.equals(e.id())) return e;
        return null;
    }

    /** partsToNode: the steps of one document's path from [root]. */
    static Point partsToNode(Dom.Element root, List<Part> parts) {
        if (parts.isEmpty()) return new Point(root, 0, false, false);
        String id = parts.get(parts.size() - 1).id;
        if (id != null && !id.isEmpty()) {
            Dom.Element el = byId(root, id);
            if (el != null) return new Point(el, 0, false, false);
        }
        Dom.Node node = root;
        for (Part p : parts) {
            if (!(node instanceof Dom.Element)) return null;
            List<Object> indexed = indexChildNodes((Dom.Element) node);
            Object next = p.index >= 0 && p.index < indexed.size() ? indexed.get(p.index) : null;
            Dom.Element parent = (Dom.Element) node;
            if (next == FIRST) {
                return new Point(parent.children.isEmpty() ? parent : parent.children.get(0), 0, false, false);
            }
            if (next == LAST) {
                return new Point(parent.children.isEmpty() ? parent : parent.children.get(parent.children.size() - 1), 0, false, false);
            }
            if (next == BEFORE) return new Point(parent, 0, true, false);
            if (next == AFTER) return new Point(parent, 0, false, true);
            if (next == null) return null;
            node = (Dom.Node) next;
        }
        Integer offset = parts.get(parts.size() - 1).offset;
        int o = offset == null ? 0 : offset;
        if (node instanceof Dom.Text) o = Math.min(o, ((Dom.Text) node).value.length());
        return new Point(node, o, false, false);
    }

    /** nodeToParts: the path to [node] (and [offset] in it) from the document element. */
    static List<Part> nodeToParts(Dom.Node node, Integer offset) {
        Dom.Element parent = node.parent;
        if (parent == null) return new ArrayList<>();
        List<Object> indexed = indexChildNodes(parent);
        int index = indexed.indexOf(node);
        String id = node instanceof Dom.Element ? ((Dom.Element) node).id() : null;
        Part part = new Part(index, id, offset);
        List<Part> out;
        if (parent.parent != null) out = nodeToParts(parent, null);
        else out = new ArrayList<>();
        out.add(part);
        List<Part> kept = new ArrayList<>();
        for (Part p : out) if (p.index != -1) kept.add(p);
        return kept;
    }

    /** The CFI of a point in a section, as foliate writes it: the section's own CFI, "!", the path. */
    public static String of(String sectionCfi, Dom.Node node, int offset) {
        List<List<Part>> local = new ArrayList<>();
        local.add(nodeToParts(node, node instanceof Dom.Text ? offset : null));
        return joinIndir(sectionCfi, toString(local));
    }

    /** foliate's fromElements: the CFIs of the spine's itemrefs in the package document. */
    public static List<String> fromElements(List<Dom.Element> elements) {
        List<String> results = new ArrayList<>();
        if (elements.isEmpty()) return results;
        Dom.Element parent = elements.get(0).parent;
        List<Part> parts = nodeToParts(parent, null);
        List<Object> indexed = indexChildNodes(parent);
        for (int index = 0; index < indexed.size(); index++) {
            if (results.size() >= elements.size()) break;
            Dom.Element el = elements.get(results.size());
            if (indexed.get(index) == el) {
                List<Part> p = new ArrayList<>();
                for (Part q : parts) p.add(q.copy());
                p.add(new Part(index, el.id(), null));
                results.add(toString(Collections.singletonList(p)));
            }
        }
        return results;
    }

    /** The point a CFI's last document path names in [root] (its section's document). */
    public static Point resolveLocal(Dom.Element root, Parsed parsed, boolean toEnd) {
        List<List<Part>> all = parsed.collapse(toEnd);
        if (all.size() < 2) return null;
        return partsToNode(root, all.get(all.size() - 1));
    }

    /**
     * As [resolveLocal], and where the path goes on past what the document
     * has, the deepest node it does reach: a place written in the original
     * book read in its translated copy (eink_package.dart), whose
     * paragraphs hold other text - the paragraph is there, the offset in it
     * may not be. Not foliate's; foliate's own is [resolveLocal].
     */
    public static Point resolveNearest(Dom.Element root, Parsed parsed) {
        Point exact = resolveLocal(root, parsed, false);
        if (exact != null) return exact;
        List<List<Part>> all = parsed.collapse(false);
        if (all.size() < 2) return null;
        List<Part> parts = all.get(all.size() - 1);
        for (int k = parts.size() - 1; k >= 1; k--) {
            List<Part> head = new ArrayList<>();
            for (int i = 0; i < k; i++) {
                Part q = parts.get(i);
                head.add(new Part(q.index, q.id, null));
            }
            Point p = partsToNode(root, head);
            if (p != null) return p;
        }
        return null;
    }

    /** The first path: the spine step, which names the section. */
    public static List<Part> top(Parsed parsed) {
        List<List<Part>> all = parsed.collapse(false);
        return all.isEmpty() ? new ArrayList<Part>() : all.get(0);
    }

    // --- helpers -----------------------------------------------------------

    private static List<List<Part>> copy(List<List<Part>> paths) {
        List<List<Part>> out = new ArrayList<>();
        for (List<Part> path : paths) {
            List<Part> p = new ArrayList<>();
            for (Part q : path) p.add(q.copy());
            out.add(p);
        }
        return out;
    }

    /** concatArrays: [a]'s last path continued by [b]'s first. */
    private static List<List<Part>> concat(List<List<Part>> a, List<List<Part>> b) {
        List<List<Part>> out = new ArrayList<>(a.subList(0, a.size() - 1));
        List<Part> joined = new ArrayList<>(a.get(a.size() - 1));
        if (!b.isEmpty()) joined.addAll(b.get(0));
        out.add(joined);
        if (b.size() > 1) out.addAll(b.subList(1, b.size()));
        return out;
    }
}
