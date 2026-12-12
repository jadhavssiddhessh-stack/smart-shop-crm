trigger AccTrigger on Account (before insert) {
 System.debug('Trigger Called'+ Trigger.new);
    
    for(Account acc:  Trigger.new){
        System.debug('Industry'+ acc.Industry);
        System.debug('IsActive'+ acc.isAvailable__c);
        if(acc.Industry != null && acc.isAvailable__c == true){
          acc.AccountNumber ='123456';
    }
    }
}