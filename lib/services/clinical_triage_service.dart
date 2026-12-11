/// Deterministic, zero-hallucination ABCDE red-flag triage engine.
/// Always runs locally in <5ms before any generative AI call so critical
/// emergencies receive immediate, clinically structured guidance even offline.
enum TriageSeverity { critical, urgent, standard }

class TriageResult {
  final TriageSeverity severity;
  final String category;
  final bool isRedFlag;
  final String formattedMarkdown;

  const TriageResult({
    required this.severity,
    required this.category,
    required this.isRedFlag,
    required this.formattedMarkdown,
  });
}

class ClinicalTriageService {
  /// Evaluates a user query for life-threatening red flags and common emergencies.
  TriageResult evaluate(String input) {
    final q = input.toLowerCase().trim();

    if (_matchesAny(q, [
      'not breathing',
      'no breathing',
      'stopped breathing',
      'unconscious',
      'unresponsive',
      'no pulse',
      'cardiac arrest',
      'cpr',
      'collapsed',
      'fainted',
      'හුස්ම',
      'සිහි',
      'மூச்சு இல்லை',
      'மயக்கம்',
    ])) {
      return const TriageResult(
        severity: TriageSeverity.critical,
        category: 'Unconscious / Not Breathing (Airway & Circulation)',
        isRedFlag: true,
        formattedMarkdown: '''🚨 **CRITICAL EMERGENCY — CALL 1990 (AMBULANCE) OR 119 IMMEDIATELY**

**ABCDE Check (Airway & Breathing):**
1. Check if the scene is safe, then tap shoulders and shout to check responsiveness.
2. **Call 1990 / 119** on speakerphone right away (or tell someone nearby to call and bring an AED).
3. Tilt head back gently and lift chin to open the airway. Look/listen for normal breathing for no more than 10 seconds.
4. **If not breathing normally (or only gasping):** Start **Hands-Only CPR**:
   - Place the heel of one hand on the center of the chest, other hand on top.
   - Push hard and fast (**100–120 compressions per minute**, ~5–6 cm deep), letting the chest rise fully between pushes.
5. **If breathing normally:** Place the person in the **recovery position** on their side and monitor breathing until help arrives.

**DO NOT:**
- Do NOT give food, water, or oral medication to an unconscious person.
- Do NOT leave the person alone unless you must step away to call for help.

*Disclaimer: This is emergency first-aid guidance, not a medical diagnosis.*''',
      );
    }

    if (_matchesAny(q, [
      'choking',
      'choke',
      'cant breathe',
      "can't breathe",
      'cannot breathe',
      'stuck in throat',
      'airway blocked',
      'හිරවෙලා',
      'விக்கல்',
    ])) {
      return const TriageResult(
        severity: TriageSeverity.critical,
        category: 'Choking / Airway Obstruction',
        isRedFlag: true,
        formattedMarkdown: '''🚨 **CRITICAL EMERGENCY — AIRWAY OBSTRUCTION**

**Immediate Steps:**
1. Ask *"Are you choking?"* If they can cough forcefully, encourage them to keep coughing.
2. **If they cannot speak, cough, or breathe (Adults/Children >1 yr):**
   - Stand behind/beside them, lean them forward, and give **5 firm back blows** between the shoulder blades with the heel of your hand.
   - If still blocked, give **5 abdominal thrusts** (fist just above the navel, pull inward and upward).
   - Alternate **5 back blows and 5 abdominal thrusts** until the object clears.
3. **Call 1990 / 119 immediately** if the airway does not clear or if the person becomes unconscious (begin CPR if unresponsive).

**DO NOT:**
- Do NOT blindly sweep your fingers into the throat if you cannot see the object.
- Do NOT give water to someone who is choking.

*Disclaimer: This is emergency first-aid guidance, not a medical diagnosis.*''',
      );
    }

    if (_matchesAny(q, [
      'severe bleeding',
      'heavy bleeding',
      'bleeding heavily',
      'wont stop bleeding',
      "won't stop bleeding",
      'spurting',
      'blood loss',
      'deep cut',
      'laceration',
      'amputation',
      'ලේ ගලන',
      'ரத்தப்போக்கு',
    ])) {
      return const TriageResult(
        severity: TriageSeverity.critical,
        category: 'Severe Bleeding (Circulation)',
        isRedFlag: true,
        formattedMarkdown: '''🚨 **CRITICAL EMERGENCY — CALL 1990 / 119 FOR SEVERE BLEEDING**

**Immediate Steps:**
1. Protect yourself if possible (gloves/clean barrier) and **apply firm, direct pressure** over the wound using a clean cloth or sterile dressing.
2. Maintain continuous pressure—do **not** lift the cloth to check if bleeding stopped.
3. If blood soaks through, place **another clean cloth on top** and press harder.
4. Keep the person lying down, calm, and warm to help prevent shock.

**DO NOT:**
- Do NOT remove an embedded object (e.g., glass/knife)—press around the edges instead.
- Do NOT remove the first blood-soaked bandage.

*Disclaimer: This is emergency first-aid guidance, not a medical diagnosis.*''',
      );
    }

    if (_matchesAny(q, [
      'chest pain',
      'heart attack',
      'stroke',
      'face droop',
      'slurred speech',
      'arm weakness',
      'tightness in chest',
      'පපුවේ වේදනා',
      'நெஞ்சு வலி',
    ])) {
      return const TriageResult(
        severity: TriageSeverity.critical,
        category: 'Suspected Cardiac / Stroke Red Flag',
        isRedFlag: true,
        formattedMarkdown: '''🚨 **CRITICAL EMERGENCY — CALL 1990 (AMBULANCE) IMMEDIATELY**

**Immediate Steps:**
1. **Call 1990 / 119 right now**—do not attempt to drive yourself to the hospital.
2. Have the person **sit or rest quietly** in a comfortable, slightly upright position.
3. Loosen tight clothing around the neck and chest.
4. Watch for sudden loss of consciousness or breathing; be ready to start CPR if they become unresponsive and stop breathing normally.

**DO NOT:**
- Do NOT let the person walk, exert themselves, or eat/drink.
- Do NOT give unprescribed medication or guess dosages.

*Disclaimer: This is emergency first-aid guidance, not a medical diagnosis.*''',
      );
    }

    if (_matchesAny(q, [
      'anaphylaxis',
      'allergic reaction',
      'swelling throat',
      'swollen tongue',
      'swollen lips',
      'bee sting breathing',
    ])) {
      return const TriageResult(
        severity: TriageSeverity.critical,
        category: 'Severe Allergic Reaction (Anaphylaxis)',
        isRedFlag: true,
        formattedMarkdown: '''🚨 **CRITICAL EMERGENCY — CALL 1990 / 119 IMMEDIATELY**

**Immediate Steps:**
1. **Call 1990 / 119** right away—airway swelling can worsen rapidly.
2. If the person carries their own prescribed **epinephrine auto-injector (EpiPen)**, help them use it on the outer mid-thigh as directed.
3. Have them lie flat (or sit upright if breathing is easier); do not make them stand or walk.

**DO NOT:**
- Do NOT wait to see if throat swelling improves on its own.
- Do NOT give food or water if swallowing or breathing is difficult.

*Disclaimer: This is emergency first-aid guidance, not a medical diagnosis.*''',
      );
    }

    if (_matchesAny(q, [
      'poison',
      'overdose',
      'swallowed chemical',
      'bleach',
      'pesticide',
      'snake bite',
      'snakebite',
    ])) {
      return const TriageResult(
        severity: TriageSeverity.critical,
        category: 'Poisoning / Envenomation',
        isRedFlag: true,
        formattedMarkdown: '''🚨 **CRITICAL EMERGENCY — CALL 1990 / 119 IMMEDIATELY**

**Immediate Steps:**
1. **Call 1990 / 119** and keep the container/substance name (or photo of snake from a safe distance) to tell medical staff.
2. **For snakebites:** Keep the person completely still, calm, and keep the bitten limb immobilized at or slightly below heart level. Remove rings/watches before swelling starts.
3. **For swallowed poison:** Check airway/breathing and place in recovery position if drowsy.

**DO NOT:**
- Do NOT induce vomiting unless explicitly instructed by a poison control doctor.
- Do NOT cut the wound, suck venom, or apply a tight tourniquet for snakebites.

*Disclaimer: This is emergency first-aid guidance, not a medical diagnosis.*''',
      );
    }

    if (_matchesAny(q, [
      'burn',
      'burned',
      'scald',
      'fire injury',
      'acid burn',
      'electric shock',
      'පිලිස්ස',
      'தீக்காயம்',
    ])) {
      return const TriageResult(
        severity: TriageSeverity.urgent,
        category: 'Burn / Thermal Injury',
        isRedFlag: true,
        formattedMarkdown: '''⚠️ **URGENT FIRST AID — BURNS**

**Immediate Steps:**
1. Ensure the source of heat/electricity is off or safe before touching the person.
2. Cool the burn under **cool (not ice-cold) running water for 20 minutes**.
3. Gently remove jewelry, watches, or loose non-sticking clothing before swelling begins.
4. Cover loosely with clean cling film or a sterile, non-fluffy dressing.
5. **Call 1990 / 119** if the burn is larger than the person's palm, deep/white/charred, electrical/chemical, or on the face, hands, feet, or airway.

**DO NOT:**
- Do NOT apply butter, oil, toothpaste, eggs, or ice.
- Do NOT pop blisters or peel off clothing stuck to the burn.

*Disclaimer: This is emergency first-aid guidance, not a medical diagnosis.*''',
      );
    }

    if (_matchesAny(q, [
      'fracture',
      'broken bone',
      'head injury',
      'neck pain',
      'spinal',
      'spine',
      'hit head',
      'accident',
    ])) {
      return const TriageResult(
        severity: TriageSeverity.urgent,
        category: 'Suspected Trauma / Fracture / Spinal Injury',
        isRedFlag: true,
        formattedMarkdown: '''⚠️ **URGENT FIRST AID — TRAUMA / FRACTURE**

**Immediate Steps:**
1. **Call 1990 / 119** if there was a high-impact fall, vehicle crash, head injury, or suspected neck/back pain.
2. Keep the person **still and warm**; support the injured limb in the position found using padding.
3. Watch for drowsiness, vomiting, confusion, or uneven pupils after a head injury.

**DO NOT:**
- Do NOT move the person if a head, neck, or spinal injury is suspected (unless in immediate danger of fire/traffic).
- Do NOT try to straighten or push a deformed bone back into place.

*Disclaimer: This is emergency first-aid guidance, not a medical diagnosis.*''',
      );
    }

    return const TriageResult(
      severity: TriageSeverity.standard,
      category: 'General First-Aid Inquiry',
      isRedFlag: false,
      formattedMarkdown: '''**ResQ Offline ABCDE Safety Checklist:**
1. **Scene Safety:** Ensure you and the person are safe from traffic, fire, or electricity.
2. **A — Airway & B — Breathing:** Check if they are conscious and breathing normally.
3. **C — Circulation:** Apply firm direct pressure to any bleeding.
4. **Escalate Early:** If symptoms worsen, breathing becomes difficult, or pain is severe, call **1990 (Ambulance)** or **119 (Police)** immediately.

*Disclaimer: This is general first-aid guidance, not a medical diagnosis.*''',
    );
  }

  bool _matchesAny(String text, List<String> keywords) {
    for (final kw in keywords) {
      if (text.contains(kw)) return true;
    }
    return false;
  }
}
