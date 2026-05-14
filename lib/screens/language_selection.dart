import 'package:flutter/material.dart';
import '../models/language_model.dart';
import '../service/api_service.dart';

class LanguageSelectionScreen extends StatefulWidget {
  @override
  _LanguageSelectionScreenState createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  final ApiService _apiService = ApiService();
  List<LanguageModel> _languages = [];
  bool _isLoading = true;
  String _errorMessage = "";
  final TextEditingController _searchController = TextEditingController();
  List<LanguageModel> _filteredLanguages = [];

  @override
  void initState() {
    super.initState();
    _loadLanguages();
  }

  void _loadLanguages() async {
    setState(() {
      _isLoading = true;
      _errorMessage = "";
    });
    try {
      print("Starting API fetch...");
      List<LanguageModel> fetchedList = await _apiService.fetchLanguages();
      setState(() {
        _languages = fetchedList;
        _filteredLanguages = fetchedList;
        _isLoading = false;
        if (_languages.isEmpty) {
          _errorMessage = "No languages found in database.";
        }
      });
    } catch (e) {
      print("Error in Selection Screen: $e");
      setState(() {
        _isLoading = false;
        _errorMessage = "Failed to load languages.";
      });
    }
  }

  void _runFilter(String enteredKeyword) {
    List<LanguageModel> results = [];
    if (enteredKeyword.isEmpty) {
      results = _languages;
    } else {
      results = _languages
          .where((lang) =>
      lang.name!.toLowerCase().contains(enteredKeyword.toLowerCase()) ||
          lang.code!.toLowerCase().contains(enteredKeyword.toLowerCase()))
          .toList();
    }

    setState(() {
      _filteredLanguages = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7F9),
      appBar: AppBar(
        title: Text("Select Language", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          // --- SEARCH BAR ---
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => _runFilter(value),
              decoration: InputDecoration(
                hintText: "Search language...",
                prefixIcon: Icon(Icons.search, color: Colors.blueAccent),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // --- GRID LIST ---
          Expanded(child: _buildBody()),

          SizedBox(height: 35,)
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (_errorMessage.isNotEmpty && _filteredLanguages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 50, color: Colors.red),
            Text(_errorMessage),
            TextButton(onPressed: _loadLanguages, child: Text("Retry"))
          ],
        ),
      );
    }

    // Use RefreshIndicator here
    return RefreshIndicator(
      onRefresh: () async {
        _loadLanguages(); // Calls the fetch logic again
      },
      child: GridView.builder(
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(20),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          childAspectRatio: 1.1,
        ),
        itemCount: _filteredLanguages.length, // Ensure this points to filtered
        itemBuilder: (context, index) {
          return _buildGridItem(_filteredLanguages[index]);
        },
      ),
    );
  }


  Widget _buildGridItem(LanguageModel lang) {
    return InkWell(
      onTap: () {
        // This passes the OBJECT back to HomeScreen
        Navigator.pop(context, lang);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                lang.flag ?? "",
                width: 60,
                height: 40,
                fit: BoxFit.cover,
                // If flag URL is broken, show a default icon
                errorBuilder: (context, error, stack) => Icon(Icons.flag, size: 40, color: Colors.grey),
              ),
            ),
            SizedBox(height: 12),
            Text(
              lang.name ?? "Unknown",
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
            ),
            SizedBox(height: 4),
            Text(
              (lang.code ?? "??").toUpperCase(),
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),


          ],
        ),
      ),
    );
  }
}
// class LanguageSelectionScreen extends StatefulWidget {
//   @override
//   _LanguageSelectionScreenState createState() => _LanguageSelectionScreenState();
// }
//
// class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
//   final ApiService _apiService = ApiService();
//   List<LanguageModel> _languages = [];
//   bool _isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadLanguages();
//   }
//
//   void _loadLanguages() async {
//     List<LanguageModel> fetchedList = await _apiService.fetchLanguages();
//     setState(() {
//       _languages = fetchedList;
//       _isLoading = false;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Color(0xFFF5F7F9),
//       appBar: AppBar(
//         title: Text("Select Language", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
//         backgroundColor: Colors.white,
//         elevation: 0,
//         centerTitle: true,
//         iconTheme: IconThemeData(color: Colors.black),
//       ),
//       body: _isLoading
//           ? Center(child:CircularProgressIndicator()) :
//       GridView.builder(
//         padding: EdgeInsets.all(20),
//         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//           crossAxisCount: 2,
//           crossAxisSpacing: 15, // Space between columns
//           mainAxisSpacing: 15,  // Space between rows
//           childAspectRatio: 1.1, // Adjust this to change card height
//         ),
//         itemCount: _languages.length,
//         itemBuilder: (context, index) {
//           return _buildGridItem(_languages[index]);
//         },
//       ),
//     );
//   }
//
//   Widget _buildGridItem(LanguageModel lang) {
//     return InkWell(
//       onTap: () {
//         Navigator.pop(context, lang);
//       },
//       child:Container(
//         decoration:BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(20),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 10,
//               offset: Offset(0, 5),
//             ),
//           ],
//         ),
//         child:Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             // Flag Section
//             ClipRRect(
//               borderRadius: BorderRadius.circular(10),
//               child: Image.network(
//                 "${lang.flag}",
//                 width: 60,
//                 height: 40,
//                 fit: BoxFit.cover,
//                 errorBuilder: (context, error, stack) => Icon(Icons.flag, size: 40, color: Colors.grey),
//               ),
//             ),
//             SizedBox(height: 12),
//             // Language Name
//             Text(
//               "${lang.name}",
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 15,
//                 color: Colors.black87,
//               ),
//             ),
//             SizedBox(height: 4),
//             Text(
//               lang.code!.toUpperCase(),
//               style: TextStyle(color: Colors.grey, fontSize: 12),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

