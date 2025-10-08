// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:shop_cart/blocs/auth/auth_bloc.dart';
// import 'package:shop_cart/blocs/auth/auth_state.dart';
// import 'package:shop_cart/models/user.dart';
// import 'package:shop_cart/screens/auth/email_password_setup_screen.dart';

// class StoreSetupScreen extends StatefulWidget {
//   final User user;

//   const StoreSetupScreen({Key? key, required this.user}) : super(key: key);

//   @override
//   _StoreSetupScreenState createState() => _StoreSetupScreenState();
// }

// class _StoreSetupScreenState extends State<StoreSetupScreen> {
//   late TextEditingController _storeNameController;
//   late TextEditingController _userNameController;
//   late TextEditingController _storeDescriptionController;
//   late TextEditingController _pinCodeController;
//   late TextEditingController _cityController;
//   late TextEditingController _stateController;
//   late TextEditingController _addressController;
//   bool _usernameAvailable = true;
//   bool _checkingUsername = false;

//   String? _storeCoverPath;
//   String? _storeProfilePath;

//   late Future<List<Map<String, dynamic>>> _docRequirementsFuture;
//   final Map<String, TextEditingController> _docNameControllers = {};
//   final Map<String, PlatformFile?> _docFiles = {};
//   final Map<String, String> _docStatus = {}; // pending/rejected/approved
//   final Map<String, String> _docServerFileNames = {}; // filename inferred from server fileUrl

//   bool _showDocsOnly = false; // after submit or when there are pending/rejected docs
//   bool _submitting = false;

//   @override
//   void initState() {
//     super.initState();
//   _storeNameController = TextEditingController(text: widget.user.storeName ?? '');
//   _userNameController = TextEditingController(text: (widget.user.username ?? '').replaceAll('@', ''));
//   _storeDescriptionController = TextEditingController(text: '');
//     _pinCodeController = TextEditingController(text: widget.user.storePinCode ?? '');
//     _cityController = TextEditingController(text: widget.user.storeCity ?? '');
//     _stateController = TextEditingController(text: widget.user.storeState ?? '');
//     _addressController = TextEditingController(text: widget.user.storeAddress ?? '');
//   _storeCoverPath = widget.user.storeCoverImage;
//   _storeProfilePath = widget.user.storeProfile;

//   _docRequirementsFuture = _loadRequirements();
//   // Prefill fresh from API without caching to avoid relying on local store
//   _prefillFromApi();
//   }
//   Future<void> _prefillFromApi() async {
//     try {
//       final repo = context.read<AuthBloc>().authRepository;
//       final fresh = await repo.fetchCurrentUserNoCache();
//       if (!mounted) return;
//       setState(() {
//         _storeNameController.text = fresh.storeName ?? '';
//         _pinCodeController.text = fresh.storePinCode ?? '';
//         _cityController.text = fresh.storeCity ?? '';
//         _stateController.text = fresh.storeState ?? '';
//         _addressController.text = fresh.storeAddress ?? '';
//         _userNameController.text = (fresh.username ?? '').replaceAll('@', '');
//         _storeCoverPath = fresh.storeCoverImage;
//         _storeProfilePath = fresh.storeProfile;
//       });
//       // After we have freshest store fields, reload requirements from submit endpoint
//       setState(() {
//         _docRequirementsFuture = _loadRequirements();
//       });
//     } catch (_) {}
//   }

//   @override
//   void dispose() {
//     _storeNameController.dispose();
//   _userNameController.dispose();
//   _storeDescriptionController.dispose();
//     _pinCodeController.dispose();
//     _cityController.dispose();
//     _stateController.dispose();
//     _addressController.dispose();
//     super.dispose();
//   }

//   // Removed old prefillExistingDocuments; statuses are fetched only after submit as per new flow.

//   Future<List<Map<String, dynamic>>> _loadRequirements() async {
//     try {
//       final repo = context.read<AuthBloc>().authRepository;
//       final list = await repo.fetchVendorDocumentRequirements();
//       if (list.isEmpty) {
//         // Fallback to known required docs when API doesn't provide list yet
//         final keys = ['Adharcard', 'IdCard'];
//         for (final k in keys) {
//           _docNameControllers[k] = _docNameControllers[k] ?? TextEditingController();
//           _docStatus[k] = '';
//         }
//         return keys.map((k) => {'key': k, 'label': _humanize(k), 'required': true}).toList();
//       }
//       final reqs = <Map<String, dynamic>>[];
//       for (final d in list) {
//         final type = (d['documentType'] ?? d['key'] ?? d['id'] ?? '').toString();
//         if (type.isEmpty) continue;
//         final label = _humanize(type);
//         _docNameControllers[type] = _docNameControllers[type] ?? TextEditingController();
//         // initialize status if provided; else blank until actual submit fetch
//         final st = (d['status'] ?? '').toString();
//         if (st.isNotEmpty) _docStatus[type] = _normalizeStatus(st);
//         final fileUrl = (d['fileUrl'] ?? '').toString();
//         if (fileUrl.isNotEmpty) _docServerFileNames[type] = _basename(fileUrl);
//         reqs.add({'key': type, 'label': label, 'required': true});
//       }
//       return reqs;
//     } catch (_) {
//       return [];
//     }
//   }

//   List<Map<String, dynamic>> _buildRequirementsFromDocs(List<Map<String, dynamic>> docs) {
//     final normalized = <Map<String, dynamic>>[];
//     for (final d in docs) {
//       final type = (d['documentType'] ?? d['key'] ?? d['id'] ?? '').toString();
//       if (type.isEmpty) continue;
//       final label = _humanize(type);
//       if (!_docNameControllers.containsKey(type)) {
//         _docNameControllers[type] = TextEditingController();
//       }
//       _docFiles[type] = _docFiles[type];
//       _docStatus[type] = _normalizeStatus((d['status'] ?? '').toString());
//       final fileUrl = (d['fileUrl'] ?? '').toString();
//       if (fileUrl.isNotEmpty) _docServerFileNames[type] = _basename(fileUrl);
//       normalized.add({'key': type, 'label': label, 'required': true});
//     }
//     return normalized;
//   }

//   String _normalizeStatus(String raw) {
//     final up = raw.trim().toUpperCase();
//     switch (up) {
//       case 'APPROVED':
//         return 'approved';
//       case 'REJECTED':
//         return 'rejected';
//       case 'SEND':
//       case 'SENT':
//       case 'PENDING':
//       default:
//         return 'pending';
//     }
//   }

//   String _basename(String pathOrUrl) {
//     if (pathOrUrl.isEmpty) return '';
//     final sanitized = pathOrUrl.split('?').first;
//     final parts = sanitized.split('/');
//     return parts.isNotEmpty ? parts.last : sanitized;
//   }

//   String _humanize(String key) {
//     if (key.isEmpty) return 'Document';
//     var s = key
//         .replaceAll(RegExp(r'[_\-]+'), ' ')
//         .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m.group(1)} ${m.group(2)}')
//         .trim();
//     if (s.isEmpty) s = 'Document';
//     return s[0].toUpperCase() + s.substring(1);
//   }

//   Future<void> _pickImage({bool isCover = false}) async {
//     final picker = ImagePicker();
//     final choice = await showModalBottomSheet<ImageSource>(
//       context: context,
//       builder: (BuildContext context) {
//         return SafeArea(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               ListTile(
//                 leading: Icon(Icons.camera_alt),
//                 title: Text('Take Photo'),
//                 onTap: () => Navigator.pop(context, ImageSource.camera),
//               ),
//               ListTile(
//                 leading: Icon(Icons.photo_library),
//                 title: Text('Choose from Gallery'),
//                 onTap: () => Navigator.pop(context, ImageSource.gallery),
//               ),
//             ],
//           ),
//         );
//       },
//     );

//     if (choice != null) {
//       final pickedFile = await picker.pickImage(source: choice);
//       if (pickedFile != null) {
//         setState(() {
//           if (isCover) {
//             _storeCoverPath = pickedFile.path;
//           } else {
//             _storeProfilePath = pickedFile.path;
//           }
//         });
//       }
//     }
//   }

//   void _saveStoreSetup() {
//     final repo = context.read<AuthBloc>().authRepository;
//     // Build JSON store payload per new API
//     final store = <String, dynamic>{
//       'userName': _userNameController.text.trim(),
//       'storeName': _storeNameController.text.trim(),
//       'description': _storeDescriptionController.text.trim(),
//       'returnPolicy': '30 days',
//       'shippingDay': 3,
//       'street': _addressController.text.trim(),
//       'city': _cityController.text.trim(),
//       'state': _stateController.text.trim(),
//       'country': 'India',
//       'pinCode': _pinCodeController.text.trim(),
//     };
//     if (_storeCoverPath != null && _storeCoverPath!.startsWith('http')) {
//       store['coverImage'] = _storeCoverPath;
//     }
//     if (_storeProfilePath != null && _storeProfilePath!.startsWith('http')) {
//       store['profileImage'] = _storeProfilePath;
//     }

//     // Build documents payload from pasted URLs (preferred) or selected files that already have URLs
//     final docsJson = <Map<String, String>>[];
//     final requiredKeys = _docNameControllers.keys.toList();
//     final missing = <String>[];
//     for (final key in requiredKeys) {
//       final pastedUrl = _docNameControllers[key]?.text.trim() ?? '';
//       String? urlToUse;
//       if (pastedUrl.isNotEmpty && pastedUrl.startsWith('http')) {
//         urlToUse = pastedUrl;
//       } else {
//         final file = _docFiles[key];
//         final p = file?.path ?? '';
//         if (p.startsWith('http')) {
//           urlToUse = p;
//         }
//       }
//       if (urlToUse != null && urlToUse.isNotEmpty) {
//         docsJson.add({'documentType': key, 'fileUrl': urlToUse});
//       } else {
//         missing.add(_humanize(key));
//       }
//     }

//     setState(() => _submitting = true);

//     // If no documents picked yet, load the required docs list (GET) instead of posting and show prompt
//     if (docsJson.isEmpty) {
//       repo.fetchVendorDocumentRequirements().then((list) {
//         if (!mounted) return;
//         final reqs = <Map<String, dynamic>>[];
//         _docServerFileNames.clear();
//         final items = list.isEmpty
//             ? [
//                 {'documentType': 'Adharcard'},
//                 {'documentType': 'IdCard'},
//               ]
//             : list;
//         for (final d in items) {
//           final type = (d['documentType'] ?? d['key'] ?? d['id'] ?? '').toString();
//           if (type.isEmpty) continue;
//           final label = _humanize(type);
//           _docNameControllers[type] = _docNameControllers[type] ?? TextEditingController();
//           _docFiles[type] = _docFiles[type];
//           final st = (d['status'] ?? '').toString();
//           _docStatus[type] = st.isNotEmpty ? _normalizeStatus(st) : '';
//           final fileUrl = (d['fileUrl'] ?? '').toString();
//           if (fileUrl.isNotEmpty) _docServerFileNames[type] = _basename(fileUrl);
//           reqs.add({'key': type, 'label': label, 'required': true});
//         }
//         setState(() {
//           _docRequirementsFuture = Future.value(reqs);
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Please upload the required documents to continue.')),
//         );
//       }).catchError((e) {
//         debugPrint('Fetch doc requirements failed: $e');
//       }).whenComplete(() {
//         if (mounted) setState(() => _submitting = false);
//       });
//       return;
//     }

//     // Validate that selected docs have usable URLs if backend requires URLs
//   if (missing.isNotEmpty) {
//       if (mounted) {
//         setState(() => _submitting = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Please provide document URLs for: ${missing.join(', ')}')),
//         );
//       }
//       return;
//     }

//     // Otherwise, proceed with actual upload and then fetch statuses
//     repo
//         .submitVendorStoreInfoAndDocuments(store: store, documents: docsJson)
//         .then((_) async {
//           // After actual submit, fetch statuses from GET docs API as requested
//           List<Map<String, dynamic>> docs = const [];
//           try {
//             docs = await repo.fetchVendorDocuments();
//           } catch (_) {
//             docs = const [];
//           }
//           // Update local status maps and UI state from fetched docs
//           for (final d in docs) {
//             final type = (d['documentType'] ?? d['key'] ?? '').toString();
//             final st = _normalizeStatus((d['status'] ?? '').toString());
//             if (type.isEmpty) continue;
//             _docStatus[type] = st;
//             final fileUrl = (d['fileUrl'] ?? '').toString();
//             if (fileUrl.isNotEmpty) _docServerFileNames[type] = _basename(fileUrl);
//           }
//           // Rebuild requirements based on fetched docs
//           if (mounted) setState(() {
//             _docRequirementsFuture = Future.value(_buildRequirementsFromDocs(docs));
//           });
//           final hasPending = docs.any((d) {
//             final st = _normalizeStatus((d['status'] ?? '').toString());
//             return st == 'pending';
//           });
//           final hasRejected = docs.any((d) {
//             final st = _normalizeStatus((d['status'] ?? '').toString());
//             return st == 'rejected';
//           });
//           final allApproved = docs.isNotEmpty && docs.every((d) {
//             final st = _normalizeStatus((d['status'] ?? '').toString());
//             return st == 'approved';
//           });
//           if (mounted) setState(() => _showDocsOnly = hasPending || hasRejected);
//           if (allApproved) {
//             if (!mounted) return;
//             final authState = context.read<AuthBloc>().state;
//             final initialEmail = authState is AuthAuthenticated ? authState.user.email : null;
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => EmailPasswordSetupScreen(initialEmail: initialEmail),
//               ),
//             );
//             return;
//           }
//           // If pending or rejected exists, stay on this screen showing only those docs
//         })
//         .catchError((e) {
//           debugPrint('Store submit (JSON) failed: $e');
//         }).whenComplete(() async {
//       if (!mounted) return;
//       setState(() => _submitting = false);
//   // Do not save store info locally; always rely on API for subsequent loads.
//   // Navigation is handled above when all docs approved and verified.
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//   title: Text('Store Setup'),
//         actions: [
//           IconButton(
//             tooltip: 'Reset store setup (local)',
//             icon: const Icon(Icons.refresh),
//             onPressed: () async {
//               // Clear local cache
//               try {
//                 await context.read<AuthBloc>().authRepository.clearStoreSetupCache();
//               } catch (_) {}
//               // Reset in-memory controllers/state
//               setState(() {
//                 _storeNameController.clear();
//                 _userNameController.text = (widget.user.username ?? '').replaceAll('@', '');
//                 _storeDescriptionController.clear();
//                 _pinCodeController.clear();
//                 _cityController.clear();
//                 _stateController.clear();
//                 _addressController.clear();
//                 _storeCoverPath = null;
//                 _storeProfilePath = null;
//                 _docFiles.updateAll((key, value) => null);
//                 _docStatus.updateAll((key, value) => '');
//                 _docServerFileNames.clear();
//                 _showDocsOnly = false;
//               });
//               if (!mounted) return;
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text('Local store setup cleared. You can re-enter details.')),
//               );
//             },
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           children: [
//             // Store Cover Photo
//             // In your build method, replace the current cover photo and profile picture widgets with this:
// if (!_showDocsOnly) Stack(
//   clipBehavior: Clip.none, // Allows children to overflow
//   children: [
//     // Store Cover Photo
//   GestureDetector(
//       onTap: () => _pickImage(isCover: true),
//       child: Container(
//         height: 180,
//         decoration: BoxDecoration(
//           color: Colors.grey[200],
//           borderRadius: BorderRadius.circular(12),
//       image: _storeCoverPath != null
//         ? DecorationImage(
//           image: _storeCoverPath!.startsWith('http')
//             ? NetworkImage(_storeCoverPath!)
//             : FileImage(File(_storeCoverPath!)) as ImageProvider,
//           fit: BoxFit.cover)
//         : null,
//         ),
//         child: _storeCoverPath == null
//             ? Center(child: Icon(Icons.add_a_photo, size: 50))
//             : null,
//       ),
//     ),
    
//     // Store Profile Picture - positioned to overlap the cover
//     Positioned(
//       bottom: -50, // Half outside (50 is half of the CircleAvatar's radius)
//       left: 20,
//       child: GestureDetector(
//         onTap: () => _pickImage(),
//         child: Container(
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             border: Border.all(
//               color: Colors.white,
//               width: 4,
//             ),
//           ),
//       child: CircleAvatar(
//             radius: 50,
//             backgroundColor: Colors.grey[200],
//       backgroundImage: _storeProfilePath != null
//         ? (_storeProfilePath!.startsWith('http')
//           ? NetworkImage(_storeProfilePath!)
//           : FileImage(File(_storeProfilePath!)) as ImageProvider)
//         : null,
//             child: _storeProfilePath == null
//                 ? Icon(Icons.add_a_photo, size: 30)
//                 : null,
//           ),
//         ),
//       ),
//     ),
//   ],
// ),
// if (!_showDocsOnly) SizedBox(height: 50), // Add space to account for the overlapping part
//             if (!_showDocsOnly) _buildTextField(
//               controller: _storeNameController,
//               label: 'Store Name*',
//               hint: 'Enter your store name',
//             ),
//             if (!_showDocsOnly) const SizedBox(height: 8),
//             if (!_showDocsOnly) _buildUsernameField(),
//              if (!_showDocsOnly) SizedBox(height: 8),
//              if (!_showDocsOnly) _buildTextField(
//               maxLines: 2,
//               controller: _storeDescriptionController,
//               label: 'Store Description*',
//               hint: 'Enter your store description',
//             ),
           
//             if (!_showDocsOnly) SizedBox(height: 16),

//             if (!_showDocsOnly) Align(
//               alignment: Alignment.centerLeft,
//               child: Text(
//                 "Store Address",
//                 textAlign: TextAlign.right,
//                 style: TextStyle(
                  
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.black,
//                 ),
//               ),
//             ),
//             if (!_showDocsOnly) SizedBox(height: 8),

//             if (!_showDocsOnly) _buildTextField(
//               label: "PIN Code",
//               hint: "Enter PIN code",
//               controller: _pinCodeController,
//               keyboardType: TextInputType.number,
//             ),
//             if (!_showDocsOnly) SizedBox(height: 16),

//             if (!_showDocsOnly) Row(
//               children: [
//                 Expanded(
//                   child: _buildTextField(
//                     label: "City",
//                     hint: "Enter city",
//                     controller: _cityController,
//                   ),
//                 ),
//                 SizedBox(width: 16),
//                 Expanded(
//                   child: _buildTextField(
//                     label: "State",
//                     hint: "Enter state",
//                     controller: _stateController,
//                   ),
//                 ),
//               ],
//             ),
//             if (!_showDocsOnly) SizedBox(height: 16),

//             if (!_showDocsOnly) _buildTextField(
//               label: "Address",
//               hint: "Enter your address",
//               controller: _addressController,
//               maxLines: 3,
//             ),

//             const SizedBox(height: 24),
//             Align(
//               alignment: Alignment.centerLeft,
//               child: Text(
//                 _showDocsOnly ? 'Pending / Rejected Documents' : 'Required Documents',
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//               ),
//             ),
//             const SizedBox(height: 8),
//             FutureBuilder<List<Map<String, dynamic>>>(
//               future: _docRequirementsFuture,
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Padding(
//                     padding: EdgeInsets.all(16),
//                     child: CircularProgressIndicator(),
//                   );
//                 }
//                 List<Map<String, dynamic>> reqs = snapshot.data ?? [];
//                 if (reqs.isEmpty) {
//                   return const SizedBox.shrink();
//                 }
//                 // Build sections
//                 final pendingOrRejected = reqs.where((req) {
//                   final key = (req['key'] ?? req['id'] ?? req['documentType'] ?? 'doc').toString();
//                   final st = (_docStatus[key] ?? '').toLowerCase();
//                   return st == 'pending' || st == 'rejected' || (_showDocsOnly && st.isEmpty);
//                 }).toList();
//                 final approved = reqs.where((req) {
//                   final key = (req['key'] ?? req['id'] ?? req['documentType'] ?? 'doc').toString();
//                   final st = (_docStatus[key] ?? '').toLowerCase();
//                   return st == 'approved';
//                 }).toList();

//                 List<Widget> children = [];

//                 // If focusing on docs only, show Pending/Rejected first
//                 if (_showDocsOnly) {
//                   if (pendingOrRejected.isNotEmpty) {
//                     children.addAll(pendingOrRejected.map((req) {
//                       final key = (req['key'] ?? req['id'] ?? req['documentType'] ?? 'doc').toString();
//                       final label = (req['label'] ?? req['documentType'] ?? req['name'] ?? key).toString();
//                       final required = (req['required'] == true);
//                       final ctrl = _docNameControllers[key]!;
//                       final file = _docFiles[key];
//                       final status = _docStatus[key] ?? '';
//                       final serverName = _docServerFileNames[key];
//                       return Padding(
//                         padding: const EdgeInsets.symmetric(vertical: 8.0),
//                         child: _buildDocumentField(
//                           label: label + (required ? ' ' : ''),
//                           controller: ctrl,
//                           selectedFile: file,
//                           status: status,
//                           serverFileName: serverName,
//                           enabled: true,
//                           onPick: () async {
//                             final res = await FilePicker.platform.pickFiles(allowMultiple: false);
//                             if (res != null && res.files.isNotEmpty) {
//                               setState(() {
//                                 _docFiles[key] = res.files.first;
//                                 _docStatus[key] = 'pending';
//                                 _docServerFileNames.remove(key);
//                               });
//                             }
//                           },
//                         ),
//                       );
//                     }));
//                   }
//                   if (approved.isNotEmpty) {
//                     children.add(const SizedBox(height: 16));
//                     children.add(Align(
//                       alignment: Alignment.centerLeft,
//                       child: Text('Approved Documents', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//                     ));
//                     children.add(const SizedBox(height: 8));
//                     children.addAll(approved.map((req) {
//                       final key = (req['key'] ?? req['id'] ?? req['documentType'] ?? 'doc').toString();
//                       final label = (req['label'] ?? req['documentType'] ?? req['name'] ?? key).toString();
//                       final ctrl = _docNameControllers[key]!;
//                       final file = _docFiles[key];
//                       final status = _docStatus[key] ?? '';
//                       final serverName = _docServerFileNames[key];
//                       return Padding(
//                         padding: const EdgeInsets.symmetric(vertical: 8.0),
//                         child: _buildDocumentField(
//                           label: label,
//                           controller: ctrl,
//                           selectedFile: file,
//                           status: status,
//                           serverFileName: serverName,
//                           enabled: false, // disable upload for approved
//                           onPick: () {},
//                         ),
//                       );
//                     }));
//                   }
//                   return Column(children: children);
//                 }

//                 // Default: show all required documents with their status
//                 return Column(
//                   children: reqs.map((req) {
//                     final key = (req['key'] ?? req['id'] ?? req['documentType'] ?? 'doc').toString();
//                     final label = (req['label'] ?? req['documentType'] ?? req['name'] ?? key).toString();
//                     final required = (req['required'] == true);
//                     final ctrl = _docNameControllers[key]!;
//                     final file = _docFiles[key];
//                     final status = _docStatus[key] ?? '';
//                     final serverName = _docServerFileNames[key];
//                     final isApproved = status.toLowerCase() == 'approved';
//                     return Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 8.0),
//                       child: _buildDocumentField(
//                         label: label + (required ? ' ' : ''),
//                         controller: ctrl,
//                         selectedFile: file,
//                         status: status,
//                         serverFileName: serverName,
//                         enabled: !isApproved,
//                         onPick: () async {
//                           final res = await FilePicker.platform.pickFiles(allowMultiple: false);
//                           if (res != null && res.files.isNotEmpty) {
//                             setState(() {
//                               _docFiles[key] = res.files.first;
//                               _docStatus[key] = 'pending';
//                               _docServerFileNames.remove(key);
//                             });
//                           }
//                         },
//                       ),
//                     );
//                   }).toList(),
//                 );
//               },
//             ),
//             const SizedBox(height: 24),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: _submitting ? null : _saveStoreSetup,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.black,
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(vertical: 14),
//                 ),
//                 child: _submitting
//                     ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
//                     : const Text('Submit'),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required String label,
//     required String hint,
//     required TextEditingController controller,
//     TextInputType keyboardType = TextInputType.text,
//     int maxLines = 1,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//             color: Colors.grey[600],
//           ),
//         ),
//         SizedBox(height: 6),
//         TextField(
//           controller: controller,
//           keyboardType: keyboardType,
//           maxLines: maxLines,
//           decoration: InputDecoration(
//             hintText: hint,
//             hintStyle: TextStyle(color: Colors.grey),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(color: Colors.grey),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(color: Colors.grey),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(color: Colors.grey, width: 2),
//             ),
//             contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildDocumentField({
//     required String label,
//     required TextEditingController controller,
//     required PlatformFile? selectedFile,
//   String? status,
//   String? serverFileName,
//   bool enabled = true,
//     required VoidCallback onPick,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisAlignment: MainAxisAlignment.start,
//       children: [
//         Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[600])),
//         const SizedBox(height: 6),
//         TextField(
//           controller: controller,
//           enabled: enabled,
//           decoration: InputDecoration(
//             hintText: 'Paste document URL (e.g., https://...)',
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//           ),
//         ),
//         const SizedBox(height: 8),
//         Align(
//           alignment: Alignment.centerLeft,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               OutlinedButton.icon(
//                 onPressed: enabled ? onPick : null,
//                 icon: const Icon(Icons.upload_file),
//                 label: Text(
//                   selectedFile?.name ?? serverFileName ?? 'Upload document',
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//               if (selectedFile != null || (serverFileName != null && serverFileName.isNotEmpty))
//                 Padding(
//                   padding: const EdgeInsets.only(top: 4.0),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text(
//                         selectedFile?.name ?? serverFileName ?? '',
//                         style: const TextStyle(fontSize: 12, color: Colors.black54),
//                       ),
//                       if ((status ?? '').isNotEmpty) ...[
//                         const SizedBox(width: 8),
//                         _StatusPill(status: status!),
//                       ],
//                     ],
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildUsernameField() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             const Text('Store Username*', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//             if (_checkingUsername)
//               const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
//             else
//               Text(
//                 _usernameAvailable ? 'Available' : 'Not available',
//                 style: TextStyle(
//                   color: _usernameAvailable ? Colors.green : Colors.red,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//           ],
//         ),
//         const SizedBox(height: 6),
//         TextField(
//           controller: _userNameController,
//           decoration: InputDecoration(
//             hintText: 'Choose a unique username (e.g., myshop123)',
//             prefixText: '@',
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(color: Colors.grey),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(color: Colors.grey),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(color: Colors.grey, width: 2),
//             ),
//             contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//           ),
//           onChanged: (_) => _debouncedCheckUsername(),
//         ),
//       ],
//     );
//   }

//   void _debouncedCheckUsername() {
//     final name = _userNameController.text.trim();
//     if (name.isEmpty) return;
//     _checkUsernameAvailability(name);
//   }

//   Future<void> _checkUsernameAvailability(String username) async {
//     setState(() {
//       _checkingUsername = true;
//     });
//     try {
//       final repo = context.read<AuthBloc>().authRepository;
//       final ok = await repo.isStoreUsernameAvailable(username);
//       if (!mounted) return;
//       setState(() {
//         _usernameAvailable = ok;
//       });
//     } catch (_) {
//       if (!mounted) return;
//       setState(() {
//         _usernameAvailable = false;
//       });
//     } finally {
//       if (!mounted) return;
//       setState(() {
//         _checkingUsername = false;
//       });
//     }
//   }

// }

// class _StatusPill extends StatelessWidget {
//   final String status; // pending | rejected | approved
//   const _StatusPill({required this.status});

//   Color get _bgColor {
//     switch (status.toLowerCase()) {
//       case 'approved':
//         return Colors.green.shade100;
//       case 'rejected':
//         return Colors.red.shade100;
//       default:
//         return Colors.orange.shade100; // pending or unknown
//     }
//   }

//   Color get _fgColor {
//     switch (status.toLowerCase()) {
//       case 'approved':
//         return Colors.green.shade800;
//       case 'rejected':
//         return Colors.red.shade800;
//       default:
//         return Colors.orange.shade800;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//       decoration: BoxDecoration(
//         color: _bgColor,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Text(
//         status,
//         style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _fgColor),
//       ),
//     );
//   }
// }


import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shop_cart/blocs/auth/auth_bloc.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/screens/auth/email_password_setup_screen.dart';

class StoreSetupScreen extends StatefulWidget {
  final User user;

  const StoreSetupScreen({super.key, required this.user});

  @override
  StoreSetupScreenState createState() => StoreSetupScreenState();
}

class StoreSetupScreenState extends State<StoreSetupScreen> {
  late TextEditingController _storeNameController;
  late TextEditingController _userNameController;
  late TextEditingController _storeDescriptionController;
  late TextEditingController _pinCodeController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _streetController;
  bool _usernameAvailable = true;
  bool _checkingUsername = false;
  bool _pickingFile = false; // Flag to prevent multiple file picker calls

  String? _storeCoverPath;
  String? _storeProfilePath;

  late Future<List<Map<String, dynamic>>> _docRequirementsFuture;
  final Map<String, PlatformFile?> _docFiles = {};
  final Map<String, String> _docStatus = {};
  final Map<String, String> _docServerFileNames = {};
  final Map<String, String> _docServerUrls = {}; // full URLs from server
  final Map<String, String> _docRejectionReasons = {}; // reason text when rejected
  final Set<String> _docDirty = <String>{}; // docs explicitly re-picked this session

  bool _showDocsOnly = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _storeNameController = TextEditingController(text: widget.user.storeName ?? '');
    _userNameController = TextEditingController(text: (widget.user.username ?? '').replaceAll('@', ''));
    _storeDescriptionController = TextEditingController(text: '');
    _pinCodeController = TextEditingController(text: widget.user.storePinCode ?? '');
    _cityController = TextEditingController(text: widget.user.storeCity ?? '');
    _stateController = TextEditingController(text: widget.user.storeState ?? '');
    _streetController = TextEditingController(text: widget.user.storeAddress ?? '');
    _storeCoverPath = widget.user.storeCoverImage;
    _storeProfilePath = widget.user.storeProfile;

    _docRequirementsFuture = _loadRequirements();
    _checkIfSubmitted();
  }

  Future<void> _checkIfSubmitted() async {
    try {
      final docs = await context.read<AuthBloc>().authRepository.getMyDocuments();
      if (docs.isNotEmpty) {
        setState(() {
          _showDocsOnly = true;
          _updateDocStatuses(docs);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error checking submitted documents: $e')));
    }
  }

  Future<List<Map<String, dynamic>>> _loadRequirements() async {
    try {
      final repo = context.read<AuthBloc>().authRepository;
      final types = await repo.getDocumentTypes();
      for (final type in types) {
        final name = (type['name'] ?? '').toString();
        if (name.isEmpty) continue;
        _docFiles.putIfAbsent(name, () => null);
        _docStatus.putIfAbsent(name, () => 'pending');
      }
      return types;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading document requirements: $e')));
      return [];
    }
  }

  void _updateDocStatuses(List<dynamic> docs) {
    String norm(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    for (final doc in docs) {
      final rawType = (doc['documentType'] ?? '').toString();
      if (rawType.isEmpty) continue;
      // find matching key among current required doc names
      String? matchedKey;
      for (final k in _docStatus.keys) {
        if (norm(k) == norm(rawType)) {
          matchedKey = k;
          break;
        }
      }
      matchedKey ??= rawType; // fallback to raw if not matched
      final st = (doc['status'] ?? '').toString();
      final normalizedStatus = st.toLowerCase() == 'send' ? 'pending' : (st.isEmpty ? 'pending' : st.toLowerCase());
      _docStatus[matchedKey] = normalizedStatus;
      final url = (doc['fileUrl'] ?? '').toString();
      _docServerUrls[matchedKey] = url;
      _docServerFileNames[matchedKey] = url.isNotEmpty ? (url.split('/').last) : '';
      // capture rejection reason when present
      if (normalizedStatus == 'rejected') {
        final reason = (doc['reason'] ?? doc['rejectionReason'] ?? doc['rejectedReason'] ?? doc['note'] ?? doc['message'] ?? '').toString();
        if (reason.isNotEmpty) {
          _docRejectionReasons[matchedKey] = reason;
        }
      } else {
        _docRejectionReasons.remove(matchedKey);
      }
    }
   _checkAllApproved();
  }

  void _checkAllApproved() {
    final allApproved = _docStatus.values.every((status) => status == 'approved');
    if (allApproved) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => EmailPasswordSetupScreen(initialEmail: widget.user.email)),
      );
    }
  }

  Future<void> _pickImage({bool isCover = false}) async {
    if (_pickingFile) return; // Prevent overlapping picker calls
    setState(() => _pickingFile = true);
    try {
      final picker = ImagePicker();
      final choice = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (BuildContext context) {
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Take Photo'),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Choose from Gallery'),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
              ],
            ),
          );
        },
      );

      if (choice != null) {
        final pickedFile = await picker.pickImage(source: choice);
        if (pickedFile != null) {
          setState(() {
            if (isCover) {
              _storeCoverPath = pickedFile.path;
            } else {
              _storeProfilePath = pickedFile.path;
            }
          });
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error picking image: $e')));
    } finally {
      setState(() => _pickingFile = false);
    }
  }

  Future<void> _pickDocument(String docType) async {
    if (_pickingFile) return; // Prevent overlapping picker calls
    setState(() => _pickingFile = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );
      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _docFiles[docType] = result.files.first;
          _docStatus[docType] = 'pending';
          _docServerFileNames.remove(docType);
          _docDirty.add(docType); // mark as explicitly changed
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error picking document: $e')));
    } finally {
      setState(() => _pickingFile = false);
    }
  }

  Future<void> _submit() async {
    if (_submitting || !_usernameAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please ensure username is available')));
      return;
    }
    if (!_showDocsOnly) {
      final anyDocMissing = _docFiles.keys.any((k) => _docFiles[k] == null && ((_docServerUrls[k] ?? '').isEmpty));
      if (_storeNameController.text.isEmpty || anyDocMissing) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields and upload all documents')));
        return;
      }
    }
    
    setState(() => _submitting = true);

    try {
      final repo = context.read<AuthBloc>().authRepository;

      // Build base store data and upload images only on first submit
      Map<String, dynamic> storeData = <String, dynamic>{};
      if (!_showDocsOnly) {
        storeData = <String, dynamic>{
          'userName': _userNameController.text.trim(),
          'storeName': _storeNameController.text.trim(),
          'description': _storeDescriptionController.text.trim(),
          'returnPolicy': '30 days',
          'shippingDay': 3,
          'street': _streetController.text.trim(),
          'city': _cityController.text.trim(),
          'state': _stateController.text.trim(),
          'country': 'UK',
          'pinCode': _pinCodeController.text.trim(),
        };

        // 1) Upload local images (cover/profile) if any to get URLs
        final imageFiles = <File>[];
        final imageKeys = <String>[]; // 'coverImage' or 'profileImage'
        if (_storeCoverPath != null && _storeCoverPath!.isNotEmpty && !_storeCoverPath!.startsWith('http')) {
          imageFiles.add(File(_storeCoverPath!));
          imageKeys.add('coverImage');
        }
        if (_storeProfilePath != null && _storeProfilePath!.isNotEmpty && !_storeProfilePath!.startsWith('http')) {
          imageFiles.add(File(_storeProfilePath!));
          imageKeys.add('profileImage');
        }
        if (imageFiles.isNotEmpty) {
          final urls = await repo.uploadMultipleDocuments(imageFiles);
          for (var i = 0; i < urls.length && i < imageKeys.length; i++) {
            storeData[imageKeys[i]] = urls[i];
            // Persist URLs back into local state to avoid re-upload next submit
            final key = imageKeys[i];
            final url = urls[i];
            if (key == 'coverImage') {
              _storeCoverPath = url;
            } else if (key == 'profileImage') {
              _storeProfilePath = url;
            }
          }
        } else {
          // If already URLs, keep them
          if (_storeCoverPath != null && _storeCoverPath!.startsWith('http')) {
            storeData['coverImage'] = _storeCoverPath;
          }
          if (_storeProfilePath != null && _storeProfilePath!.startsWith('http')) {
            storeData['profileImage'] = _storeProfilePath;
          }
        }
      }

      // Determine rejected docs that need re-upload (only these should be sent on resubmit)
      final rejectedTypes = _docStatus.entries
          .where((e) => (e.value.toLowerCase() == 'rejected'))
          .map((e) => e.key)
          .toSet();

      // 2) Upload selected document files
      final docTypesToUpload = <String>[];
      final docFilesToUpload = <File>[];
      if (!_showDocsOnly) {
        // First submit: upload all picked files for required docs
        for (final entry in _docFiles.entries) {
          final pf = entry.value;
          if (pf != null && (pf.path ?? '').isNotEmpty) {
            docTypesToUpload.add(entry.key);
            docFilesToUpload.add(File(pf.path!));
          }
        }
      } else {
        // Resubmit: only upload files that were re-picked AND belong to rejected types
        for (final docType in _docDirty) {
          if (!rejectedTypes.contains(docType)) continue; // only rejected ones
          final pf = _docFiles[docType];
          if (pf != null && (pf.path ?? '').isNotEmpty) {
            docTypesToUpload.add(docType);
            docFilesToUpload.add(File(pf.path!));
          }
        }
      }

      final uploadedDocUrls = <String>[];
      if (docFilesToUpload.isNotEmpty) {
        uploadedDocUrls.addAll(await repo.uploadMultipleDocuments(docFilesToUpload));
      }

      // Map back to document payload; also update local cache so we don't re-upload next time
      final documents = <Map<String, String>>[];
      final addedTypes = <String>{};
      for (var i = 0; i < docTypesToUpload.length && i < uploadedDocUrls.length; i++) {
        final typ = docTypesToUpload[i];
        final url = uploadedDocUrls[i];
        documents.add({'documentType': typ, 'fileUrl': url});
        addedTypes.add(typ);
        // Update caches for future submits
        _docServerUrls[typ] = url;
        _docServerFileNames[typ] = url.split('/').last;
        _docFiles[typ] = null; // clear picked file to avoid re-upload next submit
      }

      // Include existing URLs for any doc not newly uploaded only on first submit
      if (!_showDocsOnly) {
        _docServerUrls.forEach((docDisplayName, url) {
          if (!addedTypes.contains(docDisplayName) && url.isNotEmpty) {
            documents.add({'documentType': docDisplayName, 'fileUrl': url});
          }
        });
      } else {
        // On resubmit, if nothing to send, prompt the user
        if (documents.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pick files for rejected documents to resubmit.')));
          return;
        }
      }

      // 3) Submit: if this is first submit (not _showDocsOnly), send store + docs, else send documents only
      if (!_showDocsOnly) {
        await repo.submitVendorStoreInfoAndDocuments(
          store: storeData,
          documents: documents,
        );
      } else {
        // On resubmit, only send the docs (primarily re-uploaded rejected ones and any preserved URLs)
        await repo.submitVendorDocumentsOnly(documents: documents);
      }

      final updatedDocs = await repo.getMyDocuments();
      setState(() {
        _showDocsOnly = true;
        _updateDocStatuses(updatedDocs);
        // Ensure no stale local files remain so we don't re-upload on next submit
        _docFiles.updateAll((key, value) => null);
  _docDirty.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Submitted successfully!')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Submission failed: $e')));
    } finally {
      setState(() => _submitting = false);
    }
  }

  Future<void> _refreshStatuses() async {
    try {
      final repo = context.read<AuthBloc>().authRepository;
      final docs = await repo.getMyDocuments();
      setState(() {
        _updateDocStatuses(docs);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error refreshing statuses: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Store Setup'),
        actions: [
          IconButton(
            tooltip: 'Refresh status',
            icon: const Icon(Icons.sync),
            onPressed: _refreshStatuses,
          ),
          IconButton(
            tooltip: 'Reset store setup (local)',
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              try {
                await context.read<AuthBloc>().authRepository.clearStoreSetupCache();
              } catch (_) {}
              setState(() {
                _storeNameController.clear();
                _userNameController.text = (widget.user.username ?? '').replaceAll('@', '');
                _storeDescriptionController.clear();
                _pinCodeController.clear();
                _cityController.clear();
                _stateController.clear();
                _streetController.clear();
                _storeCoverPath = null;
                _storeProfilePath = null;
                _docFiles.updateAll((key, value) => null);
                _docStatus.updateAll((key, value) => 'pending');
                _docServerFileNames.clear();
                _showDocsOnly = false;
                _docRequirementsFuture = _loadRequirements();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Local store setup cleared. You can re-enter details.')),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _docRequirementsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docTypes = snapshot.data ?? [];
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!_showDocsOnly) ...[
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      GestureDetector(
                        onTap: _pickingFile ? null : () => _pickImage(isCover: true),
                        child: Container(
                          height: 180,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(12),
                            image: _storeCoverPath != null
                                ? DecorationImage(
                                    image: _storeCoverPath!.startsWith('http')
                                        ? NetworkImage(_storeCoverPath!)
                                        : FileImage(File(_storeCoverPath!)) as ImageProvider,
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: _storeCoverPath == null
                              ? const Center(child: Icon(Icons.add_a_photo, size: 50))
                              : null,
                        ),
                      ),
                      Positioned(
                        bottom: -50,
                        left: 20,
                        child: GestureDetector(
                          onTap: _pickingFile ? null : () => _pickImage(),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                            ),
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.grey[200],
                              backgroundImage: _storeProfilePath != null
                                  ? (_storeProfilePath!.startsWith('http')
                                      ? NetworkImage(_storeProfilePath!)
                                      : FileImage(File(_storeProfilePath!)) as ImageProvider)
                                  : null,
                              child: _storeProfilePath == null
                                  ? const Icon(Icons.add_a_photo, size: 30)
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 50),
                  _buildTextField(
                    label: 'Store Name*',
                    hint: 'Enter your store name',
                    controller: _storeNameController,
                  ),
                  const SizedBox(height: 8),
                  _buildUsernameField(),
                  const SizedBox(height: 8),
                  _buildTextField(
                    label: 'Store Description*',
                    hint: 'Enter your store description',
                    controller: _storeDescriptionController,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Store Address',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                  const SizedBox(height: 8),
                  _buildTextField(
                    label: 'PIN Code',
                    hint: 'Enter PIN code',
                    controller: _pinCodeController,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          label: 'City',
                          hint: 'Enter city',
                          controller: _cityController,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildTextField(
                          label: 'State',
                          hint: 'Enter state',
                          controller: _stateController,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    label: 'Street',
                    hint: 'Enter your street address',
                    controller: _streetController,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                ],
                Text(
                 'Required Documents',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...docTypes.map((type) {
                  final docName = type['name'];
                  final status = _docStatus[docName] ?? 'pending';
                  final isApproved = status.toLowerCase() == 'approved';
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: _buildDocumentField(
                      label: docName,
                      selectedFile: _docFiles[docName],
                      status: status,
                      serverFileName: _docServerFileNames[docName],
                      rejectionReason: _docRejectionReasons[docName],
                      enabled: !isApproved && !_pickingFile, // Disable button during file picking
                      onPick: () => _pickDocument(docName),
                    ),
                  );
                }),
               const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: _submitting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(_showDocsOnly ? 'Resubmit Rejected Documents' : 'Submit', style: const TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentField({
    required String label,
    required PlatformFile? selectedFile,
    String? status,
    String? serverFileName,
    String? rejectionReason,
    bool enabled = true,
    required VoidCallback onPick,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[600]),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: enabled ? onPick : null,
          icon: const Icon(Icons.upload_file),
          label: Text(
            selectedFile?.name ?? serverFileName ?? 'Upload document',
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (selectedFile != null || (serverFileName != null && serverFileName.isNotEmpty)) ...[
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                Expanded(
                  child: Text(
                    selectedFile?.name ?? serverFileName ?? '',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ),
                if ((status ?? '').isNotEmpty) ...[
                  const SizedBox(width: 8),
                  _StatusPill(status: status!),
                ],
              ],
            ),
          ),
          if ((status ?? '').toLowerCase() == 'rejected' && (rejectionReason ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                'Reason: ${rejectionReason!}',
                style: const TextStyle(fontSize: 12, color: Colors.red, fontWeight: FontWeight.w500),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildUsernameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Store Username*', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            if (_checkingUsername)
              const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
            else
              Text(
                _usernameAvailable ? 'Available' : 'Not available',
                style: TextStyle(
                  color: _usernameAvailable ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _userNameController,
          decoration: InputDecoration(
            hintText: 'Choose a unique username (e.g., myshop123)',
            prefixText: '@',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          onChanged: (_) => _debouncedCheckUsername(),
        ),
      ],
    );
  }

  void _debouncedCheckUsername() {
    final name = _userNameController.text.trim();
    if (name.isEmpty) return;
    _checkUsernameAvailability(name);
  }

  Future<void> _checkUsernameAvailability(String username) async {
    setState(() {
      _checkingUsername = true;
    });
    try {
      final repo = context.read<AuthBloc>().authRepository;
      final ok = await repo.isStoreUsernameAvailable(username);
      if (!mounted) return;
      setState(() {
        _usernameAvailable = ok;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _usernameAvailable = false;
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _checkingUsername = false;
      });
    }
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _userNameController.dispose();
    _storeDescriptionController.dispose();
    _pinCodeController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _streetController.dispose();
    super.dispose();
  }
}

class _StatusPill extends StatelessWidget {
  final String status;
  const _StatusPill({required this.status});

  Color get _bgColor {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green.shade100;
      case 'rejected':
        return Colors.red.shade100;
      default:
        return Colors.orange.shade100;
    }
  }

  Color get _fgColor {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green.shade800;
      case 'rejected':
        return Colors.red.shade800;
      default:
        return Colors.orange.shade800;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _fgColor),
      ),
    );
  }
}