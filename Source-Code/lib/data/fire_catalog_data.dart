import '../models/fire_models.dart';
import '../theme/app_colors.dart';

class FireCatalogData {
  const FireCatalogData._();

  static const List<FireClassInfo> fireClasses = [
    FireClassInfo(
      code: 'A',
      shortLabel: 'A',
      title: 'Class A — Ordinary Solids',
      description: 'Everyday things that burn and leave ash behind.',
      examples: 'Wood, paper, cloth, cardboard, furniture, trash',
      recommended: 'Water, Foam, or ABC Dry Chemical',
      warning: 'Check that no live electrical wires are nearby before using water.',
      color: AppColors.fireRed,
    ),
    FireClassInfo(
      code: 'B',
      shortLabel: 'B',
      title: 'Class B — Flammable Liquids',
      description: 'Liquids that catch fire easily and spread across surfaces.',
      examples: 'Petrol, diesel, paint, oil, alcohol, kerosene',
      recommended: 'Foam, CO₂, or Dry Chemical (ABC/BC)',
      warning: 'DO NOT use Water — it floats and spreads burning fuel.',
      color: AppColors.safetyBlue,
    ),
    FireClassInfo(
      code: 'C',
      shortLabel: 'C',
      title: 'Class C — Flammable Gases',
      description: 'Pressurized or leaking gases that ignite quickly (ISO/India Class C).',
      examples: 'LPG cylinder, propane, methane, natural gas, butane',
      recommended: 'Dry Chemical Powder (ABC/BC) — shut off gas supply first',
      warning: 'DO NOT use Water — never put out a leak without shutting off the valve.',
      color: AppColors.deepBlue,
    ),
    FireClassInfo(
      code: 'D',
      shortLabel: 'D',
      title: 'Class D — Combustible Metals',
      description: 'Special reactive metals that burn extremely hot.',
      examples: 'Magnesium, sodium, lithium, potassium, aluminum dust',
      recommended: 'Class D Dry Powder only (special metal agent / dry sand)',
      warning: 'DO NOT use Water, Foam, or CO₂ — can explode or react violently.',
      color: AppColors.deepRed,
    ),
    FireClassInfo(
      code: 'E',
      shortLabel: 'Elec',
      title: 'Electrical Fires (Live Power)',
      description: 'Fires involving live wires or plugged-in devices (US Class C / Class E).',
      examples: 'Plug sockets, switchboards, laptops, chargers, TVs',
      recommended: 'CO₂ or Dry Chemical Powder (switch off power first if safe)',
      warning: 'DO NOT use Water or Foam — severe electric shock risk.',
      color: AppColors.jetBlack,
    ),
  ];

  static const List<ExtinguisherAgent> agents = [
    ExtinguisherAgent(
      name: 'Water',
      classes: 'Class A only',
      accentColor: AppColors.jetBlack,
    ),
    ExtinguisherAgent(
      name: 'CO₂ (Carbon Dioxide)',
      classes: 'Class B & Electrical',
      accentColor: AppColors.safetyBlue,
    ),
    ExtinguisherAgent(
      name: 'ABC Dry Chemical',
      classes: 'Class A, B, C & Electrical',
      accentColor: AppColors.fireRed,
    ),
    ExtinguisherAgent(
      name: 'Class D Metal Powder',
      classes: 'Class D (Combustible Metals)',
      accentColor: AppColors.deepRed,
    ),
    ExtinguisherAgent(
      name: 'Wet Chemical',
      classes: 'Cooking Oils (Class K / F)',
      accentColor: AppColors.deepBlue,
    ),
  ];

  static const List<PassStepInfo> passSteps = [
    PassStepInfo(
      order: 0,
      letter: 'P',
      title: 'Pull the Pin',
      description: 'Hold the extinguisher upright and pull out the safety pin to break the tamper seal.',
      tip: 'Do not squeeze the lever while pulling the pin.',
      warning: 'If the pin is bent or the gauge is in the red zone, do not rely on it — evacuate.',
    ),
    PassStepInfo(
      order: 1,
      letter: 'A',
      title: 'Aim Low at the Base',
      description: 'Stand 6–8 ft (2–2.5 m) back and point the nozzle at the bottom of the fire.',
      tip: 'Target the fuel at the base — aiming at top flames wastes extinguishing agent.',
      warning: 'Never stand too close — sudden heat, smoke, or splashing fuel can burn you.',
    ),
    PassStepInfo(
      order: 2,
      letter: 'S',
      title: 'Squeeze the Handle',
      description: 'Squeeze the lever slowly and evenly to discharge a steady stream.',
      tip: 'Most home extinguishers last only 8–15 seconds, so stay controlled.',
      warning: 'Hold the hose/nozzle firmly so pressure does not whip it out of your grip.',
    ),
    PassStepInfo(
      order: 3,
      letter: 'S',
      title: 'Sweep Side to Side',
      description: 'Move the nozzle slowly left and right across the base until the fire is out.',
      tip: 'Watch closely after flames stop — hot embers can flare back up.',
      warning: 'Never turn your back on a fire. Slowly back away toward your exit and call 112.',
    ),
  ];

  static const List<SafetyReminder> defaultReminders = [
    SafetyReminder(
      id: 'r1',
      level: 'HIGH',
      title: 'Check extinguisher pressure gauge',
      note: 'Confirm the needle sits in the green zone and the seal is intact.',
      color: AppColors.fireRed,
    ),
    SafetyReminder(
      id: 'r2',
      level: 'HIGH',
      title: 'Test smoke alarms this month',
      note: 'Press the test button on every floor and replace weak batteries.',
      color: AppColors.fireRed,
    ),
    SafetyReminder(
      id: 'r3',
      level: 'INFO',
      title: 'No water on electrical or oil fires',
      note: 'Use CO₂/Dry Chemical (Electrical) or Wet Chemical (Class K/F).',
      color: AppColors.safetyBlue,
      done: true,
    ),
    SafetyReminder(
      id: 'r4',
      level: 'CHECK',
      title: 'Keep 2 exit paths unobstructed',
      note: 'Verify doors, hallways, and your outdoor meeting point.',
      color: AppColors.jetBlack,
    ),
  ];
}
