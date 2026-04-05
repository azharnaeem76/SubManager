import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/subscription.dart';

class AddSubscriptionScreen extends StatefulWidget {
  final void Function(Subscription) onAdd;

  const AddSubscriptionScreen({super.key, required this.onAdd});

  @override
  State<AddSubscriptionScreen> createState() => _AddSubscriptionScreenState();
}

class _AddSubscriptionScreenState extends State<AddSubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  BillingCycle _cycle = BillingCycle.monthly;
  SubCategory _category = SubCategory.other;
  DateTime _startDate = DateTime.now();
  DateTime? _trialEnd;
  Color _color = const Color(0xFF00BCD4);
  String _iconLetter = '?';

  static const _colorOptions = [
    Color(0xFFE50914),
    Color(0xFF1DB954),
    Color(0xFF007AFF),
    Color(0xFF10A37F),
    Color(0xFFFF6B35),
    Color(0xFF9C27B0),
    Color(0xFF00BCD4),
    Color(0xFFFFA726),
    Color(0xFFFF5252),
    Color(0xFF333333),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF12121C),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Add Subscription'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Name
            _label('Name'),
            _textField(
              controller: _nameCtrl,
              hint: 'e.g. Spotify',
              onChanged: (v) {
                if (v.isNotEmpty) {
                  setState(() => _iconLetter = v[0].toUpperCase());
                }
              },
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // Price
            _label('Price'),
            _textField(
              controller: _priceCtrl,
              hint: '9.99',
              keyboard: TextInputType.number,
              prefix: '\$ ',
              validator: (v) {
                if (v == null || v.isEmpty) return 'Required';
                if (double.tryParse(v) == null) return 'Enter a valid number';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Billing cycle
            _label('Billing Cycle'),
            _chipRow(
              BillingCycle.values,
              _cycle,
              (v) => setState(() => _cycle = v),
              (v) => v.label,
            ),
            const SizedBox(height: 16),

            // Category
            _label('Category'),
            _chipRow(
              SubCategory.values,
              _category,
              (v) => setState(() => _category = v),
              (v) => v.label,
            ),
            const SizedBox(height: 16),

            // Start date
            _label('Start Date'),
            _datePicker(_startDate, (d) => setState(() => _startDate = d)),
            const SizedBox(height: 16),

            // Trial end (optional)
            _label('Trial End Date (optional)'),
            _trialEnd == null
                ? TextButton.icon(
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Set trial end'),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().add(const Duration(days: 7)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) setState(() => _trialEnd = picked);
                    },
                  )
                : Row(
                    children: [
                      Expanded(
                        child: _datePicker(_trialEnd!, (d) => setState(() => _trialEnd = d)),
                      ),
                      IconButton(
                        icon: Icon(Icons.clear, color: Colors.white.withAlpha(100), size: 18),
                        onPressed: () => setState(() => _trialEnd = null),
                      ),
                    ],
                  ),
            const SizedBox(height: 16),

            // Color picker
            _label('Color'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _colorOptions.map((c) {
                final selected = c.toARGB32() == _color.toARGB32();
                return GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: selected
                          ? Border.all(color: Colors.white, width: 2.5)
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Icon preview
            _label('Icon Preview'),
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: _color.withAlpha(40),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      _iconLetter,
                      style: TextStyle(
                        color: _color,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'First letter of name',
                  style: TextStyle(color: Colors.white.withAlpha(80), fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Notes
            _label('Notes (optional)'),
            _textField(
              controller: _notesCtrl,
              hint: 'Any details...',
              maxLines: 3,
            ),
            const SizedBox(height: 28),

            // Submit
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BCD4),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Add Subscription',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white.withAlpha(160),
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    String hint = '',
    TextInputType keyboard = TextInputType.text,
    String? prefix,
    int maxLines = 1,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      maxLines: maxLines,
      onChanged: onChanged,
      validator: validator,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withAlpha(50)),
        prefixText: prefix,
        prefixStyle: const TextStyle(color: Colors.white, fontSize: 15),
        filled: true,
        fillColor: const Color(0xFF1E1E2C),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }

  Widget _chipRow<T>(
    List<T> values,
    T selected,
    void Function(T) onSelect,
    String Function(T) label,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: values.map((v) {
        final active = v == selected;
        return GestureDetector(
          onTap: () => onSelect(v),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: active ? const Color(0xFF00BCD4).withAlpha(30) : const Color(0xFF1E1E2C),
              borderRadius: BorderRadius.circular(8),
              border: active
                  ? Border.all(color: const Color(0xFF00BCD4).withAlpha(120))
                  : null,
            ),
            child: Text(
              label(v),
              style: TextStyle(
                color: active ? const Color(0xFF00E5FF) : Colors.white.withAlpha(120),
                fontSize: 12,
                fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _datePicker(DateTime current, void Function(DateTime) onPick) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: current,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (picked != null) onPick(picked);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2C),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today, color: Colors.white.withAlpha(100), size: 16),
            const SizedBox(width: 10),
            Text(
              DateFormat('MMM d, yyyy').format(current),
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final sub = Subscription(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameCtrl.text.trim(),
      price: double.parse(_priceCtrl.text.trim()),
      billingCycle: _cycle,
      category: _category,
      nextBillingDate: _startDate,
      startDate: _startDate,
      iconName: _iconLetter,
      color: _color,
      trialEndDate: _trialEnd,
      notes: _notesCtrl.text.trim(),
    );

    widget.onAdd(sub);
    Navigator.pop(context);
  }
}
