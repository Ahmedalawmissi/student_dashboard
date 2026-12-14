import 'package:flutter/material.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  // قائمة جهات الاتصال
  final List<ContactItem> contacts = const [
    ContactItem(
      title: 'شؤون الطلاب',
      description: 'الاستفسار عن التسجيل والدرجات',
      icon: Icons.school,
      contactType: ContactType.email,
      contactValue: 'students@university.edu',
    ),
    ContactItem(
      title: 'الدعم التقني',
      description: 'مشاكل التطبيق أو النظام',
      icon: Icons.support_agent,
      contactType: ContactType.phone,
      contactValue: '+967 700 000 001',
    ),
    ContactItem(
      title: 'الإدارة',
      description: 'التواصل مع إدارة الكلية',
      icon: Icons.business,
      contactType: ContactType.email,
      contactValue: 'admin@university.edu',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التواصل'),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: contacts.length,
        itemBuilder: (context, index) {
          final contact = contacts[index];
          return ContactCard(contact: contact);
        },
      ),
    );
  }
}

// نوع التواصل
enum ContactType { phone, email }

// نموذج بيانات جهة الاتصال
class ContactItem {
  final String title;
  final String description;
  final IconData icon;
  final ContactType contactType;
  final String contactValue;

  const ContactItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.contactType,
    required this.contactValue,
  });
}

// بطاقة جهة الاتصال
class ContactCard extends StatelessWidget {
  final ContactItem contact;

  const ContactCard({super.key, required this.contact});

  void _handleTap(BuildContext context) {
    // مثال على كيفية التعامل مع الضغط
    if (contact.contactType == ContactType.phone) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('اتصال بالرقم: ${contact.contactValue}')),
      );
    } else if (contact.contactType == ContactType.email) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('إرسال بريد إلى: ${contact.contactValue}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Icon(contact.icon, color: Colors.blue, size: 28),
        ),
        title: Text(
          contact.title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        subtitle: Text(contact.description),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _handleTap(context),
      ),
    );
  }
}