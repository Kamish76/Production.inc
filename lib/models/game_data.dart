import 'game_models.dart';

// Production.INC Game Data - starting with cardboard -> box

class GameData {
  // Foundation materials (as specified in concept)
  static const List<Material> materials = [
    Material(
      id: 'cardboard',
      name: 'Cardboard',
      description: 'Basic material for making boxes',
      buyPrice: 1.0,
      emoji: '📄',
    ),

    // Phase 1: Base materials for speaker production (wood removed)
    Material(
      id: 'basic_metals',
      name: 'Basic Metals',
      description: 'Iron, steel, copper - essential for wires and circuits',
      buyPrice: 3.0,
      emoji: '🔩',
    ),
    Material(
      id: 'advanced_metals',
      name: 'Advanced Metals',
      description: 'Specialized alloys and rare metals for magnets and drivers',
      buyPrice: 8.0,
      emoji: '⚡',
    ),
    Material(
      id: 'plastic',
      name: 'Plastic',
      description: 'Versatile polymer for insulation and housings',
      buyPrice: 2.0,
      emoji: '🧱',
    ),

    // v1.4.0 Phase 1: New material
    Material(
      id: 'glass',
      name: 'Glass',
      description: 'Glass sheets for screens and lenses',
      buyPrice: 5.0,
      emoji: '🪟',
    ),

    // Progression Overhaul: Tier 3 & Tier 4 Specialized Feedstocks
    Material(
      id: 'lithium',
      name: 'Lithium',
      description: 'Refined reactive alkali metal for high-density energy cells',
      buyPrice: 14.0,
      emoji: '🧪',
    ),
    Material(
      id: 'carbon_composite',
      name: 'Carbon Composite',
      description: 'Aerospace-grade carbon fiber weave for cleanroom chassis & rotors',
      buyPrice: 24.0,
      emoji: '⬛',
    ),
  ];

  // Foundation products (as specified in concept)
  static const List<Product> products = [
    // Original foundation product
    Product(
      id: 'box',
      name: 'Box',
      description: 'Simple cardboard box',
      sellPrice: 4.0,
      emoji: '📦',
      requiredMaterials: {'cardboard': 3},
      productionTimeSeconds: 3.0,
      baseShippingTimeSeconds: 2.0,
      levelId: ProductLevel.basicParts,
    ),

    // Phase 1: Basic parts for speaker production
    Product(
      id: 'wires',
      name: 'Wires',
      description: 'Insulated copper wires for electrical connections',
      sellPrice: 14.0,
      emoji: '🔌',
      requiredMaterials: {'basic_metals': 2, 'plastic': 1},
      productionTimeSeconds: 5.0,
      baseShippingTimeSeconds: 3.0,
      levelId: ProductLevel.basicParts,
    ),
    Product(
      id: 'circuits',
      name: 'Circuits',
      description: 'Basic electronic circuits and circuit boards',
      sellPrice: 22.0,
      emoji: '💾',
      requiredMaterials: {'basic_metals': 3, 'plastic': 2},
      productionTimeSeconds: 5.0,
      baseShippingTimeSeconds: 4.0,
      levelId: ProductLevel.basicParts,
    ),
    Product(
      id: 'enclosure_plastic',
      name: 'Plastic Enclosure',
      description: 'Durable plastic housing for electronics',
      sellPrice: 14.0,
      emoji: '📱',
      requiredMaterials: {'plastic': 4},
      productionTimeSeconds: 6.0,
      baseShippingTimeSeconds: 3.5,
      levelId: ProductLevel.basicParts,
    ),
    Product(
      id: 'sound_driver',
      name: 'Sound Driver',
      description: 'High-quality speaker driver with magnetic assembly',
      sellPrice: 32.0,
      emoji: '🔊',
      requiredMaterials: {'advanced_metals': 2, 'basic_metals': 1},
      productionTimeSeconds: 15.0,
      baseShippingTimeSeconds: 6.0,
      levelId: ProductLevel.basicParts,
    ),

    // v1.4.0 Phase 1: New basic parts
    Product(
      id: 'metal_enclosure',
      name: 'Metal Enclosure',
      description: 'Durable metal housing',
      sellPrice: 14.0,
      emoji: '🏠',
      requiredMaterials: {'basic_metals': 2, 'plastic': 1},
      productionTimeSeconds: 7.0,
      baseShippingTimeSeconds: 3.0,
      levelId: ProductLevel.basicParts,
    ),
    Product(
      id: 'lens',
      name: 'Lens',
      description: 'Precision glass lens',
      sellPrice: 32.0,
      emoji: '🔍',
      requiredMaterials: {'glass': 1, 'advanced_metals': 2},
      productionTimeSeconds: 10.0,
      baseShippingTimeSeconds: 4.0,
      levelId: ProductLevel.basicParts,
    ),
    Product(
      id: 'battery',
      name: 'Battery',
      description: 'Rechargeable battery pack',
      sellPrice: 42.0,
      emoji: '🔋',
      requiredMaterials: {'advanced_metals': 2, 'plastic': 1, 'wires': 1},
      productionTimeSeconds: 7.0,
      baseShippingTimeSeconds: 4.0,
      levelId: ProductLevel.basicParts,
      industryBranch: IndustryBranch.cleanEnergy,
    ),

    // v1.4.0 Phase 1: New intermediate parts
    Product(
      id: 'display_screen',
      name: 'Display Screen',
      description: 'LCD/LED display',
      sellPrice: 77.0,
      emoji: '📺',
      requiredMaterials: {
        'glass': 2,
        'circuits': 1,
        'metal_enclosure': 1,
        'wires': 1,
      },
      productionTimeSeconds: 9.0,
      baseShippingTimeSeconds: 5.0,
      levelId: ProductLevel.intermediate,
    ),
    Product(
      id: 'processor',
      name: 'Processor',
      description: 'Electronic processor unit',
      sellPrice: 155.0,
      emoji: '🖥️',
      requiredMaterials: {
        'advanced_metals': 3,
        'circuits': 2,
        'enclosure_plastic': 1,
        'wires': 2,
      },
      productionTimeSeconds: 11.0,
      baseShippingTimeSeconds: 6.0,
      levelId: ProductLevel.intermediate,
    ),

    // Phase 3: Retail products - Speaker (plastic only)
    Product(
      id: 'speaker',
      name: 'Speaker',
      description: 'High-quality speaker with plastic enclosure',
      sellPrice: 146.0,
      emoji: '🔈',
      requiredMaterials: {
        'wires': 2,
        'circuits': 1,
        'sound_driver': 1,
        'enclosure_plastic': 1,
        'box': 2, // Added packaging requirement
      },
      productionTimeSeconds: 10.0,
      baseShippingTimeSeconds: 5.0,
      levelId: ProductLevel.retail,
    ),

    // v1.4.0 Phase 1: New retail products
    Product(
      id: 'power_bank',
      name: 'Power Bank',
      description: 'Portable battery charger',
      sellPrice: 195.0,
      emoji: '🔌',
      requiredMaterials: {
        'circuits': 1,
        'enclosure_plastic': 1,
        'basic_metals': 1,
        'wires': 1,
        'battery': 2,
        'box': 1, // Added packaging requirement
      },
      productionTimeSeconds: 12.0,
      baseShippingTimeSeconds: 6.0,
      levelId: ProductLevel.retail,
      industryBranch: IndustryBranch.cleanEnergy,
    ),

    // v1.4.1 Phase 2: New basic parts - Advanced Components
    Product(
      id: 'solar_cells',
      name: 'Solar Cells',
      description: 'Photovoltaic cells for renewable energy',
      sellPrice: 52.0,
      emoji: '☀️',
      requiredMaterials: {'advanced_metals': 2, 'glass': 2, 'wires': 1},
      productionTimeSeconds: 7.0,
      baseShippingTimeSeconds: 4.0,
      levelId: ProductLevel.basicParts,
      industryBranch: IndustryBranch.cleanEnergy,
    ),

    // v1.4.17: New basic part - Mechanical Systems
    Product(
      id: 'gears',
      name: 'Gears',
      description: 'Precision mechanical gears for clockwork mechanisms',
      sellPrice: 7.0,
      emoji: '⚙️',
      requiredMaterials: {'basic_metals': 1},
      productionTimeSeconds: 2.0,
      baseShippingTimeSeconds: 1.0,
      levelId: ProductLevel.basicParts,
      industryBranch: IndustryBranch.robotics,
    ),

    // v1.4.1 Phase 2: New intermediate parts
    Product(
      id: 'image_sensor',
      name: 'Image Sensor',
      description: 'Digital camera sensor',
      sellPrice: 149.0,
      emoji: '📸',
      requiredMaterials: {
        'advanced_metals': 3,
        'circuits': 2,
        'lens': 1,
        'wires': 2,
      },
      productionTimeSeconds: 30.0,
      baseShippingTimeSeconds: 12.0,
      levelId: ProductLevel.intermediate,
    ),

    // v1.4.17: New intermediate part - Mechanical Systems
    Product(
      id: 'gear_mechanism',
      name: 'Gear Mechanism',
      description: 'Precision clockwork mechanism with springs and gears',
      sellPrice: 40.0,
      emoji: '🕰️',
      requiredMaterials: {'gears': 2, 'advanced_metals': 1, 'basic_metals': 1},
      productionTimeSeconds: 7.0,
      baseShippingTimeSeconds: 3.0,
      levelId: ProductLevel.intermediate,
      industryBranch: IndustryBranch.robotics,
    ),

    // v1.4.1 Phase 2: New retail products
    Product(
      id: 'solar_panel',
      name: 'Solar Panel',
      description: 'Solar power generator',
      sellPrice: 360.0,
      emoji: '🌞',
      requiredMaterials: {
        'circuits': 2,
        'metal_enclosure': 1,
        'basic_metals': 1,
        'wires': 2,
        'solar_cells': 3,
        'box': 4, // Added packaging requirement
      },
      productionTimeSeconds: 45.0,
      baseShippingTimeSeconds: 15.0,
      levelId: ProductLevel.retail,
      industryBranch: IndustryBranch.cleanEnergy,
    ),

    // v1.4.2 Phase 3: New complex parts
    Product(
      id: 'camera_module',
      name: 'Camera Module',
      description: 'Complete camera system',
      sellPrice: 550.0,
      emoji: '📷',
      requiredMaterials: {
        'lens': 1,
        'image_sensor': 1,
        'processor': 1,
        'battery': 1,
        'metal_enclosure': 1,
        'wires': 2,
      },
      productionTimeSeconds: 50.0,
      baseShippingTimeSeconds: 18.0,
      levelId: ProductLevel.complex,
    ),

    // v1.4.2 Phase 3: New retail products
    Product(
      id: 'camera',
      name: 'Digital Camera',
      description: 'Digital camera device',
      sellPrice: 560.0,
      emoji: '📹',
      requiredMaterials: {
        'circuits': 1,
        'processor': 1,
        'metal_enclosure': 1,
        'basic_metals': 1,
        'wires': 1,
        'battery': 1,
        'image_sensor': 1,
        'box': 2, // Added packaging requirement
      },
      productionTimeSeconds: 60.0,
      baseShippingTimeSeconds: 22.0,
      levelId: ProductLevel.retail,
    ),

    // v1.4.3 Phase 4: Premium Products
    Product(
      id: 'smartphone',
      name: 'Smartphone',
      description: 'Advanced mobile device',
      sellPrice: 1350.0,
      emoji: '📱',
      requiredMaterials: {
        'circuits': 2,
        'processor': 1,
        'metal_enclosure': 1,
        'basic_metals': 2,
        'wires': 3,
        'battery': 1,
        'sound_driver': 1,
        'display_screen': 1,
        'enclosure_plastic': 1,
        'camera_module': 1,
        'box': 1, // Added packaging requirement
      },
      productionTimeSeconds: 90.0,
      baseShippingTimeSeconds: 35.0,
      levelId: ProductLevel.retail,
    ),

    // v1.4.17 Phase 1: Mechanical System - Retail Products
    Product(
      id: 'wall_clock',
      name: 'Analog Wall Clock',
      description: 'Classic analog timepiece with gear mechanism',
      sellPrice: 105.0,
      emoji: '🕰️',
      requiredMaterials: {
        'gear_mechanism': 1,
        'metal_enclosure': 1,
        'enclosure_plastic': 1,
        'plastic': 1,
        'box': 1,
      },
      productionTimeSeconds: 11.0,
      baseShippingTimeSeconds: 5.0,
      levelId: ProductLevel.retail,
    ),

    Product(
      id: 'toy_robot',
      name: 'Toy Robot',
      description: 'Interactive mechanical toy with gear movement',
      sellPrice: 220.0,
      emoji: '🤖',
      requiredMaterials: {
        'gears': 3,
        'circuits': 1,
        'battery': 1,
        'enclosure_plastic': 2,
        'wires': 2,
        'box': 2,
      },
      productionTimeSeconds: 14.0,
      baseShippingTimeSeconds: 6.0,
      levelId: ProductLevel.retail,
      industryBranch: IndustryBranch.robotics,
    ),

    // =========================================================================
    // Phase 3: Robotics & Smart Automation Branch
    // =========================================================================

    // Basic Parts (Base Feedstocks)
    Product(
      id: 'silicon_wafer',
      name: 'Silicon Wafer',
      description: 'Ultra-pure crystallized silicon disc sliced for microchips',
      sellPrice: 32.0,
      emoji: '💿',
      requiredMaterials: {'glass': 2, 'advanced_metals': 1},
      productionTimeSeconds: 12.0,
      baseShippingTimeSeconds: 5.0,
      levelId: ProductLevel.basicParts,
      industryBranch: IndustryBranch.robotics,
    ),

    Product(
      id: 'copper_coils',
      name: 'Copper Coils',
      description: 'High-conductivity electromagnetic copper windings',
      sellPrice: 14.0,
      emoji: '🧲',
      requiredMaterials: {'basic_metals': 2},
      productionTimeSeconds: 4.0,
      baseShippingTimeSeconds: 2.0,
      levelId: ProductLevel.basicParts,
      industryBranch: IndustryBranch.robotics,
    ),

    // Intermediate Mechatronic Parts
    Product(
      id: 'servo_motor',
      name: 'Servo Motor',
      description: 'High-torque precision motorized actuator for robotic joints',
      sellPrice: 78.0,
      emoji: '🦾',
      requiredMaterials: {
        'copper_coils': 2,
        'gears': 2,
        'circuits': 1,
      },
      productionTimeSeconds: 9.0,
      baseShippingTimeSeconds: 4.0,
      levelId: ProductLevel.intermediate,
      industryBranch: IndustryBranch.robotics,
    ),

    Product(
      id: 'microcontroller',
      name: 'Microcontroller',
      description: 'Embedded computing unit with logic gates and integrated flash',
      sellPrice: 115.0,
      emoji: '🔲',
      requiredMaterials: {
        'silicon_wafer': 1,
        'circuits': 2,
        'wires': 2,
      },
      productionTimeSeconds: 10.0,
      baseShippingTimeSeconds: 4.0,
      levelId: ProductLevel.intermediate,
      industryBranch: IndustryBranch.robotics,
    ),

    Product(
      id: 'chassis_alloy',
      name: 'Chassis Alloy',
      description: 'Lightweight reinforced structural alloy frame',
      sellPrice: 65.0,
      emoji: '🛡️',
      requiredMaterials: {
        'metal_enclosure': 1,
        'advanced_metals': 2,
        'basic_metals': 2,
      },
      productionTimeSeconds: 9.0,
      baseShippingTimeSeconds: 4.0,
      levelId: ProductLevel.intermediate,
      industryBranch: IndustryBranch.robotics,
    ),

    // Robotics Retail Products
    Product(
      id: 'cleaning_drone',
      name: 'Cleaning Drone',
      description: 'Autonomous smart vacuum drone with lidar mapping',
      sellPrice: 480.0,
      emoji: '🛸',
      requiredMaterials: {
        'chassis_alloy': 1,
        'microcontroller': 1,
        'servo_motor': 2,
        'battery': 1,
        'box': 2,
      },
      productionTimeSeconds: 18.0,
      baseShippingTimeSeconds: 7.0,
      levelId: ProductLevel.retail,
      industryBranch: IndustryBranch.robotics,
    ),

    Product(
      id: 'robotic_arm',
      name: 'Robotic Arm',
      description: 'Multi-axis precision industrial manipulator for automated assembly',
      sellPrice: 1250.0,
      emoji: '🤖',
      requiredMaterials: {
        'chassis_alloy': 2,
        'servo_motor': 4,
        'microcontroller': 2,
        'gear_mechanism': 1,
        'box': 4,
      },
      productionTimeSeconds: 110.0,
      baseShippingTimeSeconds: 45.0,
      levelId: ProductLevel.retail,
      industryBranch: IndustryBranch.robotics,
    ),

    // =========================================================================
    // Phase 3: Renewable Energy & Grid Storage Branch
    // =========================================================================

    // Intermediate Power Hardware
    Product(
      id: 'inverter_unit',
      name: 'Inverter Unit',
      description: 'High-efficiency DC-to-AC pure sine power converter',
      sellPrice: 160.0,
      emoji: '⚡',
      requiredMaterials: {
        'copper_coils': 2,
        'circuits': 2,
        'wires': 2,
        'metal_enclosure': 1,
      },
      productionTimeSeconds: 11.0,
      baseShippingTimeSeconds: 5.0,
      levelId: ProductLevel.intermediate,
      industryBranch: IndustryBranch.cleanEnergy,
    ),

    Product(
      id: 'storage_cell',
      name: 'Storage Cell',
      description: 'High-density solid-state electrochemical energy cell',
      sellPrice: 160.0,
      emoji: '🪫',
      requiredMaterials: {
        'battery': 2,
        'advanced_metals': 2,
        'enclosure_plastic': 1,
      },
      productionTimeSeconds: 12.0,
      baseShippingTimeSeconds: 5.0,
      levelId: ProductLevel.intermediate,
      industryBranch: IndustryBranch.cleanEnergy,
    ),

    // Renewable Energy Retail Products
    Product(
      id: 'home_powerwall',
      name: 'Home Powerwall',
      description: 'Whole-home smart backup battery and energy management system',
      sellPrice: 850.0,
      emoji: '🔋',
      requiredMaterials: {
        'storage_cell': 3,
        'inverter_unit': 1,
        'metal_enclosure': 2,
        'box': 3,
      },
      productionTimeSeconds: 80.0,
      baseShippingTimeSeconds: 32.0,
      levelId: ProductLevel.retail,
      industryBranch: IndustryBranch.cleanEnergy,
    ),

    Product(
      id: 'wind_turbine_generator',
      name: 'Wind Turbine Generator',
      description: 'Commercial clean energy wind generator with variable pitch blades',
      sellPrice: 2100.0,
      emoji: '💨',
      requiredMaterials: {
        'copper_coils': 4,
        'inverter_unit': 2,
        'gear_mechanism': 2,
        'chassis_alloy': 2,
        'box': 5,
      },
      productionTimeSeconds: 140.0,
      baseShippingTimeSeconds: 55.0,
      levelId: ProductLevel.retail,
      industryBranch: IndustryBranch.cleanEnergy,
    ),

    // =========================================================================
    // Expanded Complex Parts (Tier 3 & Tier 4 Cross-Branch Assemblies)
    // =========================================================================
    Product(
      id: 'actuator_assembly',
      name: 'Actuator Assembly',
      description: 'Multi-joint precision servo actuator with integrated controller',
      sellPrice: 360.0,
      emoji: '🦾',
      requiredMaterials: {
        'servo_motor': 2,
        'chassis_alloy': 1,
        'gear_mechanism': 1,
      },
      productionTimeSeconds: 32.0,
      baseShippingTimeSeconds: 12.0,
      levelId: ProductLevel.complex,
      industryBranch: IndustryBranch.robotics,
    ),
    Product(
      id: 'smart_grid_module',
      name: 'Smart Grid Module',
      description: 'Intelligent power distribution controller with solid-state switching',
      sellPrice: 410.0,
      emoji: '🔌',
      requiredMaterials: {
        'inverter_unit': 1,
        'microcontroller': 1,
        'lithium': 2,
      },
      productionTimeSeconds: 34.0,
      baseShippingTimeSeconds: 13.0,
      levelId: ProductLevel.complex,
      industryBranch: IndustryBranch.cleanEnergy,
    ),
    Product(
      id: 'sensor_suite',
      name: 'Sensor Suite',
      description: 'Integrated optical, lidar, and telemetry array',
      sellPrice: 440.0,
      emoji: '📡',
      requiredMaterials: {
        'image_sensor': 1,
        'display_screen': 1,
        'microcontroller': 1,
      },
      productionTimeSeconds: 36.0,
      baseShippingTimeSeconds: 14.0,
      levelId: ProductLevel.complex,
      industryBranch: IndustryBranch.consumerTech,
    ),
    Product(
      id: 'power_core',
      name: 'Power Core',
      description: 'High-output lithium-buffered industrial energy core',
      sellPrice: 490.0,
      emoji: '⚡',
      requiredMaterials: {
        'storage_cell': 2,
        'copper_coils': 2,
        'lithium': 3,
      },
      productionTimeSeconds: 40.0,
      baseShippingTimeSeconds: 15.0,
      levelId: ProductLevel.complex,
      industryBranch: IndustryBranch.cleanEnergy,
    ),
    Product(
      id: 'neural_chip',
      name: 'Neural Chip',
      description: 'Cleanroom-etched AI co-processor for flagship devices',
      sellPrice: 680.0,
      emoji: '🧠',
      requiredMaterials: {
        'processor': 1,
        'silicon_wafer': 2,
        'carbon_composite': 1,
      },
      productionTimeSeconds: 48.0,
      baseShippingTimeSeconds: 18.0,
      levelId: ProductLevel.complex,
      industryBranch: IndustryBranch.consumerTech,
    ),
    Product(
      id: 'carbon_chassis',
      name: 'Carbon Chassis',
      description: 'Ultra-lightweight aerospace carbon-composite structural frame',
      sellPrice: 580.0,
      emoji: '🛡️',
      requiredMaterials: {
        'chassis_alloy': 1,
        'carbon_composite': 3,
        'metal_enclosure': 1,
      },
      productionTimeSeconds: 44.0,
      baseShippingTimeSeconds: 16.0,
      levelId: ProductLevel.complex,
      industryBranch: IndustryBranch.robotics,
    ),

    // Tier 4 Robotics Flagship Retail
    Product(
      id: 'autonomous_delivery_bot',
      name: 'Autonomous Delivery Bot',
      description: 'Self-navigating commercial courier robot with carbon chassis and AI core',
      sellPrice: 1650.0,
      emoji: '🤖',
      requiredMaterials: {
        'actuator_assembly': 2,
        'carbon_chassis': 1,
        'neural_chip': 1,
        'power_core': 1,
        'box': 4,
      },
      productionTimeSeconds: 125.0,
      baseShippingTimeSeconds: 48.0,
      levelId: ProductLevel.retail,
      industryBranch: IndustryBranch.robotics,
    ),

    // =========================================================================
    // Tier 5: Quantum & Orbital Flagship Line
    // =========================================================================
    Product(
      id: 'quantum_processor',
      name: 'Quantum Processor',
      description: 'Superconducting qubit processing unit operating near absolute zero',
      sellPrice: 1800.0,
      emoji: '💠',
      requiredMaterials: {
        'microcontroller': 2,
        'neural_chip': 1,
        'carbon_composite': 2,
      },
      productionTimeSeconds: 24.0,
      baseShippingTimeSeconds: 10.0,
      levelId: ProductLevel.intermediate,
      industryBranch: IndustryBranch.consumerTech,
    ),

    Product(
      id: 'quantum_core',
      name: 'Quantum Core',
      description: 'Zero-point magnetic confinement clean energy reactor cell',
      sellPrice: 4200.0,
      emoji: '⚛️',
      requiredMaterials: {
        'quantum_processor': 1,
        'power_core': 2,
        'lithium': 4,
      },
      productionTimeSeconds: 32.0,
      baseShippingTimeSeconds: 14.0,
      levelId: ProductLevel.complex,
      industryBranch: IndustryBranch.cleanEnergy,
    ),

    Product(
      id: 'orbital_satellite',
      name: 'Orbital Satellite',
      description: 'Commercial micro-satellite payload with quantum communications array',
      sellPrice: 18500.0,
      emoji: '🛰️',
      requiredMaterials: {
        'quantum_processor': 1,
        'quantum_core': 1,
        'carbon_chassis': 2,
        'solar_panel': 2,
        'box': 5,
      },
      productionTimeSeconds: 55.0,
      baseShippingTimeSeconds: 25.0,
      levelId: ProductLevel.retail,
      industryBranch: IndustryBranch.robotics,
    ),

    // =========================================================================
    // Macro Project Assembly Parts (Non-Retail, Nested Across Phases 1-4)
    // =========================================================================
    Product(
      id: 'modular_frame',
      name: 'Modular Frame',
      description: 'Standardized structural assembly frame for Phase 1 & 2 Project expansion',
      sellPrice: 65.0,
      emoji: '🏗️',
      requiredMaterials: {
        'metal_enclosure': 2,
        'gears': 4,
        'wires': 2,
        'box': 1,
      },
      productionTimeSeconds: 14.0,
      baseShippingTimeSeconds: 5.0,
      levelId: ProductLevel.complex,
      industryBranch: IndustryBranch.robotics,
      isProjectPart: true,
    ),
    Product(
      id: 'power_harness',
      name: 'Power Harness',
      description: 'Heavy-gauge power distribution harness for Phase 1 & 2 Project expansion',
      sellPrice: 95.0,
      emoji: '🔋',
      requiredMaterials: {
        'circuits': 2,
        'copper_coils': 3,
        'battery': 1,
      },
      productionTimeSeconds: 16.0,
      baseShippingTimeSeconds: 5.0,
      levelId: ProductLevel.complex,
      industryBranch: IndustryBranch.cleanEnergy,
      isProjectPart: true,
    ),
    Product(
      id: 'control_unit',
      name: 'Control Unit',
      description: 'Precision telemetry and motion controller (nests Modular Frame)',
      sellPrice: 430.0,
      emoji: '🎛️',
      requiredMaterials: {
        'modular_frame': 1,
        'processor': 1,
        'sensor_suite': 1,
      },
      productionTimeSeconds: 30.0,
      baseShippingTimeSeconds: 10.0,
      levelId: ProductLevel.complex,
      industryBranch: IndustryBranch.consumerTech,
      isProjectPart: true,
    ),
    Product(
      id: 'thermal_cell',
      name: 'Thermal Cell',
      description: 'High-capacity thermal regulation cell (nests Power Harness)',
      sellPrice: 350.0,
      emoji: '🌡️',
      requiredMaterials: {
        'power_harness': 1,
        'smart_grid_module': 1,
        'lithium': 2,
      },
      productionTimeSeconds: 32.0,
      baseShippingTimeSeconds: 10.0,
      levelId: ProductLevel.complex,
      industryBranch: IndustryBranch.cleanEnergy,
      isProjectPart: true,
    ),
    Product(
      id: 'autonomous_core',
      name: 'Autonomous Core',
      description: 'Self-regulating robotics command module (nests Control Unit)',
      sellPrice: 800.0,
      emoji: '🤖',
      requiredMaterials: {
        'control_unit': 1,
        'actuator_assembly': 1,
        'neural_chip': 1,
      },
      productionTimeSeconds: 45.0,
      baseShippingTimeSeconds: 15.0,
      levelId: ProductLevel.complex,
      industryBranch: IndustryBranch.robotics,
      isProjectPart: true,
    ),
    Product(
      id: 'fusion_array',
      name: 'Fusion Array',
      description: 'High-energy cleanroom containment array (nests Thermal Cell)',
      sellPrice: 820.0,
      emoji: '☀️',
      requiredMaterials: {
        'thermal_cell': 1,
        'power_core': 1,
        'carbon_chassis': 1,
      },
      productionTimeSeconds: 48.0,
      baseShippingTimeSeconds: 15.0,
      levelId: ProductLevel.complex,
      industryBranch: IndustryBranch.cleanEnergy,
      isProjectPart: true,
    ),
    Product(
      id: 'orbital_relay',
      name: 'Orbital Relay',
      description: 'Final Phase 4 orbital megastructure transceiver (nests Phase 3 & Tier 5 parts)',
      sellPrice: 3300.0,
      emoji: '🛰️',
      requiredMaterials: {
        'autonomous_core': 1,
        'fusion_array': 1,
        'quantum_processor': 1,
        'quantum_core': 1,
      },
      productionTimeSeconds: 65.0,
      baseShippingTimeSeconds: 20.0,
      levelId: ProductLevel.complex,
      industryBranch: IndustryBranch.consumerTech,
      isProjectPart: true,
    ),
  ];

  // Future machines for automation
  static const List<Machine> machines = [
    Machine(
      id: 'buyer',
      name: 'Auto Materials Buyer',
      description:
          'Automatically buys materials based on set amount per item, per machine can only buy 10 materials per item',
      requiredMaterials: {'box': 5},
      emoji: '🤖',
      type: MachineType.materialBuyer,
    ),
    Machine(
      id: 'basic_assembler',
      name: 'Basic parts manufacturer',
      description: 'Auto produces basic parts until a set amount is reached',
      requiredMaterials: {'box': 10},
      emoji: '🏭',
      type: MachineType.producer,
    ),
    Machine(
      id: 'basic_seller',
      name: 'Basic parts seller',
      description: 'Sells surplus basic parts automatically',
      requiredMaterials: {'box': 7},
      emoji: '🛒',
      type: MachineType.seller,
    ),
    Machine(
      id: 'intermediate_assembler',
      name: 'Intermediate parts manufacturer',
      description: 'Auto produces intermediate components until a set amount is reached',
      requiredMaterials: {'box': 12},
      emoji: '🏭',
      type: MachineType.producer,
    ),
    Machine(
      id: 'complex_assembler',
      name: 'Complex parts manufacturer',
      description: 'Auto produces complex sub-assemblies until a set amount is reached',
      requiredMaterials: {'box': 15},
      emoji: '🔬',
      type: MachineType.producer,
    ),
    Machine(
      id: 'retail_assembler',
      name: 'Retail products manufacturer',
      description: 'Auto produces finished retail goods until a set amount is reached',
      requiredMaterials: {'box': 20},
      emoji: '🛍️',
      type: MachineType.producer,
    ),
  ];

  // Pre-indexed lookup maps for O(1) retrieval
  static final Map<String, Material> _materialsById = {
    for (final m in materials) m.id: m,
  };
  static final Map<String, Product> _productsById = {
    for (final p in products) p.id: p,
  };
  static final Map<String, Machine> _machinesById = {
    for (final m in machines) m.id: m,
  };

  // Pre-indexed level and branch product groups
  static final Map<ProductLevel, List<Product>> _productsByLevel = {
    for (final level in ProductLevel.values)
      level: List.unmodifiable(products.where((p) => p.levelId == level)),
  };

  static final Map<IndustryBranch, List<Product>> _productsByBranch = {
    for (final branch in IndustryBranch.values)
      branch: List.unmodifiable(products.where((p) => p.industryBranch == branch)),
  };

  // Helper methods to find items by ID (O(1))
  static Material? getMaterial(String id) => _materialsById[id];
  static Product? getProduct(String id) => _productsById[id];
  static Machine? getMachine(String id) => _machinesById[id];

  // Helper methods to filter products by level (O(1) pre-computed)
  static List<Product> getProductsByLevel(ProductLevel level) =>
      _productsByLevel[level] ?? const [];

  // Phase 3: Helper methods to filter products by industry branch (O(1) pre-computed)
  static List<Product> getProductsByBranch(IndustryBranch branch) =>
      _productsByBranch[branch] ?? const [];

  static List<Product> getMaterialProducts() =>
      getProductsByLevel(ProductLevel.material);
  static List<Product> getBasicPartsProducts() =>
      getProductsByLevel(ProductLevel.basicParts);
  static List<Product> getIntermediateProducts() =>
      getProductsByLevel(ProductLevel.intermediate);
  static List<Product> getComplexProducts() =>
      getProductsByLevel(ProductLevel.complex);
  static List<Product> getRetailProducts() =>
      getProductsByLevel(ProductLevel.retail);

  // Helper to get level name as string
  static String getLevelName(ProductLevel level) {
    switch (level) {
      case ProductLevel.material:
        return 'Material';
      case ProductLevel.basicParts:
        return 'Basic Parts';
      case ProductLevel.intermediate:
        return 'Intermediate';
      case ProductLevel.complex:
        return 'Complex';
      case ProductLevel.retail:
        return 'Retail';
    }
  }

  // Factory Tiers configuration (5 Tiers + Macro Project Phases)
  static const List<FactoryTier> factoryTiers = [
    FactoryTier(
      tierNumber: 1,
      name: 'Garage Workshop',
      description: 'Small-scale manual crafting & basic parts production',
      emoji: '🏚️',
      upgradeCost: 0.0,
      autoBuyCapacityLimit: 25,
      machineLimit: 10,
      throughputLimit: 5,
      baseContractSlots: 0,
      contractRefillSeconds: 0,
      perkHighlights: [
        'Manual crafting of basic components',
        'Auto-buy capacity up to 25 units',
        'Tier 1 Auto-build supported',
        'Complete HUB Milestones to earn Milestone Points',
      ],
      allowedProductLevels: {
        ProductLevel.material,
        ProductLevel.basicParts,
      },
    ),
    FactoryTier(
      tierNumber: 2,
      name: 'Light Assembly Facility',
      description: 'Commercial facility with intermediate sub-assemblies & B2B contracts',
      emoji: '🏭',
      upgradeCost: 2500.0,
      requiredShippedProducts: {
        'box': 20,
        'wires': 15,
      },
      autoBuyCapacityLimit: 50,
      machineLimit: 20,
      throughputLimit: 10,
      baseContractSlots: 1,
      contractRefillSeconds: 180,
      phaseGateNumber: 1,
      perkHighlights: [
        'Unlocks Intermediate Parts & entry Retail items',
        'Unlocks B2B Corporate Contracts (1 slot, 3m refill)',
        'Unlocks Phase 1 Project Assembly (Modular Frame & Power Harness)',
        'Auto-buy capacity up to 50 units',
      ],
      allowedProductLevels: {
        ProductLevel.material,
        ProductLevel.basicParts,
        ProductLevel.intermediate,
        ProductLevel.complex,
        ProductLevel.retail,
      },
    ),
    FactoryTier(
      tierNumber: 3,
      name: 'Precision Tech Plant',
      description: 'High-precision clean assembly with Lithium & Complex modules',
      emoji: '🔬',
      upgradeCost: 25000.0,
      autoBuyCapacityLimit: 100,
      machineLimit: 30,
      throughputLimit: 15,
      baseContractSlots: 3,
      contractRefillSeconds: 120,
      phaseGateNumber: 2,
      perkHighlights: [
        'Unlocks Lithium & Tier 3 Complex cross-branch parts',
        'Expands B2B Contracts to 3 slots (2m refill)',
        'Unlocks Phase 2 Project Assembly & IPO eligibility',
        'Auto-buy capacity up to 100 units',
      ],
      allowedProductLevels: {
        ProductLevel.material,
        ProductLevel.basicParts,
        ProductLevel.intermediate,
        ProductLevel.complex,
        ProductLevel.retail,
      },
    ),
    FactoryTier(
      tierNumber: 4,
      name: 'Megafactory Cleanroom',
      description: 'Enterprise flagship production with Carbon Composite & AI robotics',
      emoji: '🚀',
      upgradeCost: 250000.0,
      autoBuyCapacityLimit: 250,
      machineLimit: 40,
      throughputLimit: 20,
      baseContractSlots: 5,
      contractRefillSeconds: 60,
      phaseGateNumber: 3,
      perkHighlights: [
        'Unlocks Carbon Composite & Flagship Retail (Smartphone, Delivery Bot, Wind Turbine)',
        'Expands B2B Contracts to 5 slots (1m refill)',
        'Unlocks Phase 3 Project Assembly (Autonomous Core & Fusion Array)',
        'Auto-buy capacity up to 250 units',
      ],
      allowedProductLevels: {
        ProductLevel.material,
        ProductLevel.basicParts,
        ProductLevel.intermediate,
        ProductLevel.complex,
        ProductLevel.retail,
      },
    ),
    FactoryTier(
      tierNumber: 5,
      name: 'Orbital & Quantum Foundry',
      description: 'Endgame quantum computing, zero-point energy, and orbital manufacturing',
      emoji: '🛰️',
      upgradeCost: 2500000.0,
      autoBuyCapacityLimit: 500,
      machineLimit: 60,
      throughputLimit: 30,
      baseContractSlots: 6,
      contractRefillSeconds: 30,
      phaseGateNumber: 4,
      perkHighlights: [
        'Unlocks Quantum Processor, Quantum Core & Orbital Satellite',
        'Expands B2B Contracts to 6 slots (30s refill)',
        'Unlocks Phase 4 Endgame Launch (Orbital Relay)',
        'Maximum base automation & throughput',
      ],
      allowedProductLevels: {
        ProductLevel.material,
        ProductLevel.basicParts,
        ProductLevel.intermediate,
        ProductLevel.complex,
        ProductLevel.retail,
      },
    ),
  ];

  static FactoryTier getFactoryTier(int tierNumber) {
    return factoryTiers.firstWhere(
      (t) => t.tierNumber == tierNumber,
      orElse: () => factoryTiers.first,
    );
  }

  static FactoryTier? getNextFactoryTier(int currentTierNumber) {
    try {
      return factoryTiers.firstWhere((t) => t.tierNumber == currentTierNumber + 1);
    } catch (_) {
      return null;
    }
  }

  // Phase 2: Corporate Clients Catalog
  static const List<CorporateClient> corporateClients = [
    CorporateClient(
      id: 'apex_telecom',
      name: 'Apex Telecom',
      tagline: 'Global Mobile & Connectivity Infrastructure',
      description:
          'Apex supplies worldwide network communications and seeks bulk consumer electronic units.',
      emoji: '📡',
      primaryColorHex: 0xFF00E5FF,
      discountMaterialIds: ['plastic', 'advanced_metals', 'carbon_composite'],
      demandedProductIds: [
        'wires',
        'circuits',
        'display_screen',
        'processor',
        'power_bank',
        'smartphone',
        'speaker',
        'silicon_wafer',
        'microcontroller',
        'sensor_suite',
        'neural_chip',
        'quantum_processor',
      ],
    ),
    CorporateClient(
      id: 'solaria_energy',
      name: 'Solaria Energy',
      tagline: 'Clean Energy & Smart Grid Solutions',
      description:
          'Solaria leads the transition to sustainable energy, contracting for battery units and solar hardware.',
      emoji: '☀️',
      primaryColorHex: 0xFFFFB300,
      discountMaterialIds: ['glass', 'basic_metals', 'lithium'],
      demandedProductIds: [
        'battery',
        'solar_cells',
        'solar_panel',
        'circuits',
        'inverter_unit',
        'storage_cell',
        'home_powerwall',
        'wind_turbine_generator',
        'smart_grid_module',
        'power_core',
        'quantum_core',
      ],
    ),
    CorporateClient(
      id: 'nova_robotics',
      name: 'Nova Robotics',
      tagline: 'Industrial Automation & Mechatronics',
      description:
          'Nova engineers cutting-edge robotics and requires precision sensors, gears, and smart actuators.',
      emoji: '🤖',
      primaryColorHex: 0xFFB388FF,
      discountMaterialIds: ['basic_metals', 'cardboard', 'carbon_composite'],
      demandedProductIds: [
        'gears',
        'gear_mechanism',
        'camera_module',
        'toy_robot',
        'lens',
        'copper_coils',
        'servo_motor',
        'microcontroller',
        'chassis_alloy',
        'cleaning_drone',
        'robotic_arm',
        'actuator_assembly',
        'carbon_chassis',
        'autonomous_delivery_bot',
        'orbital_satellite',
      ],
    ),
  ];

  static CorporateClient? getCorporateClient(String id) {
    try {
      return corporateClients.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  // Phase 2: Logistics Fleet Tiers Catalog
  static const List<LogisticsFleetTier> fleetTiers = [
    LogisticsFleetTier(
      tierNumber: 1,
      name: 'Courier Bikes',
      description: 'Nimble city bicycle couriers for rapid local parcels',
      emoji: '🚲',
      upgradeCost: 0.0,
      speedMultiplier: 1.0,
      maxSimultaneousShipments: 2,
      maxPayloadUnits: 20,
      maxProductVarieties: 2,
      maxUnitsPerType: 10,
      perkHighlights: [
        'Starting delivery fleet',
        '2 concurrent shipping dispatches',
        'Max 20 units payload (10/type, 2 varieties)',
      ],
    ),
    LogisticsFleetTier(
      tierNumber: 2,
      name: 'Delivery Vans',
      description: 'Commercial cargo vans equipped for express suburban delivery',
      emoji: '🚐',
      upgradeCost: 1500.0,
      speedMultiplier: 1.25,
      maxSimultaneousShipments: 4,
      maxPayloadUnits: 60,
      maxProductVarieties: 4,
      maxUnitsPerType: 20,
      perkHighlights: [
        '+25% shipping speed',
        '4 concurrent shipping dispatches',
        'Max 60 units payload (20/type, 4 varieties)',
      ],
    ),
    LogisticsFleetTier(
      tierNumber: 3,
      name: 'Freight Trucks',
      description:
          'Heavy-duty commercial semi-trucks for high-volume regional transport',
      emoji: '🚚',
      upgradeCost: 12500.0,
      speedMultiplier: 1.6,
      maxSimultaneousShipments: 7,
      maxPayloadUnits: 200,
      maxProductVarieties: 7,
      maxUnitsPerType: 50,
      perkHighlights: [
        '+60% shipping speed',
        '7 concurrent shipping dispatches',
        'Max 200 units payload (50/type, 7 varieties)',
      ],
    ),
    LogisticsFleetTier(
      tierNumber: 4,
      name: 'Cargo Planes',
      description:
          'Dedicated air freight logistics network for instant mass shipping',
      emoji: '✈️',
      upgradeCost: 75000.0,
      speedMultiplier: 2.5,
      maxSimultaneousShipments: 12,
      maxPayloadUnits: 600,
      maxProductVarieties: 12,
      maxUnitsPerType: 100,
      perkHighlights: [
        '+150% shipping speed',
        '12 concurrent shipping dispatches',
        'Max 600 units payload (100/type, 12 varieties)',
      ],
    ),
  ];

  static LogisticsFleetTier getFleetTier(int tierNumber) {
    return fleetTiers.firstWhere(
      (f) => f.tierNumber == tierNumber,
      orElse: () => fleetTiers.first,
    );
  }

  static LogisticsFleetTier? getNextFleetTier(int currentTierNumber) {
    try {
      return fleetTiers.firstWhere((f) => f.tierNumber == currentTierNumber + 1);
    } catch (_) {
      return null;
    }
  }

  // =========================================================================
  // HUB Milestones (3 selectable milestones per Tier -> +1 MP each)
  // =========================================================================
  static const List<HubMilestone> hubMilestones = [
    // Tier 1
    HubMilestone(
      id: 't1_packaging',
      tierNumber: 1,
      title: 'Packaging Line',
      description: 'Deliver foundational shipping boxes to establish warehouse flow.',
      requiredItems: {'box': 15},
      mpReward: 1,
      unlockSummary: '+1 Milestone Point',
    ),
    HubMilestone(
      id: 't1_wiring',
      tierNumber: 1,
      title: 'Basic Wiring',
      description: 'Supply insulated copper wires and circuits for starter automation.',
      requiredItems: {'wires': 10, 'circuits': 5},
      mpReward: 1,
      unlockSummary: '+1 Milestone Point',
    ),
    HubMilestone(
      id: 't1_precision_parts',
      tierNumber: 1,
      title: 'Starter Mechanics',
      description: 'Produce mechanical gears and coils to prepare for assembly.',
      requiredItems: {'gears': 12, 'copper_coils': 8},
      mpReward: 1,
      unlockSummary: '+1 Milestone Point',
    ),

    // Tier 2
    HubMilestone(
      id: 't2_logistics',
      tierNumber: 2,
      title: 'Commercial Logistics',
      description: 'Supply enclosures and clocks to qualify for regional B2B freight.',
      requiredItems: {'metal_enclosure': 15, 'wall_clock': 8},
      cashCost: 1500.0,
      mpReward: 1,
      unlockSummary: '+1 Milestone Point',
    ),
    HubMilestone(
      id: 't2_electronics_hub',
      tierNumber: 2,
      title: 'Electronics Assembly',
      description: 'Deliver displays and speakers to validate intermediate lines.',
      requiredItems: {'display_screen': 10, 'speaker': 10},
      mpReward: 1,
      unlockSummary: '+1 Milestone Point',
    ),
    HubMilestone(
      id: 't2_power_prep',
      tierNumber: 2,
      title: 'Portable Power Prep',
      description: 'Deliver batteries and power banks for energy sector certification.',
      requiredItems: {'battery': 15, 'power_bank': 8},
      mpReward: 1,
      unlockSummary: '+1 Milestone Point',
    ),

    // Tier 3
    HubMilestone(
      id: 't3_robotics_wing',
      tierNumber: 3,
      title: 'Precision Robotics Wing',
      description: 'Deliver actuator assemblies and cleaning drones for heavy automation.',
      requiredItems: {'actuator_assembly': 10, 'cleaning_drone': 8},
      cashCost: 15000.0,
      mpReward: 1,
      unlockSummary: '+1 Milestone Point',
    ),
    HubMilestone(
      id: 't3_clean_grid',
      tierNumber: 3,
      title: 'Smart Grid Integration',
      description: 'Deliver smart grid modules and solar panels for grid certification.',
      requiredItems: {'smart_grid_module': 10, 'solar_panel': 10},
      mpReward: 1,
      unlockSummary: '+1 Milestone Point',
    ),
    HubMilestone(
      id: 't3_optics_telemetry',
      tierNumber: 3,
      title: 'Optics & Telemetry',
      description: 'Deliver camera modules and sensor suites for precision QC.',
      requiredItems: {'camera_module': 8, 'sensor_suite': 8},
      mpReward: 1,
      unlockSummary: '+1 Milestone Point',
    ),

    // Tier 4
    HubMilestone(
      id: 't4_flagship_consumer',
      tierNumber: 4,
      title: 'Flagship Cleanroom',
      description: 'Deliver neural chips and smartphones at cleanroom standards.',
      requiredItems: {'neural_chip': 12, 'smartphone': 15},
      cashCost: 100000.0,
      mpReward: 1,
      unlockSummary: '+1 Milestone Point',
    ),
    HubMilestone(
      id: 't4_flagship_robotics',
      tierNumber: 4,
      title: 'Autonomous Fleet Line',
      description: 'Deliver carbon chassis and delivery bots for autonomous logistics.',
      requiredItems: {'carbon_chassis': 12, 'autonomous_delivery_bot': 10},
      mpReward: 1,
      unlockSummary: '+1 Milestone Point',
    ),
    HubMilestone(
      id: 't4_flagship_energy',
      tierNumber: 4,
      title: 'Utility Clean Energy',
      description: 'Deliver power cores and wind turbines for utility-scale power.',
      requiredItems: {'power_core': 12, 'wind_turbine_generator': 10},
      mpReward: 1,
      unlockSummary: '+1 Milestone Point',
    ),

    // Tier 5
    HubMilestone(
      id: 't5_quantum_compute',
      tierNumber: 5,
      title: 'Quantum Computing',
      description: 'Deliver superconducting quantum processors.',
      requiredItems: {'quantum_processor': 15},
      cashCost: 500000.0,
      mpReward: 1,
      unlockSummary: '+1 Milestone Point',
    ),
    HubMilestone(
      id: 't5_zero_point',
      tierNumber: 5,
      title: 'Zero-Point Confinement',
      description: 'Deliver stabilized quantum cores.',
      requiredItems: {'quantum_core': 10},
      mpReward: 1,
      unlockSummary: '+1 Milestone Point',
    ),
    HubMilestone(
      id: 't5_orbital_network',
      tierNumber: 5,
      title: 'Orbital Network',
      description: 'Deliver orbital satellites for global telemetry.',
      requiredItems: {'orbital_satellite': 6},
      mpReward: 1,
      unlockSummary: '+1 Milestone Point',
    ),
  ];

  static List<HubMilestone> getMilestonesForTier(int tierNumber) {
    return hubMilestones.where((m) => m.tierNumber == tierNumber).toList();
  }

  // =========================================================================
  // Macro Project Phases (Non-Retail Project Assembly Gates -> +3 MP each)
  // =========================================================================
  static const List<ProjectPhase> projectPhases = [
    ProjectPhase(
      phaseNumber: 1,
      targetTierNumber: 3,
      title: 'Phase 1: Precision Expansion',
      description: 'Assemble non-retail structural frames and power harnesses to unlock Tier 3 Precision Tech Plant.',
      requiredProjectParts: {
        'modular_frame': 30,
        'power_harness': 20,
      },
      cashCost: 25000.0,
      mpReward: 3,
    ),
    ProjectPhase(
      phaseNumber: 2,
      targetTierNumber: 4,
      title: 'Phase 2: Cleanroom Infrastructure',
      description: 'Upgrade Phase 1 assemblies into Control Units and Thermal Cells to unlock Tier 4 Megafactory & IPO.',
      requiredProjectParts: {
        'modular_frame': 60,
        'control_unit': 25,
        'thermal_cell': 20,
      },
      cashCost: 250000.0,
      mpReward: 3,
    ),
    ProjectPhase(
      phaseNumber: 3,
      targetTierNumber: 5,
      title: 'Phase 3: Orbital Foundry Prep',
      description: 'Combine Phase 2 modules into Autonomous Cores and Fusion Arrays to unlock Tier 5 Orbital Foundry.',
      requiredProjectParts: {
        'control_unit': 50,
        'autonomous_core': 25,
        'fusion_array': 20,
      },
      cashCost: 2500000.0,
      mpReward: 3,
    ),
    ProjectPhase(
      phaseNumber: 4,
      targetTierNumber: 5,
      title: 'Phase 4: Orbital Megastructure Launch',
      description: 'Complete the ultimate cross-branch Orbital Relay assembly for Conglomerate Mastery.',
      requiredProjectParts: {
        'autonomous_core': 40,
        'fusion_array': 30,
        'orbital_relay': 15,
      },
      cashCost: 10000000.0,
      mpReward: 3,
    ),
  ];

  static ProjectPhase? getProjectPhase(int phaseNumber) {
    try {
      return projectPhases.firstWhere((p) => p.phaseNumber == phaseNumber);
    } catch (_) {
      return null;
    }
  }

  // =========================================================================
  // Milestone Upgrade Tree (Single-Currency MP, 3 Paths, No Negative Penalties)
  // =========================================================================
  static const List<UpgradeNode> upgradeNodes = [
    // --- Branch 1: OEM Parts Supplier ---
    UpgradeNode(
      id: 'high_speed_stamping',
      name: 'High-Speed Stamping',
      description: 'Basic & Intermediate Auto-Build machines enqueue extra units per tick.',
      emoji: '⚡',
      branch: UpgradeBranch.oemParts,
      maxLevel: 3,
      mpCostPerLevel: [1, 1, 2],
      requiredTier: 1,
      effectValues: [2.0, 4.0, 6.0],
      levelDescriptions: [
        '+2 extra Basic/Intermediate builds per tick',
        '+4 extra Basic/Intermediate builds per tick',
        '+6 extra Basic/Intermediate builds per tick',
      ],
    ),
    UpgradeNode(
      id: 'lean_scrap_recovery',
      name: 'Lean Scrap Recovery',
      description: 'Chance to refund raw materials when crafting Basic or Intermediate parts.',
      emoji: '♻️',
      branch: UpgradeBranch.oemParts,
      maxLevel: 3,
      mpCostPerLevel: [1, 2, 2],
      requiredTier: 2,
      prerequisiteIds: ['high_speed_stamping'],
      effectValues: [0.10, 0.18, 0.25],
      levelDescriptions: [
        '10% material refund on Basic/Intermediate crafts',
        '18% material refund on Basic/Intermediate crafts',
        '25% material refund on Basic/Intermediate crafts',
      ],
    ),
    UpgradeNode(
      id: 'oem_bulk_contracts',
      name: 'OEM Bulk Contracts',
      description: 'Boosts Manufacturing B2B contract cash payouts for parts suppliers.',
      emoji: '📦',
      branch: UpgradeBranch.oemParts,
      maxLevel: 3,
      mpCostPerLevel: [1, 2, 2],
      requiredTier: 2,
      prerequisiteIds: ['high_speed_stamping'],
      effectValues: [1.35, 1.65, 2.0],
      levelDescriptions: [
        '+35% Manufacturing B2B contract payouts',
        '+65% Manufacturing B2B contract payouts',
        '+100% Manufacturing B2B contract payouts',
      ],
    ),
    UpgradeNode(
      id: 'compact_palletizing',
      name: 'Compact Palletizing',
      description: 'Reduces Fleet payload footprint for Basic & Intermediate parts.',
      emoji: '🚚',
      branch: UpgradeBranch.oemParts,
      maxLevel: 2,
      mpCostPerLevel: [1, 2],
      requiredTier: 3,
      prerequisiteIds: ['lean_scrap_recovery'],
      effectValues: [0.75, 0.50],
      levelDescriptions: [
        'Parts use 25% less fleet payload capacity',
        'Parts use 50% less fleet payload capacity',
      ],
    ),

    // --- Branch 2: Core Factory & Caps (All-Rounder Trunk) ---
    UpgradeNode(
      id: 'factory_expansion',
      name: 'Factory Floor Expansion',
      description: 'Raises Auto-Buy capacity limits and maximum machine ownership caps.',
      emoji: '🏭',
      branch: UpgradeBranch.coreFactory,
      maxLevel: 3,
      mpCostPerLevel: [1, 1, 2],
      requiredTier: 1,
      effectValues: [1.0, 2.0, 3.0],
      levelDescriptions: [
        '+5 machine cap & +25 Auto-Buy capacity',
        '+10 machine cap & +60 Auto-Buy capacity',
        '+20 machine cap & +120 Auto-Buy capacity',
      ],
    ),
    UpgradeNode(
      id: 'throughput_overdrive',
      name: 'Throughput Overdrive',
      description: 'Raises machine throughput upgrade ceilings and global production speed.',
      emoji: '🚀',
      branch: UpgradeBranch.coreFactory,
      maxLevel: 3,
      mpCostPerLevel: [1, 2, 2],
      requiredTier: 2,
      prerequisiteIds: ['factory_expansion'],
      effectValues: [1.15, 1.30, 1.50],
      levelDescriptions: [
        '+5 throughput cap & +15% global build speed',
        '+10 throughput cap & +30% global build speed',
        '+15 throughput cap & +50% global build speed',
      ],
    ),
    UpgradeNode(
      id: 'b2b_dispatch_desk',
      name: 'B2B Dispatch Desk',
      description: 'Adds extra concurrent B2B contract slots and speeds up contract regeneration.',
      emoji: '📋',
      branch: UpgradeBranch.coreFactory,
      maxLevel: 2,
      mpCostPerLevel: [1, 2],
      requiredTier: 2,
      prerequisiteIds: ['factory_expansion'],
      effectValues: [1.0, 2.0],
      levelDescriptions: [
        '+1 B2B contract slot & -20% refill cooldown',
        '+2 B2B contract slots & -40% refill cooldown',
      ],
    ),
    UpgradeNode(
      id: 'vertical_integration',
      name: 'Vertical Integration',
      description: 'All-Rounder synergy: boosts global build speed & sales when investing in both OEM & Retail.',
      emoji: '🔗',
      branch: UpgradeBranch.coreFactory,
      maxLevel: 3,
      mpCostPerLevel: [1, 2, 2],
      requiredTier: 3,
      prerequisiteIds: ['throughput_overdrive'],
      effectValues: [0.06, 0.12, 0.20],
      levelDescriptions: [
        '+6% global speed & revenue per shared OEM/Retail rank',
        '+12% global speed & revenue per shared OEM/Retail rank',
        '+20% global speed & revenue per shared OEM/Retail rank',
      ],
    ),

    // --- Branch 3: Flagship Retail Brand ---
    UpgradeNode(
      id: 'brand_equity',
      name: 'Brand Equity',
      description: 'Increases Retail product sell prices and Storefront Auto-Sell margins.',
      emoji: '💎',
      branch: UpgradeBranch.retailBrand,
      maxLevel: 3,
      mpCostPerLevel: [1, 1, 2],
      requiredTier: 1,
      effectValues: [1.20, 1.40, 1.65],
      levelDescriptions: [
        '+20% Retail sell value',
        '+40% Retail sell value',
        '+65% Retail sell value',
      ],
    ),
    UpgradeNode(
      id: 'jit_assembly',
      name: 'Just-In-Time Assembly',
      description: 'Chance for Retail crafting to conserve input components.',
      emoji: '🧩',
      branch: UpgradeBranch.retailBrand,
      maxLevel: 3,
      mpCostPerLevel: [1, 2, 2],
      requiredTier: 2,
      prerequisiteIds: ['brand_equity'],
      effectValues: [0.12, 0.20, 0.30],
      levelDescriptions: [
        '12% chance Retail craft saves an ingredient',
        '20% chance Retail craft saves an ingredient',
        '30% chance Retail craft saves an ingredient',
      ],
    ),
    UpgradeNode(
      id: 'express_finishing',
      name: 'Express Finishing',
      description: 'Accelerates Retail product assembly and shipping speed.',
      emoji: '⏱️',
      branch: UpgradeBranch.retailBrand,
      maxLevel: 3,
      mpCostPerLevel: [1, 2, 2],
      requiredTier: 2,
      prerequisiteIds: ['brand_equity'],
      effectValues: [1.20, 1.40, 1.65],
      levelDescriptions: [
        '+20% Retail build & shipping speed',
        '+40% Retail build & shipping speed',
        '+65% Retail build & shipping speed',
      ],
    ),
    UpgradeNode(
      id: 'luxury_tenders',
      name: 'Luxury B2B Tenders',
      description: 'Boosts Retail B2B contract cash bounties.',
      emoji: '🏆',
      branch: UpgradeBranch.retailBrand,
      maxLevel: 2,
      mpCostPerLevel: [1, 2],
      requiredTier: 3,
      prerequisiteIds: ['express_finishing'],
      effectValues: [1.25, 1.55],
      levelDescriptions: [
        '+25% Retail B2B contract payouts',
        '+55% Retail B2B contract payouts',
      ],
    ),
  ];

  static UpgradeNode? getUpgradeNode(String id) {
    try {
      return upgradeNodes.firstWhere((n) => n.id == id);
    } catch (_) {
      return null;
    }
  }

  // =========================================================================
  // Phase 5: Prestige / Venture Capital Perks Catalog
  // =========================================================================
  static const List<PrestigePerk> prestigePerks = [
    PrestigePerk(
      id: 'instant_machines',
      name: 'Instant Machine Licensing',
      description: 'Acquire auto-buy and auto-build machinery immediately without tier prerequisites.',
      emoji: '⚙️',
      goldenShareCost: 5,
      perkHighlights: [
        'Immediate auto-buy machine purchases',
        'Immediate auto-build machine assembly',
        'Bypass factory tier machine gating',
      ],
    ),
    PrestigePerk(
      id: 'prototype_blueprints',
      name: 'Prototype Tech Blueprints',
      description: 'Unlock exclusive high-margin prototype line: Quantum Processor, Quantum Core, and Orbital Satellite.',
      emoji: '🔬',
      goldenShareCost: 10,
      perkHighlights: [
        'Unlocks 3 cutting-edge prototype products',
        'Industry-leading profit margins',
        'Orbital Satellite sells for \$18,500/unit',
      ],
    ),
    PrestigePerk(
      id: 'angel_seed_capital',
      name: 'Angel Investor Seed Capital',
      description: 'Begin all post-IPO production runs with \$2,500.00 cash instead of \$100.00.',
      emoji: '💼',
      goldenShareCost: 8,
      perkHighlights: [
        '\$2,500.00 starting cash per run',
        'Instant early-game bootstrapping',
        'Rapid first-hour expansion',
      ],
    ),
    PrestigePerk(
      id: 'quantum_warp_dispatch',
      name: 'Quantum Warp Logistics',
      description: 'Global 25% shipping transit speed reduction and +1 additional simultaneous shipment dispatch slot.',
      emoji: '🌌',
      goldenShareCost: 12,
      perkHighlights: [
        '+25% global shipping speed',
        '+1 concurrent shipment dispatch slot',
        'Stacks with fleet and tech tree bonuses',
      ],
    ),
  ];

  static PrestigePerk? getPrestigePerk(String perkId) {
    try {
      return prestigePerks.firstWhere((p) => p.id == perkId);
    } catch (_) {
      return null;
    }
  }
}

