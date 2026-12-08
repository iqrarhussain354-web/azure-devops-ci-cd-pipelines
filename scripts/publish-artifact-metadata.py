"""Generates build artifact traceability metadata for Azure Pipelines CI/CD."""

import argparse
import json
from datetime import datetime, timezone
from pathlib import Path


def build_metadata(build_id: str, commit_sha: str) -> dict:
    """Create a structured release metadata payload for CD promotion."""
    return {
        "build_id": build_id,
        "commit_sha": commit_sha,
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "pipeline_stages": ["PR", "CI", "CD-Staging", "CD-Production"],
        "telemetry_targets": ["Azure Monitor", "Application Insights", "Log Analytics Workspace"],
    }


def main() -> None:
    parser = argparse.ArgumentParser(description="Generate CI/CD build metadata.")
    parser.add_argument("--build-id", required=True)
    parser.add_argument("--commit", required=True)
    parser.add_argument("--output", required=True)
    args = parser.parse_args()

    out_path = Path(args.output)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(build_metadata(args.build_id, args.commit), indent=2), encoding="utf-8")
    print(f"Wrote build metadata to {out_path}")


if __name__ == "__main__":
    main()
