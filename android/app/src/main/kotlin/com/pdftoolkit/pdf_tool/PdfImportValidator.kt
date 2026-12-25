package com.pdftoolkit.pdf_tool

/** Safety checks for PDFs received through Android content providers. */
internal object PdfImportValidator {
    const val maxBytes: Long = 100L * 1024L * 1024L

    fun validateDeclaredSize(size: Long?) {
        if (size != null && size > maxBytes) {
            throw IllegalArgumentException("The selected PDF is larger than 100 MiB.")
        }
    }

    fun validateNextChunk(totalBytes: Long, chunkBytes: Int): Long {
        require(totalBytes >= 0) { "totalBytes must not be negative" }
        require(chunkBytes >= 0) { "chunkBytes must not be negative" }
        val next = totalBytes + chunkBytes
        if (next < totalBytes || next > maxBytes) {
            throw IllegalArgumentException("The selected PDF is larger than 100 MiB.")
        }
        return next
    }
}
