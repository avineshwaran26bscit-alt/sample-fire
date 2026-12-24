import '../models/checklist_and_quiz_models.dart';

class ChecklistData {
  const ChecklistData._();

  static const List<String> lifeSafetyCategories = [
    'Emergency Exits',
    'Fire Alarms',
    'Evacuation Routes',
    'Extinguisher Access',
  ];

  static const List<String> goBagCategories = [
    'Food',
    'Water',
    'Medicine',
    'Flashlight',
    'Essential Documents',
  ];

  static const List<ChecklistEntry> defaultLifeSafety = [
    ChecklistEntry(id: 'ex1', category: 'Emergency Exits', text: 'All exit doors unlock easily from inside without a key', done: true),
    ChecklistEntry(id: 'ex2', category: 'Emergency Exits', text: 'Exit signs are clearly visible and lit during power cuts'),
    ChecklistEntry(id: 'ex3', category: 'Emergency Exits', text: 'Exit doorways are completely free of boxes or locks', done: true),
    ChecklistEntry(id: 'al1', category: 'Fire Alarms', text: 'Smoke alarms installed in every room/floor & corridor', done: true),
    ChecklistEntry(id: 'al2', category: 'Fire Alarms', text: 'Alarm test buttons checked monthly (loud & clear)'),
    ChecklistEntry(id: 'al3', category: 'Fire Alarms', text: 'Manual call points / pull stations unobstructed & labeled'),
    ChecklistEntry(id: 'ev1', category: 'Evacuation Routes', text: 'At least 2 clear exit paths identified from every area', done: true),
    ChecklistEntry(id: 'ev2', category: 'Evacuation Routes', text: 'Stairwells & hallways clear (no storage, bikes, or clutter)'),
    ChecklistEntry(id: 'ev3', category: 'Evacuation Routes', text: 'Outdoor family/team meeting point agreed & posted'),
    ChecklistEntry(id: 'fe1', category: 'Extinguisher Access', text: 'Extinguisher mounted visibly near exits & high-risk zones', done: true),
    ChecklistEntry(id: 'fe2', category: 'Extinguisher Access', text: 'Unblocked clearance maintained (nothing stacked in front)'),
    ChecklistEntry(id: 'fe3', category: 'Extinguisher Access', text: 'Pressure gauge in green zone, seal intact & expiry valid'),
  ];

  static const List<ChecklistEntry> defaultGoBag = [
    ChecklistEntry(id: 'f1', category: 'Food', text: 'Dry energy bars / biscuits (3-day supply)'),
    ChecklistEntry(id: 'f2', category: 'Food', text: 'Canned / ready-to-eat meals + manual opener'),
    ChecklistEntry(id: 'w1', category: 'Water', text: 'Sealed drinking water bottles (min 1L/person/day)', done: true),
    ChecklistEntry(id: 'w2', category: 'Water', text: 'ORS packets or water purification tablets'),
    ChecklistEntry(id: 'm1', category: 'Medicine', text: 'Personal prescription medicines (3-day supply)'),
    ChecklistEntry(id: 'm2', category: 'Medicine', text: 'Burn gel, sterile gauze, bandages & antiseptic'),
    ChecklistEntry(id: 'l1', category: 'Flashlight', text: 'Bright LED flashlight / headlamp', done: true),
    ChecklistEntry(id: 'l2', category: 'Flashlight', text: 'Spare batteries (check every 6 months)'),
    ChecklistEntry(id: 'd1', category: 'Essential Documents', text: 'ID copies (passport / Aadhaar / license) in waterproof pouch', done: true),
    ChecklistEntry(id: 'd2', category: 'Essential Documents', text: 'Insurance, prescriptions & printed emergency contacts'),
  ];
}
