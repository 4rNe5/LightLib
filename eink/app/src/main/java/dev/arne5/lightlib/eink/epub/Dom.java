package dev.arne5.lightlib.eink.epub;

import org.xmlpull.v1.XmlPullParser;
import org.xmlpull.v1.XmlPullParserException;
import org.xmlpull.v1.XmlPullParserFactory;

import java.io.IOException;
import java.io.StringReader;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * A small DOM of an XHTML or package document, as a browser's XML parser
 * builds it for what EPUB CFI counts: elements and character data, other
 * nodes (comments, processing instructions) dropped. Character data next
 * to character data is one {@link Text} (CFI reads such a run as one
 * chunk, its offsets added up), so offsets here are CFI offsets.
 */
public final class Dom {
    private Dom() {}

    public abstract static class Node {
        public Element parent;
    }

    public static final class Text extends Node {
        public final StringBuilder value = new StringBuilder();

        @Override
        public String toString() {
            return value.toString();
        }
    }

    public static final class Element extends Node {
        /** The local name, lower-cased (XHTML is lower case already). */
        public final String name;
        public final Map<String, String> attrs = new HashMap<>();
        public final List<Node> children = new ArrayList<>();

        Element(String name) {
            this.name = name;
        }

        public String attr(String key) {
            return attrs.get(key);
        }

        public String id() {
            return attrs.get("id");
        }

        public List<Element> elements() {
            List<Element> out = new ArrayList<>();
            for (Node n : children) if (n instanceof Element) out.add((Element) n);
            return out;
        }

        public Element first(String name) {
            for (Node n : children) {
                if (n instanceof Element && ((Element) n).name.equals(name)) return (Element) n;
            }
            return null;
        }

        /** Every element under this one, in document order, named [name]. */
        public List<Element> all(String name) {
            List<Element> out = new ArrayList<>();
            collect(this, name, out);
            return out;
        }

        private static void collect(Element e, String name, List<Element> out) {
            for (Node n : e.children) {
                if (n instanceof Element) {
                    Element c = (Element) n;
                    if (name == null || c.name.equals(name)) out.add(c);
                    collect(c, name, out);
                }
            }
        }

        public String text() {
            StringBuilder sb = new StringBuilder();
            text(this, sb);
            return sb.toString();
        }

        private static void text(Element e, StringBuilder sb) {
            for (Node n : e.children) {
                if (n instanceof Text) sb.append(((Text) n).value);
                else text((Element) n, sb);
            }
        }
    }

    /** The document element of [xml]; throws on a document with none. */
    public static Element parse(String xml) throws IOException {
        try {
            XmlPullParserFactory factory = XmlPullParserFactory.newInstance();
            factory.setNamespaceAware(true);
            XmlPullParser p = factory.newPullParser();
            try {
                // A browser reads a broken book as far as it can; so do we.
                p.setFeature("http://xmlpull.org/v1/doc/features.html#relaxed", true);
            } catch (XmlPullParserException ignored) {
                // A parser without it is strict.
            }
            p.setInput(new StringReader(stripDoctype(xml)));
            Entities.define(p);
            Element root = null;
            Element current = null;
            for (int t = p.nextToken(); t != XmlPullParser.END_DOCUMENT; t = p.nextToken()) {
                switch (t) {
                    case XmlPullParser.START_TAG: {
                        Element e = new Element(p.getName().toLowerCase(java.util.Locale.ROOT));
                        for (int i = 0; i < p.getAttributeCount(); i++) {
                            // By local name: xlink:href is read as href,
                            // epub:type as type.
                            e.attrs.put(p.getAttributeName(i), p.getAttributeValue(i));
                        }
                        if (current == null) {
                            if (root == null) root = e;
                        } else {
                            e.parent = current;
                            current.children.add(e);
                        }
                        current = e;
                        break;
                    }
                    case XmlPullParser.END_TAG:
                        if (current != null) current = current.parent;
                        break;
                    case XmlPullParser.TEXT:
                    case XmlPullParser.CDSECT:
                    case XmlPullParser.IGNORABLE_WHITESPACE:
                    case XmlPullParser.ENTITY_REF:
                        if (current == null) break;
                        String s = p.getText();
                        if (s == null) break;
                        addText(current, normaliseLines(s));
                        break;
                    default:
                        // Comments, processing instructions, the doctype.
                        break;
                }
            }
            if (root == null) throw new IOException("no document element");
            return root;
        } catch (XmlPullParserException e) {
            throw new IOException(e.getMessage(), e);
        }
    }

    private static void addText(Element parent, String s) {
        if (s.isEmpty()) return;
        int n = parent.children.size();
        Node last = n == 0 ? null : parent.children.get(n - 1);
        if (last instanceof Text) {
            ((Text) last).value.append(s);
        } else {
            Text t = new Text();
            t.value.append(s);
            t.parent = parent;
            parent.children.add(t);
        }
    }

    /** XML's end-of-line handling: CRLF and a lone CR are LF. */
    static String normaliseLines(String s) {
        if (s.indexOf('\r') < 0) return s;
        return s.replace("\r\n", "\n").replace('\r', '\n');
    }

    /**
     * The doctype goes before parsing: kXML in relaxed mode can read an
     * internal subset as text. Entities are defined by hand instead.
     */
    static String stripDoctype(String xml) {
        int at = xml.indexOf("<!DOCTYPE");
        if (at < 0) at = xml.indexOf("<!doctype");
        if (at < 0) return xml;
        int depth = 0;
        for (int i = at; i < xml.length(); i++) {
            char c = xml.charAt(i);
            if (c == '[') depth++;
            else if (c == ']') depth--;
            else if (c == '>' && depth <= 0) return xml.substring(0, at) + xml.substring(i + 1);
        }
        return xml;
    }
}
