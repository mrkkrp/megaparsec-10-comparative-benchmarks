#!/usr/bin/env bash
# Download the documents that the benchmarks parse into data/ and check
# them against their SHA-256 sums.
set -eu
cd "$(dirname "$0")"
mkdir -p data
json=https://raw.githubusercontent.com/miloyip/nativejson-benchmark/478d5727c2a4048e835a29c65adecc7d795360d5/data
for f in twitter.json canada.json citm_catalog.json; do
  curl -fsSL -o "data/$f" "$json/$f"
done
curl -fsSL -o data/airport-codes.csv \
  https://raw.githubusercontent.com/datasets/airport-codes/ce24a57c371f72f09a35cdcadf9e28e4d5454595/data/airport-codes.csv
# The first 30000 lines of the access log of NASA's web server in July 1995;
# head stops the download early.
{ curl -sSL https://ita.ee.lbl.gov/traces/NASA_access_log_Jul95.gz | gunzip | head -n 30000 > data/nasa-access.log; } 2> /dev/null || true
sha256sum -c sha256sums
