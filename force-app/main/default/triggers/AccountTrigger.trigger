trigger AccountTrigger on Account (after insert, after Update) {
    set<Id>AcId=new Set<Id>();
    for(Account ac : trigger.new){
        if(ac.phone !=null){
            acID.add(ac.Id);
        }
    }
    try{
        List<Contact> UpdateContact = new List<Contact>();

List<Contact> Conlist = [
    SELECT Id, Name, Account.Phone
    FROM Contact
    WHERE AccountId IN :acId
];

for(Contact con : Conlist) {
    con.Phone = con.Account.Phone;
    UpdateContact.add(con);
}

if(UpdateContact.size() > 0) {
    update UpdateContact;
} 		
    }Catch (Exception e){
        system.debug('Error Message'+e.getMessage());
    }
}