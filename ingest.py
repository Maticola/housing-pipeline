import io
from pathlib import Path

import pandas as pd
import psycopg2
import requests
from psycopg2.extras import Json, execute_values

DB = dict(host="localhost", port=5433, dbname="housing",
          user="pipeline", password="pipeline")

TABLE = "HPM09"
URL = ("https://ws.cso.ie/public/api.restful/"
       f"PxStat.Data.Cube_API.ReadDataset/{TABLE}/CSV/1.0/en")


def fetch_rows():
    resp = requests.get(URL, timeout=60)
    resp.raise_for_status()
    text = resp.content.decode("utf-8-sig")
    df = pd.read_csv(io.StringIO(text), dtype=str, keep_default_na=False)
    print(f"Downloaded {len(df)} rows. Columns: {list(df.columns)}")
    return df.to_dict("records")


def main():
    rows = fetch_rows()
    conn = psycopg2.connect(**DB)
    try:
        with conn, conn.cursor() as cur:
            cur.execute("DELETE FROM raw.cso_table WHERE table_code = %s", (TABLE,))
            execute_values(
                cur,
                "INSERT INTO raw.cso_table (table_code, row_data) VALUES %s",
                [(TABLE, Json(r)) for r in rows],
                page_size=1000,
            )
            transform = Path("sql/03_transform.sql")
            if transform.exists():
                cur.execute(transform.read_text())
                print("Transform complete")
    finally:
        conn.close()


if __name__ == "__main__":
    main()
