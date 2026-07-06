#!/usr/bin/env python3
"""
Trigger GitLab Pipeline via API
================================
Script để trigger pipeline từ command line hoặc từ AI agent.

CÁCH DÙNG:
    # Trigger pipeline đơn giản
    python trigger-pipeline.py --project-id 12345 --token YOUR_TRIGGER_TOKEN

    # Trigger với custom variables (AI prompt, v.v.)
    python trigger-pipeline.py \
        --project-id 12345 \
        --token YOUR_TRIGGER_TOKEN \
        --ref main \
        --var AI_PROMPT="Write a blog post about automation" \
        --var AI_MODEL="claude-3-5-sonnet-20241022"

    # Trigger và đợi kết quả
    python trigger-pipeline.py \
        --project-id 12345 \
        --token YOUR_TRIGGER_TOKEN \
        --wait

SETUP:
    pip install requests python-dotenv
    
    Tạo file .env:
        GITLAB_URL=https://gitlab.com
        GITLAB_PROJECT_ID=your_project_id
        GITLAB_TRIGGER_TOKEN=your_trigger_token
        GITLAB_PRIVATE_TOKEN=your_private_token
"""

import argparse
import os
import sys
import time
import json
from typing import Optional

try:
    import requests
except ImportError:
    print("❌ Cần cài requests: pip install requests")
    sys.exit(1)

try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    pass  # .env là tùy chọn


# ============================
# CONFIG
# ============================
GITLAB_URL = os.getenv("GITLAB_URL", "https://gitlab.com")
PROJECT_ID = os.getenv("GITLAB_PROJECT_ID", "")
TRIGGER_TOKEN = os.getenv("GITLAB_TRIGGER_TOKEN", "")
PRIVATE_TOKEN = os.getenv("GITLAB_PRIVATE_TOKEN", "")


# ============================
# TRIGGER PIPELINE
# ============================
def trigger_pipeline(
    gitlab_url: str,
    project_id: str,
    trigger_token: str,
    ref: str = "main",
    variables: dict = None
) -> dict:
    """Trigger a GitLab pipeline via API."""
    
    url = f"{gitlab_url}/api/v4/projects/{project_id}/trigger/pipeline"
    
    data = {
        "token": trigger_token,
        "ref": ref,
    }
    
    # Thêm variables nếu có
    if variables:
        for key, value in variables.items():
            data[f"variables[{key}]"] = value
    
    print(f"🚀 Triggering pipeline on branch '{ref}'...")
    if variables:
        print(f"   Variables: {json.dumps(variables, indent=2)}")
    
    response = requests.post(url, data=data, timeout=30)
    
    if response.status_code in [200, 201]:
        result = response.json()
        print(f"✅ Pipeline triggered!")
        print(f"   Pipeline ID: {result.get('id')}")
        print(f"   Status: {result.get('status')}")
        print(f"   URL: {result.get('web_url')}")
        return result
    else:
        print(f"❌ Trigger thất bại: {response.status_code}")
        print(f"   Response: {response.text}")
        sys.exit(1)


# ============================
# THEO DÕI PIPELINE
# ============================
def wait_for_pipeline(
    gitlab_url: str,
    project_id: str,
    pipeline_id: int,
    private_token: str,
    timeout: int = 600,  # 10 phút
    poll_interval: int = 10
) -> str:
    """Poll pipeline status until completion."""
    
    if not private_token:
        print("⚠️  Không có GITLAB_PRIVATE_TOKEN, không thể theo dõi pipeline")
        return "unknown"
    
    url = f"{gitlab_url}/api/v4/projects/{project_id}/pipelines/{pipeline_id}"
    headers = {"PRIVATE-TOKEN": private_token}
    
    print(f"\n⏳ Đang chờ pipeline #{pipeline_id}...")
    
    start_time = time.time()
    terminal_statuses = {"success", "failed", "canceled", "skipped"}
    
    while True:
        elapsed = time.time() - start_time
        
        if elapsed > timeout:
            print(f"\n⏰ Timeout sau {timeout}s")
            return "timeout"
        
        response = requests.get(url, headers=headers, timeout=10)
        
        if response.status_code != 200:
            print(f"❌ Không thể lấy status: {response.status_code}")
            time.sleep(poll_interval)
            continue
        
        pipeline = response.json()
        status = pipeline.get("status", "unknown")
        duration = pipeline.get("duration", 0)
        
        # In progress indicator
        status_icons = {
            "running": "🔄",
            "pending": "⏳",
            "success": "✅",
            "failed": "❌",
            "canceled": "🚫",
            "skipped": "⏭️",
        }
        icon = status_icons.get(status, "❓")
        
        print(f"   {icon} Status: {status} | Elapsed: {elapsed:.0f}s", end="\r")
        
        if status in terminal_statuses:
            print(f"\n\n{'=' * 40}")
            print(f"Pipeline #{pipeline_id} hoàn thành!")
            print(f"  Status: {icon} {status.upper()}")
            print(f"  Duration: {duration}s")
            print(f"  URL: {pipeline.get('web_url')}")
            print('=' * 40)
            return status
        
        time.sleep(poll_interval)


# ============================
# MAIN
# ============================
def main():
    parser = argparse.ArgumentParser(
        description="Trigger GitLab Pipeline từ command line",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__
    )
    
    parser.add_argument("--gitlab-url", default=GITLAB_URL, help="GitLab URL")
    parser.add_argument("--project-id", default=PROJECT_ID, required=not PROJECT_ID, 
                        help="GitLab Project ID")
    parser.add_argument("--token", default=TRIGGER_TOKEN, required=not TRIGGER_TOKEN,
                        help="Trigger Token (từ Settings → CI/CD → Pipeline triggers)")
    parser.add_argument("--ref", default="main", help="Branch/tag để trigger (default: main)")
    parser.add_argument("--var", action="append", nargs=1, metavar="KEY=VALUE",
                        help="CI/CD variable (có thể dùng nhiều lần)")
    parser.add_argument("--wait", action="store_true", 
                        help="Đợi pipeline hoàn thành")
    parser.add_argument("--timeout", type=int, default=600,
                        help="Timeout tính bằng giây khi --wait (default: 600)")
    
    args = parser.parse_args()
    
    # Parse variables
    variables = {}
    if args.var:
        for var in args.var:
            if "=" in var[0]:
                key, value = var[0].split("=", 1)
                variables[key] = value
            else:
                print(f"⚠️  Bỏ qua variable không hợp lệ: {var[0]} (cần format KEY=VALUE)")
    
    # Trigger
    result = trigger_pipeline(
        gitlab_url=args.gitlab_url,
        project_id=args.project_id,
        trigger_token=args.token,
        ref=args.ref,
        variables=variables
    )
    
    # Đợi nếu cần
    if args.wait and result.get("id"):
        final_status = wait_for_pipeline(
            gitlab_url=args.gitlab_url,
            project_id=args.project_id,
            pipeline_id=result["id"],
            private_token=PRIVATE_TOKEN,
            timeout=args.timeout
        )
        
        # Exit code theo kết quả
        sys.exit(0 if final_status == "success" else 1)


if __name__ == "__main__":
    main()
