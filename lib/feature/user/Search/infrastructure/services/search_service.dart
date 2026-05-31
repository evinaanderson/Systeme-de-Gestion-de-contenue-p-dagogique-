class SearchServiceApp {
  
  Future<List<String>> fetchSuggestions(String query) async {
    await Future.delayed(const Duration(milliseconds: 400));

    // Simulation API (remplace par vraie API plus tard)
    final fakeData = [
      "flutter tutorial",
      "flutter animation",
      "flutter sliverappbar",
      "flutter lottie",
      "flutter ui design",
      "flutter api rest",
      "flutter vs react native"
    ];

    return fakeData
        .where((e) => e.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}