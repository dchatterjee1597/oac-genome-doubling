"""Use only disposable, fictional examples and the synthetic R fixtures."""

from unittest.mock import patch
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
import private as adapter
import references


class PrivateChecks(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.example = Path(temp.name).resolve()
        for name in adapter.SCOPES:
            (self.example / name).mkdir()

    def test_scope_and_drift(self):
        source = self.example / "03_data" / "example.csv"
        source.write_text("demo")
        (self.example / "09_private_nonportfolio").mkdir()
        (self.example / "09_private_nonportfolio" / "skip").write_text("fictional")
        before = adapter.inventory(self.example)
        self.assertEqual(list(before), ["03_data/example.csv"])
        baseline = self.example / "baseline.json"
        adapter.write_json(baseline, before)
        adapter.check_baseline(baseline, adapter.inventory(self.example))
        source.write_text("edit")
        with self.assertRaisesRegex(ValueError, "differs"):
            adapter.check_baseline(baseline, adapter.inventory(self.example))
        with self.assertRaises(FileExistsError):
            adapter.write_json(baseline, {})

    def test_incomplete_archive(self):
        with self.assertRaisesRegex(ValueError, "exactly one"):
            adapter.profiles(self.example / "03_data")

    def test_no_nested_archive(self):
        for path in (adapter.ROOT, adapter.ROOT.parent, adapter.ROOT / "data"):
            with self.assertRaisesRegex(ValueError, "separate trees"):
                adapter.reconstruct(path, "unused")

    def test_missing_scope(self):
        with self.assertRaisesRegex(ValueError, "Missing"):
            adapter.inventory(self.example / "03_data")

    def test_offline_reference_checks(self):
        with patch.object(references, "CACHE", self.example), patch("urllib.request.urlopen") as get:
            with self.assertRaises(FileNotFoundError):
                references.verified(references.GO)
            (self.example / references.GO).write_bytes(b"corrupt")
            with self.assertRaisesRegex(ValueError, "SHA-256"):
                references.verified(references.GO, download=True)
            get.assert_not_called()

    def test_ambiguous_mapping_excluded(self):
        text = ("status\tensembl_gene_id\tsymbol\tlocus_group\tprev_symbol\n"
                "Approved\tA\tDemo1\tcoding\tOld\nApproved\tB\tDemo2\tcoding\t\n"
                "Approved\tB\tDemo3\tcoding\t\nEntry Withdrawn\tC\tDemo4\tcoding\t\n")
        with patch.object(references, "verified", side_effect=[text.encode(), b"fixture"]):
            references.prepare_local(self.example)
        self.assertEqual((self.example / "mapping.csv").read_text().splitlines()[1:],
                         ["A,Demo1,coding,Old"])

    def test_csv_never_overwritten(self):
        target = self.example / "demo.csv"
        adapter.export_csv(target, ["gene"], [["demo"]])
        with self.assertRaises(FileExistsError):
            adapter.export_csv(target, ["gene"], [["edit"]])
        self.assertEqual(target.read_text(), "gene\ndemo\n")


if __name__ == "__main__":
    unittest.main()
