import json
from pathlib import Path

REPORT = Path("/output/report.json")

def test_report_exists():
    assert REPORT.exists(), "report.json was not created"

def test_schema_keys():
    data = json.loads(REPORT.read_text())
    for key in ["total_logs", "valid_logs", "invalid_logs", "users"]:
        assert key in data

def test_counts_consistency():
    data = json.loads(REPORT.read_text())
    assert data["total_logs"] == data["valid_logs"] + data["invalid_logs"]

def test_users_sorted_desc():
    users = json.loads(REPORT.read_text())["users"]
    counts = [u["action_count"] for u in users]
    assert counts == sorted(counts, reverse=True)
