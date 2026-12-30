using System;
using System.Drawing;
using System.Drawing.Text;
using System.IO;
using System.Reflection;
using System.Windows.Forms;

namespace Gravity
{
    /// <summary>
    /// Shared UI fonts. Load the few faces used by the window directly so that
    /// constructing a toolbar or painting a thumbnail doesn't scan installed fonts.
    /// </summary>
    internal static class ReaderFonts
    {
        private static readonly PrivateFontCollection faces = new PrivateFontCollection();
        public static readonly Font Body, Title, Subtitle, Brand, Item, Button, Heading, Small;
        public static readonly Font Toolbar, Zoom, SidebarTitle;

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
                Toolbar = new Font(regular, 9.5f);
                Zoom = new Font(regular, 9.75f);
                Item = new Font(regular, 10f);
                Small = new Font(regular, 8.5f);
                Subtitle = new Font(regular, 8.25f);
                Brand = new Font(regular, 11.25f, regular.IsStyleAvailable(FontStyle.Bold) ? FontStyle.Bold : FontStyle.Regular);
                Title = new Font(medium, 9.75f);
                Button = new Font(medium, 10f);
                Heading = new Font(medium, 9f);
                SidebarTitle = new Font(medium, 8.25f);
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

        public static void PrepareWinForms()
        {
            // .NET Framework 4.8 consults both defaults during construction, before
            // a control can be assigned its own Font. There is no public setter.
            // Seed only empty, process-local caches on the UI thread. If WinForms
            // changes or access is restricted, it can initialize its own defaults.
            TrySetDefault(typeof(Control));
            TrySetDefault(typeof(ToolStripManager));
        }

        private static void TrySetDefault(Type owner)
        {
            try
            {
                var field = owner.GetField("defaultFont", BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.DeclaredOnly);
                if (field != null && field.FieldType == typeof(Font) && !field.IsInitOnly && field.GetValue(null) == null)
                    field.SetValue(null, Body.Clone());
            }
            catch (MemberAccessException) { }
            catch (System.Security.SecurityException) { }
        }
    }
}
