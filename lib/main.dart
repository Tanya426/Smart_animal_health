import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

//////////////////////////////////////////////////
// APP
//////////////////////////////////////////////////

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Color(0xFFF5F7FA),
      ),
      home: MainLayout(),
    );
  }
}

//////////////////////////////////////////////////
// MAIN LAYOUT
//////////////////////////////////////////////////

class MainLayout extends StatefulWidget {
  @override
  _MainLayoutState createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int selectedIndex = 0;

  List<Map<String, dynamic>> animals = [];
  List<Map<String, String>> vaccinations = [];

  void addAnimal(Map<String, dynamic> animal) {
    setState(() => animals.add(animal));
  }

  void deleteAnimal(int i) {
    setState(() => animals.removeAt(i));
  }

  void addVaccination(Map<String, String> v) {
    setState(() => vaccinations.add(v));
  }

  @override
  Widget build(BuildContext context) {
    List pages = [
      DashboardPage(animals),
      AddAnimalPage(addAnimal),
      AnimalsListPage(animals, deleteAnimal),
      VaccinationPage(vaccinations, addVaccination),
      HealthCheckPage(),
      SchemesPage(),
    ];

    List menu = [
      {"title": "Dashboard", "icon": Icons.dashboard},
      {"title": "Add Animal", "icon": Icons.add},
      {"title": "Animals List", "icon": Icons.list},
      {"title": "Vaccinations", "icon": Icons.medical_services},
      {"title": "Health Check", "icon": Icons.monitor_heart},
      {"title": "Gov Schemes", "icon": Icons.account_balance},
    ];

    return Scaffold(
      body: Row(
        children: [
          //////////////////////////////////////////
          // SIDEBAR
          //////////////////////////////////////////
          Container(
            width: 230,
            color: Color(0xFF0B1A33),
            child: Column(
              children: [
                SizedBox(height: 40),
                CircleAvatar(child: Text("SA")),
                SizedBox(height: 10),
                Text("Smart Animal",
                    style: TextStyle(color: Colors.white)),
                Text("Health Monitor",
                    style: TextStyle(color: Colors.white54)),
                SizedBox(height: 30),

                ...List.generate(menu.length, (i) {
                  return Padding(
                    padding: EdgeInsets.all(8),
                    child: ListTile(
                      leading: Icon(menu[i]["icon"],
                          color: Colors.white),
                      title: Text(menu[i]["title"],
                          style: TextStyle(color: Colors.white)),
                      selected: selectedIndex == i,
                      selectedTileColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      onTap: () =>
                          setState(() => selectedIndex = i),
                    ),
                  );
                })
              ],
            ),
          ),

          //////////////////////////////////////////
          // MAIN
          //////////////////////////////////////////
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: pages[selectedIndex],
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
  final List animals;

  DashboardPage(this.animals);

  String getStatus(double t) {
    if (t < 38) return "Healthy";
    if (t <= 40) return "Risk";
    return "Critical";
  }

  @override
  Widget build(BuildContext context) {
    int h = 0, r = 0, c = 0;

    for (var a in animals) {
      double temp = double.tryParse(a["temp"] ?? "0") ?? 0;
      String s = getStatus(temp);

      if (s == "Healthy") h++;
      if (s == "Risk") r++;
      if (s == "Critical") c++;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Dashboard",
            style:
                TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        SizedBox(height: 20),
        Row(
          children: [
            stat("Total", animals.length.toString()),
            stat("Healthy", h.toString()),
            stat("Risk", r.toString()),
            stat("Critical", c.toString()),
          ],
        ),
      ],
    );
  }

  Widget stat(String t, String v) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.all(5),
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Text(t),
            Text(v,
                style:
                    TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////
// ADD ANIMAL
//////////////////////////////////////////////////

class AddAnimalPage extends StatefulWidget {
  final Function addAnimal;

  AddAnimalPage(this.addAnimal);

  @override
  _AddAnimalPageState createState() => _AddAnimalPageState();
}

class _AddAnimalPageState extends State<AddAnimalPage> {
  String name = "", breed = "", age = "", temp = "";

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 450,
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Color(0xFF1F2A3C),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Text("Register Animal",
                style: TextStyle(color: Colors.white, fontSize: 22)),

            SizedBox(height: 20),

            input("Name", (v) => name = v),
            input("Breed", (v) => breed = v),
            input("Age", (v) => age = v),
            input("Temperature", (v) => temp = v),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                widget.addAnimal({
                  "name": name,
                  "breed": breed,
                  "age": age,
                  "temp": temp
                });
              },
              child: Text("Add Animal"),
            )
          ],
        ),
      ),
    );
  }

  Widget input(String l, Function f) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: TextField(
        style: TextStyle(color: Colors.white),
        onChanged: (v) => f(v),
        decoration: InputDecoration(
          hintText: l,
          hintStyle: TextStyle(color: Colors.white54),
          filled: true,
          fillColor: Colors.white10,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////
// ANIMALS LIST
//////////////////////////////////////////////////

class AnimalsListPage extends StatelessWidget {
  final List animals;
  final Function deleteAnimal;

  AnimalsListPage(this.animals, this.deleteAnimal);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: animals.length,
      itemBuilder: (c, i) {
        final a = animals[i];
        return Card(
          child: ListTile(
            title: Text(a["name"]),
            subtitle: Text("${a["breed"]} | ${a["temp"]}°C"),
            trailing: IconButton(
              icon: Icon(Icons.delete),
              onPressed: () => deleteAnimal(i),
            ),
          ),
        );
      },
    );
  }
}

//////////////////////////////////////////////////
// VACCINATION (FIXED)
//////////////////////////////////////////////////

class VaccinationPage extends StatefulWidget {
  final List vaccinations;
  final Function addVaccination;

  VaccinationPage(this.vaccinations, this.addVaccination);

  @override
  _VaccinationPageState createState() => _VaccinationPageState();
}

class _VaccinationPageState extends State<VaccinationPage> {
  String name = "", date = "";

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Vaccination Reminder",
            style:
                TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),

        SizedBox(height: 20),

        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(labelText: "Animal Name"),
                onChanged: (v) => name = v,
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: TextField(
                decoration: InputDecoration(labelText: "Date"),
                onChanged: (v) => date = v,
              ),
            ),
            SizedBox(width: 10),
            ElevatedButton(
              onPressed: () {
                widget.addVaccination({"name": name, "date": date});
              },
              child: Text("Add"),
            )
          ],
        ),

        SizedBox(height: 20),

        Expanded(
          child: widget.vaccinations.isEmpty
              ? Center(child: Text("No reminders yet 😴"))
              : ListView.builder(
                  itemCount: widget.vaccinations.length,
                  itemBuilder: (c, i) {
                    final v = widget.vaccinations[i];
                    return Card(
                      child: ListTile(
                        leading: Icon(Icons.notifications),
                        title: Text(v["name"]),
                        subtitle: Text("Due: ${v["date"]}"),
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
// HEALTH CHECK (FULL UI RESTORED)
//////////////////////////////////////////////////

class HealthCheckPage extends StatefulWidget {
  @override
  _HealthCheckPageState createState() => _HealthCheckPageState();
}

class _HealthCheckPageState extends State<HealthCheckPage> {
  String selectedAnimal = "General check (no animal)";
  TextEditingController tempController = TextEditingController();

  String result = "";
  Color resultColor = Colors.transparent;
  String message = "";

  void checkHealth() {
    double temp = double.tryParse(tempController.text) ?? 0;

    if (temp < 38) {
      result = "Healthy";
      resultColor = Colors.green;
      message = "Temperature is normal. Animal is healthy.";
    } else if (temp <= 40) {
      result = "Risk";
      resultColor = Colors.orange;
      message = "Temperature is slightly high. Monitor closely.";
    } else {
      result = "Critical";
      resultColor = Colors.red;
      message =
          "Temperature is dangerously high! Immediate veterinary attention required.";
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Health Check",
              style:
                  TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          Text("Predict health status based on temperature",
              style: TextStyle(color: Colors.grey)),

          SizedBox(height: 20),

          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Select Animal (optional)"),
                SizedBox(height: 10),

                DropdownButtonFormField(
                  value: selectedAnimal,
                  items: [
                    "General check (no animal)"
                  ]
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(e),
                          ))
                      .toList(),
                  onChanged: (v) {
                    selectedAnimal = v.toString();
                  },
                ),

                SizedBox(height: 15),

                Text("Body Temperature (°C)"),
                SizedBox(height: 10),

                TextField(
                  controller: tempController,
                  decoration: InputDecoration(
                    hintText: "e.g. 39.5",
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                ),

                SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: checkHealth,
                    child: Text("Check Health Status"),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 20),

          if (result.isNotEmpty)
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: resultColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text("$result - ${tempController.text}°C\n$message"),
            ),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////
// GOV SCHEMES (UPDATED)
//////////////////////////////////////////////////

class SchemesPage extends StatelessWidget {
  final List schemes = [
    "Vaccination program for disease control",
    "Statistical data collection",
    "Milk/Egg/Wool production survey",
    "Veterinary unit development",
    "Animal disease control programs",
    "Poultry support schemes",
    "Lab strengthening initiatives",
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Text("Government Schemes",
            style:
                TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        SizedBox(height: 20),
        ...schemes.map((e) => Card(
              child: ListTile(title: Text(e)),
            ))
      ],
    );
  }
}