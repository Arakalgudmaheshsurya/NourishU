import 'package:flutter/material.dart';

class RecipeErrorView extends StatelessWidget {
  const RecipeErrorView({super.key, required this.error});
  final List<String> error;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, color: Colors.red),
        SizedBox(height: 8),
        Text(
          "Sorry we were unable to generate the recipe",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        SizedBox(height: 8),
        ListView.builder(
          itemCount: error.length,
          shrinkWrap: true,
          itemBuilder: (context, index) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [Text(error[index]), Divider()],
            );
          },
        ),
        SizedBox(height: 8),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Text("Back to pantry")],
          ),
        ),
        SizedBox(height: 8),
      ],
    );
  }
}
