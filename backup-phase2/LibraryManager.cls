public class LibraryManager {

    public static void AddBooks() {

        List<Book__c> Booklist = new List<Book__c>();

        Booklist.add(new Book__c(
            Name = 'The Origin of Species',
            Catagory__c = 'Science',
            Author__c = 'Charles Darwin',
            Total_Copies__c = 15,
            Status__c = 'Available'
        ));

        Booklist.add(new Book__c(
            Name = 'The Discovery of India',
            Catagory__c = 'History',
            Author__c = 'Jawaharlal Nehru',
            Total_Copies__c = 10,
            Status__c = 'Available'
        ));

        Booklist.add(new Book__c(
            Name = 'The Silk Roads',
            Catagory__c = 'History',
            Author__c = 'Peter Frankopan',
            Total_Copies__c = 5,
            Status__c = 'Available'
        ));

        Booklist.add(new Book__c(
            Name = 'The Gene',
            Catagory__c = 'Science',
            Author__c = 'Siddhartha Mukherjee',
            Total_Copies__c = 8,
            Status__c = 'Available'
        ));

        Booklist.add(new Book__c(
            Name = 'Guns, Germs, and Steel',
            Catagory__c = 'History',
            Author__c = 'Jared Diamond',
            Total_Copies__c = 12,
            Status__c = 'Available'
        ));

        insert Booklist;

        for (Book__c BK : Booklist) {

            System.debug(
                'Book Name: ' + BK.Name +
                ' | Author: ' + BK.Author__c +
                ' | Id: ' + BK.Id
            );
        }
    }
    public static void addMembers(){
      list<Member__c>Memberlist=new list <Member__c>();
        Memberlist.add(new Member__c(
        Name='Kunal jadhav',
       	Phone__c='9356552538',
        Email__c='kunaljadhav12@gmail.com',
        Total_Books_Borrowed__c =0,
         Status__c='Active',
          Member_Since__c = Date.today()
            ));
        Memberlist.add(new Member__c(
        Name='Raj Pande',
        Phone__c='9322133311',
        Email__c='Rajpande24@gmail.com',
        Total_Books_Borrowed__c =0,
          Status__c='Active',
           Member_Since__c = Date.today()
        ));
         Memberlist.add(new Member__c(
        Name='Pratiksha Somavaneshi',
        Phone__c='9130781230',
        Email__c='Somavaneshipratiksha123@gmail.com',
        Total_Books_Borrowed__c =0,
          Status__c='Active',
           Member_Since__c = Date.today()
        ));
        insert Memberlist;
        for(Member__c Mem : Memberlist){
        System.debug('Member__c' + Mem.Name +' Email__c' + Mem.Email__c);
        } 
    }  
    public static void issueBook(String bookName, String memberEmail){
      list<Book__c> books=[
           Select id , Name From Book__c 
            Where Name= : bookName Limit 2]; 
        
        if(books.isEmpty()){
            System.debug('Book is not found:'+ bookName);
            return;
            }
            Book__c book = books[0];
        list<Member__c> members=[ Select id,Name,Total_Books_Borrowed__c,Email__c From Member__c
                                Where Email__c = :memberEmail Limit 2];
        if(members.isEmpty()){
            system.debug('member is not found'+memberEmail);
            return;
            }
        Member__c member = members[0];
        if(book.Available__c>0){
         Borrow_Record__c BorrowedRecord= new Borrow_Record__c();
            BorrowedRecord.Book__c = book.id;
            BorrowedRecord.Member__c = member.id;
            BorrowedRecord.Borrow_Date__c = Date.today();
            BorrowedRecord.Due_Date__c = Date.today().addDays(14);
            BorrowedRecord.Status__c = 'Borrowed';
            book.Available__c = book.Available__c -1;
            if(member.Total_Books_Borrowed__c == null){
            member.Total_Books_Borrowed__c = +1;
}else{
    member.Total_Books_Borrowed__c = member.Total_Books_Borrowed__c + 1;
     }
            insert BorrowedRecord;
            update new list<sobject>{book , member };
                system.debug('Book'+ bookName +'issued' + MemberEmail +'successfully:');
}else{
    system.debug('Sorry'+bookName + 'is currently not available');
    }
        } 
    public static void returnBook(String borrowRecordName){
        list<Borrow_Record__c> borrowedRecords = [Select id,Name,Borrow_Date__c,Return_Date__c From Borrow_Record__c
                                                Where Name = :borrowRecordName
                                                 Limit 1
                                                ];
        if(borrowedRecords.isEmpty()){
            System.debug('Borrowed Records Are Not Found');
            return;
        }
        Borrow_Record__c borrowedRecord = borrowedRecords [0];
        borrowedRecord.Return_Date__c = Date.today();
        borrowedRecord.Status__c='Returned';
        if(Date.today() > borrowedRecord.Due_Date__c){
            integer OverDueDays = borrowedRecord.Due_Date__c.daysBetween(Date.today());
           borrowedRecord.Fine_Amount__c = OverDueDays * 30;
            system.debug('Fine Applied  30'+borrowedRecord.Fine_Amount__c);
        
}else{
    borrowedRecord.Fine_Amount__c = 0;
}
   update  borrowedRecords;
         list<Book__c> books=[
           Select id , Name, Available__c From Book__c 
            where id = :BorrowedRecord.Book__c 
             Limit 1
         ];
        Book__c book = books[0];
        book.Available__c = book.Available__c +1;
        update book;
        System.debug('Book returned successfully.');
       if(borrowedRecord.Fine_Amount__c > 0){
          System.debug('Fine applied:' + borrowedRecord.Fine_Amount__c);
            }
}
   public static void checkAvailability() {
       List<Book__c> books=[
           Select id , Name, Available__c From Book__c 
             ORDER BY Available__c DESC];
       Map <String,Integer> availabilityMap = new map<String,Integer>();
       for(Book__c book : books){
           availabilityMap.put(
           book.Name,
          Integer.valueof(book.Available__c)
           );
         } 
       for (String bookName : availabilityMap.keySet()) {
    Integer copies = availabilityMap.get(bookName);

    if (copies == 0) {
        System.debug(bookName + ': NOT AVAILABLE');
    } else {
        System.debug(bookName + ': ' + copies + ' copies available');
    }
}
System.debug('Total number of books in the system: ' + availabilityMap.size());
        }
    public static void getOverdueRecords(){
        list<Borrow_Record__c> Records=[
           Select id , Name ,Status__c ,Due_Date__c  from Borrow_Record__c
             Where Status__c='Borrowed'
               AND Due_Date__c < today];
        if (records.isEmpty()){
            System.debug('No overdue records found');
  }else{
      for(Borrow_Record__c record : records){
          Date today = Date.today();
          Integer daysOverdue = today.daysBetween(record.Due_Date__c);
          System.debug('Member Name'+record.Member__r.Name + 
                       'Book Name'+ record.Book__r.Name +
                      'Due Date'+ record.Due_Date__c +
                      'days Overdue'+ daysOverdue);

          }
      integer i =0;
      integer totalOverdueRecords = 0;
      While(i< records.size()){
          totalOverdueRecords++;
          i++;
  }
      system.debug('The Total Number of daysOverdue:'+ totalOverdueRecords);
        }
    }
     }