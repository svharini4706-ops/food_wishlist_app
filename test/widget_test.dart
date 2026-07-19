import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:food_wishlist_app/providers/food_provider.dart';
import 'package:food_wishlist_app/screens/main_navigation.dart';



void main() {


  testWidgets(
      'Food App navigation test',
          (WidgetTester tester) async {


    await tester.pumpWidget(


      ChangeNotifierProvider(

        create:(context)=>FoodProvider(),


        child:
        const MaterialApp(

          home:
          MainNavigation(),

        ),

      ),


    );



    await tester.pump();



    // Check Home screen

    expect(

      find.text("Food Menu"),

      findsOneWidget,

    );



    // Tap Wishlist bottom button

    await tester.tap(

      find.text("Wishlist"),

    );


    await tester.pump();



    expect(

      find.text("My Wishlist"),

      findsOneWidget,

    );



    // Tap Recently Viewed

    await tester.tap(

      find.text("Viewed"),

    );


    await tester.pump();



    expect(

      find.text("Recently Viewed"),

      findsOneWidget,

    );


  });


}