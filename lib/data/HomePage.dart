import 'package:database/data/local/db_helper.dart';
import 'package:flutter/material.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  TextEditingController titleController = TextEditingController();
  TextEditingController descController = TextEditingController();
  List<Map<String, dynamic>> allNotes = [];
  DBHelper?dbRef;
  @override
  void initState(){
    super.initState();
    dbRef = DBHelper.getInstance;
    getNotes();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:Text("Local Database", style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),)
      ),
      // all notes will viewed here!!
      body: allNotes.isNotEmpty? ListView.builder(
        itemCount: allNotes.length,
      itemBuilder:(_, index) {
       return ListTile(
        //leading: Text(allNotes[index][DBHelper.COLUMN_NOTE_SNO]),
         leading: CircleAvatar(
           // child: Text("${allNotes[index][DBHelper.COLUMN_NOTE_SNO]}"),
           child: Text("${index+1}"),
         ),
        title: Text(allNotes[index][DBHelper.COLUMN_NOTE_TITLE]),
        subtitle: Text(allNotes[index][DBHelper.COLUMN_NOTE_DESC]),
         trailing: SizedBox(
           width: 50,
           child: Row(
             children: [
               InkWell(
                 onTap: (){
                   titleController.text= allNotes[index][DBHelper.COLUMN_NOTE_TITLE];
                   descController.text = allNotes[index][DBHelper.COLUMN_NOTE_DESC];
                   showModalBottomSheet(context: context, builder: (context){
                     return getBottomSheetWidget(isUpdate: true, sno: allNotes[index][DBHelper.COLUMN_NOTE_SNO]);
                   });
                 },
                 child:Icon(Icons.edit, color: Colors.blue,),
               ),
               InkWell(
                 onTap: () async {
                   int sno = allNotes[index][DBHelper.COLUMN_NOTE_SNO];

                   bool check = await dbRef!.deleteNote(sno: sno);

                   if (check) {
                     getNotes();
                   }
                 },
                 child: Icon(Icons.delete, color: Colors.red,),
               )

             ],
           ),
         ),
       );
      }):Center(
        child: Text("NO Data Found", style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800) ),
      ),
      floatingActionButton: FloatingActionButton(onPressed: ()async{
        // All note to be added from here!

        // bool check = await dbRef!.addNote(mTitle: "Aakash", mDesc: "He is Computer science engineer");
        // if(check){
        //   getNotes();
        // }

        showModalBottomSheet(context: context, builder: (context){

          return getBottomSheetWidget();
        });
      }, child:Icon(Icons.add)),
    );
  }
  Future<List<Map<String, dynamic>>> getNotes() async{
   allNotes = await dbRef!.getAllNotes();
   setState(() {

   });
   return allNotes;
  }

  Widget getBottomSheetWidget({bool isUpdate = false, int sno = 0}){
    return  Container(
      padding: EdgeInsets.all(12),
      width: double.infinity,
      child: Column(
        children: [
          Text(isUpdate? "Update Note":"Add Data", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, fontStyle: FontStyle.italic),),
          SizedBox(height: 12,),
          TextField(
            controller: titleController,
            decoration: InputDecoration(
                hint: Text("Enter Name Here"),
                label: Text("Title"),
                focusedBorder: OutlineInputBorder(
                  borderRadius:BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)
                )
            ),
          ),
          SizedBox(height: 10),
          TextField(
            controller: descController,
            maxLines: 4,
            decoration: InputDecoration(
                hint: Text("Write Description here!"),
                label: Text("Description"),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)
                ),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)
                )
            ),
          ),
          SizedBox(height: 11,),
          Row(
            children: [
              Expanded(child: OutlinedButton(style:OutlinedButton.styleFrom
                (shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                  side: BorderSide(
                      width: 4
                  )
              )),
                  onPressed: () async{
                    var myTitle = titleController.text;
                    var myDesc = descController.text;
                    if(myTitle.isNotEmpty && myDesc.isNotEmpty){

                      bool check = isUpdate ? await dbRef!.updateNote(mTitle: myTitle, mDesc: myDesc, sno: sno) : await dbRef!.addNote(mTitle: myTitle, mDesc: myDesc);
                      if(check){
                        getNotes();
                      }
                      titleController.clear();
                      descController.clear();
                      Navigator.pop(context);
                    }else{
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Please Add text"),));

                    }

                  }, child: Text(isUpdate?"Update Note":"Add Note"))),
              SizedBox(width: 10,),
              Expanded(child: OutlinedButton(style:OutlinedButton.styleFrom
                (shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                  side: BorderSide(
                      width: 4
                  )
              )),
                  onPressed: (){
                    Navigator.pop(context);
                  }, child: Text("Cancel"))),
            ],
          )
        ],
      ),
    );
  }
}
