package dev.arne5.lightlib.eink.data;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertTrue;

import org.junit.Rule;
import org.junit.Test;
import org.junit.rules.TemporaryFolder;

import java.io.File;
import java.io.IOException;
import java.util.Arrays;

/** Where a package copied over USB is looked for. */
public class UsbImportTest {
    @Rule
    public TemporaryFolder tmp = new TemporaryFolder();

    private File file(File dir, String name, long modified) throws IOException {
        dir.mkdirs();
        File f = new File(dir, name);
        assertTrue(f.createNewFile());
        assertTrue(f.setLastModified(modified));
        return f;
    }

    @Test
    public void nothing() {
        assertNull(UsbImport.find(Arrays.asList(tmp.getRoot())));
    }

    @Test
    public void theNewestZipAtTheTopOrInDownload() throws IOException {
        File root = tmp.getRoot();
        file(root, "lightlib-eink-20261201-1000.zip", 1_000_000_000L);
        File newer = file(new File(root, "Download"), "lightlib-eink-20261205-1807.zip", 2_000_000_000L);
        file(root, "other.zip", 3_000_000_000L);
        // A browser that saved it twice: "lightlib-eink-… (1).zip" is found too.
        UsbImport.Source s = UsbImport.find(Arrays.asList(root));
        assertEquals(newer, s.file);
        assertTrue(s.zip);
    }

    @Test
    public void theTimeInTheNameBeforeTheFilesTime() throws IOException {
        // A copy that kept the computer's time, or took the copying's: the name says which is newer.
        File root = tmp.getRoot();
        File newer = file(new File(root, "Download"), "lightlib-eink-20261205-2010.zip", 1_000_000_000L);
        File older = file(root, "lightlib-eink-20261205-2000.zip", 3_000_000_000L);
        assertEquals(newer, UsbImport.find(Arrays.asList(root)).file);
        java.util.List<UsbImport.Source> all = UsbImport.findAll(Arrays.asList(root));
        assertEquals(older, all.get(0).file);
        assertEquals(newer, all.get(1).file);
    }

    @Test
    public void anUnpackedFolder() throws IOException {
        File root = tmp.getRoot();
        file(root, "lightlib-eink.zip", 1_000_000_000L);
        file(new File(root, "LightLib"), "library.json", 2_000_000_000L);
        UsbImport.Source s = UsbImport.find(Arrays.asList(root));
        assertEquals(new File(root, "LightLib"), s.file);
        assertFalse(s.zip);
    }

    @Test
    public void aSecondCardToo() throws IOException {
        File card = tmp.newFolder("card");
        File zip = file(card, "lightlib-eink-20261205-1807 (1).zip", 2_000_000_000L);
        UsbImport.Source s = UsbImport.find(Arrays.asList(tmp.newFolder("main"), card));
        assertEquals(zip, s.file);
    }

    @Test
    public void oneFolderUnderTwoNames() throws IOException {
        // On a FAT card Download and download are one folder; here, a second root naming the same.
        File root = tmp.getRoot();
        file(new File(root, "Download"), "lightlib-eink-20261205-2010.zip", 1_000_000_000L);
        assertEquals(1, UsbImport.findAll(Arrays.asList(root, new File(root, "."))).size());
    }
}
