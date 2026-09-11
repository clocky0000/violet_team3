package com.violet.backend.payment.domain;

import java.util.List;

public enum FortuneCard {
    WHEEL_OF_FORTUNE(
            "운명의 수레바퀴",
            "WHEEL OF FORTUNE",
            "예상하지 못한 좋은 변화가 찾아올 수 있어요. 새로운 기회가 보인다면 흐름을 믿고 가볍게 잡아보세요.",
            List.of("기회", "변화", "행운")
    ),
    THE_STAR(
            "별",
            "THE STAR",
            "천천히 좋은 흐름이 열리고 있어요. 지금 품고 있는 기대와 가능성을 믿고 한 걸음 더 나아가보세요.",
            List.of("희망", "회복", "영감")
    ),
    THE_SUN(
            "태양",
            "THE SUN",
            "밝은 에너지가 따르는 날이에요. 자신감을 갖고 움직이면 좋은 결과와 소식이 찾아올 수 있어요.",
            List.of("성공", "활력", "기쁨")
    );

    private final String nameKo;
    private final String nameEn;
    private final String message;
    private final List<String> keywords;

    FortuneCard(String nameKo, String nameEn, String message, List<String> keywords) {
        this.nameKo = nameKo;
        this.nameEn = nameEn;
        this.message = message;
        this.keywords = keywords;
    }

    public String getNameKo() { return nameKo; }
    public String getNameEn() { return nameEn; }
    public String getMessage() { return message; }
    public List<String> getKeywords() { return keywords; }
}
