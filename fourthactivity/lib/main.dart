// main.dart
import 'package:flutter/material.dart';

void main() {
  runApp(const MassageAtHomeApp());
}

/// --- Simple in-memory app state for demo purposes (no persistence) ---
class AppState {
  AppState._();
  static final AppState instance = AppState._();

  // Registered users stored in memory
  final List<UserAccount> users = [];

  // Currently logged-in user (null if none)
  UserAccount? currentUser;

  // Add a user (returns true if added, false if email already used)
  bool addUser(UserAccount user) {
    if (users.any((u) => u.email == user.email)) return false;
    users.add(user);
    return true;
  }

  // Try login by email & password
  bool login(String email, String password) {
    final user = users.firstWhere(
      (u) => u.email == email && u.password == password,
      orElse: () => UserAccount.empty(),
    );
    if (!user.isEmpty) {
      currentUser = user;
      return true;
    }
    return false;
  }

  // Logout
  void logout() {
    currentUser = null;
  }

  // Add reservation for current user
  void addReservation(Reservation r) {
    if (currentUser != null) {
      currentUser!.reservations.add(r);
    }
  }
}

class UserAccount {
  final String name;
  final String email;
  final String password;
  final String role;
  final List<Reservation> reservations;

  UserAccount({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    List<Reservation>? reservations,
  }) : reservations = reservations ?? [];

  // sentinel empty user
  UserAccount.empty()
      : name = '',
        email = '',
        password = '',
        role = 'Customer',
        reservations = [];

  bool get isEmpty => email.isEmpty;
}

class Reservation {
  final String service;
  final DateTime date;
  final TimeOfDay time;
  final String notes;
  final String payment;

  Reservation({
    required this.service,
    required this.date,
    required this.time,
    required this.notes,
    required this.payment,
  });
}

/// --- The App ---
class MassageAtHomeApp extends StatelessWidget {
  const MassageAtHomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Massage at Home',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.teal.shade50,
        inputDecorationTheme: InputDecorationTheme(
            border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
      home: const LoginPage(),
      routes: {
        '/login': (_) => const LoginPage(),
        '/home': (_) => const HomeScreen(),
        '/about': (_) => const AboutScreen(),
        '/contact': (_) => const ContactScreen(),
      },
    );
  }
}

/// ---------------- LOGIN PAGE ----------------
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _error = '';

  void _login() {
    setState(() => _error = '');
    if (_formKey.currentState!.validate()) {
      final ok = AppState.instance
          .login(_emailController.text.trim(), _passwordController.text);
      if (ok) {
        // pushReplacement to Home (demonstrates pushReplacement usage)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        setState(() => _error = 'Login failed — check email & password');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login'), centerTitle: true),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 6,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('Welcome Back 👋',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: (v) => v == null || !v.contains('@')
                        ? 'Enter a valid email'
                        : null,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock),
                    ),
                    obscureText: true,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Password required' : null,
                  ),
                  const SizedBox(height: 12),
                  if (_error.isNotEmpty)
                    Text(_error, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                        onPressed: _login, child: const Text('Login')),
                  ),
                  TextButton(
                    onPressed: () {
                      // push (not replacement) to Register so user may come back
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RegisterPage()),
                      );
                    },
                    child: const Text("Don't have an account? Register"),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ---------------- REGISTER PAGE ----------------
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _pwdCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String _role = 'Customer';
  String _error = '';

  void _register() {
    setState(() => _error = '');
    if (_formKey.currentState!.validate()) {
      final user = UserAccount(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _pwdCtrl.text,
        role: _role,
      );
      final added = AppState.instance.addUser(user);
      if (!added) {
        setState(() => _error = 'An account with that email already exists.');
        return;
      }

      // After successful registration — go back to login
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registration successful — please login')),
      );
      Navigator.pop(context); // back to LoginPage
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register'), centerTitle: true),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 6,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('Create Account ✨',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Full Name', prefixIcon: Icon(Icons.person)),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Enter your name'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Email', prefixIcon: Icon(Icons.email)),
                    validator: (v) => v == null || !v.contains('@')
                        ? 'Enter valid email'
                        : null,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _pwdCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Password', prefixIcon: Icon(Icons.lock)),
                    obscureText: true,
                    validator: (v) => v == null || v.isEmpty
                        ? 'Password cannot be empty'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _confirmCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Confirm Password',
                        prefixIcon: Icon(Icons.lock_outline)),
                    obscureText: true,
                    validator: (v) =>
                        v != _pwdCtrl.text ? 'Passwords do not match' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _role,
                    items: const [
                      DropdownMenuItem(
                          value: 'Customer', child: Text('Customer')),
                      DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                    ],
                    onChanged: (v) => setState(() => _role = v ?? 'Customer'),
                    decoration: const InputDecoration(labelText: 'Role'),
                  ),
                  const SizedBox(height: 12),
                  if (_error.isNotEmpty)
                    Text(_error, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 8),
                  SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                          onPressed: _register, child: const Text('Register'))),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ---------------- HOME (Drawer + BottomNav + Tabs) ----------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _bottomIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = const [
      ServicesTab(),
      ReservationTab(), // note: different Reservation form is accessible too
      ProfileTab(),
    ];
  }

  void _onBottomTap(int idx) => setState(() => _bottomIndex = idx);

  @override
  Widget build(BuildContext context) {
    final user = AppState.instance.currentUser;
    final userEmail = user?.email ?? 'guest@example.com';

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Massahe Reservation'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.spa), text: 'Massage'),
              Tab(icon: Icon(Icons.card_giftcard), text: 'Packages'),
              Tab(icon: Icon(Icons.local_offer), text: 'Promotions'),
            ],
          ),
        ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(color: Colors.teal),
                accountName: Text(user?.name ?? 'Guest'),
                accountEmail: Text(userEmail),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.spa, color: Colors.teal, size: 32),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.home),
                title: const Text('Home'),
                onTap: () {
                  Navigator.pop(context); // close drawer
                  setState(() => _bottomIndex = 0);
                },
              ),
              ListTile(
                leading: const Icon(Icons.info),
                title: const Text('About'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/about');
                },
              ),
              ListTile(
                leading: const Icon(Icons.contact_mail),
                title: const Text('Contact'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/contact');
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: () {
                  AppState.instance.logout();
                  Navigator.pushReplacementNamed(context, '/');
                },
              ),
            ],
          ),
        ),
        body: _pages[_bottomIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _bottomIndex,
          onTap: _onBottomTap,
          selectedItemColor: Colors.teal,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(
                icon: Icon(Icons.book_online), label: 'Reserve'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

/// ---------------- SERVICES TAB (Home) ----------------
class ServicesTab extends StatelessWidget {
  const ServicesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final services = [
      {
        'name': 'Swedish Massage',
        'desc': 'Relaxing full-body massage to improve circulation.',
        'price': '₱600'
      },
      {
        'name': 'Shiatsu Massage',
        'desc': 'Pressure-based method to relieve deep tension.',
        'price': '₱700'
      },
      {
        'name': 'Hot Stone Therapy',
        'desc': 'Warm stones placed on muscles to release tension.',
        'price': '₱900'
      },
      {
        'name': 'Aromatherapy',
        'desc': 'Massage with essential oils for deep relaxation.',
        'price': '₱800'
      },
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Available Massage Services',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...services.map((s) {
          return Card(
            elevation: 3,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              leading: const Icon(Icons.spa, color: Colors.teal),
              title: Text(s['name']!),
              subtitle: Text(s['desc']!),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(s['price']!,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.teal)),
                  const SizedBox(height: 6),
                  ElevatedButton(
                    onPressed: () {
                      // navigate to prefilled reservation with chosen service
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ReservationForm(prefillService: s['name']),
                        ),
                      );
                    },
                    child: const Text('Book'),
                  )
                ],
              ),
            ),
          );
        }).toList(),
        const SizedBox(height: 18),
        const Text('Top Promotions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: const Icon(Icons.local_offer, color: Colors.teal),
            title: const Text('First-timer Offer'),
            subtitle: const Text('Get 20% off your first booking.'),
          ),
        ),
        Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: const Icon(Icons.local_offer, color: Colors.teal),
            title: const Text('Couple Deal'),
            subtitle: const Text('Book couple massage and get ₱200 off.'),
          ),
        ),
      ],
    );
  }
}

/// ---------------- RESERVATION TAB (alternate quick access) ----------------
class ReservationTab extends StatelessWidget {
  const ReservationTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AppState.instance.currentUser;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Quick Reservation',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Card(
          elevation: 3,
          child: ListTile(
            leading: const Icon(Icons.person, color: Colors.teal),
            title: Text(user?.name ?? 'Guest'),
            subtitle: Text(user?.email ?? 'Not logged in'),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ReservationForm()));
          },
          child: const Text('Make a Reservation'),
        ),
        const SizedBox(height: 20),
        const Text('Your Reservations',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Expanded(
          child: user == null
              ? const Center(child: Text('Login to see your reservations.'))
              : user.reservations.isEmpty
                  ? const Center(child: Text('No reservations yet.'))
                  : ListView.builder(
                      itemCount: user.reservations.length,
                      itemBuilder: (_, i) {
                        final r = user.reservations[i];
                        return Card(
                          child: ListTile(
                            leading:
                                const Icon(Icons.event, color: Colors.teal),
                            title: Text(r.service),
                            subtitle: Text(
                                'Date: ${r.date.toLocal().toString().split(' ')[0]} • ${r.time.format(context)}\nPayment: ${r.payment}\n${r.notes}'),
                          ),
                        );
                      },
                    ),
        ),
      ]),
    );
  }
}

/// ---------------- PROFILE TAB ----------------
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AppState.instance.currentUser;
    if (user == null) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.person, size: 80, color: Colors.teal),
          const SizedBox(height: 12),
          const Text('Not logged in', style: TextStyle(fontSize: 18)),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => Navigator.pushReplacementNamed(context, '/'),
            child: const Text('Go to Login'),
          ),
        ]),
      );
    }

    return ListView(padding: const EdgeInsets.all(16), children: [
      CircleAvatar(
        radius: 48,
        backgroundColor: Colors.teal.shade200,
        child: Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
            style: const TextStyle(fontSize: 36, color: Colors.white)),
      ),
      const SizedBox(height: 12),
      Text(user.name,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      Text(user.email, style: const TextStyle(color: Colors.black54)),
      const SizedBox(height: 12),
      ListTile(
        leading: const Icon(Icons.badge, color: Colors.teal),
        title: Text('Role: ${user.role}'),
      ),
      const Divider(),
      const Text('Booking History',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      if (user.reservations.isEmpty)
        const Text('No reservations yet')
      else
        ...user.reservations.reversed.map((r) {
          return Card(
            child: ListTile(
              leading: const Icon(Icons.event_available, color: Colors.teal),
              title: Text(r.service),
              subtitle: Text(
                  'Date: ${r.date.toLocal().toString().split(' ')[0]} • ${r.time.format(context)}\nPayment: ${r.payment}\n${r.notes}'),
            ),
          );
        }).toList(),
      const SizedBox(height: 12),
      ElevatedButton(
        onPressed: () {
          AppState.instance.logout();
          Navigator.pushReplacementNamed(context, '/');
        },
        child: const Text('Logout'),
      )
    ]);
  }
}

/// ---------------- RESERVATION FORM (full) ----------------
class ReservationForm extends StatefulWidget {
  final String? prefillService;
  const ReservationForm({super.key, this.prefillService});

  @override
  State<ReservationForm> createState() => _ReservationFormState();
}

class _ReservationFormState extends State<ReservationForm> {
  final _formKey = GlobalKey<FormState>();
  String? _service;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String _payment = 'Cash';
  final _notesCtrl = TextEditingController();

  final _services = [
    'Swedish Massage',
    'Shiatsu Massage',
    'Hot Stone Therapy',
    'Aromatherapy',
    'Couple Massage'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.prefillService != null &&
        _services.contains(widget.prefillService)) {
      _service = widget.prefillService;
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 1),
    );
    if (d != null) setState(() => _selectedDate = d);
  }

  Future<void> _pickTime() async {
    final t =
        await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (t != null) setState(() => _selectedTime = t);
  }

  void _confirm() {
    if (_formKey.currentState!.validate()) {
      if (_selectedDate == null || _selectedTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please pick date and time')));
        return;
      }
      final reservation = Reservation(
        service: _service!,
        date: _selectedDate!,
        time: _selectedTime!,
        notes: _notesCtrl.text.trim(),
        payment: _payment,
      );
      // store in current user
      AppState.instance.addReservation(reservation);

      // navigate to summary (we use push to demonstrate difference from pushReplacement earlier)
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReservationSummary(reservation: reservation),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AppState.instance.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Reservation'),
        leading: BackButton(onPressed: () => Navigator.pop(context)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(children: [
            if (user == null)
              const Card(
                color: Colors.amberAccent,
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                      'You are not logged in — reservation will be stored on current session only.'),
                ),
              ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _service,
              decoration:
                  const InputDecoration(labelText: 'Select Massage Type'),
              items: _services
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _service = v),
              validator: (v) => v == null ? 'Select a service' : null,
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.calendar_today, color: Colors.teal),
              title: Text(_selectedDate == null
                  ? 'Pick a date'
                  : _selectedDate!.toLocal().toString().split(' ')[0]),
              onTap: _pickDate,
            ),
            ListTile(
              leading: const Icon(Icons.access_time, color: Colors.teal),
              title: Text(_selectedTime == null
                  ? 'Pick a time'
                  : _selectedTime!.format(context)),
              onTap: _pickTime,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _payment,
              decoration: const InputDecoration(labelText: 'Payment Method'),
              items: const [
                DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                DropdownMenuItem(value: 'GCash', child: Text('GCash')),
                DropdownMenuItem(
                    value: 'Credit Card', child: Text('Credit Card')),
              ],
              onChanged: (v) => setState(() => _payment = v ?? 'Cash'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              minLines: 1,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                  onPressed: _confirm,
                  child: const Text('Confirm Reservation')),
            ),
          ]),
        ),
      ),
    );
  }
}

/// ---------------- RESERVATION SUMMARY ----------------
class ReservationSummary extends StatelessWidget {
  final Reservation reservation;
  const ReservationSummary({super.key, required this.reservation});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reservation Summary')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Reservation Confirmed',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text('Service: ${reservation.service}',
              style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 6),
          Text('Date: ${reservation.date.toLocal().toString().split(' ')[0]}',
              style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 6),
          Text('Time: ${reservation.time.format(context)}',
              style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 6),
          Text('Payment: ${reservation.payment}',
              style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 12),
          if (reservation.notes.isNotEmpty) Text('Notes: ${reservation.notes}'),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              // pushReplacement to Home demonstrates different nav behaviour
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()));
            },
            child: const Text('Back to Home'),
          ),
        ]),
      ),
    );
  }
}

/// ---------------- ABOUT / CONTACT ----------------
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
            'Massage Haven — on-demand massage at your home. Our therapists are certified and trained in '
            'Swedish, Shiatsu, Hot Stone and Aromatherapy techniques. Safety and hygiene are our priority.'),
      ),
    );
  }
}

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: const [
          ListTile(
              leading: Icon(Icons.phone, color: Colors.teal),
              title: Text('0999-123-4567')),
          ListTile(
              leading: Icon(Icons.email, color: Colors.teal),
              title: Text('support@massagehaven.com')),
          ListTile(
              leading: Icon(Icons.location_on, color: Colors.teal),
              title: Text('123 Wellness St., Your City')),
        ]),
      ),
    );
  }
}
