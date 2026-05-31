import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:find_ruhi/Home/models/foundItem.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class ReportItemScreen extends StatefulWidget {
  @override
  _ReportItemScreenState createState() => _ReportItemScreenState();
}

class _ReportItemScreenState extends State<ReportItemScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _itemNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _finderNameController = TextEditingController();
  final _finderPhoneController = TextEditingController();
  final _finderEmailController = TextEditingController();
  final _nidNumberController = TextEditingController();
  final _witnessNameController = TextEditingController();
  final _witnessPhoneController = TextEditingController();
  final _estimatedValueController = TextEditingController();
  final _identificationMarksController = TextEditingController();

  String? _selectedCategory;
  XFile? _selectedImage;
  Uint8List? _webImage;
  List<XFile> _proofImages = [];
  List<Uint8List> _webProofImages = [];
  DateTime? _foundDate;
  TimeOfDay? _foundTime;
  bool _isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  final List<String> _categories = [
    'Electronics',
    'Documents', 
    'Jewelry',
    'Clothing',
    'Bags',
    'Keys',
    'Money/Wallet',
    'Mobile Phone',
    'Laptop/Tablet',
    'Watch',
    'Other'
  ];

  final Map<String, IconData> _categoryIcons = {
    'Electronics': Iconsax.cpu,
    'Documents': Iconsax.document,
    'Jewelry': Iconsax.gemini,
    'Clothing': Iconsax.chart,
    'Bags': Iconsax.bag,
    'Keys': Iconsax.key,
    'Money/Wallet': Iconsax.wallet_3,
    'Mobile Phone': Iconsax.mobile,
    'Laptop/Tablet': Iconsax.monitor,
    'Watch': Iconsax.watch,
    'Other': Iconsax.box
  };

  // Replace with your ImageKit credentials
  final String _imageKitPublicKey = 'public_6w+2/cRYrWMSpM7jZGNrJOMZGa4=';
  final String _imageKitPrivateKey = 'private_D6COPOdYCKLlBbQnq3751TgXhpY=';
  final String _imageKitUrlEndpoint = 'https://ik.imagekit.io/findRuhi';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _itemNameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _finderNameController.dispose();
    _finderPhoneController.dispose();
    _finderEmailController.dispose();
    _nidNumberController.dispose();
    _witnessNameController.dispose();
    _witnessPhoneController.dispose();
    _estimatedValueController.dispose();
    _identificationMarksController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImage = pickedFile;
      });

      // For web, read bytes
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _webImage = bytes;
        });
      }
    }
  }

  Future<void> _pickProofImages() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage(
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (pickedFiles.isNotEmpty) {
      setState(() {
        _proofImages = pickedFiles;
      });

      // For web, read bytes for all images
      if (kIsWeb) {
        List<Uint8List> webImages = [];
        for (XFile file in pickedFiles) {
          final bytes = await file.readAsBytes();
          webImages.add(bytes);
        }
        setState(() {
          _webProofImages = webImages;
        });
      }
    }
  }

  Future<String> _uploadImageToImageKit(XFile imageFile, [Uint8List? webBytes]) async {
    try {
      Uint8List bytes;
      if (kIsWeb && webBytes != null) {
        bytes = webBytes;
      } else if (kIsWeb) {
        bytes = _webImage!;
      } else {
        bytes = await File(imageFile.path).readAsBytes();
      }
      
      final base64Image = base64Encode(bytes);

      final response = await http.post(
        Uri.parse('https://upload.imagekit.io/api/v1/files/upload'),
        headers: {
          'Authorization': 'Basic ${base64Encode(utf8.encode('$_imageKitPrivateKey:'))}',
        },
        body: {
          'file': base64Image,
          'fileName': 'found_item_${DateTime.now().millisecondsSinceEpoch}_${Uuid().v4().substring(0, 8)}.jpg',
          'publicKey': _imageKitPublicKey,
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return responseData['url'];
      } else {
        throw Exception('Failed to upload image');
      }
    } catch (e) {
      throw Exception('Error uploading image: $e');
    }
  }

  Future<List<String>> _uploadProofImages() async {
    List<String> proofUrls = [];
    
    for (int i = 0; i < _proofImages.length; i++) {
      final imageUrl = await _uploadImageToImageKit(
        _proofImages[i], 
        kIsWeb && i < _webProofImages.length ? _webProofImages[i] : null
      );
      proofUrls.add(imageUrl);
    }
    
    return proofUrls;
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _foundDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(Duration(days: 365)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue[600]!,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.grey[800]!,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _foundDate) {
      setState(() {
        _foundDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _foundTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue[600]!,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.grey[800]!,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _foundTime) {
      setState(() {
        _foundTime = picked;
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate() || _selectedCategory == null) {
      _showSnackBar('Please fill in all required fields', Colors.red[600]!);
      return;
    }

    if (_selectedImage == null) {
      _showSnackBar('Please select an image of the item', Colors.red[600]!);
      return;
    }

    if (_foundDate == null || _foundTime == null) {
      _showSnackBar('Please select date and time when item was found', Colors.red[600]!);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final imageUrl = await _uploadImageToImageKit(_selectedImage!);
      final proofUrls = await _uploadProofImages();

      final foundItem = {
        'id': Uuid().v4(),
        'itemName': _itemNameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'category': _selectedCategory!,
        'location': _locationController.text.trim(),
        'foundDate': '${_foundDate!.day}-${_foundDate!.month}-${_foundDate!.year}',
        'foundTime': '${_foundTime!.format(context)}',
        'finderName': _finderNameController.text.trim(),
        'finderPhone': _finderPhoneController.text.trim(),
        'finderEmail': _finderEmailController.text.trim(),
        'nidNumber': _nidNumberController.text.trim(),
        'witnessName': _witnessNameController.text.trim(),
        'witnessPhone': _witnessPhoneController.text.trim(),
        'estimatedValue': _estimatedValueController.text.trim(),
        'identificationMarks': _identificationMarksController.text.trim(),
        'imageUrl': imageUrl,
        'proofImages': proofUrls,
        'createdAt': FieldValue.serverTimestamp(),
        'reportDate': '${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}',
        'status': 'active', // For future status tracking
      };

      await FirebaseFirestore.instance
          .collection('found_items')
          .doc(foundItem['id'] as String)
          .set(foundItem);

      _showSnackBar('Item reported successfully!', Colors.green[600]!);
      _resetForm();
    } catch (e) {
      _showSnackBar('Error reporting item: $e', Colors.red[600]!);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _resetForm() {
    _itemNameController.clear();
    _descriptionController.clear();
    _locationController.clear();
    _finderNameController.clear();
    _finderPhoneController.clear();
    _finderEmailController.clear();
    _nidNumberController.clear();
    _witnessNameController.clear();
    _witnessPhoneController.clear();
    _estimatedValueController.clear();
    _identificationMarksController.clear();
    setState(() {
      _selectedCategory = null;
      _selectedImage = null;
      _webImage = null;
      _proofImages.clear();
      _webProofImages.clear();
      _foundDate = null;
      _foundTime = null;
    });
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildDateTimeSelectors() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Iconsax.calendar, color: Colors.blue[600], size: 22),
              SizedBox(width: 12),
              Text(
                'When did you find this item?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _selectDate,
                  child: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey[50],
                    ),
                    child: Row(
                      children: [
                        Icon(Iconsax.calendar, color: Colors.grey[600], size: 20),
                        SizedBox(width: 12),
                        Text(
                          _foundDate != null 
                            ? '${_foundDate!.day}/${_foundDate!.month}/${_foundDate!.year}'
                            : 'Select Date',
                          style: TextStyle(
                            color: _foundDate != null ? Colors.grey[800] : Colors.grey[500],
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: GestureDetector(
                  onTap: _selectTime,
                  child: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey[50],
                    ),
                    child: Row(
                      children: [
                        Icon(Iconsax.clock, color: Colors.grey[600], size: 20),
                        SizedBox(width: 12),
                        Text(
                          _foundTime != null 
                            ? _foundTime!.format(context)
                            : 'Select Time',
                          style: TextStyle(
                            color: _foundTime != null ? Colors.grey[800] : Colors.grey[500],
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProofUploadSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Iconsax.document_upload, color: Colors.orange[600], size: 22),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Proof Documents (Optional)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    Text(
                      'GD copy, Police report, etc.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          GestureDetector(
            onTap: _pickProofImages,
            child: Container(
              width: double.infinity,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange[200]!, width: 2, style: BorderStyle.solid),
              ),
              child: _proofImages.isEmpty
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Iconsax.document_upload, size: 40, color: Colors.orange[400]),
                      SizedBox(height: 8),
                      Text(
                        'Tap to upload proof documents',
                        style: TextStyle(
                          color: Colors.orange[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'Multiple images allowed',
                        style: TextStyle(
                          color: Colors.orange[400],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  )
                : GridView.builder(
                    padding: EdgeInsets.all(8),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: _proofImages.length,
                    itemBuilder: (context, index) {
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey[200],
                        ),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: kIsWeb
                                ? Image.memory(
                                    _webProofImages[index],
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                  )
                                : Image.file(
                                    File(_proofImages[index].path),
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                  ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _proofImages.removeAt(index);
                                    if (kIsWeb && index < _webProofImages.length) {
                                      _webProofImages.removeAt(index);
                                    }
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.red[600],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Iconsax.close_circle,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: Container(
          margin: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Iconsax.arrow_left, color: Colors.grey[800]),
          ),
        ),
        title: Text(
          'Report Found Item',
          style: TextStyle(
            color: Colors.grey[800],
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: AnimatedBuilder(
          animation: _slideAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _slideAnimation.value),
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: EdgeInsets.all(20),
                  children: [
                    // Image Upload Section (existing)
                    AnimationConfiguration.staggeredList(
                      position: 0,
                      duration: Duration(milliseconds: 600),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildImageUploadSection(),
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                    
                    // Item Name (existing input field)
                    AnimationConfiguration.staggeredList(
                      position: 1,
                      duration: Duration(milliseconds: 600),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildInputField(
                            controller: _itemNameController,
                            label: 'Item Name',
                            icon: Iconsax.box,
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return 'Please enter item name';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    
                    // Category Dropdown (existing)
                    AnimationConfiguration.staggeredList(
                      position: 2,
                      duration: Duration(milliseconds: 600),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildCategoryDropdown(),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    
                    // Description (existing)
                    AnimationConfiguration.staggeredList(
                      position: 3,
                      duration: Duration(milliseconds: 600),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildInputField(
                            controller: _descriptionController,
                            label: 'Description',
                            icon: Iconsax.document_text,
                            maxLines: 3,
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return 'Please enter description';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    // Identification Marks - NEW
                    AnimationConfiguration.staggeredList(
                      position: 4,
                      duration: Duration(milliseconds: 600),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildInputField(
                            controller: _identificationMarksController,
                            label: 'Special Identification Marks (Optional)',
                            hintText: 'Scratches, dents, serial numbers, unique features...',
                            icon: Iconsax.scan_barcode,
                            maxLines: 2,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    // Estimated Value - NEW
                    AnimationConfiguration.staggeredList(
                      position: 5,
                      duration: Duration(milliseconds: 600),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildInputField(
                            controller: _estimatedValueController,
                            label: 'Estimated Value (Optional)',
                            hintText: 'Approximate value in BDT',
                            icon: Iconsax.money,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    
                    // Location (existing)
                    AnimationConfiguration.staggeredList(
                      position: 6,
                      duration: Duration(milliseconds: 600),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildInputField(
                            controller: _locationController,
                            label: 'Location Found',
                            hintText: 'Specific location where you found the item',
                            icon: Iconsax.location,
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return 'Please enter location';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    // Date and Time Selectors - NEW
                    AnimationConfiguration.staggeredList(
                      position: 7,
                      duration: Duration(milliseconds: 600),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildDateTimeSelectors(),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    
                    // Finder Name (existing)
                    AnimationConfiguration.staggeredList(
                      position: 8,
                      duration: Duration(milliseconds: 600),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildInputField(
                            controller: _finderNameController,
                            label: 'Your Name',
                            icon: Iconsax.profile_circle,
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return 'Please enter your name';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    // NID Number - NEW
                    AnimationConfiguration.staggeredList(
                      position: 9,
                      duration: Duration(milliseconds: 600),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildInputField(
                            controller: _nidNumberController,
                            label: 'NID Number',
                            hintText: 'Your National ID number for verification',
                            icon: Iconsax.card,
                            keyboardType: TextInputType.number,

                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    
                    // Phone (existing)
                    AnimationConfiguration.staggeredList(
                      position: 10,
                      duration: Duration(milliseconds: 600),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildInputField(
                            controller: _finderPhoneController,
                            label: 'Phone Number',
                            icon: Iconsax.call,
                            keyboardType: TextInputType.phone,
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return 'Please enter phone number';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    
                    // Email (existing)
                    AnimationConfiguration.staggeredList(
                      position: 11,
                      duration: Duration(milliseconds: 600),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildInputField(
                            controller: _finderEmailController,
                            label: 'Email Address',
                            icon: Iconsax.sms,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return 'Please enter email';
                              }
                              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value!)) {
                                return 'Please enter a valid email';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    // Witness Information - NEW
                    AnimationConfiguration.staggeredList(
                      position: 12,
                      duration: Duration(milliseconds: 600),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: Container(
                            padding: EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  spreadRadius: 0,
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Iconsax.people, color: Colors.purple[600], size: 22),
                                    SizedBox(width: 12),
                                    Text(
                                      'Witness Information (Optional)',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[800],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16),
                                _buildInputField(
                                  controller: _witnessNameController,
                                  label: 'Witness Name',
                                  hintText: 'Name of person who witnessed you finding the item',
                                  icon: Iconsax.user,
                                ),
                                SizedBox(height: 16),
                                _buildInputField(
                                  controller: _witnessPhoneController,
                                  label: 'Witness Phone',
                                  hintText: 'Contact number of the witness',
                                  icon: Iconsax.call,
                                  keyboardType: TextInputType.phone,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    // Proof Documents Upload - NEW
                    AnimationConfiguration.staggeredList(
                      position: 13,
                      duration: Duration(milliseconds: 600),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildProofUploadSection(),
                        ),
                      ),
                    ),
                    SizedBox(height: 32),
                    
                    // Submit Button (existing)
                    AnimationConfiguration.staggeredList(
                      position: 14,
                      duration: Duration(milliseconds: 600),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildSubmitButton(),
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Helper method for input fields with hint text support
  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    String? hintText,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        style: TextStyle(
          fontSize: 16,
          color: Colors.grey[800],
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hintText,
          prefixIcon: Container(
            margin: EdgeInsets.all(12),
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.blue[600], size: 20),
          ),
          labelStyle: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
          hintStyle: TextStyle(
            color: Colors.grey[400],
            fontSize: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          errorStyle: TextStyle(
            color: Colors.red[600],
            fontSize: 12,
          ),
        ),
      ),
    );
  }


  Widget _buildImageUploadSection() {
    return Container(
      height: 240,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            Colors.blue.withOpacity(0.05),
            Colors.purple.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Colors.grey.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _pickImage,
          borderRadius: BorderRadius.circular(20),
          child: _selectedImage != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    children: [
                      kIsWeb && _webImage != null
                          ? Image.memory(
                              _webImage!,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                            )
                          : !kIsWeb
                              ? Image.file(
                                  File(_selectedImage!.path),
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                )
                              : Container(),
                      Positioned(
                        top: 16,
                        right: 16,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: IconButton(
                            onPressed: _pickImage,
                            icon: Icon(Iconsax.edit, color: Colors.blue[600]),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blue[600]!, Colors.purple[600]!],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Iconsax.camera,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Add Photo',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Tap to select a clear image of the item',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            Colors.white,
            Colors.grey[50]!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: _selectedCategory,
        decoration: InputDecoration(
          labelText: 'Category',
          labelStyle: TextStyle(
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Container(
            padding: EdgeInsets.all(12),
            child: Icon(
              _selectedCategory != null 
                  ? _categoryIcons[_selectedCategory!] 
                  : Iconsax.category,
              color: Colors.grey[600],
              size: 22,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        ),
        validator: (value) {
          if (value == null) {
            return 'Please select a category';
          }
          return null;
        },
        items: _categories.map((category) {
          return DropdownMenuItem(
            value: category,
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue[100]!, Colors.purple[100]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _categoryIcons[category],
                    size: 18,
                    color: Colors.blue[700],
                  ),
                ),
                SizedBox(width: 12),
                Text(
                  category,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            _selectedCategory = value;
          });
        },
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [Colors.blue[600]!, Colors.purple[600]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.4),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isLoading
            ? CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.add_circle, color: Colors.white, size: 24),
                  SizedBox(width: 12),
                  Text(
                    'Report Found Item',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

