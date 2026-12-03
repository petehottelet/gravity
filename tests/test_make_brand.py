"""Offline regression checks for the optional icon generator."""

import contextlib
import io
import shutil
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from PIL import Image

from tools import make_brand


class IconGenerationTests(unittest.TestCase):
    def test_bundled_shell_icons_include_native_scaled_frames(self):
        # 48px Explorer icons at 125%, 150%, 200%, and 400%; 32px at 250%.
        required = (60, 72, 80, 96, 192)
        for name in ("Gravity.ico", "GravityPdf.ico"):
            with Image.open(make_brand.ROOT / "src" / name) as icon:
                for size in required:
                    with self.subTest(icon=name, size=size):
                        self.assertIn((size, size), icon.ico.sizes())
                        self.assertEqual(icon.ico.getimage((size, size)).size, (size, size))

    def assert_rounded_tile(self, image):
        alpha = image.getchannel("A")
        size = image.width
        # The curve must remain visible even at small Windows shell sizes.
        inset = size // 8
        for x in (0, size - 1):
            for y in (0, size - 1):
                self.assertEqual(alpha.getpixel((x, y)), 0)
        for edge in (0, size - 1):
            for offset in (inset, size - 1 - inset):
                self.assertLessEqual(alpha.getpixel((offset, edge)), 128)
                self.assertLessEqual(alpha.getpixel((edge, offset)), 128)
            self.assertEqual(alpha.getpixel((size // 2, edge)), 255)
            self.assertEqual(alpha.getpixel((edge, size // 2)), 255)

    def test_bundled_app_icons_have_visible_rounded_corners(self):
        with Image.open(make_brand.ROOT / "src" / "Gravity.ico") as icon:
            for size in make_brand.ICON_SIZES:
                with self.subTest(size=size):
                    self.assert_rounded_tile(icon.ico.getimage((size, size)))
        with Image.open(make_brand.ROOT / "assets" / "gravity-icon-1024.png") as image:
            self.assert_rounded_tile(image)

    def test_icons_build_without_wordmark_font_and_preserve_logos(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            for folder in ("assets", "src", "docs"):
                (root / folder).mkdir()
            mark = root / "assets" / "g-mark.png"
            shutil.copyfile(make_brand.MARK_PATH, mark)
            logos = ("src/Lockup.png", "docs/logo-light.png", "docs/logo-dark.png")
            for logo in logos:
                (root / logo).write_bytes(b"existing finished logo artwork")

            # A wordmark lookup must not depend on fonts installed on this machine.
            # Keep the Windows font registry unavailable during the complete render.
            with (
                patch.object(make_brand, "ROOT", root),
                patch.object(make_brand, "MARK_PATH", mark),
                patch.object(sys, "argv", ["make_brand.py"]),
                patch.dict(sys.modules, {"winreg": None}),
                contextlib.redirect_stdout(io.StringIO()),
            ):
                make_brand.main()

            for logo in logos:
                self.assertEqual((root / logo).read_bytes(), b"existing finished logo artwork")
            for icon in ("Gravity.ico", "GravityPdf.ico"):
                with Image.open(root / "src" / icon) as image:
                    self.assertEqual(image.format, "ICO")
                    self.assertEqual(image.ico.sizes(), {(s, s) for s in make_brand.ICON_SIZES})
                    if icon == "Gravity.ico":
                        for size in make_brand.ICON_SIZES:
                            with self.subTest(generated_size=size):
                                self.assert_rounded_tile(image.ico.getimage((size, size)))
            for name, size in (("gravity-icon-1024.png", 1024), ("gravity-pdf-512.png", 512)):
                with Image.open(root / "assets" / name) as image:
                    self.assertEqual(image.size, (size, size))
                    self.assertIsNotNone(image.getbbox())
                    if name == "gravity-icon-1024.png":
                        self.assert_rounded_tile(image)


if __name__ == "__main__":
    unittest.main()
