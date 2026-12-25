import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartCropAdvisorApp());
}

class SmartCropAdvisorApp extends StatelessWidget {
  const SmartCropAdvisorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Crop Advisor AI',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

// ================= HOME SCREEN =================

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F0),
      appBar: AppBar(
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        title: const Text(
          'Smart Crop Advisor AI',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.green.shade700,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.agriculture, color: Colors.white, size: 55),
                  SizedBox(height: 12),
                  Text(
                    'Welcome, Farmer!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Your AI-powered farming assistant',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Explore Services',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            _serviceCard(
              icon: Icons.camera_alt,
              title: 'Crop Disease Detection',
              description: 'Identify possible crop diseases from a leaf photo.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DiseaseDetectionScreen(),
                  ),
                );
              },
            ),
            _serviceCard(
              icon: Icons.grass,
              title: 'Crop Information',
              description: 'Explore crop growing periods and basic information.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CropInformationScreen(),
                  ),
                );
              },
            ),
            _serviceCard(
              icon: Icons.eco,
              title: 'Fertilizer Information',
              description: 'Explore organic and chemical fertilizer guidance.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FertilizerInformationScreen(),
                  ),
                );
              },
            ),
            _serviceCard(
              icon: Icons.currency_rupee,
              title: 'Investment Calculator',
              description: 'Estimate farming costs and expected investment.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const InvestmentCalculatorScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                'Smart Farming • Better Decisions • Healthy Crops',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _serviceCard({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      color: Colors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade100,
          child: Icon(icon, color: Colors.green.shade800),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(description),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

// ================= CROP INFORMATION DATA =================

final Map<String, Map<String, dynamic>> cropData = {
  'Rice': {
    'duration': '100–150 days',
    'season': 'Kharif and Rabi',
    'soil': 'Clayey and loamy soil',
    'water': 'Requires regular water supply',
    'harvest': 'Harvest when grains turn golden yellow.',
  },
  'Wheat': {
    'duration': '100–120 days',
    'season': 'Rabi',
    'soil': 'Well-drained loamy soil',
    'water': 'Moderate irrigation',
    'harvest': 'Harvest when plants turn golden yellow.',
  },
  'Cotton': {
    'duration': '150–180 days',
    'season': 'Kharif',
    'soil': 'Black cotton soil',
    'water': 'Moderate water requirement',
    'harvest': 'Pick when cotton bolls open fully.',
  },
  'Sugarcane': {
    'duration': '10–18 months',
    'season': 'Varies by region',
    'soil': 'Deep, fertile loamy soil',
    'water': 'High water requirement',
    'harvest': 'Harvest when the crop reaches maturity.',
  },
  'Tomato': {
    'duration': '90–120 days',
    'season': 'Varies by region',
    'soil': 'Well-drained sandy loam',
    'water': 'Regular and consistent irrigation',
    'harvest': 'Harvest when fruits reach the desired maturity.',
  },
  'Corn (Maize)': {
    'duration': '90–120 days',
    'season': 'Kharif, Rabi and Zaid',
    'soil': 'Well-drained fertile loamy soil',
    'water': 'Moderate water requirement',
    'harvest': 'Harvest when kernels become mature.',
  },
};

// ================= FERTILIZER INFORMATION DATA =================

final Map<String, Map<String, dynamic>> fertilizerData = {
  'Rice': {
    'organic': ['Farmyard manure (FYM)', 'Compost', 'Green manure'],
    'chemical': ['Urea', 'DAP', 'MOP (Muriate of Potash)'],
    'note': 'Apply fertilizers based on soil testing and crop growth stage.',
  },
  'Wheat': {
    'organic': ['Farmyard manure (FYM)', 'Vermicompost', 'Compost'],
    'chemical': ['Urea', 'DAP', 'MOP'],
    'note': 'Nitrogen application should be adjusted according to crop stage.',
  },
  'Cotton': {
    'organic': ['Farmyard manure', 'Vermicompost', 'Compost'],
    'chemical': ['Urea', 'DAP', 'MOP'],
    'note': 'Nutrient requirements vary with soil type and cotton variety.',
  },
  'Sugarcane': {
    'organic': ['Press mud', 'Farmyard manure', 'Compost'],
    'chemical': ['Urea', 'DAP', 'MOP'],
    'note': 'Split fertilizer applications according to crop growth stages.',
  },
  'Tomato': {
    'organic': ['Vermicompost', 'Farmyard manure', 'Neem cake'],
    'chemical': ['Urea', 'DAP', 'MOP'],
    'note': 'Maintain balanced nitrogen, phosphorus and potassium nutrition.',
  },
  'Corn (Maize)': {
    'organic': ['Farmyard manure', 'Compost', 'Vermicompost'],
    'chemical': ['Urea', 'DAP', 'MOP'],
    'note': 'Apply nitrogen in split doses based on crop growth.',
  },
};

// ================= DISEASE INFORMATION HELPER =================

Map<String, dynamic> _diseaseInfo(
  String crop,
  String disease,
  List<String> symptoms, {
  String category = 'fungal',
}) {
  final List<String> causes;
  final List<String> treatment;
  final List<String> prevention;

  switch (category) {
    case 'healthy':
      causes = [
        'No visible disease symptoms are represented by this healthy classification.',
        'The image appears consistent with a healthy crop, but image-based assessment is not a complete field diagnosis.',
      ];
      treatment = [
        'No disease treatment is indicated by this classification.',
        'Continue normal crop care, balanced nutrition, and suitable irrigation.',
        'Monitor the crop for any new symptoms or pest activity.',
      ];
      prevention = [
        'Use quality seeds or healthy planting material.',
        'Maintain field sanitation and suitable crop spacing.',
        'Inspect plants regularly throughout the growing season.',
      ];
      break;

    case 'pest':
      causes = [
        'Symptoms may be associated with insect or mite feeding.',
        'Pest populations can increase under favorable weather and crop conditions.',
        'Confirm the pest by inspecting leaves, stems, and other affected plant parts.',
      ];
      treatment = [
        'Inspect plants to confirm the pest and estimate its population.',
        'Use suitable cultural or biological control methods where available.',
        'Use pesticides only when locally recommended and follow the product label and expert guidance.',
      ];
      prevention = [
        'Monitor crops regularly for early signs of infestation.',
        'Conserve beneficial insects and avoid unnecessary broad-spectrum pesticide use.',
        'Remove suitable weed or volunteer-crop hosts where practical.',
      ];
      break;

    case 'virus':
      causes = [
        'Symptoms may be associated with a plant virus.',
        'Viruses may spread through insect vectors, infected planting material, or contaminated tools, depending on the disease.',
        'A field diagnosis or laboratory confirmation may be needed to identify the exact virus.',
      ];
      treatment = [
        'There is generally no curative treatment for a virus-infected plant.',
        'Remove severely infected plants where recommended by local agricultural experts.',
        'Manage known insect vectors using locally recommended integrated pest-management methods.',
      ];
      prevention = [
        'Use certified healthy seeds or planting material.',
        'Grow resistant or tolerant varieties where available.',
        'Disinfect tools when appropriate and monitor insect vectors.',
      ];
      break;

    case 'bacterial':
      causes = [
        'Symptoms may be associated with bacterial infection.',
        'Bacteria can spread through infected seeds, plant debris, water splash, or contaminated tools, depending on the disease.',
        'Warm, wet, or humid conditions may favor some bacterial diseases.',
      ];
      treatment = [
        'Remove and safely manage severely infected plant material where practical.',
        'Avoid working among wet plants and reduce unnecessary leaf wetness.',
        'Consult a local agricultural expert before selecting any crop-protection product.',
      ];
      prevention = [
        'Use certified disease-free seeds or planting material.',
        'Practice crop rotation and field sanitation where suitable.',
        'Clean tools and manage irrigation to reduce disease spread.',
      ];
      break;

    default:
      causes = [
        'Symptoms may be associated with a fungal or fungus-like plant pathogen.',
        'Weather, crop density, susceptible varieties, and infected crop residues can influence disease development.',
        'The exact causal organism should be confirmed when symptoms are unclear.',
      ];
      treatment = [
        'Remove heavily infected plant material where practical and permitted.',
        'Use resistant or tolerant varieties where available.',
        'Consult a local agricultural expert before selecting a fungicide or other treatment.',
      ];
      prevention = [
        'Use healthy seeds or planting material.',
        'Practice crop rotation and manage infected crop residues where suitable.',
        'Maintain suitable plant spacing and monitor crops regularly.',
      ];
  }

  return {
    'crop': crop,
    'disease': disease,
    'symptoms': symptoms,
    'causes': causes,
    'treatment': treatment,
    'prevention': prevention,
  };
}

// ================= ALL 45 DISEASE CLASSES =================

Map<String, Map<String, dynamic>> diseaseInformation = {
  "Corn_Blight": _diseaseInfo("Corn (Maize)", "Corn Blight", [
    "Long brown or tan lesions develop on leaves.",
    "Lesions may enlarge and merge; severely affected leaves can dry.",
    "Disease severity may increase in warm, humid conditions.",
  ]),
  "Corn_Common_Rust": _diseaseInfo("Corn (Maize)", "Common Rust", [
    "Small reddish-brown raised pustules appear on leaves.",
    "Pustules may occur on both leaf surfaces.",
    "Severe infection can cause yellowing and leaf drying.",
  ]),
  "Corn_Gray_Leaf_Spot": _diseaseInfo("Corn (Maize)", "Gray Leaf Spot", [
    "Long rectangular gray or brown lesions develop between leaf veins.",
    "Lesions may expand and merge.",
    "Severe infection can cause premature leaf drying.",
  ]),
  "Corn_Healthy": _diseaseInfo(
    "Corn (Maize)",
    "Healthy Corn",
    [
      "Leaves are generally green and well developed.",
      "No obvious disease lesions or unusual discoloration are visible.",
      "Plants show normal growth.",
    ],
    category: 'healthy',
  ),
  "Cotton_bacterial_blight": _diseaseInfo(
    "Cotton",
    "Bacterial Blight",
    [
      "Angular water-soaked spots appear on leaves.",
      "Dark lesions may develop along veins.",
      "Affected leaves may dry or fall.",
    ],
    category: 'bacterial',
  ),
  "Cotton_curl_virus": _diseaseInfo(
    "Cotton",
    "Cotton Leaf Curl Virus",
    [
      "Leaves curl upward or downward and may become smaller.",
      "Veins may become thickened; leaf-like growths can appear underneath.",
      "Plants may become stunted.",
    ],
    category: 'virus',
  ),
  "Cotton_fussarium_wilt": _diseaseInfo("Cotton", "Fusarium Wilt", [
    "Leaves yellow and branches may wilt.",
    "Brown discoloration may be visible inside vascular tissues.",
    "Severe infection can cause plant death.",
  ]),
  "Cotton_healthy": _diseaseInfo(
    "Cotton",
    "Healthy Cotton",
    [
      "Leaves are generally green and well formed.",
      "Plants show normal branching and growth.",
      "No obvious disease symptoms are visible.",
    ],
    category: 'healthy',
  ),
  "Rice_Bacterial Leaf Blight": _diseaseInfo(
    "Rice",
    "Bacterial Leaf Blight",
    [
      "Yellowing often begins near leaf tips or edges.",
      "Long yellow-to-whitish lesions develop along leaves.",
      "Leaves may dry under severe infection.",
    ],
    category: 'bacterial',
  ),
  "Rice_Brown Spot": _diseaseInfo("Rice", "Brown Spot", [
    "Small circular or oval brown spots appear on leaves.",
    "Spots may have gray centers and dark margins.",
    "Severe infection can affect grain quality.",
  ]),
  "Rice_Healthy Rice Leaf": _diseaseInfo(
    "Rice",
    "Healthy Rice Leaf",
    [
      "Leaves are generally green and intact.",
      "No obvious brown spots or disease lesions are visible.",
      "Plants show normal growth.",
    ],
    category: 'healthy',
  ),
  "Rice_Leaf Blast": _diseaseInfo("Rice", "Rice Leaf Blast", [
    "Spindle-shaped lesions develop with gray centers and brown margins.",
    "Lesions may enlarge along leaves.",
    "Severe infection can cause leaves to dry.",
  ]),
  "Rice_Leaf scald": _diseaseInfo("Rice", "Leaf Scald", [
    "Large lesions develop from leaf tips or margins.",
    "Lesions may show alternating light and dark bands.",
    "Affected leaves can become dry and scorched.",
  ]),
  "Rice_Sheath Blight": _diseaseInfo("Rice", "Sheath Blight", [
    "Oval greenish-gray lesions appear on leaf sheaths.",
    "Lesions often develop near the waterline and may spread upward.",
    "Severely affected leaves may dry.",
  ]),
  "Sugarcane_Healthy": _diseaseInfo(
    "Sugarcane",
    "Healthy Sugarcane",
    [
      "Leaves are generally green and upright.",
      "Stalks show normal growth.",
      "No obvious disease symptoms are visible.",
    ],
    category: 'healthy',
  ),
  "Sugarcane_Mosaic": _diseaseInfo(
    "Sugarcane",
    "Sugarcane Mosaic",
    [
      "Light and dark green mosaic patterns appear on leaves.",
      "Yellow streaks may develop.",
      "Plants may show reduced growth.",
    ],
    category: 'virus',
  ),
  "Sugarcane_RedRot": _diseaseInfo("Sugarcane", "Red Rot", [
    "Internal stalk tissues develop red discoloration.",
    "White patches may appear within affected red tissue.",
    "Stalks may become dry or hollow.",
  ]),
  "Sugarcane_Rust": _diseaseInfo("Sugarcane", "Sugarcane Rust", [
    "Small yellowish spots appear on leaves.",
    "Orange-brown rust pustules may develop.",
    "Severe infection can cause leaf drying.",
  ]),
  "Sugarcane_Yellow": _diseaseInfo("Sugarcane", "Yellow Leaf Disease", [
    "Yellowing may develop along the leaf midrib.",
    "Leaf tips may become yellow or dry.",
    "Plants may show reduced growth.",
  ]),
  "Tomato_Bacterial_spot": _diseaseInfo(
    "Tomato",
    "Bacterial Spot",
    [
      "Small dark spots develop on leaves.",
      "Spots may have yellow halos.",
      "Dark raised spots may also develop on fruits.",
    ],
    category: 'bacterial',
  ),
  "Tomato_Early_blight": _diseaseInfo("Tomato", "Early Blight", [
    "Brown spots with concentric rings develop on leaves.",
    "Older leaves are often affected first.",
    "Yellowing and leaf drop may occur.",
  ]),
  "Tomato_Late_blight": _diseaseInfo("Tomato", "Late Blight", [
    "Large irregular water-soaked lesions appear on leaves.",
    "White growth may appear on leaf undersides in humid conditions.",
    "Brown lesions may develop on stems and fruits.",
  ]),
  "Tomato_Leaf_Mold": _diseaseInfo("Tomato", "Leaf Mold", [
    "Pale yellow patches appear on upper leaf surfaces.",
    "Olive-green or gray mold growth may occur underneath leaves.",
    "Affected leaves may curl and dry.",
  ]),
  "Tomato_Septoria_leaf_spot": _diseaseInfo(
    "Tomato",
    "Septoria Leaf Spot",
    [
      "Small circular spots with dark margins develop on leaves.",
      "Spots may have gray or tan centers.",
      "Older leaves often become affected first.",
    ],
  ),
  "Tomato_Spider_mites Two-spotted_spider_mite": _diseaseInfo(
    "Tomato",
    "Two-Spotted Spider Mite",
    [
      "Tiny yellow or white speckles appear on leaves.",
      "Fine webbing may be visible on leaf undersides.",
      "Leaves may turn bronze and dry.",
    ],
    category: 'pest',
  ),
  "Tomato_Target_Spot": _diseaseInfo("Tomato", "Target Spot", [
    "Circular brown lesions with concentric rings develop.",
    "Spots may appear on leaves, stems, and fruits.",
    "Severe infection can cause leaf drop.",
  ]),
  "Tomato_Tomato_Yellow_Leaf_Curl_Virus": _diseaseInfo(
    "Tomato",
    "Tomato Yellow Leaf Curl Virus",
    [
      "Leaves curl upward and become smaller.",
      "Leaves may turn yellow.",
      "Plants become stunted and fruit production may decline.",
    ],
    category: 'virus',
  ),
  "Tomato_Tomato_mosaic_virus": _diseaseInfo(
    "Tomato",
    "Tomato Mosaic Virus",
    [
      "Light and dark green mosaic patterns appear on leaves.",
      "Leaves may become distorted.",
      "Plant growth and fruit development may be affected.",
    ],
    category: 'virus',
  ),
  "Tomato_healthy": _diseaseInfo(
    "Tomato",
    "Healthy Tomato",
    [
      "Leaves are generally green and well formed.",
      "No obvious disease spots or unusual curling are visible.",
      "Plants show normal growth and fruit development.",
    ],
    category: 'healthy',
  ),
  "Tomato_powdery_mildew": _diseaseInfo("Tomato", "Powdery Mildew", [
    "White powdery patches appear on leaf surfaces.",
    "Leaves may yellow and dry.",
    "Severe infection can reduce plant vigor.",
  ]),
  "Wheat_Aphid": _diseaseInfo(
    "Wheat",
    "Aphid Infestation",
    [
      "Small insects may cluster on leaves and stems.",
      "Leaves may yellow or curl.",
      "Sticky honeydew may appear on plants.",
    ],
    category: 'pest',
  ),
  "Wheat_Black Rust": _diseaseInfo("Wheat", "Black Rust (Stem Rust)", [
    "Dark reddish-brown pustules develop on stems and leaves.",
    "Pustules may become black near crop maturity.",
    "Severe infection can weaken stems.",
  ]),
  "Wheat_Blast": _diseaseInfo("Wheat", "Wheat Blast", [
    "Spikelets may become bleached or white.",
    "Partially or completely white grain heads may develop.",
    "The neck of the spike may show darkened areas.",
  ]),
  "Wheat_Brown Rust": _diseaseInfo("Wheat", "Brown Rust (Leaf Rust)", [
    "Small orange-brown pustules appear on leaves.",
    "Pustules are often scattered across leaf surfaces.",
    "Severe infection can reduce green leaf area.",
  ]),
  "Wheat_Common Root Rot": _diseaseInfo("Wheat", "Common Root Rot", [
    "Roots may show brown or black discoloration.",
    "Plants may appear stunted or yellow.",
    "Affected plants may produce fewer tillers.",
  ]),
  "Wheat_Fusarium Head Blight": _diseaseInfo(
    "Wheat",
    "Fusarium Head Blight",
    [
      "Individual spikelets may become prematurely bleached.",
      "Pink or orange fungal growth may appear in humid conditions.",
      "Shriveled or lightweight grains may develop.",
    ],
  ),
  "Wheat_Healthy": _diseaseInfo(
    "Wheat",
    "Healthy Wheat",
    [
      "Leaves are generally green.",
      "Stems are upright and well developed.",
      "No obvious disease lesions or pest damage are visible.",
    ],
    category: 'healthy',
  ),
  "Wheat_Leaf Blight": _diseaseInfo("Wheat", "Leaf Blight", [
    "Brown or yellow lesions develop on leaves.",
    "Lesions may expand and merge.",
    "Severely affected leaves may dry prematurely.",
  ]),
  "Wheat_Mildew": _diseaseInfo("Wheat", "Powdery Mildew", [
    "White powdery patches appear on leaves and stems.",
    "Patches may become gray as disease progresses.",
    "Leaves may yellow and dry.",
  ]),
  "Wheat_Mite": _diseaseInfo(
    "Wheat",
    "Wheat Mite Infestation",
    [
      "Fine pale stippling may appear on leaves.",
      "Leaves may become yellow or bronze.",
      "Plant growth may be affected in severe infestations.",
    ],
    category: 'pest',
  ),
  "Wheat_Septoria": _diseaseInfo("Wheat", "Septoria Leaf Disease", [
    "Brown or gray lesions develop on leaves.",
    "Small dark fruiting bodies may appear within lesions.",
    "Severe infection can cause premature leaf drying.",
  ]),
  "Wheat_Smut": _diseaseInfo("Wheat", "Wheat Smut", [
    "Grain heads may contain dark masses of spores.",
    "Infected kernels may be replaced by black powdery material.",
    "Some infected plants may show distorted heads.",
  ]),
  "Wheat_Stem fly": _diseaseInfo(
    "Wheat",
    "Stem Fly Infestation",
    [
      "Central shoots may wilt or dry.",
      "Dead-heart symptoms may occur.",
      "Plants may show reduced tillering and growth.",
    ],
    category: 'pest',
  ),
  "Wheat_Tan spot": _diseaseInfo("Wheat", "Tan Spot", [
    "Tan or brown oval lesions develop on leaves.",
    "Lesions may develop yellow borders.",
    "Dark spots may appear in lesion centers.",
  ]),
  "Wheat_Yellow Rust": _diseaseInfo("Wheat", "Yellow Rust (Stripe Rust)", [
    "Yellow-orange pustules appear in stripes along leaves.",
    "Leaves may turn yellow and dry.",
    "Severe infection can reduce grain development.",
  ]),
};

// ================= DISEASE DETECTION SCREEN =================

class DiseaseDetectionScreen extends StatefulWidget {
  const DiseaseDetectionScreen({super.key});

  @override
  State<DiseaseDetectionScreen> createState() =>
      _DiseaseDetectionScreenState();
}

class _DiseaseDetectionScreenState extends State<DiseaseDetectionScreen> {
  final ImagePicker _picker = ImagePicker();

  Interpreter? _interpreter;
  List<String> _classNames = [];

  final List<File> _selectedImages = [];
  final List<Map<String, dynamic>> _predictionResults = [];

  bool _loadingModel = true;
  bool _predicting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadModel();
  }

  Future<void> _loadModel() async {
    final bundle = DefaultAssetBundle.of(context);

    try {
      final interpreter = await Interpreter.fromAsset(
        'assets/models/crop_disease_model.tflite',
      );

      final labels = await bundle.loadString(
        'assets/models/class_names.txt',
      );

      final names = labels
          .split(RegExp(r'\r?\n'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final outputShape = interpreter.getOutputTensor(0).shape;

      if (names.length != outputShape.last) {
        interpreter.close();
        throw Exception('Model output and class label count do not match.');
      }

      if (!mounted) {
        interpreter.close();
        return;
      }

      setState(() {
        _interpreter = interpreter;
        _classNames = names;
        _loadingModel = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingModel = false;
          _error = 'Unable to load AI model: $e';
        });
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_predicting || _loadingModel) return;

    try {
      List<XFile> pickedImages = [];

      if (source == ImageSource.gallery) {
        pickedImages = await _picker.pickMultiImage(imageQuality: 95);
      } else {
        final XFile? picked = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 95,
        );

        if (picked != null) {
          pickedImages = [picked];
        }
      }

      if (pickedImages.isEmpty || !mounted) return;

      final newFiles = pickedImages
          .map((image) => File(image.path))
          .toList();

      setState(() {
        _selectedImages.addAll(newFiles);
        _error = null;
        _predicting = true;
      });

      await _analyzePendingImages();
    } catch (e) {
      if (mounted) {
        setState(() {
          _predicting = false;
          _error = 'Image selection failed: $e';
        });
      }
    }
  }

  Future<void> _analyzePendingImages() async {
    try {
      for (int i = _predictionResults.length;
          i < _selectedImages.length;
          i++) {
        if (!mounted) return;

        final file = _selectedImages[i];
        final result = await _predictImage(file);

        if (!mounted) return;

        setState(() {
          _predictionResults.add({
            'file': file,
            ...result,
          });
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Image analysis failed: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _predicting = false;
        });
      }
    }
  }

  void _removeImage(int index) {
    if (_predicting) return;

    if (index < 0 || index >= _selectedImages.length) return;

    setState(() {
      _selectedImages.removeAt(index);

      if (index < _predictionResults.length) {
        _predictionResults.removeAt(index);
      }

      _error = null;
    });
  }

  void _clearAllImages() {
    if (_predicting) return;

    setState(() {
      _selectedImages.clear();
      _predictionResults.clear();
      _error = null;
    });
  }

  Future<void> _reanalyzeImages() async {
    if (_predicting || _selectedImages.isEmpty) return;

    setState(() {
      _predictionResults.clear();
      _predicting = true;
      _error = null;
    });

    await _analyzePendingImages();
  }

  Future<Map<String, dynamic>> _predictImage(File file) async {
    if (_interpreter == null) {
      return {'error': 'AI model is not ready.'};
    }

    try {
      final bytes = await file.readAsBytes();
      final decoded = img.decodeImage(bytes);

      if (decoded == null) {
        throw Exception('Unable to read this image.');
      }

      final resized = img.copyResize(
        decoded,
        width: 160,
        height: 160,
        interpolation: img.Interpolation.linear,
      );

      final input = Float32List(160 * 160 * 3);
      int index = 0;

      for (int y = 0; y < 160; y++) {
        for (int x = 0; x < 160; x++) {
          final pixel = resized.getPixel(x, y);

          input[index++] = pixel.r.toDouble();
          input[index++] = pixel.g.toDouble();
          input[index++] = pixel.b.toDouble();
        }
      }

      final inputTensor = input.reshape([1, 160, 160, 3]);

      final output = List.generate(
        1,
        (_) => List<double>.filled(_classNames.length, 0),
      );

      _interpreter!.run(inputTensor, output);

      final scores = output[0];
      int bestIndex = 0;

      for (int i = 1; i < scores.length; i++) {
        if (scores[i] > scores[bestIndex]) {
          bestIndex = i;
        }
      }

      return {
        'prediction': _classNames[bestIndex],
        'confidence': scores[bestIndex] * 100,
      };
    } catch (e) {
      return {'error': 'Prediction failed: $e'};
    }
  }

  Widget _buildDiseaseInformationCard(String prediction) {
    final info = diseaseInformation[prediction];

    if (info == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Detailed information for this disease will be available soon.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    Widget informationSection(
      String title,
      List items,
      IconData icon,
    ) {
      return ExpansionTile(
        leading: Icon(icon, color: Colors.green),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        children: items.map<Widget>((item) {
          return ListTile(
            leading: const Icon(
              Icons.check_circle_outline,
              color: Colors.green,
              size: 20,
            ),
            title: Text(item.toString()),
          );
        }).toList(),
      );
    }

    return Card(
      color: Colors.white,
      elevation: 2,
      margin: const EdgeInsets.only(top: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Disease Information',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('Crop: ${info['crop']}'),
            Text('Disease: ${info['disease']}'),
            const Divider(),
            informationSection(
              'Symptoms',
              info['symptoms'],
              Icons.warning_amber,
            ),
            informationSection(
              'Possible Causes',
              info['causes'],
              Icons.biotech,
            ),
            informationSection(
              'Recommended Management',
              info['treatment'],
              Icons.medical_services,
            ),
            informationSection(
              'Prevention Methods',
              info['prevention'],
              Icons.shield,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _interpreter?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F0),
      appBar: AppBar(
        title: const Text('Crop Disease Detection'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const Icon(
              Icons.document_scanner,
              size: 65,
              color: Colors.green,
            ),
            const SizedBox(height: 12),
            const Text(
              'AI Crop Disease Detector',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Take a photo or select multiple crop leaf images to identify their predicted categories.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            if (_loadingModel)
              const CircularProgressIndicator()
            else if (_selectedImages.isEmpty)
              Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: const Icon(
                  Icons.add_a_photo,
                  size: 75,
                  color: Colors.green,
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.photo_library,
                      size: 35,
                      color: Colors.green,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_selectedImages.length} image(s) selected',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      '${_predictionResults.length} image(s) analyzed',
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 22),

            if (_error != null)
              Text(
                _error!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),

            if (!_loadingModel)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _predicting
                          ? null
                          : () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Camera'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _predicting
                          ? null
                          : () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: Text(
                        _selectedImages.isEmpty
                            ? 'Gallery'
                            : 'Add More Photos',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade100,
                        foregroundColor: Colors.green.shade900,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),

            if (_selectedImages.isNotEmpty) ...[
              const SizedBox(height: 22),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Selected Images',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _predicting ? null : _reanalyzeImages,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Re-analyze'),
                  ),
                ],
              ),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _predicting ? null : _clearAllImages,
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  label: const Text(
                    'Clear All Images',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ],

            if (_predicting) ...[
              const SizedBox(height: 20),
              const CircularProgressIndicator(),
              const SizedBox(height: 10),
              Text(
                'Analyzing images... '
                '${_predictionResults.length}/${_selectedImages.length}',
              ),
            ],

            if (_selectedImages.isNotEmpty) ...[
              const SizedBox(height: 20),
              ..._selectedImages.asMap().entries.map((entry) {
                final index = entry.key;
                final file = entry.value;

                final result = index < _predictionResults.length
                    ? _predictionResults[index]
                    : null;

                final prediction = result?['prediction'] as String?;
                final confidence = result?['confidence'] as double?;
                final predictionError = result?['error'] as String?;

                return Card(
                  color: Colors.white,
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 20),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Image ${index + 1}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: _predicting
                                  ? null
                                  : () => _removeImage(index),
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              tooltip: 'Remove image',
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            file,
                            height: 210,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (result == null)
                          const Center(
                            child: Text('Waiting for analysis...'),
                          )
                        else if (predictionError != null)
                          Text(
                            predictionError,
                            style: const TextStyle(color: Colors.red),
                          )
                        else ...[
                          const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 36,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Prediction Result',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            prediction ?? 'Unknown',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 17,
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Model score: '
                            '${confidence?.toStringAsFixed(2) ?? 'N/A'}%',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'AI predictions are estimates. Confirm results with a local agricultural expert before applying treatments.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                          if (prediction != null)
                            _buildDiseaseInformationCard(prediction),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}

// ================= CROP INFORMATION SCREEN =================

class CropInformationScreen extends StatelessWidget {
  const CropInformationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F0),
      appBar: AppBar(
        title: const Text('Crop Information'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: cropData.keys.map((crop) {
          return Card(
            color: Colors.white,
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 14),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: Colors.green.shade100,
                child: const Icon(Icons.grass, color: Colors.green),
              ),
              title: Text(
                crop,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  'Growing duration: ${cropData[crop]!['duration']}',
                ),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CropDetailsScreen(crop: crop),
                  ),
                );
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ================= CROP DETAILS SCREEN =================

class CropDetailsScreen extends StatelessWidget {
  final String crop;

  const CropDetailsScreen({super.key, required this.crop});

  @override
  Widget build(BuildContext context) {
    final details = cropData[crop]!;

    Widget detailCard(String title, String value, IconData icon) {
      return Card(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          leading: Icon(icon, color: Colors.green.shade700, size: 30),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(value, style: const TextStyle(fontSize: 15)),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F0),
      appBar: AppBar(
        title: Text(crop),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(Icons.agriculture, size: 70, color: Colors.green),
          const SizedBox(height: 12),
          Center(
            child: Text(
              crop,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 22),
          detailCard('Growing Duration', details['duration'], Icons.calendar_month),
          detailCard('Growing Season', details['season'], Icons.wb_sunny),
          detailCard('Soil Requirements', details['soil'], Icons.landscape),
          detailCard('Water Requirements', details['water'], Icons.water_drop),
          detailCard('Harvesting Information', details['harvest'], Icons.agriculture),
        ],
      ),
    );
  }
}

// ================= FERTILIZER INFORMATION SCREEN =================

class FertilizerInformationScreen extends StatelessWidget {
  const FertilizerInformationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F0),
      appBar: AppBar(
        title: const Text('Fertilizer Information'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: fertilizerData.keys.map((crop) {
          return Card(
            color: Colors.white,
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 14),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: Colors.green.shade100,
                child: const Icon(Icons.eco, color: Colors.green),
              ),
              title: Text(
                crop,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              subtitle: const Text('View organic and chemical fertilizers'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FertilizerDetailsScreen(crop: crop),
                  ),
                );
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ================= FERTILIZER DETAILS SCREEN =================

class FertilizerDetailsScreen extends StatelessWidget {
  final String crop;

  const FertilizerDetailsScreen({super.key, required this.crop});

  @override
  Widget build(BuildContext context) {
    final details = fertilizerData[crop]!;

    Widget fertilizerSection(String title, List items, IconData icon) {
      return Card(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 14),
        child: ExpansionTile(
          leading: Icon(icon, color: Colors.green.shade700),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          children: items.map<Widget>((item) {
            return ListTile(
              leading: const Icon(
                Icons.check_circle_outline,
                color: Colors.green,
              ),
              title: Text(item.toString()),
            );
          }).toList(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F0),
      appBar: AppBar(
        title: Text('$crop Fertilizers'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(Icons.eco, size: 70, color: Colors.green),
          const SizedBox(height: 12),
          Center(
            child: Text(
              crop,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 22),
          fertilizerSection(
            'Organic Fertilizers',
            details['organic'],
            Icons.compost,
          ),
          fertilizerSection(
            'Chemical Fertilizers',
            details['chemical'],
            Icons.science,
          ),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Important Note',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(details['note']),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================= INVESTMENT STORAGE =================

class InvestmentStorage {
  static const String storageKey = 'saved_investments';

  static Future<List<Map<String, dynamic>>> getInvestments() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(storageKey);

    if (savedData == null) return [];

    final List<dynamic> decoded = jsonDecode(savedData);

    return decoded
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<void> saveInvestments(
    List<Map<String, dynamic>> investments,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(storageKey, jsonEncode(investments));
  }

  static Future<void> saveInvestment(
    Map<String, dynamic> investment,
  ) async {
    final investments = await getInvestments();

    final index = investments.indexWhere(
      (item) => item['id'] == investment['id'],
    );

    if (index == -1) {
      investments.insert(0, investment);
    } else {
      investments[index] = investment;
    }

    await saveInvestments(investments);
  }

  static Future<void> deleteInvestment(String id) async {
    final investments = await getInvestments();

    investments.removeWhere((item) => item['id'] == id);

    await saveInvestments(investments);
  }

  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKey);
  }
}

// ================= INVESTMENT CALCULATOR SCREEN =================

class InvestmentCalculatorScreen extends StatefulWidget {
  const InvestmentCalculatorScreen({super.key});

  @override
  State<InvestmentCalculatorScreen> createState() =>
      _InvestmentCalculatorScreenState();
}

class _InvestmentCalculatorScreenState
    extends State<InvestmentCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _areaController = TextEditingController();

  final TextEditingController _seedsController = TextEditingController();
  final TextEditingController _fertilizerController = TextEditingController();
  final TextEditingController _pesticideController = TextEditingController();
  final TextEditingController _labourController = TextEditingController();
  final TextEditingController _irrigationController = TextEditingController();
  final TextEditingController _machineryController = TextEditingController();
  final TextEditingController _landPreparationController =
      TextEditingController();
  final TextEditingController _transportController = TextEditingController();
  final TextEditingController _otherController = TextEditingController();

  final TextEditingController _yieldController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  final List<String> _crops = [
    'Rice',
    'Wheat',
    'Cotton',
    'Sugarcane',
    'Tomato',
    'Corn (Maize)',
    'Other',
  ];

  String _selectedCrop = 'Rice';
  String? _recordId;

  double _totalInvestment = 0;
  double _investmentPerAcre = 0;
  double _expectedRevenue = 0;
  double _expectedProfit = 0;
  double _profitPerAcre = 0;

  bool _calculated = false;

  @override
  void dispose() {
    _areaController.dispose();
    _seedsController.dispose();
    _fertilizerController.dispose();
    _pesticideController.dispose();
    _labourController.dispose();
    _irrigationController.dispose();
    _machineryController.dispose();
    _landPreparationController.dispose();
    _transportController.dispose();
    _otherController.dispose();
    _yieldController.dispose();
    _priceController.dispose();

    super.dispose();
  }

  double _readValue(TextEditingController controller) {
    return double.tryParse(controller.text.trim()) ?? 0;
  }

  String? _validateNumber(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Please enter a value' : null;
    }

    final number = double.tryParse(value.trim());

    if (number == null || !number.isFinite || number < 0) {
      return 'Enter a valid non-negative number';
    }

    return null;
  }

  Map<String, double> _getExpenses() {
    return {
      'Seeds': _readValue(_seedsController),
      'Fertilizers': _readValue(_fertilizerController),
      'Pesticides': _readValue(_pesticideController),
      'Labour': _readValue(_labourController),
      'Irrigation': _readValue(_irrigationController),
      'Machinery': _readValue(_machineryController),
      'Land Preparation': _readValue(_landPreparationController),
      'Transportation': _readValue(_transportController),
      'Other Expenses': _readValue(_otherController),
    };
  }

  void _calculateInvestment() {
    if (!_formKey.currentState!.validate()) return;

    final area = _readValue(_areaController);

    if (area <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Land area must be greater than zero.'),
        ),
      );
      return;
    }

    final hasYield = _yieldController.text.trim().isNotEmpty;
    final hasPrice = _priceController.text.trim().isNotEmpty;

    if (hasYield != hasPrice) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter both expected yield and selling price, or leave both empty.',
          ),
        ),
      );
      return;
    }

    final yieldValue = _readValue(_yieldController);
    final priceValue = _readValue(_priceController);

    final expenses = _getExpenses();

    double total = 0;

    for (final expense in expenses.values) {
      total += expense;
    }

    final investmentPerAcre = total / area;
    final revenue = hasYield ? yieldValue * priceValue : 0;
    final profit = revenue - total;

    setState(() {
      _totalInvestment = total;
      _investmentPerAcre = investmentPerAcre;
      _expectedRevenue = revenue.toDouble();
      _expectedProfit = profit;
      _profitPerAcre = profit / area;
      _calculated = true;
    });
  }

  Future<void> _saveInvestment() async {
    if (!_calculated) {
      _calculateInvestment();

      if (!_calculated) return;
    }

    final area = _readValue(_areaController);
    final hasProduction = _yieldController.text.trim().isNotEmpty;

    final investment = {
      'id': _recordId ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      'crop': _selectedCrop,
      'area': area,
      'expenses': _getExpenses(),
      'totalInvestment': _totalInvestment,
      'investmentPerAcre': _investmentPerAcre,
      'yield': hasProduction ? _readValue(_yieldController) : null,
      'sellingPrice': hasProduction ? _readValue(_priceController) : null,
      'revenue': _expectedRevenue,
      'profit': _expectedProfit,
      'profitPerAcre': _profitPerAcre,
      'date': DateTime.now().toIso8601String(),
    };

    await InvestmentStorage.saveInvestment(investment);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Investment record saved successfully!'),
      ),
    );

    setState(() {
      _recordId = null;
    });
  }

  void _resetFields() {
    _formKey.currentState?.reset();

    _areaController.clear();
    _seedsController.clear();
    _fertilizerController.clear();
    _pesticideController.clear();
    _labourController.clear();
    _irrigationController.clear();
    _machineryController.clear();
    _landPreparationController.clear();
    _transportController.clear();
    _otherController.clear();
    _yieldController.clear();
    _priceController.clear();

    setState(() {
      _selectedCrop = 'Rice';
      _recordId = null;
      _calculated = false;
      _totalInvestment = 0;
      _investmentPerAcre = 0;
      _expectedRevenue = 0;
      _expectedProfit = 0;
      _profitPerAcre = 0;
    });
  }

  void _loadInvestment(Map<String, dynamic> investment) {
    final expenses =
        Map<String, dynamic>.from(investment['expenses'] ?? {});

    setState(() {
      _recordId = investment['id'];
      _selectedCrop = investment['crop'];

      _areaController.text = investment['area'].toString();

      _seedsController.text = expenses['Seeds']?.toString() ?? '';
      _fertilizerController.text =
          expenses['Fertilizers']?.toString() ?? '';
      _pesticideController.text =
          expenses['Pesticides']?.toString() ?? '';
      _labourController.text = expenses['Labour']?.toString() ?? '';
      _irrigationController.text =
          expenses['Irrigation']?.toString() ?? '';
      _machineryController.text =
          expenses['Machinery']?.toString() ?? '';
      _landPreparationController.text =
          expenses['Land Preparation']?.toString() ?? '';
      _transportController.text =
          expenses['Transportation']?.toString() ?? '';
      _otherController.text =
          expenses['Other Expenses']?.toString() ?? '';

      _yieldController.text = investment['yield']?.toString() ?? '';
      _priceController.text =
          investment['sellingPrice']?.toString() ?? '';

      _calculated = false;
    });

    Navigator.pop(context);
  }

  Widget _inputField(
    String label,
    TextEditingController controller, {
    bool required = false,
    String suffix = '₹',
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (value) =>
            _validateNumber(value, required: required),
        onChanged: (_) {
          if (_calculated) {
            setState(() {
              _calculated = false;
            });
          }
        },
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.green.shade700),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultCard(String title, double value) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(title),
        trailing: Text(
          '₹${value.toStringAsFixed(2)}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.green,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F0),
      appBar: AppBar(
        title: const Text('Investment Calculator'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Investment History',
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => InvestmentHistoryScreen(
                    onEdit: _loadInvestment,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Calculate Your Farming Investment',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Enter your actual expenses. No default prices are used.',
            ),

            _sectionTitle('Crop Details', Icons.grass),

            DropdownButtonFormField<String>(
              initialValue: _selectedCrop,
              decoration: const InputDecoration(
                labelText: 'Select Crop',
                border: OutlineInputBorder(),
              ),
              items: _crops.map((crop) {
                return DropdownMenuItem(
                  value: crop,
                  child: Text(crop),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedCrop = value;
                    _calculated = false;
                  });
                }
              },
            ),

            const SizedBox(height: 14),

            _inputField(
              'Land Area',
              _areaController,
              required: true,
              suffix: 'Acres',
            ),

            _sectionTitle('Farming Expenses', Icons.currency_rupee),

            _inputField('Seeds Cost', _seedsController),
            _inputField('Fertilizer Cost', _fertilizerController),
            _inputField('Pesticides Cost', _pesticideController),
            _inputField('Labour Cost', _labourController),
            _inputField('Irrigation Cost', _irrigationController),
            _inputField('Machinery Cost', _machineryController),
            _inputField('Land Preparation Cost', _landPreparationController),
            _inputField('Transportation Cost', _transportController),
            _inputField('Other Expenses', _otherController),

            _sectionTitle(
              'Expected Production (Optional)',
              Icons.inventory,
            ),

            _inputField(
              'Expected Total Yield',
              _yieldController,
              suffix: 'Kg',
            ),
            _inputField(
              'Expected Selling Price',
              _priceController,
              suffix: '₹ / Kg',
            ),

            const SizedBox(height: 10),

            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _calculateInvestment,
                icon: const Icon(Icons.calculate),
                label: const Text('Calculate Investment'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                ),
              ),
            ),

            if (_calculated) ...[
              _sectionTitle('Calculation Results', Icons.analytics),

              _resultCard('Total Investment', _totalInvestment),
              _resultCard('Investment Per Acre', _investmentPerAcre),
              _resultCard('Expected Revenue', _expectedRevenue),
              _resultCard('Estimated Profit / Loss', _expectedProfit),
              _resultCard('Profit / Loss Per Acre', _profitPerAcre),

              if (_yieldController.text.trim().isEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Enter expected yield and selling price to calculate revenue and profit/loss.',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),

              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _saveInvestment,
                  icon: const Icon(Icons.save),
                  label: Text(
                    _recordId == null
                        ? 'Save Investment'
                        : 'Update Investment',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: _resetFields,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset All Fields'),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}

// ================= INVESTMENT HISTORY SCREEN =================

class InvestmentHistoryScreen extends StatefulWidget {
  final Function(Map<String, dynamic>) onEdit;

  const InvestmentHistoryScreen({
    super.key,
    required this.onEdit,
  });

  @override
  State<InvestmentHistoryScreen> createState() =>
      _InvestmentHistoryScreenState();
}

class _InvestmentHistoryScreenState
    extends State<InvestmentHistoryScreen> {
  List<Map<String, dynamic>> _investments = [];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final records = await InvestmentStorage.getInvestments();

      if (!mounted) return;

      setState(() {
        _investments = records;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to load history: $e')),
      );
    }
  }

  Future<void> _deleteInvestment(String id) async {
    await InvestmentStorage.deleteInvestment(id);
    await _loadHistory();
  }

  Future<void> _clearAllHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Clear All History?'),
          content: const Text(
            'Are you sure you want to delete all saved investment records? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete All'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await InvestmentStorage.clearHistory();
      await _loadHistory();
    }
  }

  Future<void> _confirmDelete(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Investment?'),
          content: const Text(
            'Do you want to delete this investment record?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await _deleteInvestment(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F0),
      appBar: AppBar(
        title: const Text('Investment History'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        actions: [
          if (_investments.isNotEmpty)
            IconButton(
              tooltip: 'Clear All History',
              icon: const Icon(Icons.delete_sweep),
              onPressed: _clearAllHistory,
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _investments.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 75,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No investment records found.',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Your saved calculations will appear here.',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadHistory,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _investments.length,
                    itemBuilder: (context, index) {
                      final investment = _investments[index];

                      final area =
                          (investment['area'] as num).toDouble();

                      final total =
                          (investment['totalInvestment'] as num).toDouble();

                      final revenue =
                          (investment['revenue'] as num).toDouble();

                      final profit =
                          (investment['profit'] as num).toDouble();

                      final date = DateTime.tryParse(
                        investment['date'] ?? '',
                      );

                      final formattedDate = date == null
                          ? 'Unknown date'
                          : '${date.day}/${date.month}/${date.year}';

                      final hasProduction = investment['yield'] != null;

                      return Card(
                        color: Colors.white,
                        elevation: 3,
                        margin: const EdgeInsets.only(bottom: 15),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      investment['crop'] ?? 'Unknown Crop',
                                      style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (value) {
                                      if (value == 'edit') {
                                        widget.onEdit(investment);
                                      } else if (value == 'delete') {
                                        _confirmDelete(investment['id']);
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            Icon(Icons.edit),
                                            SizedBox(width: 10),
                                            Text('Edit'),
                                          ],
                                        ),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.delete,
                                              color: Colors.red,
                                            ),
                                            SizedBox(width: 10),
                                            Text('Delete'),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Text(
                                'Date: $formattedDate',
                                style: const TextStyle(
                                  color: Colors.black54,
                                ),
                              ),
                              const Divider(),
                              _historyRow('Land Area', '$area Acres'),
                              _historyRow(
                                'Total Investment',
                                '₹${total.toStringAsFixed(2)}',
                              ),
                              if (hasProduction) ...[
                                _historyRow(
                                  'Expected Revenue',
                                  '₹${revenue.toStringAsFixed(2)}',
                                ),
                                _historyRow(
                                  'Estimated Profit / Loss',
                                  '₹${profit.toStringAsFixed(2)}',
                                  valueColor: profit >= 0
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ] else
                                const Padding(
                                  padding: EdgeInsets.only(top: 8),
                                  child: Text(
                                    'Production estimate not entered.',
                                    style: TextStyle(
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _historyRow(
    String title,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}