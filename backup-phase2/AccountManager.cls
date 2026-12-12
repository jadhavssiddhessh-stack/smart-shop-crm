public class AccountManager {
    public static void Createaccounts(){
        list<Account>accounts=new list<Account>{
new account(name='Toyota company',phone='9922211333',Industry='Engry'),
new account(name='It company',phone='9922729811',Industry='IT'),
new account(name='Tcs',phone='0000001000',Industry='Technology')
};
insert accounts;
        for (Account acc :accounts){
            system.debug('Inserted account Id'+ acc.Id);
        } 
    }
}