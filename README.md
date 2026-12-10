# HairBe

<p align="center">
  <img src="docs/achievements/swmaestro.png" width="100%" alt="SW마에스트로 14기 우수상, 아남타워건물주팀 헤어비: 얼굴형 분석과 가상 헤어 체험">
  <img src="docs/achievements/hairbe.png" width="100%" alt="누적 다운로드 10만+ (Google Play와 App Store 합산), Google Play 뷰티 카테고리 랭킹 6위">
</p>

## 서비스 개요

"야, 나 앞머리 있는게 나아, 없는게 나아??"  
"아... 스타일 좀 바꾸고 싶은데, 머리 어떻게 하지???"

여러분, 머리는 바꾸고 싶은데, 나한테 잘 어울릴지는 모르겠고... 직접 해보기에는 망설인 경험이 있으신가요?  
나에게 어울리는 스타일을 정교하게 추천받고, AI를 사용해 자연스럽게 헤어를 바꿔볼 수 있는 서비스 '헤어비'를 체험해보세요!

### 문제 인식

- 헤어스타일은 직접 해 보기 전에는 어울릴지 알 수 없어, 새로운 스타일을 시도하기 부담스러움
  - 자체 설문(2023.05.21~05.24, 120명)에서 70.2%가 어울리지 않을까 봐 새로운 스타일을 시도하지 못한다고 답함
- 스타일의 어울림을 결정하는 요소가 많아, 개인이 판단하기 어려움
  - 같은 설문에서 81%가 자신에게 어울리는 스타일을 알기 어렵다고 답함
  - '톤앤핏' 대표 김혜인, '스타일 하우' 대표 김송하 인터뷰

### 해결 방안

- 얼굴형 분석으로 전문가 수준의 헤어스타일 추천 제공
- 생성형 AI로 사진 품질의 가상 헤어 체험 제공
- 어울리는 스타일을 추천받고 다양한 스타일을 미리 체험해 볼 수 있는 환경을 만들어 문제 해결

## 기술 스택

**언어, 프레임워크**\
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white) ![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)

**상태 관리, 라우팅**\
![Riverpod](https://img.shields.io/badge/Riverpod-2D3748?style=for-the-badge&logo=flutter&logoColor=white) ![go_router](https://img.shields.io/badge/go__router-02569B?style=for-the-badge&logo=flutter&logoColor=white)

**네트워크, 데이터**\
![Dio](https://img.shields.io/badge/Dio-0175C2?style=for-the-badge&logo=dart&logoColor=white) ![Retrofit](https://img.shields.io/badge/Retrofit-0175C2?style=for-the-badge&logo=dart&logoColor=white) ![freezed](https://img.shields.io/badge/freezed-0175C2?style=for-the-badge&logo=dart&logoColor=white) ![json_serializable](https://img.shields.io/badge/json__serializable-0175C2?style=for-the-badge&logo=dart&logoColor=white)

**Firebase**\
![Analytics](https://img.shields.io/badge/Analytics-DD2C00?style=for-the-badge&logo=firebase&logoColor=white) ![Crashlytics](https://img.shields.io/badge/Crashlytics-DD2C00?style=for-the-badge&logo=firebase&logoColor=white) ![Cloud Messaging](https://img.shields.io/badge/Cloud%20Messaging-DD2C00?style=for-the-badge&logo=firebase&logoColor=white) ![Remote Config](https://img.shields.io/badge/Remote%20Config-DD2C00?style=for-the-badge&logo=firebase&logoColor=white)

**얼굴 인식, 결제**\
![Google ML Kit](https://img.shields.io/badge/Google%20ML%20Kit-4285F4?style=for-the-badge&logo=google&logoColor=white) ![RevenueCat](https://img.shields.io/badge/RevenueCat-F2545B?style=for-the-badge&logo=revenuecat&logoColor=white)

## 아키텍처

> `main` 브랜치(Redesign) 코드 기준입니다.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/architecture-dark.png">
  <img src="docs/architecture.png" width="700" alt="사용자 입력이 View, Notifier를 거쳐 domain의 Repository 인터페이스를 호출하고, datasource의 RepositoryImpl이 그 인터페이스를 구현해 DataSource로 API 서버, S3, RevenueCat을 호출하는 구조. core의 di가 구현체를 만들어 인터페이스로 제공하고, Firebase 푸시 알림은 core의 notification과 router를 거쳐 화면으로 이어진다.">
</picture>

### 폴더 구조

```
lib/
├── main.dart            초기화 후 ProviderScope와 MaterialApp.router 실행
├── env/                 dev, prod 진입점과 서버 주소, 키 설정
├── core/
│   ├── di/              Repository 인터페이스 타입 Provider (구현체 연결)
│   ├── router/          go_router 라우트와 시작 상태에 따른 redirect
│   ├── network/         Dio, HttpClient 설정
│   ├── storage/         SharedPreferences, 앱 폴더, Remote Config 값
│   ├── initialize/      Firebase, Crashlytics, FCM 권한, RevenueCat 초기화
│   ├── notification/    FCM 수신과 알림 탭 시 결과 화면 이동
│   └── firebase/        환경별 Firebase 옵션
├── domain/
│   ├── model/           API 응답과 화면에서 함께 쓰는 모델 (freezed, json_serializable)
│   └── repository/      Repository 인터페이스
├── datasource/
│   ├── datasource/      API, S3, RevenueCat, Remote Config, 기기 기능 호출
│   └── repository/      domain Repository 구현체
├── presentation/        기능별 폴더 (view, component, provider)
│   ├── splash/          시작 화면, 서버 점검, 업데이트, 약관 동의
│   ├── home/            홈, 약관
│   ├── faceshape/       얼굴 촬영, 광대와 턱 선택, 얼굴형 리포트, 추천 스타일
│   ├── photo/           앨범, 카메라, 사진 상세
│   ├── editor/          AI 헤어 에디터 (스타일 선택, 결제, 생성 대기, 결과)
│   ├── user/            사용자 정보와 내 기록 (AI 헤어생성, 얼굴형 분석)
│   ├── settings/        설정
│   ├── ui/              Redesign 디자인 시스템 (색상, 글꼴, 크기, 다이얼로그)
│   └── util/            카메라와 앨범 권한, 이미지 크기 계산
├── common/              공통 위젯, 상수, 예외, 레이아웃, 유틸, 에러 화면 (env만 참조)
└── l10n/, generated/    다국어 문자열 (intl)
```

## 화면

> 모든 화면은 각 브랜치의 실제 Flutter 위젯을 테스트 환경에서 렌더링한 목업입니다.
> 화면에 사용된 인물 사진들은 AI로 생성된 이미지들이며, 분석 수치와 기록 및 결제 내용은 예시 데이터입니다.

HairBe에는 두 버전의 UI가 있습니다. 얼굴형 분석 화면은 Release와 Redesign이 같아서 한 번만 실었습니다.


| 버전           | 브랜치             | 설명                             |
| ------------ | --------------- | ------------------------------ |
| **Release**  | `prod`          | 스토어에 출시한 버전 (2.1.2)            |
| **Redesign** | `main`, `dev`   | 홈, AI 헤어 에디터, 내 기록을 새로 디자인한 버전 |



| Release 홈                                                                                                             | Redesign 홈                                                                                                       |
| :---------------------------------------------------------------------------------------------------------------------: | :----------------------------------------------------------------------------------------------------------------: |
| <img src="docs/portfolio/v1/0-common/01-home.png" width="180" alt="AI 헤어 에디터 카드 아래에 얼굴형 분석과 검사지 확인 버튼이 있는 Release 홈"> | <img src="docs/portfolio/v2/0-common/01-home.png" width="180" alt="AI 헤어 에디터 카드와 얼굴형 분석 카드가 위아래로 놓인 Redesign 홈"> |


Release 홈은 AI 헤어 에디터 카드 아래에 얼굴형 분석과 검사지 확인 버튼을 둡니다.\
Redesign은 두 기능을 같은 크기의 카드로 위아래에 두고, 에디터 카드에서는 같은 얼굴의 두 헤어스타일을 슬라이더로 비교해 보여줍니다.

<details>
<summary><b>얼굴형 분석 리포트</b> (공통)</summary>
<br>

가이드 타원에 얼굴을 맞춰 촬영하고 광대와 턱 모양을 고르면 얼굴형 리포트가 열립니다. 리포트는 얼굴형 설명, 측정 위치와 세로 비율, 추천 스타일(BEST PICK)과 피할 스타일(WORST PICK)로 이어지고, 스타일마다 그 이유를 따로 볼 수 있습니다.

| 얼굴 촬영 | 광대 확인 | 턱 모양 선택 |
| :---: | :---: | :---: |
| <img src="docs/portfolio/v1/1-face-report/01-camera.png" width="180" alt="얼굴을 타원형 가이드에 맞추는 촬영 화면"> | <img src="docs/portfolio/v1/1-face-report/02-cheekbone-check.png" width="180" alt="촬영한 사진을 보며 광대가 부각되는지 고르는 화면"> | <img src="docs/portfolio/v1/1-face-report/03-chin-check.png" width="180" alt="턱 사진과 네 가지 윤곽 그림을 비교해 고르는 화면"> |

| 얼굴형 리포트 | 측정 위치 | 얼굴 비율 |
| :---: | :---: | :---: |
| <img src="docs/portfolio/v1/1-face-report/04-report.png" width="180" alt="얼굴형 일러스트와 긴 둥근형 설명이 담긴 리포트"> | <img src="docs/portfolio/v1/1-face-report/05-measurements.png" width="180" alt="얼굴 사진 위에 측정선과 비율이 표시된 분석 사진"> | <img src="docs/portfolio/v1/1-face-report/06-proportions.png" width="180" alt="얼굴의 세로 비율과 이목구비 분석을 설명하는 리포트"> |

| 추천 스타일 | 추천 이유 | 피할 스타일 | 피할 이유 |
| :---: | :---: | :---: | :---: |
| <img src="docs/portfolio/v1/1-face-report/07-best-picks.png" width="180" alt="BEST PICK으로 추천하는 네 가지 헤어스타일"> | <img src="docs/portfolio/v1/1-face-report/08-best-reason.png" width="180" alt="긴머리를 추천하는 이유를 설명하는 화면"> | <img src="docs/portfolio/v1/1-face-report/09-worst-picks.png" width="180" alt="WORST PICK으로 피할 두 가지 헤어스타일"> | <img src="docs/portfolio/v1/1-face-report/10-worst-reason.png" width="180" alt="턱 밑 기장 단발을 피하는 이유를 설명하는 화면"> |

</details>

<details>
<summary><b>AI 헤어 체험</b> (Release)</summary>
<br>

여성 앞머리와 남성 헤어스타일을 체험합니다. 사진을 골라 1:1로 자른 뒤 헤어 파츠를 사진 위에 올려 위치, 크기, 각도를 맞추면 AI가 파츠를 자연스럽게 합성한 사진을 만듭니다. 남성은 '헤어 제거'로 원래 머리를 지운 사진 위에 파츠를 올립니다. 남성 체험 화면의 사진(원본, 헤어 제거, 결과)은 발표자료에 담긴 실제 앱 화면에서 가져왔습니다.

| 체험 선택 | 사진 선택 | 1:1 자르기 |
| :---: | :---: | :---: |
| <img src="docs/portfolio/v1/2-hair-tryon/01-editor-select.png" width="180" alt="AI 앞머리 생성과 AI 남자머리 생성 중 하나를 고르는 화면"> | <img src="docs/portfolio/v1/2-hair-tryon/02-album.png" width="180" alt="카메라 버튼과 앨범 사진이 격자로 놓인 사진 선택 화면"> | <img src="docs/portfolio/v1/2-hair-tryon/03-crop.png" width="180" alt="사진을 1:1 비율로 자르는 화면"> |

| 앞머리 편집 | 생성 중 | 앞머리 결과 |
| :---: | :---: | :---: |
| <img src="docs/portfolio/v1/2-hair-tryon/04-bang-editor.png" width="180" alt="시스루뱅 파츠를 사진 위에 기울여 맞추는 편집 화면"> | <img src="docs/portfolio/v1/2-hair-tryon/05-bang-generating.png" width="180" alt="파츠를 올린 사진 위에 생성 진행률이 표시된 화면"> | <img src="docs/portfolio/v1/2-hair-tryon/06-bang-result.png" width="180" alt="시스루뱅이 합성된 결과와 공유, 저장 버튼"> |

| 남성 헤어 편집 | 생성 중 | 남성 결과 |
| :---: | :---: | :---: |
| <img src="docs/portfolio/v1/2-hair-tryon/07-men-editor.png" width="180" alt="머리를 지운 사진 위에 포마드컷 파츠를 올린 편집 화면"> | <img src="docs/portfolio/v1/2-hair-tryon/08-men-generating.png" width="180" alt="남성 사진 위에 생성 진행률이 표시된 화면"> | <img src="docs/portfolio/v1/2-hair-tryon/09-men-result.png" width="180" alt="포마드컷이 적용된 남성 결과와 공유, 저장 버튼"> |

</details>

<details>
<summary><b>AI 헤어 에디터</b> (Redesign)</summary>
<br>

파츠를 직접 맞추는 대신 사진 한 장과 원하는 스타일 여러 개를 고르고 결제를 확인하면 한 번에 생성합니다. 생성은 대기 순서대로 진행되고 화면을 벗어나도 멈추지 않으며, 완료 알림을 받을 수 있습니다. 결과는 원본과 비교해 보고 한 장씩 또는 전체를 저장합니다.

| 에디터 시작 | 사진 선택 | 스타일 선택 | 결제 확인 |
| :---: | :---: | :---: | :---: |
| <img src="docs/portfolio/v2/2-hair-tryon/01-start.png" width="180" alt="여러 헤어스타일 체험과 오늘의 무료 체험을 고르는 시작 화면"> | <img src="docs/portfolio/v2/2-hair-tryon/02-album.png" width="180" alt="헤어 생성에 쓸 사진 한 장을 고르는 1단계 화면"> | <img src="docs/portfolio/v2/2-hair-tryon/03-style-select.png" width="180" alt="여러 헤어스타일 썸네일에 선택 표시가 된 2단계 화면"> | <img src="docs/portfolio/v2/2-hair-tryon/04-payment.png" width="180" alt="상품 내용과 세부정보를 확인하는 결제 확인 화면"> |

| 생성 대기 | 생성 결과 | 결과 보기와 원본 비교 |
| :---: | :---: | :---: |
| <img src="docs/portfolio/v2/2-hair-tryon/05-generating.png" width="180" alt="대기 순위와 완료 알림 받기 버튼이 있는 생성 대기 화면"> | <img src="docs/portfolio/v2/2-hair-tryon/06-results.png" width="180" alt="스타일별 생성 결과 목록과 전체 저장 버튼"> | <img src="docs/portfolio/v2/2-hair-tryon/07-result-detail.png" width="180" alt="결과 사진을 크게 보고 원본 대조 버튼과 스타일 목록이 있는 화면"> |

</details>

<details>
<summary><b>내 기록, 설정, 약관 동의</b></summary>
<br>

Release는 홈의 '나의 검사지 확인하기'에서 지난 얼굴형 분석 결과를 봅니다. Redesign은 **MY**의 내 기록에서 AI 헤어 생성 기록과 얼굴형 분석 기록을 탭으로 나눠 보여주고, 메뉴에 설정을 따로 둡니다. 처음 실행할 때 뜨는 약관 동의는 Release와 Redesign이 같습니다.

| 약관 동의 (공통) | 설정 (Redesign) |
| :---: | :---: |
| <img src="docs/portfolio/v1/0-common/02-terms-agreement.png" width="180" alt="필수 개인정보 수집과 선택 마케팅 알림 동의를 받는 화면"> | <img src="docs/portfolio/v2/0-common/02-settings.png" width="180" alt="내 정보 확인, 문의하기, 이용약관, 개인정보 처리방침이 있는 설정 화면"> |

| 검사지 목록 (Release) | AI 헤어생성 기록 (Redesign) | 얼굴형 분석 기록 (Redesign) |
| :---: | :---: | :---: |
| <img src="docs/portfolio/v1/1-face-report/11-history.png" width="180" alt="지난 얼굴형 분석 결과 목록"> | <img src="docs/portfolio/v2/2-hair-tryon/08-history.png" width="180" alt="내 기록의 AI 헤어생성 탭에서 생성 기록을 카드로 보는 화면"> | <img src="docs/portfolio/v2/1-face-report/01-history.png" width="180" alt="내 기록의 얼굴형 분석 탭에서 분석 결과 목록을 보는 화면"> |

</details>