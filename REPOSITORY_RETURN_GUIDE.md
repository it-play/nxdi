# NXDI 저장소 복귀 이력

2026년 12월 23일 복귀 기준 저장소는 [it-play/nxdi](https://github.com/it-play/nxdi)다. 9월 28일부터 사용한 [임시 포크](https://github.com/tmp-it-play/nxdi)의 커밋과 기존 운영 환경을 보존한다.

## 코드와 작업 규칙

- 복귀 전 원본 `main`은 `e204e5a`, 임시 포크의 마지막 `main`은 `7f2c7de`였다. 원본만의 커밋은 없었고 임시 포크가 101개 커밋 앞섰다. [두 시점 사이의 변경](https://github.com/it-play/nxdi/compare/e204e5a...7f2c7de)을 이력과 함께 복귀 브랜치에 반영했다.
- `0e7dc3b`에서 임시 작업 지침을 제거하고 커밋·PR 스킬과 PR 생성 스크립트를 이전 기준으로 복원했다. `e37acde`에서 두 스킬과 스크립트를 실제 브랜치 구성에 맞췄다. 공시 스킬, 테스트 정책, CI 개선은 유지했다.
- 임시 포크의 브랜치 이름과 분기점, PR 의무는 종료됐다. PR을 만들 때는 `origin`과 대상 브랜치를 확인한다. `it-play/nxdi`도 포크이므로 GitHub CLI에서 저장소를 지정할 때는 `--repo it-play/nxdi`를 사용한다.

## 다른 로컬 복제본 전환

각 복제본에서 작업 파일, 미전송 커밋, 별도 push 주소와 추적 브랜치를 먼저 확인한다. 미완료 작업은 보존한다.

```bash
git status --short --branch
git branch -vv
git remote -v
git remote set-url origin https://github.com/it-play/nxdi.git
git fetch origin
git remote set-head origin --auto
git remote -v
git symbolic-ref --short refs/remotes/origin/HEAD
git branch -vv
```

fetch와 push 주소가 모두 원본을 가리키는지 확인한다. 별도의 push 주소가 남아 있으면 용도를 확인하고 함께 변경한다. 로컬 `main`에 고유한 커밋이 없다면 `main`에서 `git merge --ff-only origin/main`으로 갱신한다. 이력이 갈라졌다면 변경을 먼저 비교한다.

## 운영 전환과 검증

복귀 직전 [클라이언트 CI](https://github.com/tmp-it-play/nxdi/actions/runs/46556579819)와 Vercel 운영 배포는 `7f2c7de`에서 성공했다. [마지막 서버 배포](https://github.com/tmp-it-play/nxdi/actions/runs/46291741028)는 `2a98dcf`였다. 두 커밋의 `server/` 내용이 동일하고 운영 서버의 소스·배포 파일도 일치했다. 현재 마이그레이션 6개의 적용과 체크섬을 확인했다.

1. 양쪽 서버 배포를 중지하고 진행 중이거나 대기 중인 실행이 없는지 확인한다. `server/**` 변경을 포함한 복귀 PR의 병합이 서버 재시작으로 이어지지 않도록 한다. [원본 CI](https://github.com/it-play/nxdi/actions/workflows/ci.yml)의 Client와 Server 결과를 병합 전후에 확인한다.
2. 원본 `main`에 임시 포크 이력이 포함된 뒤 기존 Vercel 프로젝트를 원본에 연결한다. 루트 `client`, 운영 브랜치 `main`, 기존 도메인과 환경변수를 유지한다. 운영 배포의 Git 저장소와 SHA를 대조한다. [변경 감지](client/vercel.json)로 취소되면 [해당 배포만 다시 빌드](https://vercel.com/docs/project-configuration/project-settings)한다.
3. 정상 이미지와 운영 설정의 복구 수단을 확보한다. 원본 `production` 환경, [서버 기동 조건](server/src/config/env.ts), DB 연결과 기존 암호화 키를 확인한다. [배포 절차](server/deploy/deployspec.yml)는 컨테이너를 중지한 뒤 빌드하므로 점검 시간에 [원본 서버 배포](https://github.com/it-play/nxdi/actions/workflows/deploy-server.yml)만 활성화하고 한 번 실행한다.
4. 배포 SHA와 성공 상태, 컨테이너와 Nginx 검사를 확인한다. [홈](https://nxdi.vercel.app/)과 [API 프록시](https://nxdi.vercel.app/api/public/home)는 각각 HTTP 200과 HTML, JSON을 반환해야 한다. [백엔드 상태](https://kimtaeeun.site/nxdi-api/health)의 서비스와 DB가 모두 `ok`인지 확인한다.
5. 임시 포크의 배포를 중지 상태로 유지한다. 다른 서비스에 영향이 없는 임시 전용 권한만 정리하고 기존 PR 이력은 보존한다.

전환 중 문제가 생기면 추가 배포를 멈춘다. 프런트엔드는 직전 정상 배포로 도메인을 되돌린다. 서버는 DB 변경 여부와 호환성을 확인한 뒤 보관한 정상 이미지와 설정으로 복구한다. `e204e5a`는 도구 원복 기준이므로 운영 서버 복구에 사용하지 않는다.
