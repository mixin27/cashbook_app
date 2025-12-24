import 'package:flutter/material.dart';
import 'package:logging/logging.dart';

import '../../../data/contacts/models/contact_model.dart';
import '../../../data/contacts/repositories/contacts_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class EditContactViewModel extends ChangeNotifier {
  final ContactsRepository _repository;
  final String bookId;
  final String? contactId; // If null, create mode

  // Form State
  String _name = '';
  String? _phone;
  String? _email;
  String? _address;

  late Command0 loadContactCommand;
  late Command0 saveContactCommand;

  final _log = Logger('EditContactViewModel');

  EditContactViewModel({
    required ContactsRepository repository,
    required this.bookId,
    this.contactId,
  }) : _repository = repository {
    loadContactCommand = Command0(_loadContact);
    saveContactCommand = Command0(_saveContact);
  }

  // Getters
  String get name => _name;
  String? get phone => _phone;
  String? get email => _email;
  String? get address => _address;
  bool get isEditing => contactId != null;

  // Setters
  void setName(String value) {
    _name = value;
    notifyListeners();
  }

  void setPhone(String? value) {
    _phone = value;
    notifyListeners();
  }

  void setEmail(String? value) {
    _email = value;
    notifyListeners();
  }

  void setAddress(String? value) {
    _address = value;
    notifyListeners();
  }

  Future<Result<void>> _loadContact() async {
    if (contactId == null) return const Result.ok(null);

    try {
      final result = await _repository.getContactById(contactId!);
      switch (result) {
        case Ok<ContactModel?>():
          final contact = result.value;
          if (contact != null) {
            _name = contact.name;
            _phone = contact.phone;
            _email = contact.email;
            _address = contact.address;
            notifyListeners();
            return const Result.ok(null);
          } else {
            return Result.error(Exception('Contact not found'));
          }
        case Error<ContactModel?>():
          return Result.error(result.error);
      }
    } catch (e) {
      _log.severe('Error loading contact', e);
      return Result.error(Exception(e.toString()));
    }
  }

  Future<Result<void>> _saveContact() async {
    try {
      if (isEditing) {
        return await _repository.updateContact(
          contactId: contactId!,
          name: _name.trim(),
          phone: _phone?.trim().isEmpty == true ? null : _phone?.trim(),
          email: _email?.trim().isEmpty == true ? null : _email?.trim(),
          address: _address?.trim().isEmpty == true ? null : _address?.trim(),
        );
      } else {
        final result = await _repository.createContact(
          bookId: bookId,
          name: _name.trim(),
          phone: _phone?.trim().isEmpty == true ? null : _phone?.trim(),
          email: _email?.trim().isEmpty == true ? null : _email?.trim(),
          address: _address?.trim().isEmpty == true ? null : _address?.trim(),
        );
        switch (result) {
          case Ok():
            return const Result.ok(null);
          case Error():
            return Result.error(result.error);
        }
      }
    } catch (e) {
      _log.severe('Error saving contact', e);
      return Result.error(Exception(e.toString()));
    }
  }
}
