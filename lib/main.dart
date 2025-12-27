import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'pages/add_contact_page.dart';
import 'pages/contact_list_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const PearlConnect());
}

class PearlConnect extends StatelessWidget {
  const PearlConnect({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const PearlConnectHome(),
      theme: ThemeData(
        primaryColor: Colors.green,
      ),
      routes: {
        '/add-contact': (context) => const AddContactPage(),
      },
    );
  }
}

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Map<String, dynamic>>> getChats() {
    return _firestore
        .collection('chats')
        .orderBy('time', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => (doc.data() as Map<String, dynamic>?) ?? <String, dynamic>{})
            .toList());
  }

  Future<void> addChat(String name, String msg, String img) async {
    await _firestore.collection('chats').add({
      'name': name,
      'msg': msg,
      'time': DateTime.now().toIso8601String(),
      'unread': 0,
      'img': img,
    });
  }

  Future<void> updateChat(String docId, Map<String, dynamic> newData) async {
    await _firestore.collection('chats').doc(docId).update(newData);
  }
}

class PearlConnectHome extends StatefulWidget {
  const PearlConnectHome({super.key});

  @override
  State<PearlConnectHome> createState() => _PearlConnectHomeState();
}

class _PearlConnectHomeState extends State<PearlConnectHome> {
  int selectedBottomIndex = 0;

  final List<String> filters = ["All", "Unread", "Favorites", "Groups", "Calls"];
  final ChatService _chatService = ChatService();

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      AllChatsPage(chatService: _chatService, filters: filters),
      const ContactListPage(),
      const ReelsPage(),
      const CallsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text(
          "Pearl Connect",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: const [
          Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.camera_alt_outlined)),
          Padding(padding: EdgeInsets.only(right: 8), child: Icon(Icons.more_vert)),
        ],
      ),
      body: IndexedStack(index: selectedBottomIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedBottomIndex,
        onTap: (value) => setState(() => selectedBottomIndex = value),
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: "Chats"),
          BottomNavigationBarItem(icon: Icon(Icons.contacts), label: "Contacts"),
          BottomNavigationBarItem(icon: Icon(Icons.video_library), label: "Reels"),
          BottomNavigationBarItem(icon: Icon(Icons.call), label: "Calls"),
        ],
      ),
      floatingActionButton: selectedBottomIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AddContactPage()),
                );
              },
              backgroundColor: Colors.green,
              child: const Icon(Icons.message),
            )
          : selectedBottomIndex == 1
              ? FloatingActionButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/add-contact');
                  },
                  backgroundColor: Colors.green,
                  child: const Icon(Icons.add),
                )
              : null,
    );
  }
}

class AllChatsPage extends StatefulWidget {
  final ChatService chatService;
  final List<String> filters;
  const AllChatsPage({super.key, required this.chatService, required this.filters});

  @override
  State<AllChatsPage> createState() => _AllChatsPageState();
}

class _AllChatsPageState extends State<AllChatsPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  int _selectedFilter = 0;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: "Search contacts or messages",
              filled: true,
              fillColor: Colors.grey.shade200,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),

        // Filter Chips
        SizedBox(
          height: 44,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            scrollDirection: Axis.horizontal,
            itemCount: widget.filters.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: ChoiceChip(
                  selected: _selectedFilter == index,
                  label: Text(widget.filters[index]),
                  onSelected: (_) {
                    setState(() => _selectedFilter = index);
                  },
                ),
              );
            },
          ),
        ),

        const Divider(height: 1),

        // Chat list from Firestore
        Expanded(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: widget.chatService.getChats(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text("No chats yet"));
              }

              final query = _searchCtrl.text.trim().toLowerCase();
              final chats = snapshot.data!
                  .where((c) {
                    if (_selectedFilter == 1) {
                      return (c['unread'] ?? 0) > 0;
                    }
                    return true;
                  })
                  .where((c) {
                    if (query.isEmpty) return true;
                    final name = (c['name'] ?? '').toString().toLowerCase();
                    final msg = (c['msg'] ?? '').toString().toLowerCase();
                    return name.contains(query) || msg.contains(query);
                  })
                  .toList();

              if (chats.isEmpty) return const Center(child: Text("No matches"));

              return ListView.separated(
                itemCount: chats.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final chat = chats[index];
                  final img = (chat['img'] ?? '').toString();
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: img.isNotEmpty ? NetworkImage(img) : null,
                      radius: 25,
                      child: img.isEmpty ? const Icon(Icons.person) : null,
                    ),
                    title: Text((chat['name'] ?? '').toString()),
                    subtitle: Text((chat['msg'] ?? '').toString()),
                    trailing: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text((chat['time'] ?? '').toString(), style: const TextStyle(fontSize: 12)),
                        if ((chat['unread'] ?? 0) > 0)
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                            child: Text((chat['unread'] ?? 0).toString(), style: const TextStyle(color: Colors.white, fontSize: 12)),
                          ),
                      ],
                    ),
                    onTap: () {},
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class ReelsPage extends StatelessWidget {
  const ReelsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 9 / 16,
      ),
      itemCount: 12,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(8),
            image: DecorationImage(
              image: NetworkImage('https://i.pravatar.cc/500?img=${index + 10}'),
              fit: BoxFit.cover,
            ),
          ),
          child: Align(
            alignment: Alignment.bottomLeft,
            child: Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(6)),
              child: const Text('Reel', style: TextStyle(color: Colors.white)),
            ),
          ),
        );
      },
    );
  }
}

class CallsPage extends StatelessWidget {
  const CallsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final mockCalls = List.generate(10, (i) {
      final time = "${7 + i % 12}:${((i * 3) % 60).toString().padLeft(2, '0')}";
      return {
        'name': "Contact ${i + 1}",
        'time': time,
        'type': i % 2 == 0 ? "Incoming" : "Outgoing",
      };
    });

    return ListView.separated(
      itemCount: mockCalls.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final call = mockCalls[index];
        final String name = (call['name'] ?? '').toString();
        final String type = (call['type'] ?? '').toString();
        final String time = (call['time'] ?? '').toString();
        return ListTile(
          leading: CircleAvatar(child: Text(name.isNotEmpty ? name[0] : '?')),
          title: Text(name),
          subtitle: Text("$type • $time"),
          trailing: Icon(
            type == "Incoming" ? Icons.call_received : Icons.call_made,
            color: type == "Incoming" ? Colors.red : Colors.green,
          ),
          onTap: () {},
        );
      },
    );
  }
}