import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/core_cubits/theme_cubit.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});
  static var routeName = 'settings';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Settings')),
      body: ListView(
        children: [
          BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, state) {
              return Card(
                child: Container(
                  padding: EdgeInsets.only(bottom: 16),

                  child: Column(
                    children: [
                      ListTile(title: Text("Change Theme")),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ThemePreview(
                            image:
                                "https://i.pinimg.com/736x/3a/9a/33/3a9a3384f9aa2f14bec7a97352e7a139.jpg",
                            title: "Light",
                            checked: state == ThemeMode.light,
                            onTap: () {
                              context.read<ThemeCubit>().changeTheme(
                                ThemeMode.light,
                              );
                            },
                          ),
                          ThemePreview(
                            checked: state == ThemeMode.dark,

                            title: "Dark",
                            image:
                                "https://cdn.pixabay.com/photo/2023/01/28/06/57/man-7750139_1280.png",
                            onTap: () {
                              context.read<ThemeCubit>().changeTheme(
                                ThemeMode.dark,
                              );
                            },
                          ),
                          ThemePreview(
                            checked: state == ThemeMode.system,

                            title: "System",
                            image:
                                "https://image.shutterstock.com/image-vector/day-night-concept-sun-moon-260nw-2410445893.jpg",
                            onTap: () {
                              context.read<ThemeCubit>().changeTheme(
                                ThemeMode.system,
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ignore: must_be_immutable
class ThemePreview extends StatelessWidget {
  ThemePreview({
    super.key,
    required this.checked,
    required this.title,
    required this.image,
    required this.onTap,
  });
  bool checked;
  String title;
  String image;
  GestureTapCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: MediaQuery.of(context).size.width / 3.5,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade100),
          borderRadius: BorderRadius.circular(10),
        ),

        child: Column(
          children: [
            Container(
              height: 150,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                image: DecorationImage(
                  image: CachedNetworkImageProvider(image),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Row(
                children: [
                  Text(title),
                  Spacer(),
                  Checkbox(value: checked, onChanged: (value) {}),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
