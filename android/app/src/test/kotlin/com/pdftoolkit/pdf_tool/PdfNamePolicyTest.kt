package com.pdftoolkit.pdf_tool

import org.junit.Assert.assertEquals
import org.junit.Test

class PdfNamePolicyTest {
    @Test
    fun preventsPathTraversalAndAddsPdfExtension() {
        assertEquals(".._secret.pdf", PdfNamePolicy.sanitize("../secret"))
    }

    @Test
    fun boundsAndDefaultsNames() {
        assertEquals("document.pdf", PdfNamePolicy.sanitize("  "))
        assertEquals(184, PdfNamePolicy.sanitize("a".repeat(200)).length)
    }
}
