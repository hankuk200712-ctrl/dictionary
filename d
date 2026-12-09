import streamlit as st
import random
import os
from pathlib import Path
from PIL import Image

# =====================================
# 1. 페이지 설정
# =====================================

st.set_page_config(
    page_title="부산 생물 도감",
    page_icon="🌊",
    layout="wide"
)

st.title("🌊 부산 인근 해양보호구역 생물 도감")
st.subheader("부산의 바다 혹은 주변에 서식하는 생물을 만나보세요!")

st.markdown("""
낙동강 하구, 오륙도 및 남형제섬, 나무섬 일대의
다양한 해양생물과 생태적 특징을 알아보는 도감입니다.
""")

st.divider()


# =====================================
# 2. 해양생물 데이터
# =====================================

marine_data = {

    "잘피 (거머리말)": {
        "region": "낙동강 하구",
        "category": "해초류",
        "status": "해양보호생물",
        "summary": "바닷속에 뿌리를 내리고 살아가는 해양 현화식물",
        "description": "잘피는 바닷속 모래나 진흙 바닥에 뿌리를 내리고 살아가는 해양 현화식물이다. 광합성을 통해 산소를 공급하고 다양한 해양생물에게 먹이와 서식처를 제공한다.",
        "image": "seagrass.jpg"
    },

    "상괭이": {
        "region": "낙동강 하구",
        "category": "포유류",
        "status": "해양보호 / 멸종위기 생물",
        "summary": "우리나라의 작은 인종을 공식화하는",
        "description": "상괭이는 등지느러미가 유일하지 않은 작은 고래이다. 대부분의 파인애플 해양에서 생활하며 물고기와 갑각류 등을 먹습니다.",
        "image": "porpoise.jpg"
    },

    "흰발농게": {
        "region": "낙동강 하구",
        "category": "절지동물",
        "status": "해양보호생물 / 멸종위기 야생생물 II급",
        "summary": "수컷의 한쪽 집게발이 크고 흰색인 갯벌 생물",
        "description": "흰발농게는 갯벌에 구멍을 파고 살아가는 작은 게이다. 수컷은 한쪽 집게발이 매우 크고 흰색을 띤다.",
        "image": "crab.jpg"
    },

    "검은머리갈매기": {
        "region": "낙동강 하구",
        "category": "조류",
        "status": "멸종위기 야생생물 II급",
        "summary": "번식기에 머리가 검은색으로 변하는 갈매기",
        "description": "검은머리갈매기는 해안 습지와 갯벌에서 생활하며 갯벌과 하구에서 먹이를 찾는다.",
        "image": "gull.jpg"
    },

    "부채뿔산호": {
        "region": "오륙도 및 남형제섬",
        "category": "자포동물",
        "status": "해양보호생물",
        "summary": "바닷속에서 가지를 뻗어 살아가는 산호류",
        "description": "부채뿔산호는 자포동물에 속하는 산호류이다. 촉수를 이용해 먹이를 포획하며 산호 군락은 다양한 해양생물에게 서식 공간을 제공한다.",
        "image": "coral.jpg"
    },

    "해마": {
        "region": "오륙도 및 남형제섬",
        "category": "어류",
        "status": "해양보호생물",
        "summary": "말과 비슷한 머리 모양을 가진 독특한 물고기",
        "description": "해마는 실고기과에 속하는 어류이다. 꼬리로 해조류 등을 붙잡고 생활하며 수컷이 육아낭에서 알을 보호하는 독특한 번식 방식으로 알려져 있다.",
        "image": "seahorse.jpg"
    },

    "감태": {
        "region": "나무섬 일대",
        "category": "해조류",
        "status": "해양보호생물",
        "summary": "연안 암반에 붙어 자라는 대형 갈조류",
        "description": "감태는 갈조류에 속하는 대형 해조류이다. 바닷속 암반에 부착하여 자라며 다양한 해양생물에게 먹이와 은신처를 제공한다.",
        "image": "kelp.jpg"
    },

    "유착나무돌산호": {
        "region": "나무섬 일대",
        "category": "자포동물",
        "status": "해양보호생물",
        "summary": "단단한 골격을 형성하는 돌산호류",
        "description": "유착나무돌산호는 자포동물에 속하는 돌산호류이다. 여러 산호 개체가 군체를 이루며 석회질 골격을 형성한다.",
        "image": "coral2.jpg"
    }
}


# =====================================
# 3. 필터링 함수
# =====================================

regions = ["전체", "낙동강 하구", "오륙도 및 남형제섬", "나무섬 일대"]

categories = ["전체"] + sorted(set(
    data["category"] for data in marine_data.values()
))


def filter_species(region, category):

    result = []

    for name, data in marine_data.items():

        if region != "전체" and data["region"] != region:
            continue

        if category != "전체" and data["category"] != category:
            continue

        result.append(name)

    return result


# =====================================
# 4. Colab 업로드 이미지 불러오기 함수
# =====================================

def load_image(name):

    filename = marine_data[name]["image"]

    if not filename:
        return None

    # Colab의 이미지 저장 위치를 순서대로 확인
    possible_paths = [
        Path("/content/marine_images") / filename,
        Path("/content") / filename,
        Path("marine_images") / filename,
        Path(filename)
    ]

    for path in possible_paths:

        if path.exists():

            try:
                with Image.open(path) as img:
                    return img.copy()

            except Exception:
                return None

    return None


# =====================================
# 5. 생물 상세 정보 함수
# =====================================

def show_species(name):

    data = marine_data[name]

    st.markdown(f"## 🐚 {name}")

    img = load_image(name)

    if img is not None:
        st.image(img, use_container_width=True)
    else:
        st.info("이미지를 불러올 수 없습니다. 이미지 파일명을 확인해 주세요.")

    col1, col2 = st.columns(2)

    with col1:
        st.markdown("**📍 서식 보호구역**")
        st.write(data["region"])

        st.markdown("**🧬 생물 분류**")
        st.write(data["category"])

    with col2:
        st.markdown("**🛡️ 보호 등급**")
        st.write(data["status"])

        st.markdown("**📌 한 줄 요약**")
        st.write(data["summary"])

    st.markdown("### 🌱 생태 특징")
    st.write(data["description"])


# =====================================
# 6. 사이드바 필터
# =====================================

st.sidebar.title("🔍 생물 탐색")

selected_region = st.sidebar.selectbox(
    "서식 보호구역",
    regions
)

selected_category = st.sidebar.selectbox(
    "생물 분류",
    categories
)

candidates = filter_species(
    selected_region,
    selected_category
)

st.sidebar.write(f"검색 결과: {len(candidates)}종")


# =====================================
# 7. 화면 탭 구성
# =====================================

tab1, tab2, tab3 = st.tabs([
    "📖 생물 도감",
    "📚 전체 생물 목록",
    "🎲 랜덤 뽑기 & 퀴즈"
])


# =====================================
# 탭 1. 생물 도감
# =====================================

with tab1:

    st.header("해양생물 상세 검색")

    if len(candidates) > 0:

        selected_species = st.sidebar.selectbox(
            "생물 선택",
            candidates,
            key="species_select"
        )

        if st.sidebar.button("상세 보기"):
            st.session_state["show_detail"] = selected_species

        if "show_detail" not in st.session_state:
            st.session_state["show_detail"] = candidates[0]

        if st.session_state["show_detail"] not in candidates:
            st.session_state["show_detail"] = candidates[0]

        show_species(st.session_state["show_detail"])

    else:
        st.warning("선택한 조건에 해당하는 생물이 없습니다.")


# =====================================
# 탭 2. 전체 생물 목록
# =====================================

with tab2:

    st.header("📚 전체 생물 한눈에 보기")

    for name, data in marine_data.items():

        with st.expander(name):

            img = load_image(name)

            if img is not None:
                st.image(img, width=300)

            st.write("보호구역:", data["region"])
            st.write("분류:", data["category"])
            st.write("보호 등급:", data["status"])
            st.write("요약:", data["summary"])


# =====================================
# 탭 3. 랜덤 추첨 및 퀴즈
# =====================================

with tab3:

    st.header("🎲 오늘의 해양생물 랜덤 뽑기")

    st.write("현재 사이드바 필터 조건에 맞는 생물 중 한 종을 추첨합니다.")

    if st.button("🎯 랜덤 뽑기 & 퀴즈 만들기"):

        if len(candidates) > 0:
            quiz_candidates = candidates
        else:
            quiz_candidates = list(marine_data.keys())

        selected = random.choice(quiz_candidates)

        st.session_state["quiz_species"] = selected
        st.session_state["quiz_candidate_count"] = len(quiz_candidates)

        st.session_state["quiz_question_type"] = random.choice(
            ["region", "category"]
        )

        data = marine_data[selected]

        correct = (
            data["region"]
            if st.session_state["quiz_question_type"] == "region"
            else data["category"]
        )

        if st.session_state["quiz_question_type"] == "region":

            wrong = [
                r for r in regions
                if r != "전체" and r != correct
            ]

            question = f"{selected}이(가) 서식하는 보호구역은 어디일까요?"

        else:

            wrong = [
                c for c in categories
                if c != "전체" and c != correct
            ]

            question = f"{selected}의 생물 분류는 무엇일까요?"

        choices = [correct] + random.sample(wrong, 2)
        random.shuffle(choices)

        st.session_state["quiz_correct"] = correct
        st.session_state["quiz_choices"] = choices
        st.session_state["quiz_question"] = question

        st.session_state["quiz_explanation"] = (
            f"이 생물의 서식 보호구역은 {data['region']}이며, "
            f"생물 분류는 {data['category']}입니다. "
            f"생태 특징: {data['summary']}"
        )

    # 추첨 결과 출력
    if "quiz_species" in st.session_state:

        selected = st.session_state["quiz_species"]

        st.success(
            f"총 {st.session_state['quiz_candidate_count']}종 후보 중 선정!"
        )

        st.markdown(f"## 🐚 오늘의 주인공: {selected}")

        img = load_image(selected)

        if img is not None:
            st.image(img, width=350)
        else:
            st.info("이미지를 불러올 수 없습니다.")

        data = marine_data[selected]

        st.write("보호구역:", data["region"])
        st.write("분류:", data["category"])
        st.write("보호 등급:", data["status"])
        st.write("생태 특징:", data["description"])

        st.divider()

        st.subheader("📝 자동 생성 퀴즈")

        st.write(st.session_state["quiz_question"])

        answer = st.radio(
            "정답을 선택하세요.",
            st.session_state["quiz_choices"],
            key="quiz_answer"
        )

        if st.button("정답 확인"):

            if answer == st.session_state["quiz_correct"]:
                st.success("🎉 정답입니다!")
            else:
                st.error("❌ 오답입니다.")

            st.info(
                "정답: " + st.session_state["quiz_correct"]
            )

            st.write(st.session_state["quiz_explanation"])


# =====================================
# 8. 하단 안내
# =====================================

st.divider()

st.markdown("""
### 🌱 해양생태계 보호의 중요성

해양보호구역은 해양생물의 서식지를 보전하고
해양생태계의 건강성을 유지하기 위한 중요한 공간입니다.

작은 생물 하나하나의 가치를 이해하는 것이
해양생태계 보호의 첫걸음입니다.

<center>🌊 Ocean Biodiversity Archive 🌊</center>
""", unsafe_allow_html=True)
