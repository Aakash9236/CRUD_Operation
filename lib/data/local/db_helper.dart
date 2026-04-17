import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  DBHelper._();
  static final DBHelper getInstance = DBHelper._();
  static final String TABLE_NOTE = "note";
  static final String COLUMN_NOTE_SNO = "s_no";
  static final String COLUMN_NOTE_TITLE = "title";
  static final String COLUMN_NOTE_DESC = "desc";

  Database? myDB;
// db open (if path exist then open else create db)
  Future<Database> getDB() async{
    // if (myDB != null) {
    //   return myDB!;
    // } else {
    //   myDB = await openDB();
    //   return myDB!;
    // }

     myDB ??= await openDB();
     return myDB!;
  }
  Future<Database> openDB() async{
    Directory appDir = await getApplicationDocumentsDirectory();
    String dbPath = join(appDir.path, "noteDB.db");
    return await openDatabase(dbPath , onCreate:(db, version){
     // db.execute("create table note (s_no integer primary key autoincrement, title text, desc text)");
      db.execute("create table $TABLE_NOTE ("
          "$COLUMN_NOTE_SNO integer primary key autoincrement, "
          "$COLUMN_NOTE_TITLE text, "
          "$COLUMN_NOTE_DESC text)");
      //
      //
      //
      //
      // aise hi n number of table create kr skte hai bs table name same nhi hona chahiye

    },version: 1);

  }
  // all quesries
// sbke liye alg alg function hoga like insertion, update, delete, select, aise sbke liye alg
// alg query hogi

// insertion

   Future<bool> addNote({required String mTitle, required String mDesc}) async{
    // 
    var db = await getDB();
    int rowsEffected = await db.insert(TABLE_NOTE,{
      COLUMN_NOTE_TITLE : mTitle,
      COLUMN_NOTE_DESC: mDesc
    });
    return rowsEffected > 0;
   }

   // reading all ata ye sbhi data ko show karega
   Future<List<Map<String, dynamic>>> getAllNotes() async{
    var db = await getDB();


    //isme jis perticular column ka data chahiye us column ko bh likh skte hai aur where clause bhi use kr skte hai
    // List<Map<String,dynamic>> mData = await db.query(TABLE_NOTE, columns: [COLUMN_NOTE_TITLE] );
    // it will return all the data that stored in database
    List<Map<String,dynamic>> mData = await db.query(TABLE_NOTE  );
    return mData;
   }

   Future<bool> updateNote({required String mTitle, required String mDesc, required int sno})async{
    var db = await getDB();
    int rowsEffected = await db.update(TABLE_NOTE, {
      COLUMN_NOTE_TITLE : mTitle,
      COLUMN_NOTE_DESC: mDesc
    },
    where: "$COLUMN_NOTE_SNO = $sno"
    );
    return rowsEffected>0;
   }
   Future <bool> deleteNote({required int sno})async{
    var db = await getDB();
    //db.delete(TABLE_NOTE, where:"$COLUMN_NOTE_SNO = $sno");
    // or
   int rowsEffected =await db.delete(TABLE_NOTE, where: "$COLUMN_NOTE_SNO = ?",
     whereArgs: [sno],);
   return rowsEffected>0;
   }

}