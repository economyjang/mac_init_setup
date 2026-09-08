# 다른 AI 플랫폼에 붙이기

로직은 `register_asset.py` 하나뿐. 각 플랫폼엔 "언제 부르고 무엇을 판단할지"만 알려준다.

공통 지시문 (아래 각 플랫폼에 그대로 넣기):

```
"자산 등록해 줘" 요청 시:
1. 대상 문서를 확인한다(미지정이면 물어본다).
2. project = 그 문서가 나온 git repo의 toplevel basename. 없으면 _shared.
3. category = 문서 내용을 보고 직접 정한다. 가능 값은
   `python3 ~/.claude/skills/asset-register/register_asset.py --info` 로 확인.
4. 실행:
   python3 ~/.claude/skills/asset-register/register_asset.py <파일> \
     --project <프로젝트> --category <구분> --summary "<한 줄 요약>"
5. EXISTS 가 나오면 기존 파일을 읽어 같은 문서의 새 버전인지 판단하고,
   사용자 동의를 받은 뒤에만 --overwrite 로 재실행한다.
6. git add/commit/push 는 하지 않는다. 사용자가 직접 한다.
```

- **Cursor** — `.cursor/rules/asset-register.mdc` 에 `description: 자산 등록 요청 처리` frontmatter + 위 지시문
- **Codex CLI / Gemini CLI** — `AGENTS.md` 에 `## 자산 등록` 섹션으로 위 지시문
- **셸 단독** — `alias 자산등록='python3 ~/.claude/skills/asset-register/register_asset.py'` (project/category 직접 입력)

## 불가능한 환경
claude.ai / ChatGPT 웹 등 브라우저 챗 UI는 로컬 파일시스템 접근이 없어 동작 불가.
