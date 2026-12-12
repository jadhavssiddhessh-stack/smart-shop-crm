trigger BookTrigger on Book__c (before insert, Before update) {
for (Book__c Book: Trigger.New){
    if (book.Total_Copies__c == null || book.Total_Copies__c == 0) {
            book.addError('Total Copies must be greater than 0.');
        }
    if (book.Available__c== Null) {
        book.Available__c = book.Total_Copies__c;
        }
}
 if (Trigger.isbefore && Trigger.isupdate){
    for (Book__c Book: Trigger.New){
        Book__c oldBook = Trigger.oldMap.get(book.id);
       if (book.Available__c ==0) {
           book.Status__c='Fully Borrowed';
    }
        if (book.Available__c >0 && oldbook.Status__c=='Fully Borrowed') {
           book.Status__c='Available';
    }
    } 
    }
}