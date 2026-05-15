import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:my_app/shared/cubit/cubit.dart';

Widget defaultButton({
  double width = double.infinity,
  Color background = Colors.blue,
  bool isUpperCase = true,
  double radius = 10.0,
  required VoidCallback function,
  required String text,
}) => Container(
  width: width,
  child: MaterialButton(
    height: 40,
    onPressed: function,
    child: Text(
      isUpperCase ? text.toUpperCase() : text,
      style: TextStyle(color: Colors.white),
    ),
  ),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    color: background,
  ),
);

Widget defaultFormfield({
  required TextEditingController controller,
  required TextInputType type,
  GestureTapCallback? onTap,
  Function(String)? onSubmit,
  Function(String)? onChanged,
  bool isPassword = false,
  required String? Function(String?) validate,
  required String label,
  required IconData prifix,
  IconData? suffix,
  VoidCallback? suffixPressed,
}) => TextFormField(
  controller: controller,

  onTap: onTap,

  obscureText: isPassword,

  keyboardType: type,

  onFieldSubmitted: onSubmit,
  onChanged: onChanged,

  validator: validate,

  decoration: InputDecoration(
    labelText: label,

    prefixIcon: Icon(prifix),

    suffixIcon: suffix != null
        ? IconButton(onPressed: suffixPressed, icon: Icon(suffix))
        : null,

    border: OutlineInputBorder(),
  ),
);

Widget buildTaskitem(Map task, context) => Dismissible(
  key: Key(task['id'].toString()),

  onDismissed: (direction) {
    AppCubit.get(context).deleteData(id: task['id']);
  },
  child: Padding(
    padding: const EdgeInsets.all(20.0),
    child: Row(
      children: [
        CircleAvatar(child: Text('${task['time']}'), radius: 40),
        SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${task['title']}',
                style: TextStyle(
                  fontSize: 18,
                   fontWeight: FontWeight.bold,
                   color: Colors.white,
                   ),
              ),
              Text('${task['date']}', style: TextStyle(
                color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {
            AppCubit.get(context).updateData(status: 'done', id: task['id']);
          },
          icon: Icon(Icons.check_box, color: Colors.green),
        ),
        IconButton(
          onPressed: () {
            AppCubit.get(context).updateData(status: 'archive', id: task['id']);
          },
          icon: Icon(Icons.archive, color: Colors.white60),
        ),
      ],
    ),
  ),
);

Widget taskBuilder({required List<Map> tasks}) => ConditionalBuilder(
  condition: tasks.length > 0,
  builder: (context) => ListView.separated(
    itemBuilder: (context, index) => buildTaskitem(tasks[index], context),
    separatorBuilder: (context, index) => Padding(
      padding: const EdgeInsetsDirectional.only(start: 20),
      child: Container(
        width: double.infinity,
        height: 1,
        color: Colors.grey[300],
      ),
    ),
    itemCount: tasks.length,
  ),
  fallback: (context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(Icons.menu, size: 80, color: Colors.white60),
        Text(
          'No Tasks Yet, Please Add Some Tasks',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white60,
          ),
        ),
      ],
    ),
  ),
);
