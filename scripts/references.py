"""Pin public annotations. Only the explicit preparation command uses the network."""

import csv
import hashlib
import io
import urllib.request
from collections import Counter
from pathlib import Path

CACHE = Path(__file__).resolve().parents[1] / "results" / "reference"
HGNC = "hgnc_complete_set_2023-10-01.txt"
GO = "GO_Biological_Process_2023.gmt"
SOURCES = {
    HGNC: ("https://storage.googleapis.com/public-download-files/hgnc/archive/archive/quarterly/tsv/hgnc_complete_set_2023-10-01.txt",
           "66f5e9ce5c1643dab6fa363b954fd15597ae0e23fc0a34c390f11b5f96a0cc55"),
    GO: ("https://maayanlab.cloud/Enrichr/geneSetLibrary?mode=text&libraryName=GO_Biological_Process_2023",
         "4be7e1b5ed62ab3a8a4837743fa8c9520fc572c5d28dcad8478ed136189908b9"),
}


def verified(name, download=False):
    path = CACHE / name
    if path.resolve() != path:
        raise ValueError("Reference path must stay inside the checkout")
    url, digest = SOURCES[name]
    missing = not path.exists()
    if missing and not download:
        raise FileNotFoundError("Prepare public annotations with scripts/references.py first")
    if missing:
        with urllib.request.urlopen(url, timeout=120) as response:
            content = response.read()
    else:
        content = path.read_bytes()
    if hashlib.sha256(content).hexdigest() != digest:
        raise ValueError(f"Unexpected SHA-256 for {name}. Review the source version.")
    if missing:
        CACHE.mkdir(parents=True, exist_ok=True)
        with path.open("xb") as target:
            target.write(content)
    return content


def prepare_local(inputs):
    rows = list(csv.DictReader(io.StringIO(verified(HGNC).decode("utf8")), delimiter="\t"))
    approved = [r for r in rows if r["status"] == "Approved" and r["ensembl_gene_id"]]
    multiplicity = Counter(r["ensembl_gene_id"] for r in approved)
    with (inputs / "mapping.csv").open("x", newline="", encoding="utf8") as stream:
        writer = csv.writer(stream)
        writer.writerow(["gene", "symbol", "group", "previous"])
        for row in approved:
            if multiplicity[row["ensembl_gene_id"]] == 1:
                writer.writerow([row[k] for k in ("ensembl_gene_id", "symbol", "locus_group",
                                                  "prev_symbol")])
    with (inputs / "library.gmt").open("xb") as stream:
        stream.write(verified(GO))
    return {name: {"url": url, "sha256": digest} for name, (url, digest) in SOURCES.items()}


if __name__ == "__main__":
    for filename in SOURCES:
        verified(filename, download=True)
        print(f"Verified {filename}")
