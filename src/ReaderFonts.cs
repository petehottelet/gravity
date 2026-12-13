using System;
using System.Drawing;
using System.Drawing.Text;
using System.IO;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace Gravity
{
    /// <summary>
    /// The reader paints with just the Windows UI faces. Opening their files directly avoids
    /// enumerating every installed family before the first frame. Keep the collection alive
    /// with its fonts for the lifetime of the UI thread.
    /// </summary>
    internal static class ReaderFonts
    {
        private static readonly PrivateFontCollection faces = new PrivateFontCollection();
        public static readonly Font Body, Title, Subtitle, Brand, Item, Button, Heading, Small;

        static ReaderFonts()
        {
            var folder = Environment.GetFolderPath(Environment.SpecialFolder.Fonts);
            try
            {
                foreach (var name in new[] { "segoeui.ttf", "segoeuib.ttf", "seguisb.ttf" })
                    faces.AddFontFile(Path.Combine(folder, name));
            }
            catch (Exception) { } // Fall back to system lookup for unavailable faces.
            using (var regular = Family("Segoe UI"))
            using (var medium = Family("Segoe UI Semibold"))
            {
                Body = new Font(regular, 9f);
                Item = new Font(regular, 10f);
                Small = new Font(regular, 8.5f);
                Subtitle = new Font(regular, 8.25f);
                Brand = new Font(regular, 11.25f, regular.IsStyleAvailable(FontStyle.Bold) ? FontStyle.Bold : FontStyle.Regular);
                Title = new Font(medium, 9.75f);
                Button = new Font(medium, 10f);
                Heading = new Font(medium, 9f);
            }
        }

        private static FontFamily Family(string name)
        {
            try { return new FontFamily(name, faces); }
            catch (ArgumentException)
            {
                using (var fallback = new Font(name, 9f)) return fallback.FontFamily;
            }
        }

        public static Task PrepareSystemFonts()
        {
            // Creating a GDI handle during the GDI+ system font scan would block painting.
            // Let TextRenderer cache the reader's handles on the UI thread first.
            foreach (var font in new[] { Body, Title, Subtitle, Brand, Item, Button, Heading, Small })
                TextRenderer.MeasureText("M", font);
            // Do not occupy the worker needed for the first file read on a cold thread pool.
            return Task.Factory.StartNew(delegate { using (new Font("Segoe UI", 9f)) { } },
                TaskCreationOptions.LongRunning);
        }
    }
}
