class PassengerScreen extends StatefulWidget {
  final String from,to,date,airline,time,bag; final String? returnDate;
  final DateTime travelDate; final int adults,children,infants,total;
  const PassengerScreen({super.key,required this.from,required this.to,required this.date,
    this.returnDate,required this.travelDate,required this.adults,required this.children,
    required this.infants,required this.airline,required this.time,required this.bag,required this.total});
  @override State<PassengerScreen> createState()=>_PassengerState();
}
class _PassengerState extends State<PassengerScreen> {
  final form=GlobalKey<FormState>();
  late List<String> cats;
  late List<Map<String,TextEditingController>> ctrls;
  late List<String> titles,genders,accompanying;
  @override void initState(){super.initState();
    cats=[for(int i=1;i<=widget.adults;i++)'Adult $i',
          for(int i=1;i<=widget.children;i++)'Child $i',
          for(int i=1;i<=widget.infants;i++)'Infant $i'];
    ctrls=cats.map((_)=>{'first':TextEditingController(),'middle':TextEditingController(),
      'last':TextEditingController(),'dob':TextEditingController()}).toList();
    titles=cats.map((_)=>'Mr').toList();
    genders=cats.map((_)=>'Male').toList();
    accompanying=cats.map((_)=>'Adult 1').toList();
  }
  int? ageOnTravel(String s){
    final p=s.trim().split('/'); if(p.length!=3) return null;
    final d=int.tryParse(p[0]),m=int.tryParse(p[1]),y=int.tryParse(p[2]);
    if(d==null||m==null||y==null) return null;
    var age=widget.travelDate.year-y;
    if(widget.travelDate.month<m||(widget.travelDate.month==m&&widget.travelDate.day<d)) age--;
    return age;
  }
  String? dobError(int idx,String? v){
    if(v==null||v.trim().isEmpty) return 'Required, DD/MM/YYYY';
    final age=ageOnTravel(v); if(age==null||age<0) return 'Use DD/MM/YYYY';
    final cat=cats[idx];
    if(cat.startsWith('Adult')&&age<12) return 'Adult must be 12+ on travel date';
    if(cat.startsWith('Child')&&(age<2||age>11)) return 'Child must be 2-11 on travel date';
    if(cat.startsWith('Infant')&&age>=2) return 'Infant must be under 2 on travel date';
    return null;
  }
  Widget field(TextEditingController t,String label,{bool req=true,TextInputType? type,String? Function(String?)? validator})=>Padding(
    padding:const EdgeInsets.only(bottom:12),
    child:TextFormField(controller:t,keyboardType:type,
      decoration:InputDecoration(labelText:label,border:const OutlineInputBorder()),
      validator:validator??((v)=>req&&(v==null||v.trim().isEmpty)?'Required':null)));
  @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Passenger Details')),
    body:Form(key:form,child:ListView(padding:const EdgeInsets.all(20),children:[
      Text('${widget.airline}: ${widget.from} to ${widget.to} on ${widget.date}\n${paxLabel(widget.adults,widget.children,widget.infants)}'),
      const SizedBox(height:8),
      const Text('Enter names exactly as on valid photo ID. For children and infants, bring birth certificate or photo ID.',
        style:TextStyle(fontWeight:FontWeight.bold)),
      const SizedBox(height:16),
      for(int i=0;i<cats.length;i++) Card(margin:const EdgeInsets.only(bottom:16),
        child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(cats[i],style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold,color:green)),
          Text(cats[i].startsWith('Adult')?'12 years and above':cats[i].startsWith('Child')?'2 to 11 years, own seat':'Under 2 years, on adult lap, no seat',
            style:const TextStyle(color:Colors.grey)),
          const SizedBox(height:12),
          if(cats[i].startsWith('Adult')) Padding(padding:const EdgeInsets.only(bottom:12),
            child:DropdownButtonFormField<String>(value:titles[i],
              decoration:const InputDecoration(labelText:'Title',border:OutlineInputBorder()),
              items:['Mr','Mrs','Miss','Ms','Dr'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),
              onChanged:(v)=>setState(()=>titles[i]=v!))),
          field(ctrls[i]['first']!,'First name'),
          field(ctrls[i]['middle']!,'Middle name (optional)',req:false),
          field(ctrls[i]['last']!,'Last name / Surname'),
          field(ctrls[i]['dob']!,'Date of birth DD/MM/YYYY',validator:(v)=>dobError(i,v)),
          DropdownButtonFormField<String>(value:genders[i],
            decoration:const InputDecoration(labelText:'Gender',border:OutlineInputBorder()),
            items:['Male','Female'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),
            onChanged:(v)=>setState(()=>genders[i]=v!)),
          if(cats[i].startsWith('Infant')) Padding(padding:const EdgeInsets.only(top:12),
            child:DropdownButtonFormField<String>(value:accompanying[i],
              decoration:const InputDecoration(labelText:'Accompanying adult (lap)',border:OutlineInputBorder()),
              items:[for(int a=1;a<=widget.adults;a++)'Adult $a'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),
              onChanged:(v)=>setState(()=>accompanying[i]=v!))),
        ]))),
      FilledButton(onPressed:(){
        if(!form.currentState!.validate()) return;
        final lines=[for(int i=0;i<cats.length;i++)
          '${cats[i]}: ${cats[i].startsWith('Adult')?'${titles[i]} ':''}${ctrls[i]['first']!.text.trim()} ${ctrls[i]['middle']!.text.trim()} ${ctrls[i]['last']!.text.trim()}, DOB ${ctrls[i]['dob']!.text.trim()}, ${genders[i]}${cats[i].startsWith('Infant')?', with ${accompanying[i]}':''}'];
        Navigator.push(c,MaterialPageRoute(builder:(_)=>ContactScreen(
          from:widget.from,to:widget.to,date:widget.date,returnDate:widget.returnDate,
          adults:widget.adults,children:widget.children,infants:widget.infants,
          airline:widget.airline,time:widget.time,bag:widget.bag,total:widget.total,
          passengersText:lines.join('\n'))));
      },child:const Padding(padding:EdgeInsets.all(14),child:Text('Continue to Contact Details'))),
    ])));
}
class ContactScreen extends StatefulWidget {
  final String from,to,date,airline,time,bag,passengersText; final String? returnDate;
  final int adults,children,infants,total;
  const ContactScreen({super.key,required this.from,required this.to,required this.date,
    this.returnDate,required this.adults,required this.children,required this.infants,
    required this.airline,required this.time,required this.bag,required this.total,required this.passengersText});
  @override State<ContactScreen> createState()=>_ContactState();
}
class _ContactState extends State<ContactScreen> {
  final form=GlobalKey<FormState>();
  final name=TextEditingController(),phone=TextEditingController(),
        email=TextEditingController(),relation=TextEditingController();
  Widget field(TextEditingController t,String label,{bool req=true,TextInputType? type,String? Function(String?)? validator})=>Padding(
    padding:const EdgeInsets.only(bottom:12),
    child:TextFormField(controller:t,keyboardType:type,
      decoration:InputDecoration(labelText:label,border:const OutlineInputBorder()),
      validator:validator??((v)=>req&&(v==null||v.trim().isEmpty)?'Required':null)));
  @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Contact Person')),
    body:Form(key:form,child:ListView(padding:const EdgeInsets.all(20),children:[
      const Text('Who should we send the ticket and flight updates to?',
        style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
      const SizedBox(height:16),
      field(name,'Contact person full name'),
      field(phone,'Phone / WhatsApp number',type:TextInputType.phone,
        validator:(v)=>(v==null||v.trim().length<10)?'Enter valid phone number':null),
      field(email,'Email address',type:TextInputType.emailAddress,
        validator:(v)=>(v==null||!v.contains('@'))?'Enter valid email':null),
      field(relation,'Relationship to passenger (optional)',req:false),
      FilledButton(onPressed:(){
        if(!form.currentState!.validate()) return;
        Navigator.push(c,MaterialPageRoute(builder:(_)=>ConfirmScreen(
          from:widget.from,to:widget.to,date:widget.date,returnDate:widget.returnDate,
          adults:widget.adults,children:widget.children,infants:widget.infants,
          airline:widget.airline,time:widget.time,bag:widget.bag,total:widget.total,
          passengersText:widget.passengersText,contact:name.text.trim(),
          phone:phone.text.trim(),email:email.text.trim(),relation:relation.text.trim())));
      },child:const Padding(padding:EdgeInsets.all(14),child:Text('Review Booking'))),
    ])));
}
class ConfirmScreen extends StatefulWidget {
  final String from,to,date,airline,time,bag,passengersText,contact,phone,email,relation;
  final String? returnDate; final int adults,children,infants,total;
  const ConfirmScreen({super.key,required this.from,required this.to,required this.date,
    this.returnDate,required this.adults,required this.children,required this.infants,
    required this.airline,required this.time,required this.bag,required this.total,
    required this.passengersText,required this.contact,required this.phone,
    required this.email,required this.relation});
  @override State<ConfirmScreen> createState()=>_ConfirmState();
}
class _ConfirmState extends State<ConfirmScreen> {
  bool agreed=false;
  Widget row(String k,String v)=>Padding(padding:const EdgeInsets.symmetric(vertical:4),
    child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
      SizedBox(width:130,child:Text(k,style:const TextStyle(fontWeight:FontWeight.bold))),
      Expanded(child:Text(v))]));
  @override Widget build(BuildContext c){
    final service=(5000*fareFactor(widget.adults,widget.children,widget.infants)).round();
    return Scaffold(appBar:AppBar(title:const Text('Confirm Booking')),
      body:ListView(padding:const EdgeInsets.all(20),children:[
        const Text('Check everything carefully before payment.',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
        const SizedBox(height:12),
        row('Route','${widget.from} to ${widget.to}'),
        row('Airline','${widget.airline} ${widget.time}'),
        row('Departure',widget.date),
        if(widget.returnDate!=null) row('Return',widget.returnDate!),
        row('Passengers',paxLabel(widget.adults,widget.children,widget.infants)),
        row('Names',widget.passengersText),
        row('Contact',widget.contact),row('Phone',widget.phone),row('Email',widget.email),
        if(widget.relation.isNotEmpty) row('Relationship',widget.relation),
        row('Baggage',widget.bag),
        const Divider(),
        row('Fare + taxes',money(widget.total)),
        row('Service fee',money(service)),
        row('Total to pay',money(widget.total+service)),
        const Text('Adult 100%, Child 75%, Infant 10%, applied to fare and service fee.',
          style:TextStyle(fontSize:12,color:Colors.grey)),
        TextButton(onPressed:()=>Navigator.push(c,MaterialPageRoute(
          builder:(_)=>const InfoScreen(title:'Terms of Booking',body:termsText))),
          child:const Text('Read Terms, refunds and changes')),
        CheckboxListTile(value:agreed,onChanged:(v)=>setState(()=>agreed=v??false),
          title:const Text('I confirm all names, dates of birth, phone, email, date and baggage are correct')),
        FilledButton(onPressed:agreed?()=>Navigator.push(c,MaterialPageRoute(
          builder:(_)=>PaymentScreen(total:widget.total+service,
            summary:'${widget.airline} ${widget.from} to ${widget.to} on ${widget.date}\n${widget.passengersText}'))):null,
          child:const Padding(padding:EdgeInsets.all(14),child:Text('Proceed to Payment'))),
      ]));
  }
}
class PaymentScreen extends StatelessWidget {
  final int total; final String summary;
  const PaymentScreen({super.key,required this.total,required this.summary});
  @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Payment')),
    body:Padding(padding:const EdgeInsets.all(20),child:Column(children:[
      Expanded(child:SingleChildScrollView(child:Text(summary,textAlign:TextAlign.center))),
      Text('Total: ${money(total)}',style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:green)),
      const SizedBox(height:16),
      ...['Pay with Card','Bank Transfer','USSD'].map((m)=>Padding(
        padding:const EdgeInsets.only(bottom:12),
        child:SizedBox(width:double.infinity,child:OutlinedButton(onPressed:(){
          final ref='KOBE${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
          myBookings.add({'ref':ref,'summary':summary,'total':total,'method':m});
          Navigator.pushReplacement(c,MaterialPageRoute(builder:(_)=>SuccessScreen(ref:ref,summary:summary)));
        },child:Padding(padding:const EdgeInsets.all(14),child:Text(m)))))),
      const Text('Test version: Paystack/Flutterwave checkout will be connected here. No real payment is taken in this test build.',textAlign:TextAlign.center),
    ])));
}
class SuccessScreen extends StatelessWidget {
  final String ref,summary;
  const SuccessScreen({super.key,required this.ref,required this.summary});
  @override Widget build(BuildContext c)=>Scaffold(body:SafeArea(child:Padding(
    padding:const EdgeInsets.all(24),
    child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
      const Icon(Icons.check_circle,color:green,size:80),const SizedBox(height:16),
      const Text('Booking Received',style:TextStyle(fontSize:26,fontWeight:FontWeight.bold)),
      Expanded(child:SingleChildScrollView(child:Text('Reference: $ref\n$summary',textAlign:TextAlign.center))),
      const Text('Arrive at the airport 2 hours before departure with valid photo ID. Children and infants: bring birth certificate.',textAlign:TextAlign.center),
      const SizedBox(height:16),
      FilledButton(onPressed:()=>Navigator.popUntil(c,(r)=>r.isFirst),child:const Text('Back to Home')),
    ]))));
}
class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});
  @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('My Bookings')),
    body:myBookings.isEmpty?const Center(child:Text('No bookings yet'))
      :ListView(children:myBookings.map((b)=>ListTile(leading:const Icon(Icons.flight,color:green),
        title:Text(b['ref']),subtitle:Text('${b['summary']}\n${money(b['total'])} - ${b['method']}'),
        isThreeLine:true)).toList()));
}
const privacyText='''
Privacy Policy - Kobe Travels

Kobe Travels collects information needed to book flights: passenger names, dates of birth, gender, contact name, phone, email, route and dates, and booking history. For children and infants, a parent or guardian must provide the details.

We use it to book flights, issue tickets, send confirmations, process payments, and provide support. We share necessary details with the operating airline or ticketing partner and payment providers. We do not sell personal data.

You may request access, correction or deletion of your data by contacting Kobe Travels.
''';
const termsText='''
Terms of Booking - Kobe Travels

1. Passenger names must match valid photo ID. Adult is 12+, Child is 2-11, Infant is under 2 on the travel date. Wrong age category may lead to fare difference or denied boarding.
2. Infants sit on the accompanying adult lap, maximum 1 infant per adult, and do not get a separate seat. Bring birth certificate for children and infants.
3. Fares, taxes, baggage and refund/change rules are set by the airline and fare type. Service fees shown before payment are non-refundable unless Kobe Travels cannot issue the ticket paid for.
4. Refunds and date changes are subject to airline rules and penalties. Promo fares may be non-refundable. No-show passengers may lose ticket value.
5. Arrive 2 hours before departure. Kobe Travels is not responsible for missed flights due to late arrival, wrong terminal, or invalid ID.
6. Excess baggage is paid to the airline. Power banks must be in hand luggage only.
7. Delayed or cancelled flights are governed by the airline and NCAA rules.
8. Kobe Travels is a travel booking service, not an airline.
''';
class InfoScreen extends StatelessWidget {
  final String title,body;
  const InfoScreen({super.key,required this.title,required this.body});
  @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:Text(title)),
    body:SingleChildScrollView(padding:const EdgeInsets.all(16),
      child:SelectableText(body,style:const TextStyle(fontSize:15,height:1.5))));
}
