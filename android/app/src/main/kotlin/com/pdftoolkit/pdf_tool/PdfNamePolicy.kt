package com.pdftoolkit.pdf_tool

/** Keeps SAF and MediaStore output names inside the destination directory. */
internal object PdfNamePolicy {
    fun sanitize(fileName: String): String {
        val cleaned = fileName
            .replace(Regex("[\\\\/:*?\"<>|\\u0000-\\u001F]"), "_")
            .trim()
            .take(180)
            .ifBlank { "document" }
        return if (cleaned.lowercase().endsWith(".pdf")) cleaned else "$cleaned.pdf"
    }
}
