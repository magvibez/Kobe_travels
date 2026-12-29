import 'package:flutter/material.dart';

void main() => runApp(const KobeApp());

const green = Color(0xFF0B6B3A);
const cities = ['Lagos','Abuja','Port Harcourt','Benin','Asaba','Enugu','Owerri','Uyo','Kano','Ibadan'];
const airlines = [
  {'name':'Air Peace','time':'07:00 - 08:15','price':95000,'bag':'20kg checked + 7kg hand'},
  {'name':'Ibom Air','time':'09:30 - 10:45','price':102000,'bag':'20kg checked + 7kg hand'},
  {'name':'United Nigeria','time':'13:00 - 14:10','price':88000,'bag':'15kg checked + 7kg hand'},
  {'name':'Aero Contractors','time':'16:20 - 17:35','price':91000,'bag':'20kg checked + 7kg hand'},
];
String money(int v) => 'NGN ${v.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
List<Map<String,dynamic>> myBookings = [];

class KobeApp extends StatelessWidget {
  const KobeApp({super.key});
  @override Widget build(BuildContext c) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Kobe Travels',
    theme: ThemeData(colorSchemeSeed: green, useMaterial3: true),
    home: const WelcomeScreen(),
  );
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override Widget build(BuildContext c) => Scaffold(body: SafeArea(child: Padding(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const CircleAvatar(radius: 44, backgroundColor: green,
        child: Text('K', style: TextStyle(fontSize: 44, color: Colors.white, fontWeight: FontWeight.bold))),
      const SizedBox(height: 16),
      const Text('Kobe Travels', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: green)),
      const Text('Book local Nigerian flights, no stress.', textAlign: TextAlign.center),
      const SizedBox(height: 32),
      SizedBox(width: double.infinity, child: FilledButton(
        onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => const SearchScreen(guest: true))),
        child: const Padding(padding: EdgeInsets.all(14), child: Text('Continue as Guest')))),
      const SizedBox(height: 12),
      SizedBox(width: double.infinity, child: OutlinedButton(
        onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => const LoginScreen())),
        child: const Padding(padding: EdgeInsets.all(14), child: Text('Login with Phone Number')))),
      const SizedBox(height: 24),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        TextButton(onPressed: () => Navigator.push(c, MaterialPageRoute(
          builder: (_) => const InfoScreen(title: 'Privacy Policy', body: privacyText))),
          child: const Text('Privacy Policy')),
        const Text('|'),
        TextButton(onPressed: () => Navigator.push(c, MaterialPageRoute(
          builder: (_) => const InfoScreen(title: 'Terms of Booking', body: termsText))),
          child: const Text('Terms')),
      ]),
    ]),
  )));
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginState();
}
class _LoginState extends State<LoginScreen> {
  final phone = TextEditingController();
  @override Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Login')),
    body: Padding(padding: const EdgeInsets.all(20), child: Column(children: [
      TextField(controller: phone, keyboardType: TextInputType.phone,
        decoration: const InputDecoration(labelText: 'Phone number', hintText: '0803 000 0000', border: OutlineInputBorder())),
      const SizedBox(height: 16),
      SizedBox(width: double.infinity, child: FilledButton(
        onPressed: () {
          if (phone.text.trim().length < 10) {
            ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('Enter a valid phone number')));
            return;
          }
          Navigator.pushReplacement(c, MaterialPageRoute(builder: (_) => const SearchScreen(guest: false)));
        },
        child: const Padding(padding: EdgeInsets.all(14), child: Text('Send OTP / Continue')))),
      const SizedBox(height: 12),
      const Text('Test version: OTP login with Firebase will be activated in the next update.',
        textAlign: TextAlign.center),
    ])),
  );
}

class SearchScreen extends StatefulWidget {
  final bool guest;
  const SearchScreen({super.key, required this.guest});
  @override State<SearchScreen> createState() => _SearchState();
}
class _SearchState extends State<SearchScreen> {
  String from = 'Benin', to = 'Lagos';
  bool roundTrip = false;
  int passengers = 1;
  DateTime date = DateTime.now().add(const Duration(days: 7));
  DateTime returnDate = DateTime.now().add(const Duration(days: 14));

  Future<void> pickDate(bool isReturn) async {
    final d = await showDatePicker(context: context,
      initialDate: isReturn ? returnDate : date,
      firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
    if (d != null) setState(() => isReturn ? returnDate = d : date = d);
  }
  String fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';

  @override Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: Text(widget.guest ? 'Kobe Travels - Guest' : 'Kobe Travels'), actions: [
      IconButton(icon: const Icon(Icons.receipt_long), tooltip: 'My Bookings',
        onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => const BookingsScreen()))),
    ]),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Where are you flying?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      SegmentedButton<bool>(
        segments: const [ButtonSegment(value: false, label: Text('One-way')),
                         ButtonSegment(value: true, label: Text('Round-trip'))],
        selected: {roundTrip},
        onSelectionChanged: (s) => setState(() => roundTrip = s.first)),
      const SizedBox(height: 16),
      DropdownButtonFormField<String>(value: from, decoration: const InputDecoration(labelText: 'From', border: OutlineInputBorder()),
        items: cities.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (v) => setState(() => from = v!)),
      const SizedBox(height: 12),
      IconButton(onPressed: () => setState(() { final t = from; from = to; to = t; }),
        icon: const Icon(Icons.swap_vert, color: green)),
      DropdownButtonFormField<String>(value: to, decoration: const InputDecoration(labelText: 'To', border: OutlineInputBorder()),
        items: cities.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (v) => setState(() => to = v!)),
      const SizedBox(height: 12),
      ListTile(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: const BorderSide(color: Colors.grey)),
        leading: const Icon(Icons.calendar_month), title: Text('Departure: ${fmt(date)}'),
        onTap: () => pickDate(false)),
      if (roundTrip) ...[
        const SizedBox(height: 12),
        ListTile(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: const BorderSide(color: Colors.grey)),
          leading: const Icon(Icons.calendar_month), title: Text('Return: ${fmt(returnDate)}'),
          onTap: () => pickDate(true)),
      ],
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Passengers', style: TextStyle(fontSize: 16)),
        Row(children: [
          IconButton(onPressed: () => setState(() { if (passengers > 1) passengers--; }), icon: const Icon(Icons.remove_circle_outline)),
          Text('$passengers', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          IconButton(onPressed: () => setState(() { if (passengers < 9) passengers++; }), icon: const Icon(Icons.add_circle_outline)),
        ]),
      ]),
      const SizedBox(height: 20),
      FilledButton(onPressed: () {
        if (from == to) {
          ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('Departure and destination cannot be the same')));
          return;
        }
        Navigator.push(c, MaterialPageRoute(builder: (_) => ResultsScreen(
          from: from, to: to, date: fmt(date), returnDate: roundTrip ? fmt(returnDate) : null, passengers: passengers)));
      }, child: const Padding(padding: EdgeInsets.all(14), child: Text('Search Flights'))),
    ]),
  );
}

class ResultsScreen extends StatelessWidget {
  final String from, to, date; final String? returnDate; final int passengers;
  const ResultsScreen({super.key, required this.from, required this.to, required this.date, this.returnDate, required this.passengers});
  @override Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: Text('$from to $to')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Text('Departure: $date${returnDate != null ? '  Return: $returnDate' : ''}  Passengers: $passengers'),
      const SizedBox(height: 12),
      ...airlines.map((a) {
        final total = (a['price'] as int) * passengers * (returnDate != null ? 2 : 1);
        return Card(child: ListTile(
          leading: const Icon(Icons.flight, color: green),
          title: Text('${a['name']}  ${a['time']}', style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('$from to $to\nBaggage: ${a['bag']}\nFinal price: ${money(total)}'),
          isThreeLine: true,
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => PassengerScreen(
            from: from, to: to, date: date, returnDate: returnDate, passengers: passengers,
            airline: a['name'] as String, time: a['time'] as String, bag: a['bag'] as String, total: total))),
        ));
      }),
      const Text('Prices shown are test prices until live airline API is connected. Final price is confirmed before payment.'),
    ]),
  );
}

class PassengerScreen extends StatefulWidget {
  final String from, to, date, airline, time, bag; final String? returnDate;
  final int passengers, total;
  const PassengerScreen({super.key, required this.from, required this.to, required this.date, this.returnDate,
    required this.passengers, required this.airline, required this.time, required this.bag, required this.total});
  @override State<PassengerScreen> createState() => _PassengerState();
}
class _PassengerState extends State<PassengerScreen> {
  final form = GlobalKey<FormState>();
  final first = TextEditingController(), last = TextEditingController(), middle = TextEditingController();
  final dob = TextEditingController(), phone = TextEditingController(), contact = TextEditingController(), email = TextEditingController();
  Widget field(TextEditingController t, String label, {bool required = true, TextInputType? type}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(controller: t, keyboardType: type,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      validator: (v) => required && (v == null || v.trim().isEmpty) ? 'Required' : null));
  @override Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Passenger Details')),
    body: Form(key: form, child: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Enter names exactly as on valid photo ID.', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      field(first, 'First name'), field(last, 'Last name'), field(middle, 'Middle name (optional)', required: false),
      field(dob, 'Date of birth DD/MM/YYYY'), field(phone, 'Principal passenger phone', type: TextInputType.phone),
      field(contact, 'Contact person name'), field(email, 'Contact email', type: TextInputType.emailAddress),
      FilledButton(onPressed: () {
        if (!form.currentState!.validate()) return;
        Navigator.push(c, MaterialPageRoute(builder: (_) => ConfirmScreen(
          from: widget.from, to: widget.to, date: widget.date, returnDate: widget.returnDate,
          passengers: widget.passengers, airline: widget.airline, time: widget.time, bag: widget.bag, total: widget.total,
          name: '${first.text.trim()} ${middle.text.trim()} ${last.text.trim()}',
          dob: dob.text.trim(), phone: phone.text.trim(), contact: contact.text.trim(), email: email.text.trim())));
      }, child: const Padding(padding: EdgeInsets.all(14), child: Text('Review Booking'))),
    ])),
  );
}

class ConfirmScreen extends StatefulWidget {
  final String from, to, date, airline, time, bag, name, dob, phone, contact, email;
  final String? returnDate; final int passengers, total;
  const ConfirmScreen({super.key, required this.from, required this.to, required this.date, this.returnDate,
    required this.passengers, required this.airline, required this.time, required this.bag, required this.total,
    required this.name, required this.dob, required this.phone, required this.contact, required this.email});
  @override State<ConfirmScreen> createState() => _ConfirmState();
}
class _ConfirmState extends State<ConfirmScreen> {
  bool agreed = false;
  Widget row(String k, String v) => Padding(padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 130, child: Text(k, style: const TextStyle(fontWeight: FontWeight.bold))),
      Expanded(child: Text(v))]));
  @override Widget build(BuildContext c) {
    final service = 5000 * widget.passengers;
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Booking')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Check everything carefully before payment.', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        row('Route', '${widget.from} to ${widget.to}'), row('Airline', '${widget.airline} ${widget.time}'),
        row('Departure', widget.date), if (widget.returnDate != null) row('Return', widget.returnDate!),
        row('Passengers', '${widget.passengers}'), row('Passenger', widget.name), row('Date of birth', widget.dob),
        row('Phone', widget.phone), row('Contact', widget.contact), row('Email', widget.email),
        row('Baggage', widget.bag),
        const Divider(),
        row('Fare + taxes', money(widget.total)), row('Service fee', money(service)),
        row('Total to pay', money(widget.total + service)),
        TextButton(onPressed: () => Navigator.push(c, MaterialPageRoute(
          builder: (_) => const InfoScreen(title: 'Terms of Booking', body: termsText))),
          child: const Text('Read Terms, refunds and changes')),
        CheckboxListTile(value: agreed, onChanged: (v) => setState(() => agreed = v ?? false),
          title: const Text('I confirm names, phone, email, date and baggage are correct')),
        FilledButton(onPressed: agreed ? () => Navigator.push(c, MaterialPageRoute(
          builder: (_) => PaymentScreen(total: widget.total + service,
            summary: '${widget.airline} ${widget.from} to ${widget.to} on ${widget.date} for ${widget.name}'))) : null,
          child: const Padding(padding: EdgeInsets.all(14), child: Text('Proceed to Payment'))),
      ]),
    );
  }
}

class PaymentScreen extends StatelessWidget {
  final int total; final String summary;
  const PaymentScreen({super.key, required this.total, required this.summary});
  @override Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Payment')),
    body: Padding(padding: const EdgeInsets.all(20), child: Column(children: [
      Text(summary, textAlign: TextAlign.center),
      const SizedBox(height: 12),
      Text('Total: ${money(total)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: green)),
      const SizedBox(height: 24),
      ...['Pay with Card', 'Bank Transfer', 'USSD'].map((m) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: SizedBox(width: double.infinity, child: OutlinedButton(
          onPressed: () {
            final ref = 'KOBE${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
            myBookings.add({'ref': ref, 'summary': summary, 'total': total, 'method': m});
            Navigator.pushReplacement(c, MaterialPageRoute(builder: (_) => SuccessScreen(ref: ref, summary: summary)));
          },
          child: Padding(padding: const EdgeInsets.all(14), child: Text(m)))))),
      const Text('Test version: Paystack/Flutterwave checkout will be connected here. No real payment is taken in this test build.',
        textAlign: TextAlign.center),
    ])),
  );
}

class SuccessScreen extends StatelessWidget {
  final String ref, summary;
  const SuccessScreen({super.key, required this.ref, required this.summary});
  @override Widget build(BuildContext c) => Scaffold(body: SafeArea(child: Padding(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.check_circle, color: green, size: 80),
      const SizedBox(height: 16),
      const Text('Booking Received', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      Text('Reference: $ref\n$summary', textAlign: TextAlign.center),
      const SizedBox(height: 12),
      const Text('Arrive at the airport 2 hours before departure with valid photo ID.', textAlign: TextAlign.center),
      const SizedBox(height: 24),
      FilledButton(onPressed: () => Navigator.popUntil(c, (r) => r.isFirst),
        child: const Text('Back to Home')),
    ]),
  )));
}

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});
  @override Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('My Bookings')),
    body: myBookings.isEmpty
      ? const Center(child: Text('No bookings yet'))
      : ListView(children: myBookings.map((b) => ListTile(
          leading: const Icon(Icons.flight, color: green),
          title: Text(b['ref']), subtitle: Text('${b['summary']}\n${money(b['total'])} - ${b['method']}'),
          isThreeLine: true)).toList()),
  );
}

const privacyText = '''
Privacy Policy - Kobe Travels

Kobe Travels collects information needed to book flights: passenger name, date of birth, phone number, contact name and email, travel route and dates, and booking history.

We use it to book flights, issue tickets, send confirmations by email and WhatsApp, process payments, and provide support. We share necessary details with the operating airline or ticketing partner and payment providers. We do not sell personal data.

You may request access, correction or deletion of your data by contacting Kobe Travels.
''';

const termsText = '''
Terms of Booking - Kobe Travels

1. Passenger names must match valid photo ID. Incorrect names may lead to denied boarding and may not be changeable after ticketing.
2. Fares, taxes, baggage and refund/change rules are set by the airline and fare type. Service fees shown before payment are non-refundable unless Kobe Travels cannot issue the ticket paid for.
3. Refunds and date changes are subject to airline rules and penalties. Promo fares may be non-refundable.
4. No-show passengers may lose the value of their ticket.
5. Arrive 2 hours before departure. Kobe Travels is not responsible for missed flights due to late arrival, wrong terminal, or invalid ID.
6. Excess baggage is paid to the airline. Power banks must be in hand luggage only.
7. Delayed or cancelled flights are governed by the airline and NCAA rules. Kobe Travels will assist customers to contact the airline.
8. Kobe Travels is a travel booking service, not an airline.
''';

class InfoScreen extends StatelessWidget {
  final String title, body;
  const InfoScreen({super.key, required this.title, required this.body});
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Text(body),
      ),
    );
  }
}
