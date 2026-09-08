---
name: asset-register
description: "\"자산 등록해 줘\" 요청 시 작업한 문서를 {프로젝트}/{구분} 구조로 사내 문서 repo에 복사하고 출처 메타를 남긴다. 사용자가 '자산 등록', '자산으로 등록', 'register asset'이라고 말하면 사용."
---

# 자산 등록

`R = python3 <이 SKILL.md가 있는 폴더>/register_asset.py` (Windows에서 `python3` 없으면 `python` 사용)

저장 구조: `<설정한 root>/{project}/{category}/{원본파일명}`
(`root`는 사용자가 `--set-root` 로 지정한다. 문서 repo의 `docs/` 를 root로 잡았다면
결과는 `<repo>/docs/{project}/{category}/` 가 된다. 스크립트가 `docs` 를 덧붙이지 않는다.)

## 절차

1. **대상 문서 확인** — 명시 안 했으면 물어본다. 추측해서 복사하지 않는다.

2. **project 결정** — 문서가 나온 코드 repo 이름. `git -C <문서가 있는 디렉터리> rev-parse --show-toplevel` 의 basename을 쓴다. git repo가 아니거나 특정 프로젝트에 안 속하면 `_shared`.

3. **category 결정** — **네가 문서 내용을 보고 정한다.** 가능한 값은 `R --info` 로 확인. 애매하면 사용자에게 묻는다. 목록에 맞는 게 없으면 `asset.config`의 `categories`에 새 값을 추가할지 사용자에게 제안한다.

4. **실행**
   ```
   R <파일> --project <프로젝트> --category <구분> --summary "<한 줄 요약>"
   ```
   `--summary`는 네가 문서를 읽고 쓴다. 나중에 이 문서가 뭐였는지 찾는 유일한 단서다.

5. **결과 처리**
   - `문서 repo 경로 미설정` → 사용자에게 문서 repo 클론 경로를 묻고 `R --set-root <경로>` 후 재시도. 최초 1회만.
   - `EXISTS` → **덮어쓰기 전에 반드시 확인.** 기존 파일을 읽어 같은 문서의 새 버전인지 판단하고, 사용자에게 알린 뒤 동의를 받아 `--overwrite` 로 재실행한다. 별개 문서면 덮어쓰지 말고 파일명을 구분되게 바꿔서 등록한다.
   - 성공 → 복사 경로를 그대로 보고한다.

## 규칙
- **git 조작 금지.** 복사만 한다. `git add/commit/push`는 사용자가 직접 한다.
- 텍스트 문서(`.md`/`.txt`)에는 출처 frontmatter가 자동 주입된다. 바이너리(docx/pdf 등)는 원본 그대로 복사.
- 분류 판단 주체는 스크립트가 아니라 **너**다. 스크립트는 경로 조립·충돌 차단·메타 주입만 한다.

## 주입되는 frontmatter
```yaml
---
asset:
  source: /원본/경로/문서.md
  project: playv_api
  category: be
  registered: 2026-07-23
  summary: 결제 웹훅 재시도 설계 정리
---
```
