List<Integer> scores = new List<Integer>();
scores.add(85);
scores.add(42);
scores.add(67);
scores.add(60);

for(Integer score : scores) {
    if(score >= 60) {
        System.debug(score + ' - Pass');
    } else {
        System.debug(score + ' - Fail');
    }
 }