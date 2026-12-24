package com.pdftoolkit.pdf_tool

import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test

class PdfImportValidatorTest {
    @Test
    fun acceptsAFileAtTheLimit() {
        assertEquals(
            PdfImportValidator.maxBytes,
            PdfImportValidator.validateNextChunk(PdfImportValidator.maxBytes - 1, 1),
        )
    }

    @Test
    fun rejectsADeclaredOversizeFile() {
        assertThrows(IllegalArgumentException::class.java) {
            PdfImportValidator.validateDeclaredSize(PdfImportValidator.maxBytes + 1)
        }
    }

    @Test
    fun rejectsAnUnknownSizeStreamWhenItExceedsTheLimit() {
        assertThrows(IllegalArgumentException::class.java) {
            PdfImportValidator.validateNextChunk(PdfImportValidator.maxBytes, 1)
        }
    }
}
