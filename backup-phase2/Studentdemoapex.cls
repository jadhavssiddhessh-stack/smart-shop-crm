public class Studentdemoapex {

    public static void showDetails() {

        String studentName = 'Rahul';
        Integer marks = 85;

        System.debug('Student Name: ' + studentName);
        System.debug('Marks: ' + marks);

        if (marks >= 40) {
            System.debug('Result: PASS');
        } else {
            System.debug('Result: FAIL');
        }
    }
 }