import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';

import '../data/task_repository.dart';

import '../models/task_model.dart';

import '../providers/task_provider.dart';

class AddEditTaskPage extends StatefulWidget {

  final String? taskId;

  const AddEditTaskPage({
    super.key,
    this.taskId,
  });


  @override
  State<AddEditTaskPage> createState() =>
      _AddEditTaskPageState();
}

class _AddEditTaskPageState extends State<AddEditTaskPage> {

  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();

  final _descriptionController = TextEditingController();


  DateTime _dueDate = DateTime.now();

  String _priority = 'High';

  bool _isSaving = false;

  bool _isLoadingTask = false;

  TaskModel? _existingTask;


  bool get _isEditing => widget.taskId != null;


  @override
  void initState() {
    super.initState();

    if (_isEditing) {
      _loadTask();
    }
  }

  Future<void> _loadTask() async {

    setState(() {
      _isLoadingTask = true;
    });

    try {

      final userId = FirebaseAuth.instance.currentUser!.uid;

      final task = await context.read<TaskRepository>().getTask(
        userId,
        widget.taskId!,
      );

      if (!mounted) return;

      if (task != null) {

        _existingTask = task;

        _titleController.text = task.title;

        _descriptionController.text = task.description;

        _dueDate = task.dueDate;

        _priority = task.priority;
      }

    } catch (e) {

      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not load task: $e'),
          ),
        );
      }

    } finally {

      if (mounted) {

        setState(() {
          _isLoadingTask = false;
        });
      }
    }
  }


  @override
  void dispose() {

    _titleController.dispose();

    _descriptionController.dispose();

    super.dispose();
  }


  Future<void> _selectDueDate() async {

    final selectedDate = await showDatePicker(

      context: context,

      initialDate: _dueDate,

      firstDate: DateTime(2020),

      lastDate: DateTime(2100),

      builder: (context, child) {

        return Theme(

          data: Theme.of(context).copyWith(

            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryPurple,
            ),
          ),

          child: child!,
        );
      },
    );


    if (selectedDate != null) {

      setState(() {
        _dueDate = selectedDate;
      });
    }
  }


  Future<void> _saveTask() async {

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {

      final userId = FirebaseAuth.instance.currentUser!.uid;

      final provider = context.read<TaskProvider>();


      if (_isEditing && _existingTask == null) {

        throw Exception('Task could not be found.');
      }


      if (_isEditing && _existingTask != null) {

        final updatedTask = _existingTask!.copyWith(

          title: _titleController.text.trim(),

          description: _descriptionController.text.trim(),

          dueDate: _dueDate,

          priority: _priority,
        );

        await provider.updateTask(

          userId: userId,

          task: updatedTask,
        );
      }


      else {

        await provider.addTask(

          userId: userId,

          title: _titleController.text.trim(),

          description: _descriptionController.text.trim(),

          dueDate: _dueDate,

          priority: _priority,
        );
      }


      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(

          SnackBar(

            content: Text(
              _isEditing
                  ? 'Task updated successfully'
                  : 'Task added successfully',
            ),
          ),
        );

        context.pop();
      }

    } catch (e) {

      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(

          SnackBar(
            content: Text('Could not save task: $e'),
          ),
        );
      }

    } finally {

      if (mounted) {

        setState(() {
          _isSaving = false;
        });
      }
    }
  }


  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: Text(
          _isEditing ? 'Edit Task' : 'Add New Task',
        ),
      ),

      body: _isLoadingTask

          ? const Center(
        child: CircularProgressIndicator(
          color: AppTheme.primaryPurple,
        ),
      )

          : SafeArea(

        child: Form(

          key: _formKey,

          child: ListView(

            padding: const EdgeInsets.fromLTRB(
              18,
              20,
              18,
              24,
            ),

            children: [

              const Text(
                'Task Title',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 8),

              TextFormField(

                controller: _titleController,

                textCapitalization: TextCapitalization.sentences,

                decoration: const InputDecoration(
                  hintText: 'Enter task title',
                ),

                validator: (value) {

                  if (value == null || value.trim().isEmpty) {

                    return 'Please enter a task title';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              const Text(
                'Description',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 8),

              TextFormField(

                controller: _descriptionController,

                maxLines: 4,

                textCapitalization: TextCapitalization.sentences,

                decoration: const InputDecoration(
                  hintText: 'Description',
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 20),


              const Text(
                'Due Date',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 8),

              InkWell(

                onTap: _selectDueDate,

                borderRadius: BorderRadius.circular(10),

                child: InputDecorator(

                  decoration: const InputDecoration(
                    suffixIcon: Icon(
                      Icons.calendar_month_outlined,
                    ),
                  ),

                  child: Text(
                    DateFormat('MMM d, yyyy').format(_dueDate),
                  ),
                ),
              ),

              const SizedBox(height: 22),


              const Text(
                'Priority',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              Row(

                children: [

                  ...['Low', 'Medium', 'High'].map((priority) {

                    final selected = _priority == priority;

                    return Expanded(

                      child: Padding(

                        padding: const EdgeInsets.only(right: 6),

                        child: ChoiceChip(

                          label: SizedBox(

                            width: double.infinity,

                            child: Text(
                              priority,
                              textAlign: TextAlign.center,
                            ),
                          ),

                          selected: selected,

                          showCheckmark: false,

                          onSelected: (_) {

                            setState(() {
                              _priority = priority;
                            });
                          },

                          selectedColor: AppTheme.primaryPurple,

                          backgroundColor: Colors.white,

                          side: BorderSide(

                            color: selected
                                ? AppTheme.primaryPurple
                                : AppTheme.dividerColor,
                          ),

                          labelStyle: TextStyle(

                            color: selected
                                ? Colors.white
                                : AppTheme.textPrimary,

                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),


      bottomNavigationBar: SafeArea(

        minimum: const EdgeInsets.fromLTRB(
          18,
          8,
          18,
          14,
        ),

        child: ElevatedButton(

          onPressed: _isSaving || _isLoadingTask
              ? null
              : _saveTask,

          child: _isSaving

              ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )

              : Text(
            _isEditing ? 'Update Task' : 'Save Task',
          ),
        ),
      ),
    );
  }
}
