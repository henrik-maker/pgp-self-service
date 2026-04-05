// ============================================================
// Customer Self-Service Portal — Flutter
// Structure:
//   main.dart          — app entry point & theme
//   login_screen.dart  — login page
//   portal_screen.dart — main shell with sidebar nav
//   sections/          — company, billing, contacts, invoice, subscriptions
// ============================================================
// All code is in this single file for convenience.
// Split into separate files as needed.
// ============================================================

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const CustomerPortalApp());
}

// ─── App ─────────────────────────────────────────────────────
class CustomerPortalApp extends StatelessWidget {
  const CustomerPortalApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PGP Self Service',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF185FA5)),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFDDDDDD))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFDDDDDD))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF185FA5), width: 2)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: const AuthGate(),
    );
  }
}

// ─── Auth Gate (checks if user is logged in) ─────────────────
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData) {
          return PortalScreen(user: snapshot.data!);
        }
        return const LoginScreen();
      },
    );
  }
}

// ─── Login Screen ────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String? _error;
  bool _loading = false;
  bool _showRegister = false;

  Future<void> _login() async {
    setState(() { _loading = true; _error = null; });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );
    } on FirebaseAuthException catch (e) {
      setState(() => _error = _authError(e.code));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _authError(String code) {
    switch (code) {
      case 'user-not-found': return 'No account found with this email.';
      case 'wrong-password': return 'Incorrect password.';
      case 'invalid-email': return 'Invalid email address.';
      case 'too-many-requests': return 'Too many attempts. Please try again later.';
      default: return 'Sign in failed. Please try again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFE0E0E0))),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: _showRegister
                    ? RegisterForm(onBack: () => setState(() => _showRegister = false))
                    : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _logo(),
                    const SizedBox(height: 24),
                    const Text('Sign in', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    const Text('Sign in to your self service portal', style: TextStyle(fontSize: 13, color: Color(0xFF888888))),
                    const SizedBox(height: 24),
                    _label('Email'),
                    const SizedBox(height: 5),
                    TextField(controller: _emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'you@company.com')),
                    const SizedBox(height: 12),
                    _label('Password'),
                    const SizedBox(height: 5),
                    TextField(controller: _passCtrl, obscureText: true, decoration: const InputDecoration(hintText: '••••••••'), onSubmitted: (_) => _login()),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(_error!, style: const TextStyle(fontSize: 12, color: Color(0xFFA32D2D))),
                    ],
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(onPressed: () {}, style: TextButton.styleFrom(foregroundColor: const Color(0xFF185FA5), padding: EdgeInsets.zero), child: const Text('Forgot password?', style: TextStyle(fontSize: 12))),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _loading ? null : _login,
                        style: FilledButton.styleFrom(backgroundColor: const Color(0xFF185FA5), padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                        child: _loading ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Sign in'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don't have an account? ", style: TextStyle(fontSize: 13, color: Color(0xFF888888))),
                        GestureDetector(onTap: () => setState(() => _showRegister = true), child: const Text('Register', style: TextStyle(fontSize: 13, color: Color(0xFF185FA5), fontWeight: FontWeight.w500))),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Register Form ────────────────────────────────────────────
class RegisterForm extends StatefulWidget {
  final VoidCallback onBack;
  const RegisterForm({super.key, required this.onBack});
  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _pass2Ctrl = TextEditingController();
  final _pgpIdCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  String? _error;
  bool _loading = false;

  String _generateCustomerNumber() {
    final ts = DateTime.now().millisecondsSinceEpoch;
    return 'C-${ts.toString().substring(7)}';
  }

  Future<void> _register() async {
    if (_passCtrl.text != _pass2Ctrl.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    if (_pgpIdCtrl.text.trim().isEmpty) {
      setState(() => _error = 'PGP ID is required.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );
      final customerNumber = _generateCustomerNumber();
      await FirebaseFirestore.instance.collection('customers').doc(cred.user!.uid).set({
        'email': _emailCtrl.text.trim(),
        'companyName': _companyCtrl.text.trim(),
        'pgpId': _pgpIdCtrl.text.trim(),
        'customerNumber': customerNumber,
        'address': '',
        'city': '',
        'postalCode': '',
        'country': '',
        'vatNumber': '',
        'billingEmail': '',
        'invoiceReference': '',
        'contacts': [],
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException catch (e) {
      String msg;
      switch (e.code) {
        case 'email-already-in-use': msg = 'An account with this email already exists.'; break;
        case 'weak-password': msg = 'Password must be at least 6 characters.'; break;
        case 'invalid-email': msg = 'Invalid email address.'; break;
        default: msg = 'Registration failed. Please try again.';
      }
      setState(() => _error = msg);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _logo(),
        const SizedBox(height: 24),
        const Text('Create account', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        const Text('Register for self service access', style: TextStyle(fontSize: 13, color: Color(0xFF888888))),
        const SizedBox(height: 24),
        _label('Company name'),
        const SizedBox(height: 5),
        TextField(controller: _companyCtrl, decoration: const InputDecoration(hintText: 'Acme Corp')),
        const SizedBox(height: 12),
        _label('Email'),
        const SizedBox(height: 5),
        TextField(controller: _emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'you@company.com')),
        const SizedBox(height: 12),
        _label('Password'),
        const SizedBox(height: 5),
        TextField(controller: _passCtrl, obscureText: true, decoration: const InputDecoration(hintText: '••••••••')),
        const SizedBox(height: 12),
        _label('Confirm password'),
        const SizedBox(height: 5),
        TextField(controller: _pass2Ctrl, obscureText: true, decoration: const InputDecoration(hintText: '••••••••')),
        const SizedBox(height: 12),
        _label('PGP ID'),
        const SizedBox(height: 5),
        TextField(controller: _pgpIdCtrl, decoration: const InputDecoration(hintText: 'Found in your PGP app')),
        const SizedBox(height: 4),
        const Text('Find your PGP ID in the PGP app under Settings.', style: TextStyle(fontSize: 11, color: Color(0xFF888888))),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: const TextStyle(fontSize: 12, color: Color(0xFFA32D2D))),
        ],
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _loading ? null : _register,
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF185FA5), padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            child: _loading ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Create account'),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton(onPressed: widget.onBack, style: TextButton.styleFrom(foregroundColor: const Color(0xFF185FA5)), child: const Text('← Back to sign in', style: TextStyle(fontSize: 13))),
        ),
      ],
    );
  }
}

// ─── Portal Screen ────────────────────────────────────────────
class PortalScreen extends StatefulWidget {
  final User user;
  const PortalScreen({super.key, required this.user});
  @override
  State<PortalScreen> createState() => _PortalScreenState();
}

class _PortalScreenState extends State<PortalScreen> {
  int _selectedIndex = 0;
  Map<String, dynamic>? _customerData;
  bool _loading = true;

  final List<_NavItem> _navItems = const [
    _NavItem(label: 'Company info', icon: Icons.business_outlined),
    _NavItem(label: 'Billing details', icon: Icons.receipt_outlined),
    _NavItem(label: 'Contact persons', icon: Icons.people_outlined),
    _NavItem(label: 'Invoice reference', icon: Icons.tag_outlined),
    _NavItem(label: 'Subscriptions', icon: Icons.subscriptions_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _loadCustomer();
  }

  Future<void> _loadCustomer() async {
    final doc = await FirebaseFirestore.instance.collection('customers').doc(widget.user.uid).get();
    if (mounted) {
      setState(() {
        _customerData = doc.data();
        _loading = false;
      });
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final companyName = _customerData?['companyName'] ?? 'My Company';
    final customerNumber = _customerData?['customerNumber'] ?? '';
    final isWide = MediaQuery.of(context).size.width > 700;

    final sections = [
      CompanySection(uid: widget.user.uid, data: _customerData ?? {}, onSaved: _loadCustomer),
      BillingSection(uid: widget.user.uid, data: _customerData ?? {}, onSaved: _loadCustomer),
      const ContactsSection(),
      InvoiceSection(uid: widget.user.uid, data: _customerData ?? {}, onSaved: _loadCustomer),
      SubscriptionsSection(uid: widget.user.uid),
    ];

    final sidebar = Container(
      width: 210,
      decoration: const BoxDecoration(color: Colors.white, border: Border(right: BorderSide(color: Color(0xFFE8E8E8)))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(companyName, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                const SizedBox(height: 2),
                Text(customerNumber, style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE8E8E8)),
          const SizedBox(height: 8),
          ...List.generate(_navItems.length, (i) {
            final selected = _selectedIndex == i;
            return InkWell(
              onTap: () => setState(() => _selectedIndex = i),
              child: Container(
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFFE8F0FA) : Colors.transparent,
                  border: Border(left: BorderSide(color: selected ? const Color(0xFF185FA5) : Colors.transparent, width: 2)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    Icon(_navItems[i].icon, size: 16, color: selected ? const Color(0xFF185FA5) : const Color(0xFF888888)),
                    const SizedBox(width: 10),
                    Text(_navItems[i].label, style: TextStyle(fontSize: 13, fontWeight: selected ? FontWeight.w500 : FontWeight.w400, color: selected ? const Color(0xFF185FA5) : const Color(0xFF555555))),
                  ],
                ),
              ),
            );
          }),
          const Spacer(),
          const Divider(height: 1, color: Color(0xFFE8E8E8)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout, size: 14),
              label: const Text('Sign out', style: TextStyle(fontSize: 13)),
              style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF666666), side: const BorderSide(color: Color(0xFFDDDDDD)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
            ),
          ),
        ],
      ),
    );

    if (isWide) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: Row(children: [sidebar, Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(32), child: sections[_selectedIndex]))]),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(_navItems[_selectedIndex].label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        actions: [IconButton(icon: const Icon(Icons.logout, size: 20), onPressed: _logout)],
      ),
      drawer: Drawer(child: sidebar),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: sections[_selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE8F0FA),
        destinations: _navItems.map((n) => NavigationDestination(icon: Icon(n.icon, size: 20), label: n.label.split(' ').first)).toList(),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  const _NavItem({required this.label, required this.icon});
}

// ─── Shared Widgets ───────────────────────────────────────────
Widget _logo() => Container(
  width: 40, height: 40,
  decoration: BoxDecoration(color: const Color(0xFF185FA5), borderRadius: BorderRadius.circular(8)),
  child: const Icon(Icons.dashboard_rounded, color: Colors.white, size: 22),
);

Widget _label(String text) => Text(text.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF888888), letterSpacing: 0.5));

Widget _saveButton(BuildContext context, VoidCallback onPressed) => Padding(
  padding: const EdgeInsets.only(top: 16),
  child: FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF185FA5), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
    child: const Text('Save changes'),
  ),
);

class _SectionHeader extends StatelessWidget {
  final String title, description;
  const _SectionHeader({required this.title, required this.description});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500)),
      const SizedBox(height: 4),
      Text(description, style: const TextStyle(fontSize: 13, color: Color(0xFF888888))),
      const SizedBox(height: 20),
    ],
  );
}

class _PortalCard extends StatelessWidget {
  final Widget child;
  const _PortalCard({required this.child});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE8E8E8))),
    child: child,
  );
}

Widget _field(String lbl, TextEditingController ctrl, {String hint = ''}) => Padding(
  padding: const EdgeInsets.only(top: 12),
  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _label(lbl), const SizedBox(height: 5),
    TextField(controller: ctrl, decoration: InputDecoration(hintText: hint.isEmpty ? lbl : hint)),
  ]),
);

// ─── Company Section ──────────────────────────────────────────
class CompanySection extends StatefulWidget {
  final String uid;
  final Map<String, dynamic> data;
  final VoidCallback onSaved;
  const CompanySection({super.key, required this.uid, required this.data, required this.onSaved});
  @override
  State<CompanySection> createState() => _CompanySectionState();
}

class _CompanySectionState extends State<CompanySection> {
  late final _name = TextEditingController(text: widget.data['companyName'] ?? '');
  late final _address = TextEditingController(text: widget.data['address'] ?? '');
  late final _city = TextEditingController(text: widget.data['city'] ?? '');
  late final _postal = TextEditingController(text: widget.data['postalCode'] ?? '');
  late final _country = TextEditingController(text: widget.data['country'] ?? '');
  late final _vat = TextEditingController(text: widget.data['vatNumber'] ?? '');
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    await FirebaseFirestore.instance.collection('customers').doc(widget.uid).update({
      'companyName': _name.text.trim(),
      'address': _address.text.trim(),
      'city': _city.text.trim(),
      'postalCode': _postal.text.trim(),
      'country': _country.text.trim(),
      'vatNumber': _vat.text.trim(),
    });
    widget.onSaved();
    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(_snackbar('Company information saved'));
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _SectionHeader(title: 'Company information', description: "Update your company's registered name and address."),
      _PortalCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _field('Company name', _name),
        _field('Street address', _address),
        Row(children: [Expanded(child: _field('City', _city)), const SizedBox(width: 12), Expanded(child: _field('Postal code', _postal))]),
        Row(children: [Expanded(child: _field('Country', _country)), const SizedBox(width: 12), Expanded(child: _field('VAT / Org number', _vat))]),
        _saving ? const Padding(padding: EdgeInsets.only(top: 16), child: CircularProgressIndicator()) : _saveButton(context, _save),
      ])),
    ],
  );
}

// ─── Billing Section ──────────────────────────────────────────
class BillingSection extends StatefulWidget {
  final String uid;
  final Map<String, dynamic> data;
  final VoidCallback onSaved;
  const BillingSection({super.key, required this.uid, required this.data, required this.onSaved});
  @override
  State<BillingSection> createState() => _BillingSectionState();
}

class _BillingSectionState extends State<BillingSection> {
  late final _billingName = TextEditingController(text: widget.data['companyName'] ?? '');
  late final _billingAddress = TextEditingController(text: widget.data['address'] ?? '');
  late final _billingCity = TextEditingController(text: widget.data['city'] ?? '');
  late final _billingPostal = TextEditingController(text: widget.data['postalCode'] ?? '');
  late final _billingEmail = TextEditingController(text: widget.data['billingEmail'] ?? '');
  late final _paymentTerms = TextEditingController(text: widget.data['paymentTerms'] ?? 'Net 30');
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    await FirebaseFirestore.instance.collection('customers').doc(widget.uid).update({
      'billingEmail': _billingEmail.text.trim(),
      'paymentTerms': _paymentTerms.text.trim(),
    });
    widget.onSaved();
    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(_snackbar('Billing details saved'));
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _SectionHeader(title: 'Billing details', description: 'Manage billing address and payment information.'),
      _PortalCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _field('Billing company name', _billingName),
        _field('Billing address', _billingAddress),
        Row(children: [Expanded(child: _field('City', _billingCity)), const SizedBox(width: 12), Expanded(child: _field('Postal code', _billingPostal))]),
        Row(children: [Expanded(child: _field('Email for invoices', _billingEmail)), const SizedBox(width: 12), Expanded(child: _field('Payment terms', _paymentTerms))]),
        _saving ? const Padding(padding: EdgeInsets.only(top: 16), child: CircularProgressIndicator()) : _saveButton(context, _save),
      ])),
    ],
  );
}

// ─── Contacts Section ─────────────────────────────────────────
class ContactsSection extends StatefulWidget {
  const ContactsSection({super.key});
  @override
  State<ContactsSection> createState() => _ContactsSectionState();
}

class _ContactsSectionState extends State<ContactsSection> {
  final List<Map<String, String>> _contacts = [
    {'name': 'Anna Johansson', 'email': 'anna@acme.com', 'role': 'Primary contact'},
    {'name': 'Marcus Karlsson', 'email': 'marcus@acme.com', 'role': 'Finance'},
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _SectionHeader(title: 'Contact persons', description: 'Manage people who receive communications from us.'),
      _PortalCard(child: Column(children: [
        ..._contacts.map((c) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            CircleAvatar(radius: 18, backgroundColor: const Color(0xFFE8F0FA), child: Text(c['name']!.split(' ').map((w) => w[0]).take(2).join(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF185FA5)))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c['name']!, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
              Text('${c['email']} · ${c['role']}', style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
            ])),
            OutlinedButton(onPressed: () {}, style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF666666), side: const BorderSide(color: Color(0xFFDDDDDD)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), minimumSize: Size.zero), child: const Text('Edit', style: TextStyle(fontSize: 12))),
          ]),
        )),
        const SizedBox(height: 8),
        SizedBox(width: double.infinity, child: OutlinedButton.icon(
          onPressed: () => setState(() => _contacts.add({'name': 'New Contact', 'email': '', 'role': 'Contact'})),
          icon: const Icon(Icons.add, size: 16),
          label: const Text('Add contact person'),
          style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF888888), side: const BorderSide(color: Color(0xFFDDDDDD)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), padding: const EdgeInsets.symmetric(vertical: 10)),
        )),
      ])),
    ],
  );
}

// ─── Invoice Section ──────────────────────────────────────────
class InvoiceSection extends StatefulWidget {
  final String uid;
  final Map<String, dynamic> data;
  final VoidCallback onSaved;
  const InvoiceSection({super.key, required this.uid, required this.data, required this.onSaved});
  @override
  State<InvoiceSection> createState() => _InvoiceSectionState();
}

class _InvoiceSectionState extends State<InvoiceSection> {
  late final _ref = TextEditingController(text: widget.data['invoiceReference'] ?? '');
  late final _notes = TextEditingController(text: widget.data['invoiceNotes'] ?? '');
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    await FirebaseFirestore.instance.collection('customers').doc(widget.uid).update({
      'invoiceReference': _ref.text.trim(),
      'invoiceNotes': _notes.text.trim(),
    });
    widget.onSaved();
    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(_snackbar('Invoice reference saved'));
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _SectionHeader(title: 'Invoice reference', description: 'This reference will appear on all invoices we send to you.'),
      _PortalCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _field('Invoice reference / PO number', _ref, hint: 'PO-2026-0042'),
        const SizedBox(height: 12),
        _label('Additional notes for invoices'), const SizedBox(height: 5),
        TextField(controller: _notes, maxLines: 3, decoration: InputDecoration(hintText: 'Notes for your invoices…', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))),
        _saving ? const Padding(padding: EdgeInsets.only(top: 16), child: CircularProgressIndicator()) : _saveButton(context, _save),
      ])),
    ],
  );
}

// ─── Subscriptions Section ────────────────────────────────────
class SubscriptionsSection extends StatefulWidget {
  final String uid;
  const SubscriptionsSection({super.key, required this.uid});
  @override
  State<SubscriptionsSection> createState() => _SubscriptionsSectionState();
}

class _SubscriptionsSectionState extends State<SubscriptionsSection> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(title: 'Subscriptions', description: 'Your active subscriptions. Contact us to make changes.'),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('customers').doc(widget.uid).collection('subscriptions').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            final docs = snapshot.data?.docs ?? [];
            if (docs.isEmpty) {
              return _PortalCard(child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: Text('No active subscriptions.', style: TextStyle(color: Color(0xFF888888)))),
              ));
            }
            return _PortalCard(child: Column(
              children: docs.map((doc) {
                final d = doc.data() as Map<String, dynamic>;
                final cancelled = d['status'] == 'cancelled';
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(d['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(d['price'] ?? '', style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
                    ])),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(color: cancelled ? const Color(0xFFF0F0F0) : const Color(0xFFE6F4EA), borderRadius: BorderRadius.circular(99)),
                      child: Text(cancelled ? 'Cancelled' : 'Active', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: cancelled ? const Color(0xFF888888) : const Color(0xFF2E7D32))),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: cancelled ? null : () => _confirmCancel(doc.id, d['name'] ?? ''),
                      style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFA32D2D), side: BorderSide(color: cancelled ? const Color(0xFFDDDDDD) : const Color(0xFFA32D2D)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), minimumSize: Size.zero, disabledForegroundColor: const Color(0xFFBBBBBB)),
                      child: const Text('Cancel', style: TextStyle(fontSize: 12)),
                    ),
                  ]),
                );
              }).toList(),
            ));
          },
        ),
      ],
    );
  }

  void _confirmCancel(String docId, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Cancel subscription?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        content: Text('This will immediately cancel "$name". You will lose access right away.', style: const TextStyle(fontSize: 13, color: Color(0xFF666666))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Keep subscription', style: TextStyle(color: Color(0xFF666666)))),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await FirebaseFirestore.instance.collection('customers').doc(widget.uid).collection('subscriptions').doc(docId).update({'status': 'cancelled'});
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(_snackbar('Subscription cancelled'));
            },
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFA32D2D)),
            child: const Text('Cancel immediately'),
          ),
        ],
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────
SnackBar _snackbar(String msg) => SnackBar(
  content: Text(msg),
  backgroundColor: const Color(0xFF185FA5),
  behavior: SnackBarBehavior.floating,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  duration: const Duration(seconds: 2),
);