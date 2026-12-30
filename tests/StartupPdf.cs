using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Text;

namespace Gravity.Tests
{
    /// <summary>Stream numbered pages with individual, uncompressed grayscale images.
    /// Keep the fixture generator's memory use independent of the total image bytes.</summary>
    internal static class StartupPdf
    {
        public static void Write(string path, int pages, int side)
        {
            using (var file = File.Create(path))
            {
                Action<string> write = text =>
                {
                    var bytes = Encoding.ASCII.GetBytes(text);
                    file.Write(bytes, 0, bytes.Length);
                };
                var offsets = new List<long>();
                Action<string> start = body =>
                {
                    offsets.Add(file.Position);
                    write(offsets.Count + " 0 obj\n" + body + "\n");
                };
                write("%PDF-1.4\n");
                start("<< /Type /Catalog /Pages 2 0 R >>\nendobj");
                var kids = new StringBuilder();
                for (int i = 0; i < pages; i++) kids.Append(4 + 3 * i).Append(" 0 R ");
                start("<< /Type /Pages /Count " + pages + " /Kids [" + kids + "] >>\nendobj");
                start("<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj");

                var pixels = new byte[side * side];
                for (int y = 0; y < side; y++)
                    for (int x = 0; x < side; x++)
                        pixels[y * side + x] = (byte)(32 + (x + y) * 96 / side);
                for (int i = 0; i < pages; i++)
                {
                    int page = 4 + 3 * i;
                    start("<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents " + (page + 1) +
                        " 0 R /Resources << /Font << /F1 3 0 R >> /XObject << /Im " + (page + 2) + " 0 R >> >> >>\nendobj");
                    string content = "BT /F1 24 Tf 72 700 Td (Page " + (i + 1) + " of " + pages +
                        ") Tj ET\nq 468 0 0 468 72 162 cm /Im Do Q";
                    start("<< /Length " + content.Length + " >>\nstream\n" + content + "\nendstream\nendobj");
                    start("<< /Type /XObject /Subtype /Image /Width " + side + " /Height " + side +
                        " /ColorSpace /DeviceGray /BitsPerComponent 8 /Length " + pixels.Length + " >>\nstream");
                    file.Write(pixels, 0, pixels.Length);
                    write("\nendstream\nendobj\n");
                }

                long xref = file.Position;
                write("xref\n0 " + (offsets.Count + 1) + "\n0000000000 65535 f \n");
                foreach (long offset in offsets) write(offset.ToString("D10", CultureInfo.InvariantCulture) + " 00000 n \n");
                write("trailer\n<< /Size " + (offsets.Count + 1) + " /Root 1 0 R >>\nstartxref\n" + xref + "\n%%EOF\n");
            }
        }
    }
}
