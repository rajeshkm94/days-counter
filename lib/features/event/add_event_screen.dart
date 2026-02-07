import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/event_model.dart';
import '../../data/services/event_service.dart';
import '../../data/services/settings_service.dart';
import '../../widgets/color_picker_dialog.dart';

/// Screen for adding a new event or editing an existing one
class AddEventScreen extends StatefulWidget {
  final EventModel? event;

  const AddEventScreen({super.key, this.event});

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  late DateTime _selectedDate;
  late Color _selectedColor;
  late bool _showYears;
  late bool _showMonths;
  late bool _showWeeks;
  late bool _showDays;

  bool get isEditing => widget.event != null;

  @override
  void initState() {
    super.initState();
    
    if (isEditing) {
      _titleController.text = widget.event!.title;
      _descriptionController.text = widget.event!.description ?? '';
      _selectedDate = widget.event!.date;
      _selectedColor = Color(widget.event!.color);
      _showYears = widget.event!.showYears;
      _showMonths = widget.event!.showMonths;
      _showWeeks = widget.event!.showWeeks;
      _showDays = widget.event!.showDays;
    } else {
      _selectedDate = DateTime.now();
      _selectedColor = AppTheme.eventColors[2]; // Orange default
      _showYears = true;
      _showMonths = true;
      _showWeeks = false;
      _showDays = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<SettingsService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit event' : 'Add event'),
        actions: [
          TextButton(
            onPressed: _saveEvent,
            child: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Title field
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Event title',
                hintText: 'Enter event title',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a title';
                }
                return null;
              },
              textCapitalization: TextCapitalization.sentences,
            ),
            
            const SizedBox(height: 16),
            
            // Date picker
            Card(
              child: ListTile(
                leading: Icon(Icons.calendar_today, color: _selectedColor),
                title: const Text('Event date'),
                subtitle: Text(
                  DateFormat(settings.dateFormat).format(_selectedDate),
                  style: TextStyle(color: _selectedColor),
                ),
                onTap: _pickDate,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Description field
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'Add a description',
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            
            const SizedBox(height: 24),
            
            // Unit toggles
            Text(
              'Display units',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            
            Card(
              child: Column(
                children: [
                  CheckboxListTile(
                    title: const Text('Years'),
                    value: _showYears,
                    onChanged: (value) {
                      setState(() => _showYears = value ?? true);
                    },
                    activeColor: _selectedColor,
                  ),
                  CheckboxListTile(
                    title: const Text('Months'),
                    value: _showMonths,
                    onChanged: (value) {
                      setState(() => _showMonths = value ?? true);
                    },
                    activeColor: _selectedColor,
                  ),
                  CheckboxListTile(
                    title: const Text('Weeks'),
                    value: _showWeeks,
                    onChanged: (value) {
                      setState(() => _showWeeks = value ?? false);
                    },
                    activeColor: _selectedColor,
                  ),
                  CheckboxListTile(
                    title: const Text('Days'),
                    value: _showDays,
                    onChanged: (value) {
                      setState(() => _showDays = value ?? true);
                    },
                    activeColor: _selectedColor,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Color selection
            Text(
              'Color',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Preset colors
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppTheme.eventColors.map((color) {
                        final isSelected = color == _selectedColor;
                        return GestureDetector(
                          onTap: () {
                            setState(() => _selectedColor = color);
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(
                                      color: theme.colorScheme.onSurface,
                                      width: 3,
                                    )
                                  : null,
                            ),
                            child: isSelected
                                ? Icon(
                                    Icons.check,
                                    color: color.computeLuminance() > 0.5
                                        ? Colors.black
                                        : Colors.white,
                                    size: 20,
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Advanced color picker button
                    OutlinedButton.icon(
                      onPressed: _openColorPicker,
                      icon: const Icon(Icons.palette),
                      label: const Text('More colors'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _openColorPicker() async {
    final color = await showColorPickerDialog(
      context,
      initialColor: _selectedColor,
    );
    
    if (color != null) {
      setState(() => _selectedColor = color);
    }
  }

  void _saveEvent() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    final eventService = context.read<EventService>();
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    
    if (isEditing) {
      // Update existing event
      final updated = widget.event!.copyWith(
        title: title,
        date: _selectedDate,
        description: description.isEmpty ? null : description,
        color: _selectedColor.toARGB32(),
        showYears: _showYears,
        showMonths: _showMonths,
        showWeeks: _showWeeks,
        showDays: _showDays,
      );
      eventService.updateEvent(updated);
    } else {
      // Create new event
      eventService.addEvent(
        title: title,
        date: _selectedDate,
        description: description.isEmpty ? null : description,
        color: _selectedColor.toARGB32(),
        showYears: _showYears,
        showMonths: _showMonths,
        showWeeks: _showWeeks,
        showDays: _showDays,
      );
    }
    
    Navigator.pop(context);
  }
}
