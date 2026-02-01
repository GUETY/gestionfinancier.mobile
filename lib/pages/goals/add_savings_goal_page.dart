import 'package:flutter/material.dart';

class AddSavingsGoalPage extends StatefulWidget {
  const AddSavingsGoalPage({Key? key}) : super(key: key);

  @override
  State<AddSavingsGoalPage> createState() => _AddSavingsGoalPageState();
}

class _AddSavingsGoalPageState extends State<AddSavingsGoalPage> {
  bool isPriority = false;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: const Color(0xFF101622),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Nouvel Objectif',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    const Text('Image de couverture', style: TextStyle(color: Color(0xFF90a4cb), fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {},
                      child: Container(
                        width: double.infinity,
                        height: 160,
                        decoration: BoxDecoration(
                          color: const Color(0xFF182234),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white10, width: 2, style: BorderStyle.solid),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0d59f2).withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.add_photo_alternate, color: Color(0xFF0d59f2), size: 32),
                            ),
                            const SizedBox(height: 8),
                            const Text('Importer ou choisir une image', style: TextStyle(color: Color(0xFF90a4cb), fontSize: 15)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Nom de l'objectif
                    const Text("Nom de l'objectif", style: TextStyle(color: Color(0xFF90a4cb), fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF182234),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: TextField(
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                        decoration: InputDecoration(
                          hintText: 'ex: Maison, Voyage, Mariage...',
                          hintStyle: const TextStyle(color: Color(0xFF64748b)),
                          border: InputBorder.none,
                          prefixIcon: const Icon(Icons.label, color: Color(0xFF64748b)),
                          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 0),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Montant cible
                    const Text('Montant cible (€)', style: TextStyle(color: Color(0xFF90a4cb), fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF182234),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 8),
                          const Icon(Icons.payments, color: Color(0xFF64748b)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              keyboardType: TextInputType.numberWithOptions(decimal: true),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                              decoration: const InputDecoration(
                                hintText: '0.00',
                                hintStyle: TextStyle(color: Color(0xFF64748b)),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          const Text('€', style: TextStyle(color: Color(0xFF64748b), fontWeight: FontWeight.bold)),
                          const SizedBox(width: 12),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Date cible
                    const Text('Date cible', style: TextStyle(color: Color(0xFF90a4cb), fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF182234),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 8),
                          const Icon(Icons.calendar_month, color: Color(0xFF64748b)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                              decoration: const InputDecoration(
                                hintText: 'mm/dd/yyyy',
                                hintStyle: TextStyle(color: Color(0xFF64748b)),
                                border: InputBorder.none,
                              ),
                              readOnly: true,
                              onTap: () async {
                                DateTime? picked = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2100),
                                  builder: (context, child) {
                                    return Theme(
                                      data: ThemeData.dark(),
                                      child: child!,
                                    );
                                  },
                                );
                                // TODO: gérer la date sélectionnée
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Objectif prioritaire
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF182234),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.star, color: Colors.orange, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text('Objectif prioritaire', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                                  Text('PLACER EN HAUT DE LA LISTE', style: TextStyle(color: Color(0xFF64748b), fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1)),
                                ],
                              ),
                            ],
                          ),
                          Switch(
                            value: isPriority,
                            onChanged: (val) => setState(() => isPriority = val),
                            activeColor: const Color(0xFF0d59f2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            // Bouton principal en bas
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0d59f2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  elevation: 8,
                  shadowColor: const Color(0xFF0d59f2).withOpacity(0.3),
                ),
                onPressed: () {},
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text("Créer l'Objectif", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Colors.white)),
                    SizedBox(width: 8),
                    Icon(Icons.check_circle, color: Colors.white),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
