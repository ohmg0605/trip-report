# 생도 국외여행 보고서

방학 국외여행 허가서·계획서 구글폼 답안을 정해진 표기 형식으로 자동 작성해 주는 웹앱입니다.
교번 + 이름 + 비밀번호로 들어가면 어느 기기에서든 같은 기록이 보여요.

## 구성

| 파일 | 역할 |
| --- | --- |
| `index.html` | 앱 화면 전체 |
| `config.js` | Supabase 연결 정보 (Project URL, Publishable 키) |
| `supabase/schema.sql` | Supabase에 한 번 실행하는 데이터베이스 설정 |

- **GitHub**: 이 코드를 보관하는 곳
- **Vercel**: 이 저장소를 가져다 인터넷 주소(`*.vercel.app`)로 띄워 주는 곳. 코드가 바뀌면 자동으로 다시 배포돼요.
- **Supabase**: 생도별 기록을 저장하는 데이터베이스

## 처음 설정 (한 번만)

### 1. Supabase 프로젝트 만들기
1. supabase.com 에 로그인 → **New project**
2. 이름 `trip-report`, Database Password 는 아무거나 길게(따로 적어 두기), Region 은 **Northeast Asia (Seoul)** → **Create new project**
3. 1~2분 기다리기

### 2. 데이터베이스 설정
1. 왼쪽 메뉴 **SQL Editor** → **New query**
2. 이 저장소의 `supabase/schema.sql` 내용을 전부 복사해 붙여 넣기 → **Run**
3. 아래에 `Success. No rows returned` 가 나오면 끝

### 3. 연결 정보 넣기
1. Supabase 왼쪽 아래 **Project Settings** → **API Keys** (또는 **Data API**)
2. **Project URL** 과 **Publishable key**(없으면 `anon` `public` 키)를 복사
3. `config.js` 의 `supabaseUrl`, `supabaseKey` 따옴표 안에 붙여 넣기
   - Publishable/anon 키는 공개돼도 괜찮은 키예요. **secret / service_role 키는 절대 넣지 마세요.**

### 4. Vercel 배포
1. vercel.com 로그인 → **Add New… → Project**
2. **Import Git Repository** 에서 GitHub 연결 → `trip-report` 의 **Import**
3. 설정은 건드리지 말고 **Deploy**
4. 끝나면 나오는 `https://….vercel.app` 주소가 앱 주소예요. 폰 홈 화면에 추가해 두면 편해요.

## 보안 메모
- 기록 표는 직접 읽을 수 없게 잠겨 있고, 교번·이름·비밀번호가 맞을 때만 `cadet_login` / `cadet_save` 함수로 읽고 씁니다.
- 비밀번호는 암호화(bcrypt)되어 저장돼요. 잊어버리면 Supabase 대시보드 Table Editor 에서 그 교번 줄을 지우고 새로 만들어야 해요.
