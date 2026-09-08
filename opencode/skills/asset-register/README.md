# asset-register — 문서 자산 등록 스킬

AI로 작업한 문서를 사내 문서 repo에 `{프로젝트}/{구분}/` 구조로 모은다.
Claude Code / Cursor 양쪽에서 동일하게 동작한다. (macOS / Windows 공통)

## 설치

쓰는 도구의 스킬 경로에 그대로 클론한다. **폴더 이름은 반드시 `asset-register`.**

**Claude Code**

```bash
git clone https://github.com/Spodia-Inc/docs-skills ~/.claude/skills/asset-register
```

**Cursor**

```bash
git clone https://github.com/Spodia-Inc/docs-skills ~/.cursor/skills/asset-register
```

둘 다 쓰면 두 번 클론한다. 설치 후 Claude Code / Cursor **재시작**.

> Windows PowerShell도 경로만 `$HOME\.claude\skills\asset-register` 형태로 같다.
> private repo라 GitHub 인증이 되어 있어야 한다 (`gh auth login` 또는 SSH 키).

**셸이 익숙하지 않다면** Claude Code / Cursor에 아래를 붙여넣어도 된다.

```
https://github.com/Spodia-Inc/docs-skills 를 이 도구의 스킬 폴더에
asset-register 라는 이름으로 클론해줘
```

## 업데이트

분류 항목(`asset.config`)이 바뀌면 클론한 폴더에서 pull 하면 된다.

```bash
git -C ~/.claude/skills/asset-register pull
git -C ~/.cursor/skills/asset-register pull   # Cursor도 쓴다면
```

`asset.config` 는 실행할 때마다 읽으므로 **pull 즉시 반영**된다(재시작 불필요).
`SKILL.md` 가 바뀐 경우에만 새 세션이 필요하다.

## 최초 1회 설정

문서 repo를 클론한 뒤, AI에게 `자산 등록해 줘` 라고 하면 경로 미설정 에러가 뜨면서
AI가 클론 경로를 물어보고 알아서 설정해준다. 직접 하려면:

```bash
python3 ~/.claude/skills/asset-register/register_asset.py --set-root ~/workspace/<문서repo>/docs
```

경로는 `~/.claude/asset-register.local.json` 에 **개인별로** 저장된다.
스킬을 업데이트해도 유지되고, Claude Code / Cursor가 같은 설정을 공유한다.

> Python 3 필요. macOS/Linux는 `python3`, Windows는 보통 `python` 명령.

## 사용

작업한 문서가 있는 상태에서:

```
자산 등록해 줘 (파일명)
```

AI가 알아서:

1. `project` = 그 문서가 나온 git repo 이름 (특정 프로젝트에 안 속하면 `_shared`)
2. `category` = 문서 **내용을 읽고** 판단
3. `<설정한 root>/{project}/{category}/` 에 복사 + 출처 frontmatter 주입

**커밋/푸시는 하지 않는다.** 문서 repo에서 직접 `git add/commit/push` 할 것.

결과 예시:

`--set-root ~/workspace/<문서repo>/docs` 로 잡았다면:

```
<문서repo>/docs/
  playv_api/backend/결제-웹훅-설계.md
  playv_club_front/frontend/화면-설계.md
  _shared/architecture/2026-로드맵.md
```

스크립트는 `root` 아래에 `{project}/{category}` 만 만든다. `docs` 같은 상위 폴더를
쓰고 싶으면 그 폴더까지 포함해 `root` 로 지정하면 된다.

```yaml
---
asset:
  source: /Users/me/workspace/playv_api/notes/설계.md
  project: playv_api
  category: backend
  registered: 2026-07-23
  summary: 결제 웹훅 재시도 설계
---
```

같은 경로에 같은 파일명이 이미 있으면 **덮어쓰지 않고 멈춘다.** AI가 기존 파일을 읽어
같은 문서의 새 버전인지 확인하고 동의를 받은 뒤에만 덮어쓴다.

## 분류 구분(category) 추가

`asset.config` 의 `categories` 에 추가 후 PR. 머지되면 각자 `git pull`.

현재 값: `backend` `frontend` `infra` `mobile` `architecture` `troubleshooting` `etc` `common`

## 그 외 도구

Codex CLI / Gemini CLI 등은 `PORTING.md` 참고.
