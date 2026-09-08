#!/usr/bin/env python3
"""자산 등록: AI가 정한 project/category로 문서 repo에 복사하고 출처 메타를 남긴다.

분류 판단은 AI가 한다. 이 스크립트는 경로 조립 / 충돌 차단 / 메타 주입만 담당.
"""
import argparse
import datetime
import shutil
import json
import sys
from pathlib import Path

# 배포되는 공통 정책(categories). 스킬과 함께 갱신된다.
CONFIG = Path(__file__).with_name("asset.config")
# 개인별 설정(문서 repo 클론 경로). 배포 대상이 아니라 각자 로컬에만 있다.
LOCAL = Path.home() / ".claude" / "asset-register.local.json"
TEXT_EXT = {".md", ".markdown", ".txt"}


def load_config():
    if not CONFIG.exists():
        sys.exit(f"설정 없음: {CONFIG}")
    return json.loads(CONFIG.read_text(encoding="utf-8"))


def get_root():
    root = json.loads(LOCAL.read_text(encoding="utf-8")).get("root") if LOCAL.exists() else None
    if not root or not Path(root).expanduser().is_dir():
        sys.exit(
            f"문서 repo 경로 미설정/없음: {root or '(비어 있음)'}\n"
            "문서 repo를 로컬에 클론한 뒤 `register_asset.py --set-root <클론경로>` 실행."
        )
    return Path(root).expanduser()


def set_root(path):
    p = Path(path).expanduser()
    if not p.is_dir():
        sys.exit(f"경로 없음: {p} (먼저 문서 repo를 클론할 것)")
    LOCAL.parent.mkdir(parents=True, exist_ok=True)
    LOCAL.write_text(json.dumps({"root": str(p)}, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return f"repo 경로 설정: {p}\n(저장 위치: {LOCAL})"


def frontmatter(src, project, category, summary):
    lines = [
        "---",
        "asset:",
        f"  source: {src}",
        f"  project: {project}",
        f"  category: {category}",
        f"  registered: {datetime.date.today().isoformat()}",
    ]
    if summary:
        lines.append(f"  summary: {summary}")
    lines += ["---", ""]
    return "\n".join(lines)


def register(a, cfg, root):
    src = Path(a.file).expanduser()
    if not src.is_file():
        sys.exit(f"파일 없음: {src}")
    if a.category not in cfg["categories"]:
        sys.exit(f"허용 안 된 category: {a.category} (가능: {', '.join(cfg['categories'])})")

    dest_dir = root / a.project / a.category
    dest = dest_dir / src.name
    if dest.exists() and not a.overwrite:
        sys.exit(
            f"EXISTS {dest}\n"
            "같은 문서의 새 버전이면 --overwrite 로 재실행. 다른 문서면 파일명을 바꿔서 등록할 것."
        )

    existed = dest.exists()
    dest_dir.mkdir(parents=True, exist_ok=True)
    if src.suffix.lower() in TEXT_EXT:
        body = src.read_text(encoding="utf-8")
        dest.write_text(frontmatter(src, a.project, a.category, a.summary) + body, encoding="utf-8")
    else:
        shutil.copy2(src, dest)

    print(f"{'OVERWRITE' if existed else 'COPY'} {src.name} -> {dest}")
    print(f"\n※ 복사만 함. 커밋/푸시는 {root} 에서 직접.")


def main():
    p = argparse.ArgumentParser(description="자산 등록")
    p.add_argument("file", nargs="?", help="등록할 문서")
    p.add_argument("--project", help="프로젝트명 (문서가 나온 repo 이름, 공용이면 _shared)")
    p.add_argument("--category", help="구분 (be/fe 등, config의 categories 중 하나)")
    p.add_argument("--summary", help="한 줄 요약 (메타에 기록)")
    p.add_argument("--overwrite", action="store_true", help="기존 파일 덮어쓰기")
    p.add_argument("--set-root", metavar="PATH", help="문서 repo 클론 경로 설정 (최초 1회)")
    p.add_argument("--info", action="store_true", help="현재 root/categories 보기")
    a = p.parse_args()

    cfg = load_config()

    if a.set_root:
        print(set_root(a.set_root))
        return

    if a.info:
        local = json.loads(LOCAL.read_text(encoding="utf-8")) if LOCAL.exists() else {}
        print(f"root: {local.get('root') or '(미설정)'}")
        print(f"categories: {', '.join(cfg['categories'])}")
        return

    if not (a.file and a.project and a.category):
        p.error("file, --project, --category 모두 필요")

    register(a, cfg, get_root())


if __name__ == "__main__":
    main()
