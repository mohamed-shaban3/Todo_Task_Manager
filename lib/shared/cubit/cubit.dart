import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/modules/Tasks/archived_tasks/archived_tasks_screen.dart';
import 'package:my_app/modules/Tasks/done_tasks/done_tasks_screen.dart';
import 'package:my_app/modules/Tasks/new_tasks/new_tasks_screen.dart';
import 'package:my_app/shared/cubit/states.dart';
import 'package:sqflite/sqflite.dart';

class AppCubit extends Cubit<AppStates> {
  AppCubit() : super(AppInitialState());

  static AppCubit get(context) => BlocProvider.of(context);


   int currentIndex = 0;
  List<Widget> screen = 
  [
    NewTasksScreen(),
    DoneTasksScreen(),
    ArchivedTasksScreen(),
  ];
  List<String> titles = ['New Tasks', 'Done Tasks', 'Archived Tasks'];

  void changeIndex(int index) {
    currentIndex = index;
    emit(AppChangeBottomNavBarState());
  }

     Database ? database;

  List<Map> newTasks = []; // انتي هتتملي امتي؟ عند ال onOpen هتاخد tasks = value
  List<Map> doneTasks = [];
  List<Map> archivedTasks = [];


  void createDatabase() {
    // اول حاجه اكريت object من ال Datebase
    // بما ان openDatabase بترجع Future اذن نستخدم async,await
     openDatabase(
      'my_todo.db',
      version: 1,
      onCreate: (database, vesion) {
        // عند انشاء جدول ال نوع بيكون كد datetype
        // name datatype
        // id INTEGER
        // title TEXT //(String=TEXT)
        // date TEXT
        // time TEXT
        // status TEXT

        print('database created');

        //  بما ان execute بترجع Future اذن نستخدم   async,await or .then((value){})
        database
            .execute(
              'CREATE TABLE tasks (id INTEGER PRIMARY KEY, title TEXT, date TEXT, time TEXT, status TEXT)',
            )
            .then((value) {
              print('table is created');
            })
            .catchError((error) {
              print('Error when Creating Table ${error.toString()}');
            });
      },

      onOpen: (database) {
       getDataFromDatabase(database);
        print('database is opened');
      },
    ).then((value) {
      database = value;
      emit(AppCreateDatabaseState());
    });
  }

  insertToDatabase({
    required String title,
    required String time,
    required String date,
    // ال status مش هتاخده مني عشان انا هاحطه بايدي
  }) async 
  {
    await database!.transaction((txn) async {
      await txn.rawInsert(
            'INSERT INTO tasks(title, date, time, status) VALUES("$title", "$date", "$time", "new")',
          )
          .then((value) {
            emit(AppInsertDatabaseState());
            print('$value inserted successfully');

             getDataFromDatabase(database);

          })
          .catchError((error) {
            print('Error when Inserting New Record ${error.toString()}');
          });
    });
  }

  // عايز اجيب الداتا
  void getDataFromDatabase(database) 
  { //لازما نعمل كده دايما عشان وانا ببدا في ال get يصفر
    // طب ليه بصفرهم عشان لما يبدأ يعمل add فيهم علي نظافه
    newTasks = [];
    doneTasks = [];
    archivedTasks = []; 

    emit(AppGetDatabaseLoadingState());

     database.rawQuery('SELECT * FROM tasks').then((value){
       
        value.forEach((element)
        {
          if(element['status'] == 'new')
          {
            newTasks.add(element);
          }
          else if(element['status'] == 'done')
          {
            doneTasks.add(element);
          }
          else
          {
            archivedTasks.add(element);
          }
        });

        emit(AppGetDatabaseState());
       });
  }

// اني اضغط علي اي زرار ده يعملها update
  void updateData({
    required String status,
    required int id,
  })
  {
     database!.rawUpdate(
    'UPDATE tasks SET status = ? WHERE id = ?',
    ['$status', '$id' ],
    ).then((value)
    {
      getDataFromDatabase(database);
      emit(AppUpdateDatabaseState());
    });
  }

  void deleteData({
    required int id,
  })
  {
    database!.rawDelete(
    'DELETE FROM tasks WHERE id = ?',[id],
    ).then((value)
    {
      getDataFromDatabase(database);
      emit(AppDeleteDatabaseState());
    });
  }

  bool isBottomSheetShow = false;
  IconData fabIcon = Icons.edit;

  void changeBottomSheetState({
    required bool isShow,
    required IconData icon,
  }) 
  {
    isBottomSheetShow = isShow;
    fabIcon = icon;
    emit(AppChangeBottomSheetState());
  }

}

