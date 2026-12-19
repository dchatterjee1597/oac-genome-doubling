"""Local archive adapter. Only generated results inside the checkout are writable."""

import argparse
import csv
import hashlib
import json
import platform
import subprocess
import tempfile
from datetime import datetime, timezone
from pathlib import Path

import openpyxl
import references

ROOT = Path(__file__).resolve().parents[1]
PRIVATE = ROOT / "results" / "private"
SCOPES = ("03_data", "04_analysis", "05_results", "06_deliverables")
STATISTICS = ("baseMean", "log2FoldChange", "lfcSE", "stat", "pvalue", "padj", "symbol")


def checksum(path):
    h = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def inventory(archive):
    records = {}
    for folder in SCOPES:
        scope = archive / folder
        if not scope.is_dir() or scope.resolve().parent != archive:
            raise ValueError(f"Missing or redirected evidence directory: {folder}")
        for path in sorted(scope.rglob("*")):
            if path.resolve() != path:
                raise ValueError("Unexpected link in evidence tree")
            if path.is_file():
                records[path.relative_to(archive).as_posix()] = {
                    "bytes": path.stat().st_size, "sha256": checksum(path)
                }
    return records


def write_json(path, obj):
    with path.open("x", encoding="utf-8") as stream:
        json.dump(obj, stream, indent=2, sort_keys=True)
        stream.write("\n")


def check_baseline(path, current):
    if path.exists() and json.loads(path.read_text(encoding="utf-8")) != current:
        raise ValueError("Archive differs from the local baseline. Investigate before rerunning.")


def rows(path):
    book = openpyxl.load_workbook(path, read_only=True, data_only=True)
    try:
        return [r for r in book.active.values if any(v is not None for v in r)]
    finally:
        book.close()


def export_csv(path, header, body):
    with path.open("x", newline="", encoding="utf-8") as stream:
        writer = csv.writer(stream)
        writer.writerow(header)
        writer.writerows(body)


def extract_tables(data, target):
    meta = data / "raw" / "sample_metadata"
    header, *records = rows(meta / "Book1.xlsx")
    if header[1:5] != ("Tumour Sample", "Matched normal", "RNAseq?", "WGD call"):
        raise ValueError("Unexpected metadata layout")
    export_csv(target / "metadata.csv", ["sample", "rna", "wgd"],
               ((r[1], r[3], r[4]) for r in records))

    differential = data / "processed" / "differential_expression"
    for suffix, name in [("", "annotations"), ("_Protein_coding_genes", "coding")]:
        header, *records = rows(differential / f"WGD_DEGs_P_0.01{suffix}.xlsx")
        if header[1:8] != STATISTICS or header[9] != "coding/non-coding":
            raise ValueError("Unexpected annotation layout")
        export_csv(target / f"{name}.csv", ["gene", *STATISTICS, "biotype"],
                   ((*r[:8], r[9]) for r in records))


def profiles(data):
    folder = data / "raw" / "wgs_copy_number"
    files = sorted(folder.glob("*.copynumber.txt"))
    if len(files) != 2 or not files[0].name.startswith("1631_") or not files[1].name.startswith("PD"):
        raise ValueError("Expected exactly one additional and one benchmark profile")
    return files


def reconstruct(archive, rscript, biology=False):
    archive = archive.resolve(strict=True)
    if archive == ROOT or ROOT in archive.parents or archive in ROOT.parents:
        raise ValueError("Archive and project must be separate trees")
    if PRIVATE.resolve() != PRIVATE:
        raise ValueError("Results must stay inside the checkout")
    data = archive / "03_data"
    before = inventory(archive)
    baseline = PRIVATE / "baseline.json"
    check_baseline(baseline, before)
    additional, benchmark = profiles(data)
    PRIVATE.mkdir(parents=True, exist_ok=True)
    stamp = datetime.now(timezone.utc).strftime("run_%Y%m%dT%H%M%SZ_")
    run = Path(tempfile.mkdtemp(prefix=stamp, dir=PRIVATE))
    print(f"Private outputs: {run.relative_to(ROOT)}", flush=True)
    inputs = run / "inputs"
    inputs.mkdir()
    sources_used = references.prepare_local(inputs) if biology else {}
    extract_tables(data, inputs)
    subprocess.run([rscript, "--vanilla", "scripts/archive.R", archive,
                    run.name, additional, benchmark, 'biology' if biology else 'private'], cwd=ROOT, check=True)
    if inventory(archive) != before:
        raise RuntimeError("Source evidence changed during execution")
    if not baseline.exists():
        write_json(baseline, before)
    check_baseline(baseline, before)
    sources = [*ROOT.glob("R/*.R"), ROOT / "scripts/archive.R", ROOT / "scripts/explorer.html",
               ROOT / "scripts/references.py", Path(__file__).resolve(),
               ROOT / "requirements-private.txt"]
    if biology:
        sources.append(ROOT / "scripts/biology.html")
    write_json(run / "verified.json", {
        "public_references": sources_used,
        "status": "passed", "completed_utc": datetime.now(timezone.utc).isoformat(),
        "python": platform.python_version(), "openpyxl": openpyxl.__version__,
        "evidence_files": len(before), "baseline_sha256": checksum(baseline),
        "code": {p.relative_to(ROOT).as_posix(): checksum(p) for p in sources},
        "artifacts": {p.relative_to(run).as_posix(): checksum(p)
                      for p in sorted(run.rglob("*")) if p.is_file()},
    })
    section = "biology" if biology else "transcriptome"
    print(f"Verified {len(before)} unchanged source files. Open outputs/{section}/index.html.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path, help="Read-only original project directory")
    parser.add_argument("--rscript", default="Rscript", help="Rscript executable path")
    parser.add_argument("--biology", action="store_true", help="Include Stage 4 using local public annotations")
    args = parser.parse_args()
    reconstruct(args.archive, args.rscript, args.biology)
