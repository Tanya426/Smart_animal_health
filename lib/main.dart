import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(MyApp());
}

//////////////////////////////////////////////////
// APP
//////////////////////////////////////////////////

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDark = false;

  void toggleTheme() => setState(() => isDark = !isDark);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDark
          ? ThemeData.dark()
          : ThemeData(
              scaffoldBackgroundColor: Color(0xFFF5F7FA),
              primaryColor: Colors.blue,
            ),
      home: MainLayout(toggleTheme, isDark),
    );
  }
}

//////////////////////////////////////////////////
// MAIN LAYOUT
//////////////////////////////////////////////////

class MainLayout extends StatefulWidget {
  final Function toggleTheme;
  final bool isDark;

  MainLayout(this.toggleTheme, this.isDark);

  @override
  _MainLayoutState createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int selectedIndex = 0;

  List<Map<String, String>> animals = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString('animals');

    if (data != null) {
      animals = (jsonDecode(data) as List)
          .map((e) => Map<String, String>.from(e))
          .toList();
    }
    setState(() {});
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('animals', jsonEncode(animals));
  }

  void addAnimal(Map<String, String> animal) {
    animals.add(animal);
    saveData();
    setState(() {});
  }

  void deleteAnimal(int i) {
    animals.removeAt(i);
    saveData();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    List pages = [
      DashboardPage(animals.length),
      AddAnimalPage(addAnimal),
      AnimalsListPage(animals, deleteAnimal),
      VaccinationPage(),
      NotificationPage(),
      SchemesPage(),
    ];

    List menu = [
      "Dashboard",
      "Add Animal",
      "Animals List",
      "Vaccinations",
      "Notifications",
      "Government Schemes"
    ];

    return Scaffold(
      body: Row(
        children: [
          //////////////////////////////////////////
          // SIDEBAR
          //////////////////////////////////////////
          Container(
            width: 220,
            color: Colors.blue[50],
            child: Column(
              children: [
                SizedBox(height: 30),
                Text("🐄 Smart Animal",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Divider(),

                ...List.generate(menu.length, (i) {
                  return ListTile(
                    title: Text(menu[i]),
                    selected: selectedIndex == i,
                    selectedTileColor: Colors.blue.withOpacity(0.2),
                    onTap: () => setState(() => selectedIndex = i),
                  );
                })
              ],
            ),
          ),

          //////////////////////////////////////////
          // MAIN
          //////////////////////////////////////////
          Expanded(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: Icon(widget.isDark
                        ? Icons.light_mode
                        : Icons.dark_mode),
                    onPressed: () => widget.toggleTheme(),
                  ),
                ),

                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: pages[selectedIndex],
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

class DashboardPage extends StatelessWidget {
  final int count;

  DashboardPage(this.count);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text("Dashboard",
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        SizedBox(height: 20),
        Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            children: [
              Text("Total Animals"),
              Text(count.toString(),
                  style:
                      TextStyle(fontSize: 22, fontWeight: FontWeight.bold))
            ],
          ),
        )
      ],
    );
  }
}

//////////////////////////////////////////////////
// ADD ANIMAL
//////////////////////////////////////////////////

class AddAnimalPage extends StatelessWidget {
  final Function addAnimal;

  AddAnimalPage(this.addAnimal);

  @override
  Widget build(BuildContext context) {
    String breed = "", age = "", gender = "", owner = "";

    return Center(
      child: Container(
        width: 500,
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Text("Add Animal",
                style:
                    TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),

            SizedBox(height: 20),

            TextField(
              decoration: InputDecoration(labelText: "Breed"),
              onChanged: (v) => breed = v,
            ),

            TextField(
              decoration: InputDecoration(labelText: "Age"),
              onChanged: (v) => age = v,
            ),

            TextField(
              decoration: InputDecoration(labelText: "Gender"),
              onChanged: (v) => gender = v,
            ),

            TextField(
              decoration: InputDecoration(labelText: "Owner"),
              onChanged: (v) => owner = v,
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                addAnimal({
                  "breed": breed,
                  "age": age,
                  "gender": gender,
                  "owner": owner
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Animal Added ✅")),
                );
              },
              child: Text("Submit"),
            )
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////
// ANIMAL LIST (NO CRASH)
//////////////////////////////////////////////////

class AnimalsListPage extends StatelessWidget {
  final List animals;
  final Function deleteAnimal;

  AnimalsListPage(this.animals, this.deleteAnimal);

  String date() {
    final now = DateTime.now();
    return "${now.day}/${now.month}/${now.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Animals List",
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),

        SizedBox(height: 20),

        Expanded(
          child: ListView.builder(
            itemCount: animals.length,
            itemBuilder: (c, i) {
              final a = animals[i];

              return Container(
                margin: EdgeInsets.only(bottom: 20),
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 5)
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(a["breed"] ?? "No Breed",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),

                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(a["gender"] ?? "N/A",
                              style: TextStyle(color: Colors.blue)),
                        )
                      ],
                    ),

                    SizedBox(height: 10),
                    Text("Age: ${a["age"] ?? "N/A"} years"),
                    Text("Owner: ${a["owner"] ?? "Unknown"}"),

                    SizedBox(height: 10),
                    Text("Added: ${date()}",
                        style: TextStyle(color: Colors.grey)),

                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => deleteAnimal(i),
                      ),
                    )
                  ],
                ),
              );
            },
          ),
        )
      ],
    );
  }
}

//////////////////////////////////////////////////
// VACCINATION
//////////////////////////////////////////////////

class VaccinationPage extends StatefulWidget {
  @override
  _VaccinationPageState createState() => _VaccinationPageState();
}

class _VaccinationPageState extends State<VaccinationPage> {
  List<Map<String, String>> vaccinations = [];

  String name = "";
  String date = "";

  void addVaccination() {
    if (name.isEmpty || date.isEmpty) return;

    vaccinations.add({"name": name, "date": date});
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text("Vaccinations",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),

        TextField(
          decoration: InputDecoration(labelText: "Animal Name"),
          onChanged: (v) => name = v,
        ),

        TextField(
          decoration: InputDecoration(labelText: "Date"),
          onChanged: (v) => date = v,
        ),

        ElevatedButton(
          onPressed: addVaccination,
          child: Text("Add"),
        ),

        Expanded(
          child: ListView.builder(
            itemCount: vaccinations.length,
            itemBuilder: (c, i) {
              final v = vaccinations[i];
              return ListTile(
                title: Text(v["name"] ?? ""),
                subtitle: Text(v["date"] ?? ""),
              );
            },
          ),
        )
      ],
    );
  }
}

//////////////////////////////////////////////////
// NOTIFICATIONS
//////////////////////////////////////////////////

class NotificationPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text("Notifications"));
  }
}

//////////////////////////////////////////////////
// SCHEMES
//////////////////////////////////////////////////

class SchemesPage extends StatelessWidget {
  final List<Map<String, String>> schemes = [
    {
      "title": "National Livestock Mission",
      "desc": "Livestock development & breed improvement",
      "eligibility": "All farmers",
      "benefits": "Financial assistance"
    },
    {
      "title": "Dairy Entrepreneurship Development Scheme",
      "desc": "Support for dairy farms",
      "eligibility": "Farmers",
      "benefits": "Subsidy up to 25%"
    },
    {
      "title": "Rashtriya Gokul Mission",
      "desc": "Indigenous cattle development",
      "eligibility": "Cattle farmers",
      "benefits": "Support for native breeds"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Text("Government Schemes",
            style:
                TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        SizedBox(height: 20),
        ...schemes.map((s) => Card(
              child: ListTile(
                title: Text(s["title"]!),
                subtitle: Text(
                    "${s["desc"]}\nEligibility: ${s["eligibility"]}\nBenefits: ${s["benefits"]}"),
              ),
            ))
      ],
    );
  }
}