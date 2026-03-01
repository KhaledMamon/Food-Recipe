import 'package:flutter/material.dart';
import 'package:food_recipe/recipes_list.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
// import 'package:dio/dio.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  runApp(

    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'food recipe',
      home: const Recipe(),
    ),
  );
}

