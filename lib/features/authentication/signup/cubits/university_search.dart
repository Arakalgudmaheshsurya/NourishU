import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/utils/universities_list.dart';

class UniversitySearchCubit extends Cubit<List<String>> {
  UniversitySearchCubit() : super(universitiesList);

  void setSearchQuery(String query) {
    List<String> filtered = List.from(
      universitiesList
          .where(
            (university) =>
                university.toLowerCase().contains(query.toLowerCase()),
          )
          .toList(),
    );

    log(filtered.length.toString());
    emit(filtered);
  }
}
