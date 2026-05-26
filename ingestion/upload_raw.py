"""
upload_raw.py — Download NYC Taxi parquet files and upload to S3.

Usage:
    python upload_raw.py --year 2024 --month 1
    python upload_raw.py --year 2024 --month 1 --bucket my-bucket-name

Environment variables:
    RAW_BUCKET          S3 bucket name (fallback if --bucket not passed)
    AWS_ACCESS_KEY_ID   AWS credentials (or use IAM role)
    AWS_SECRET_ACCESS_KEY
"""

import argparse
import io
import os
import sys

import boto3
import requests
from botocore.exceptions import BotoCoreError, ClientError

BASE_URL = (
    "https://d37ci6vzurychx.cloudfront.net/trip-data/"
    "yellow_tripdata_{year}-{month:02d}.parquet"
)


def upload_month(year: int, month: int, bucket: str) -> None:
    url = BASE_URL.format(year=year, month=month)
    print(f"[1/3] Downloading: {url}")

    try:
        resp = requests.get(url, stream=True, timeout=180)
        resp.raise_for_status()
    except requests.RequestException as e:
        print(f"ERROR: Download failed — {e}", file=sys.stderr)
        sys.exit(1)

    data = resp.content
    size_mb = len(data) / (1024 * 1024)
    print(f"      Downloaded {size_mb:.1f} MB")

    s3_key = f"raw/taxi/year={year}/month={month:02d}/trips.parquet"
    print(f"[2/3] Uploading to s3://{bucket}/{s3_key}")

    s3 = boto3.client("s3")
    try:
        s3.upload_fileobj(
            io.BytesIO(data),
            bucket,
            s3_key,
            ExtraArgs={"ContentType": "application/octet-stream"},
        )
    except (BotoCoreError, ClientError) as e:
        print(f"ERROR: S3 upload failed — {e}", file=sys.stderr)
        sys.exit(1)

    print(f"[3/3] Done — s3://{bucket}/{s3_key}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="Upload NYC Taxi data to S3 raw landing zone"
    )
    parser.add_argument("--year",  type=int, required=True,  help="Trip year, e.g. 2024")
    parser.add_argument("--month", type=int, required=True,  help="Trip month, 1-12")
    parser.add_argument(
        "--bucket",
        default=os.environ.get("RAW_BUCKET"),
        help="S3 bucket name (or set RAW_BUCKET env var)",
    )
    args = parser.parse_args()

    if not args.bucket:
        print("ERROR: provide --bucket or set RAW_BUCKET env var", file=sys.stderr)
        sys.exit(1)

    if not (1 <= args.month <= 12):
        print("ERROR: --month must be 1-12", file=sys.stderr)
        sys.exit(1)

    upload_month(args.year, args.month, args.bucket)
