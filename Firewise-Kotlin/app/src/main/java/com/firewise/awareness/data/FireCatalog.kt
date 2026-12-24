package com.firewise.awareness.data

import androidx.compose.ui.graphics.Color

val FireRed = Color(0xFFD32F2F)
val DeepRed = Color(0xFFB71C1C)
val SafetyBlue = Color(0xFF1565C0)
val DeepBlue = Color(0xFF0D47A1)
val JetBlack = Color(0xFF0F1115)

data class FireClassInfo(
    val code: String,
    val shortLabel: String,
    val title: String,
    val desc: String,
    val examples: String,
    val recommended: String,
    val warning: String,
    val color: Color
)

data class PassStep(val order: Int, val letter: String, val title: String, val desc: String, val tip: String, val warn: String)
data class QuizQuestion(val category: String, val question: String, val options: List<String>, val correctIndex: Int, val explanation: String)

object FireCatalog {
    val fireClasses = listOf(
        FireClassInfo("A", "A", "Class A — Ordinary Solids", "Everyday things that burn and leave ash.", "Wood, paper, cloth, cardboard, trash", "Water, Foam, or ABC Dry Chemical", "Check no live electrical wires are nearby before using water.", FireRed),
        FireClassInfo("B", "B", "Class B — Flammable Liquids", "Liquids that ignite easily and spread.", "Petrol, diesel, paint, oil, alcohol, kerosene", "Foam, CO₂, or Dry Chemical (ABC/BC)", "DO NOT use Water — it spreads burning fuel.", SafetyBlue),
        FireClassInfo("C", "C", "Class C — Flammable Gases", "Pressurized/leaking gases (ISO/India Class C).", "LPG cylinder, propane, methane, natural gas", "Dry Chemical Powder — shut off gas supply first", "DO NOT use Water or extinguish a leak without shutting off the valve.", DeepBlue),
        FireClassInfo("D", "D", "Class D — Combustible Metals", "Reactive metals that burn extremely hot.", "Magnesium, sodium, lithium, potassium, aluminum dust", "Class D Dry Powder only", "DO NOT use Water, Foam, or CO₂ — can explode.", DeepRed),
        FireClassInfo("E", "Elec", "Electrical Fires (Live Power)", "Energized wires & appliances (US Class C / Class E).", "Plug sockets, panels, laptops, chargers, TVs", "CO₂ or Dry Chemical Powder (cut power if safe)", "DO NOT use Water or Foam — shock hazard.", JetBlack)
    )

    val passSteps = listOf(
        PassStep(0, "P", "Pull the Pin", "Hold upright and pull the safety pin to break the seal.", "Do not squeeze the lever while pulling.", "If damaged or gauge is red, evacuate instead."),
        PassStep(1, "A", "Aim Low at the Base", "Stand 6–8 ft (2–2.5 m) back and aim at the bottom of the fire.", "Target the fuel base, not the top flames.", "Never stand too close — heat/smoke can burn you."),
        PassStep(2, "S", "Squeeze the Handle", "Squeeze slowly and evenly for a steady stream.", "Most home units last only 8–15 seconds.", "Hold the hose firmly against pressure."),
        PassStep(3, "S", "Sweep Side to Side", "Move slowly left and right across the base until out.", "Watch closely for hot embers re-igniting.", "Never turn your back on a fire. Back toward exit & call 112.")
    )

    val defaultLifeSafety = listOf(
        "ex1" to ("Emergency Exits" to "Exit doors unlock easily from inside without a key"),
        "ex2" to ("Emergency Exits" to "Exit signs visible & lit during power cuts"),
        "al1" to ("Fire Alarms" to "Smoke alarms installed in every room/floor"),
        "al2" to ("Fire Alarms" to "Alarm test buttons checked monthly"),
        "ev1" to ("Evacuation Routes" to "At least 2 clear exit paths identified"),
        "ev2" to ("Evacuation Routes" to "Stairwells & hallways free of clutter"),
        "fe1" to ("Extinguisher Access" to "Extinguisher mounted visibly near exits"),
        "fe2" to ("Extinguisher Access" to "Green pressure gauge, seal intact & valid expiry")
    )

    val defaultGoBag = listOf(
        "f1" to ("Food" to "Dry energy bars / biscuits (3-day supply)"),
        "w1" to ("Water" to "Sealed drinking water (min 1L/person/day)"),
        "m1" to ("Medicine" to "Personal medicines (3-day) & burn gel first aid"),
        "l1" to ("Flashlight" to "Bright LED flashlight + spare batteries"),
        "d1" to ("Essential Documents" to "ID copies, insurance & contacts in waterproof pouch")
    )

    val quizQuestions = listOf(
        QuizQuestion("Electrical Safety", "A laptop charger sparks and catches fire. Which extinguisher is safe?", listOf("Water", "CO₂ or Dry Chemical", "Soapy water"), 1, "Never use water on live electrical fires — shock risk."),
        QuizQuestion("P.A.S.S. Method", "What does 'A' stand for in P.A.S.S.?", listOf("Activate sprinkler", "Aim low at the base", "Always use water"), 1, "Aim at the base where the fuel is burning."),
        QuizQuestion("Emergency India", "Which national emergency number should you call in India?", listOf("112", "555", "811"), 0, "Call 112 (or 101 for Fire Service) from safety outside."),
        QuizQuestion("Fire Classes", "Wood, paper, and cloth belong to which class?", listOf("Class A", "Class B", "Class D"), 0, "Class A covers ordinary solid combustibles."),
        QuizQuestion("Kitchen Safety", "A pan of cooking oil catches fire. What should you NEVER do?", listOf("Cover with metal lid", "Turn off burner", "Pour water on it"), 2, "Water causes a violent grease flare-up."),
        QuizQuestion("Evacuation", "What should you use to evacuate a multi-storey building?", listOf("Elevator", "Stairs", "Stay in hallway"), 1, "Always use stairs; never use elevators during a fire.")
    )
}
