import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/core_cubits/user_session_cubit.dart';
import 'package:nourishu_ai/core_models/user_session_model.dart';
import 'package:nourishu_ai/features/homepage/presentation/nutrients_progress.dart';
import 'package:nourishu_ai/features/nutritional_intake/presentation/nutritional_intake_view.dart';
import 'package:nourishu_ai/features/nutritional_intake/repository/nutritional_repo.dart';
import 'package:nourishu_ai/features/pantry/presentation/pantry_view.dart';
import 'package:nourishu_ai/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListView(
          // shrinkWrap: true,
          children: [
            BlocBuilder<UserSessionCubit, UserSessionModel?>(
              builder: (context, state) {
                return Text(
                  "Hi! ${state?.fullname.split(" ").first ?? 'user'},",
                  style: Theme.of(context).textTheme.headlineMedium,
                );
              },
            ),
            Text("Welcome to NourishU"),
            SizedBox(height: 16),
            Text(
              "Explore today's pantry",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 8),

            InkWell(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  PantryView.routeName,
                  arguments: {"interactive": false},
                );
              },
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: CachedNetworkImageProvider(
                      "https://cabinetsys.com/wp-content/uploads/2017/04/adobestock_73631653.jpg",
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            SizedBox(height: 16),
            Text(
              "Looking for some recipe?",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            SizedBox(
              height: 150,
              child: ListView(
                scrollDirection: Axis.horizontal,
                // padding: const EdgeInsets.only(left: 20),
                children: [
                  _MealCard(
                    title: 'Breakfast',
                    imageUrl:
                        'https://potatorolls.com/wp-content/uploads/Lumberjack-Breakfast2.jpg',
                  ),
                  SizedBox(width: 16),
                  _MealCard(
                    title: 'Lunch',
                    imageUrl:
                        'https://www.yummytoddlerfood.com/wp-content/uploads/2022/04/Homemade-Lunch-1-horiz.jpg',
                  ),
                  SizedBox(width: 16),
                  _MealCard(
                    title: 'Dinner',
                    imageUrl:
                        'https://assets.bonappetit.com/photos/62b367a6a38f8b1339b88b79/16:9/w_6095,h_3428,c_limit/The%20Therapeutic%20Power%20of%20Dinner%20Parties.jpg',
                  ),
                  SizedBox(width: 20),
                ],
              ),
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Nutrition Progress",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    final repo = SupabaseNutrientsIntakeRepository(
                      Supabase.instance.client,
                    );

                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => NutrientsIntakePage(
                          repository: repo,
                          userId: supabase.auth.currentUser!.id,
                        ),
                      ),
                    );
                  },
                  child: Text("View more"),
                ),
              ],
            ),
            NutrientsProgress(),
          ],
        ),
      ),
    );
  }
}

class _MealCard extends StatelessWidget {
  final String title;
  final String imageUrl;

  const _MealCard({required this.title, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          PantryView.routeName,
          arguments: {"interactive": true, 'type': title},
        );
      },
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              image: DecorationImage(
                image: NetworkImage(imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
