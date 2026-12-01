"""Download the Online Retail II dataset from the UCI Machine Learning Repository
and save it as data/online_retail_II.csv (both years combined)."""
import io, urllib.request, zipfile
from pathlib import Path
import pandas as pd

URL = "https://archive.ics.uci.edu/static/public/502/online+retail+ii.zip"
OUT = Path(__file__).resolve().parents[1] / "data" / "online_retail_II.csv"

def main():
    OUT.parent.mkdir(exist_ok=True)
    print("Downloading (about 45 MB)...")
    raw = urllib.request.urlopen(URL).read()
    with zipfile.ZipFile(io.BytesIO(raw)) as z:
        xlsx = z.read("online_retail_II.xlsx")
    print("Reading both sheets (2009-10 and 2010-11), this takes about a minute...")
    sheets = pd.read_excel(io.BytesIO(xlsx), sheet_name=None,
                           dtype={"Invoice": str, "StockCode": str})
    pd.concat(sheets.values(), ignore_index=True).to_csv(OUT, index=False)
    print(f"Saved {OUT}")

if __name__ == "__main__":
    main()
