package dev.arne5.lightlib.eink.epub;

import java.io.ByteArrayOutputStream;
import java.io.Closeable;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.net.URLDecoder;
import java.nio.charset.Charset;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.zip.ZipEntry;
import java.util.zip.ZipFile;

/**
 * An EPUB: its zip, its package (manifest, spine, the table of contents)
 * and each section's CFI, as foliate-js reads them (reader_web/foliate-js
 * epub.js: a section's CFI comes from its itemref in the package; its
 * size, for how far a book is read, is the file's length in the zip).
 */
public final class Book implements Closeable {
    private static final Charset UTF8 = Charset.forName("UTF-8");

    public static final class Item {
        public final String id;
        public final String path;
        public final String mediaType;
        public final String properties;

        Item(String id, String path, String mediaType, String properties) {
            this.id = id;
            this.path = path;
            this.mediaType = mediaType;
            this.properties = properties == null ? "" : properties;
        }
    }

    public static final class Section {
        public final int index;
        public final Item item;
        public final boolean linear;
        public final String cfi;
        /** The file's length in the zip (foliate's section size). */
        public final long size;

        Section(int index, Item item, boolean linear, String cfi, long size) {
            this.index = index;
            this.item = item;
            this.linear = linear;
            this.cfi = cfi;
            this.size = size;
        }
    }

    public static final class TocEntry {
        public final String title;
        /** The section's index, -1 when the entry names no section. */
        public final int section;
        public final String fragment;
        public final int depth;

        TocEntry(String title, int section, String fragment, int depth) {
            this.title = title;
            this.section = section;
            this.fragment = fragment;
            this.depth = depth;
        }
    }

    private final ZipFile zip;
    public final String opfPath;
    public final String title;
    public final List<Section> sections = new ArrayList<>();
    public final List<TocEntry> toc = new ArrayList<>();
    private final Map<String, Item> byPath = new HashMap<>();
    private final Map<String, Integer> sectionByPath = new HashMap<>();
    private final long linearTotal;

    public Book(File file) throws IOException {
        zip = new ZipFile(file);
        try {
            Dom.Element container = Dom.parse(text("META-INF/container.xml"));
            String opf = null;
            for (Dom.Element rootfile : container.all("rootfile")) {
                String type = rootfile.attr("media-type");
                if (type == null || type.equals("application/oebps-package+xml")) {
                    opf = rootfile.attr("full-path");
                    break;
                }
            }
            if (opf == null) throw new IOException("no package document");
            opfPath = opf;
            Dom.Element pkg = Dom.parse(text(opf));

            Map<String, Item> manifest = new HashMap<>();
            Dom.Element man = pkg.first("manifest");
            if (man != null) {
                for (Dom.Element e : man.elements()) {
                    if (!e.name.equals("item")) continue;
                    String href = e.attr("href");
                    if (href == null) continue;
                    Item item = new Item(e.attr("id"), resolve(opf, href), e.attr("media-type"), e.attr("properties"));
                    if (item.id != null) manifest.put(item.id, item);
                    byPath.put(item.path, item);
                }
            }

            Dom.Element spine = pkg.first("spine");
            List<Dom.Element> itemrefs = new ArrayList<>();
            if (spine != null) {
                for (Dom.Element e : spine.elements()) if (e.name.equals("itemref")) itemrefs.add(e);
            }
            List<String> cfis = Cfi.fromElements(itemrefs);
            long total = 0;
            for (int i = 0; i < itemrefs.size(); i++) {
                Dom.Element ref = itemrefs.get(i);
                Item item = manifest.get(ref.attr("idref"));
                if (item == null) continue;
                boolean linear = !"no".equals(ref.attr("linear"));
                ZipEntry entry = zip.getEntry(item.path);
                long size = entry == null ? 0 : Math.max(0, entry.getSize());
                String cfi = i < cfis.size() ? cfis.get(i) : "epubcfi(/6/" + ((i + 1) * 2) + ")";
                // A section keeps the spine's index, as in foliate.
                sections.add(new Section(i, item, linear, cfi, size));
                sectionByPath.put(item.path, i);
                if (linear && size > 0) total += size;
            }
            linearTotal = total;

            String docTitle = null;
            Dom.Element meta = pkg.first("metadata");
            if (meta != null) {
                for (Dom.Element e : meta.all("title")) {
                    docTitle = e.text().trim();
                    break;
                }
            }
            title = docTitle == null ? "" : docTitle;

            readToc(pkg, manifest, spine);
        } catch (IOException | RuntimeException e) {
            zip.close();
            throw e;
        }
    }

    /** A section by spine index (the spine may skip a missing item). */
    public Section section(int index) {
        for (Section s : sections) if (s.index == index) return s;
        return null;
    }

    public int indexOf(Section s) {
        return sections.indexOf(s);
    }

    public Section sectionOfPath(String path) {
        Integer i = sectionByPath.get(path);
        return i == null ? null : section(i);
    }

    public byte[] bytes(String path) throws IOException {
        ZipEntry entry = zip.getEntry(path);
        if (entry == null) throw new IOException("missing " + path);
        InputStream in = zip.getInputStream(entry);
        try {
            ByteArrayOutputStream out = new ByteArrayOutputStream((int) Math.max(1024, entry.getSize()));
            byte[] buf = new byte[16384];
            for (int n; (n = in.read(buf)) > 0; ) out.write(buf, 0, n);
            return out.toByteArray();
        } finally {
            in.close();
        }
    }

    public boolean has(String path) {
        return zip.getEntry(path) != null;
    }

    public String text(String path) throws IOException {
        byte[] b = bytes(path);
        int start = b.length >= 3 && (b[0] & 0xff) == 0xEF && (b[1] & 0xff) == 0xBB && (b[2] & 0xff) == 0xBF ? 3 : 0;
        return new String(b, start, b.length - start, UTF8);
    }

    public Dom.Element document(Section s) throws IOException {
        return Dom.parse(text(s.item.path));
    }

    /**
     * How far a book is read, as foliate's SectionProgress has it: the
     * linear sections' sizes before this one, and [within] of this one.
     */
    public double fraction(Section s, double within) {
        if (linearTotal <= 0) return 0;
        long before = 0;
        for (Section x : sections) {
            if (x == s) break;
            if (x.linear && x.size > 0) before += x.size;
        }
        long size = s.linear && s.size > 0 ? s.size : 0;
        return Math.max(0, Math.min(1, (before + within * size) / (double) linearTotal));
    }

    /** The section a book-wide [fraction] falls in, and how far into it. */
    public double[] sectionAt(double fraction) {
        if (linearTotal <= 0 || sections.isEmpty()) return new double[] {0, 0};
        double target = fraction * linearTotal;
        long sum = 0;
        for (int i = 0; i < sections.size(); i++) {
            Section s = sections.get(i);
            long size = s.linear && s.size > 0 ? s.size : 0;
            if (size > 0 && sum + size >= target) return new double[] {i, (target - sum) / size};
            sum += size;
        }
        return new double[] {sections.size() - 1, 1};
    }

    /** The section a CFI names (foliate's resolveCFI: the itemref by its idref), or null. */
    public Section sectionOf(Cfi.Parsed parsed, Dom.Element opfRoot) {
        List<Cfi.Part> top = Cfi.top(parsed);
        if (top.isEmpty()) return null;
        // foliate asks again without the ID assertion (old epub.js wrote wrong ones).
        top.get(top.size() - 1).id = null;
        Cfi.Point p = Cfi.partsToNode(opfRoot, top);
        if (p != null && p.node instanceof Dom.Element && ((Dom.Element) p.node).name.equals("itemref")) {
            String idref = ((Dom.Element) p.node).attr("idref");
            for (Section s : sections) if (idref != null && idref.equals(s.item.id)) return s;
        }
        // Without the package, by the fake numbering (/6/(n+1)*2).
        int index = top.get(top.size() - 1).index / 2 - 1;
        return section(index);
    }

    public Dom.Element packageDocument() throws IOException {
        return Dom.parse(text(opfPath));
    }

    /** A path in the zip, from [href] as written in the file at [base]. */
    public static String resolve(String base, String href) {
        String h = href;
        int hash = h.indexOf('#');
        if (hash >= 0) h = h.substring(0, hash);
        try {
            h = URLDecoder.decode(h.replace("+", "%2B"), "UTF-8");
        } catch (Exception ignored) {
            // As written.
        }
        if (h.startsWith("/")) h = h.substring(1);
        else {
            int slash = base.lastIndexOf('/');
            String dir = slash >= 0 ? base.substring(0, slash + 1) : "";
            h = dir + h;
        }
        List<String> parts = new ArrayList<>();
        for (String p : h.split("/")) {
            if (p.isEmpty() || p.equals(".")) continue;
            if (p.equals("..")) {
                if (!parts.isEmpty()) parts.remove(parts.size() - 1);
            } else parts.add(p);
        }
        StringBuilder sb = new StringBuilder();
        for (String p : parts) {
            if (sb.length() > 0) sb.append('/');
            sb.append(p);
        }
        return sb.toString();
    }

    public static String fragmentOf(String href) {
        int hash = href.indexOf('#');
        return hash >= 0 ? href.substring(hash + 1) : null;
    }

    private void readToc(Dom.Element pkg, Map<String, Item> manifest, Dom.Element spine) {
        try {
            for (Item item : manifest.values()) {
                if (item.properties.contains("nav")) {
                    Dom.Element nav = Dom.parse(text(item.path));
                    for (Dom.Element n : nav.all("nav")) {
                        String type = n.attr("type");
                        if (type != null && type.contains("toc")) {
                            Dom.Element ol = n.first("ol");
                            if (ol != null) readNavList(ol, item.path, 0);
                            break;
                        }
                    }
                    if (!toc.isEmpty()) return;
                }
            }
            String ncxId = spine == null ? null : spine.attr("toc");
            Item ncx = ncxId == null ? null : manifest.get(ncxId);
            if (ncx == null) {
                for (Item item : manifest.values()) {
                    if ("application/x-dtbncx+xml".equals(item.mediaType)) ncx = item;
                }
            }
            if (ncx != null) {
                Dom.Element doc = Dom.parse(text(ncx.path));
                Dom.Element map = doc.first("navmap");
                if (map == null) map = firstNamed(doc, "navmap");
                if (map != null) readNavPoints(map, ncx.path, 0);
            }
        } catch (IOException | RuntimeException ignored) {
            // A book without a usable table of contents still reads.
        }
    }

    private static Dom.Element firstNamed(Dom.Element e, String name) {
        List<Dom.Element> all = e.all(name);
        return all.isEmpty() ? null : all.get(0);
    }

    private void readNavList(Dom.Element ol, String base, int depth) {
        for (Dom.Element li : ol.elements()) {
            if (!li.name.equals("li")) continue;
            Dom.Element a = li.first("a");
            if (a == null) a = li.first("span");
            if (a != null) {
                String href = a.attr("href");
                add(a.text(), href == null ? null : resolve(base, href), href == null ? null : fragmentOf(href), depth);
            }
            Dom.Element sub = li.first("ol");
            if (sub != null) readNavList(sub, base, depth + 1);
        }
    }

    private void readNavPoints(Dom.Element parent, String base, int depth) {
        for (Dom.Element point : parent.elements()) {
            if (!point.name.equals("navpoint")) continue;
            Dom.Element label = firstNamed(point, "text");
            Dom.Element content = point.first("content");
            String src = content == null ? null : content.attr("src");
            add(label == null ? "" : label.text(), src == null ? null : resolve(base, src), src == null ? null : fragmentOf(src), depth);
            readNavPoints(point, base, depth + 1);
        }
    }

    private void add(String title, String path, String fragment, int depth) {
        Integer section = path == null ? null : sectionByPath.get(path);
        String t = title == null ? "" : title.replaceAll("\\s+", " ").trim();
        toc.add(new TocEntry(t, section == null ? -1 : section, fragment, depth));
    }

    public List<TocEntry> toc() {
        return Collections.unmodifiableList(toc);
    }

    public Item itemOfPath(String path) {
        return byPath.get(path);
    }

    /** The cover image's path in the zip, or null. */
    public String coverPath() throws IOException {
        Dom.Element pkg = packageDocument();
        Dom.Element man = pkg.first("manifest");
        if (man == null) return null;
        for (Dom.Element e : man.elements()) {
            String props = e.attr("properties");
            if (props != null && props.contains("cover-image")) return resolve(opfPath, e.attr("href"));
        }
        Dom.Element meta = pkg.first("metadata");
        if (meta != null) {
            for (Dom.Element m : meta.all("meta")) {
                if ("cover".equals(m.attr("name"))) {
                    String id = m.attr("content");
                    for (Dom.Element e : man.elements()) {
                        if (id != null && id.equals(e.attr("id"))) return resolve(opfPath, e.attr("href"));
                    }
                }
            }
        }
        return null;
    }

    @Override
    public void close() throws IOException {
        zip.close();
    }
}
