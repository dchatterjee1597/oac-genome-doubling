"""Negative checks run in an isolated copy of the release."""
from pathlib import Path
import json
import shutil
import sys
import tempfile
import unittest

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'publication'))
import release


class Checks(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        self.files = json.loads((release.ROOT/release.MANIFEST).read_text('utf8'))
        self.paths = [*self.files, release.MANIFEST]
        for name in self.paths:
            out = self.root/name
            out.parent.mkdir(parents=True,exist_ok=True)
            shutil.copyfile(release.ROOT/name,out)

    def test_good(self):
        release.verify(self.root,self.files,self.paths)

    def test_private(self):
        with self.assertRaises(ValueError):
            release.verify(self.root,self.files,self.paths+['publication/report.txt'])

    def test_hidden(self):
        (self.root/'site/.extra').touch()
        with self.assertRaises(ValueError):
            release.verify(self.root,self.files,self.paths)

    def test_drift(self):
        (self.root/'site/index.html').write_text('changed')
        with self.assertRaises(ValueError):
            release.verify(self.root,self.files,self.paths)


if __name__=='__main__':
    unittest.main()
