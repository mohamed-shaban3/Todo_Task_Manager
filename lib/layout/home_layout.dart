import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:my_app/shared/components/components.dart';
import 'package:my_app/shared/cubit/cubit.dart';
import 'package:my_app/shared/cubit/states.dart';
import 'package:sqflite/sqflite.dart';

import '../modules/Tasks/archived_tasks/archived_tasks_screen.dart';
import '../modules/Tasks/done_tasks/done_tasks_screen.dart';
import '../modules/Tasks/new_tasks/new_tasks_screen.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
class HomeLayout extends StatelessWidget {
 

  var scaffoldkey = GlobalKey<ScaffoldState>();
  
  var titlecontroller = TextEditingController();
  var timecontroller = TextEditingController();
  var formkey = GlobalKey<FormState>();
  var datecontroller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (BuildContext context) => AppCubit()..createDatabase(),

      child: BlocConsumer<AppCubit, AppStates>(
        listener: (BuildContext context, AppStates state) 
        { 
          if (state is AppInsertDatabaseState)
          {
            Navigator.pop(context);
          }

        },
        builder: (BuildContext context, AppStates state) 
        {
          
          AppCubit cubit = AppCubit.get(context);

          return Scaffold(
            key: scaffoldkey,
            appBar: AppBar(
              title: Text(
                cubit.titles[cubit.currentIndex],
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              backgroundColor: Colors.transparent, 
              elevation: 0, 
              centerTitle: true,
            ),
            extendBodyBehindAppBar: true,
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0F172A), 
                    Color(0xFF1E293B), 
                  ],
                ),
              ),
            

              child: ConditionalBuilder(
                condition: state is! AppGetDatabaseLoadingState, 
                builder: (context) => cubit.screen[cubit.currentIndex],
                fallback: (context) => Center(child: CircularProgressIndicator()),
              ),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed:() 
                  {
                    if (cubit.isBottomSheetShow)
                    {
                      if (formkey.currentState!.validate()) 
                      {
                        cubit.insertToDatabase(
                          title: titlecontroller.text,
                          time: timecontroller.text,
                          date: datecontroller.text,
                        );
                      }
                    } else 
                    {
                      scaffoldkey.currentState
                          ?.showBottomSheet(
                            (context) => Container(
                              color: Colors.grey,
                              padding: EdgeInsets.all(20),
                              child: Form(
                                key: formkey,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    defaultFormfield(
                                      controller: titlecontroller,
                                      type: TextInputType.text,
                                      validate: (value) {
                                        if (value?.isEmpty ?? false) {
                                          return 'title must not be empty';
                                        }
                                        return null;
                                      },
                                      label: 'Task Title',
                                      prifix: Icons.title,
                                    ),
                                    SizedBox(height: 15),
                                    defaultFormfield(
                                      controller: timecontroller,
                                      onTap: () {
                                        showTimePicker(
                                          context: context,
                                          initialTime: TimeOfDay.now(),
                                        ).then((value) {
                                          if (value != null) {
                                            timecontroller.text = value
                                                .format(context)
                                                .toString();
                                            print(value.format(context));
                                          }
                                        });
                                      },
                                      type: TextInputType.datetime,
                                      validate: (value) {
                                        if (value?.isEmpty ?? false) {
                                          return 'time must not be empty';
                                        }
                                        return null;
                                      },
                                      label: 'Task Time',
                                      prifix: Icons.watch_later_outlined,
                                    ),
                                    SizedBox(height: 15),
                                    defaultFormfield(
                                      controller: datecontroller,
                                      onTap: () {
                                        showDatePicker(
                                          context: context,
                                          initialDate: DateTime.now(),
                                          firstDate:
                                              DateTime.now(), 
                                          lastDate: DateTime.parse(
                                            '2030-06-03',
                                          ), 
                                        ).then((value)
                                        {
                                          datecontroller.text =
                                              DateFormat.yMMMd().format(value!);
                                          print(
                                            DateFormat.yMMMd().format(value),
                                          ); 
                                        });
                                      },
                                      type: TextInputType.datetime,
                                      validate: (value) {
                                        if (value?.isEmpty ?? false) {
                                          return 'date must not be empty';
                                        }
                                        return null;
                                      },
                                      label: 'Task Date',
                                      prifix: Icons.calendar_today,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            elevation: 20,
                          ).closed.then((value)
                          {
                            cubit.changeBottomSheetState(
                              isShow: false,
                               icon: Icons.edit
                               );
                          });
            
                      cubit.changeBottomSheetState(
                        isShow: true, 
                        icon: Icons.add
                        );
                    }
                  },
              child: Icon(cubit.fabIcon,
              color: Color(0xFF16213E),
              ),
              backgroundColor: Colors.white,
              mini: true,
            ),
            bottomNavigationBar: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex:cubit.currentIndex,
              onTap: (index) {
               cubit.changeIndex(index);
              },
              backgroundColor: Color(0xFF16213E),
              selectedItemColor: Colors.white,
              unselectedItemColor: Colors.white54,
              elevation: 0,
              
              items: [
                BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'Tasks'),
                BottomNavigationBarItem(icon: Icon(Icons.check), label: 'Done'),
                BottomNavigationBarItem(
                  icon: Icon(Icons.archive_outlined),
                  label: 'Archived',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
