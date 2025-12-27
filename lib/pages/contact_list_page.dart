import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../modules/contacts/contact_model.dart';
import 'add_contact_page.dart';

class ContactListPage extends StatelessWidget {
  const ContactListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Contacts"),
        backgroundColor: Colors.green,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('contacts').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("No contacts yet. Add one to get started!"),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final contact = Contact.fromMap(doc.id, doc.data() as Map<String, dynamic>);

              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: contact.profilePic != null && contact.profilePic!.isNotEmpty
                      ? NetworkImage(contact.profilePic!)
                      : null,
                  child: contact.profilePic == null || contact.profilePic!.isEmpty
                      ? Text(contact.name[0].toUpperCase())
                      : null,
                ),
                title: Text(contact.name),
                subtitle: Text(contact.phone),
                trailing: PopupMenuButton(
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: const Text("Edit"),
                      onTap: () {
                        // Edit functionality
                      },
                    ),
                    PopupMenuItem(
                      child: const Text("Delete"),
                      onTap: () {
                        FirebaseFirestore.instance.collection('contacts').doc(contact.id).delete();
                      },
                    ),
                  ],
                ),
                onTap: () {
                  // View contact details
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddContactPage()),
          );
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }
}