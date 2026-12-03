// ignore_for_file: avoid_slow_async_io, unawaited_futures, deprecated_member_use, sort_constructors_first, implementation_imports
import 'package:drift/drift.dart' as drift;
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lat_lng_to_timezone/lat_lng_to_timezone.dart' as tzlookup;
import 'package:timezone/timezone.dart' as tz;

import '../../core/database.dart';
import '../../data/city_database.dart';
import '../../data/models.dart';
import '../ui/utils/responsive_helper.dart';
import 'styles.dart';
import 'widgets/celestial_widgets.dart';

class InputScreen extends ConsumerStatefulWidget {
  const InputScreen({super.key, this.onSelectionMode = false});
  final bool onSelectionMode;

  @override
  ConsumerState<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends ConsumerState<InputScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _citySearchController = TextEditingController();
  final TextEditingController _latitudeController = TextEditingController();
  final TextEditingController _longitudeController = TextEditingController();
  final TextEditingController _timezoneController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  DateTime _selectedTime = DateTime.now();
  City? _selectedCity;
  List<AutoSuggestBoxItem<City>> _cityItems = [];
  List<AutoSuggestBoxItem<String>> _timezoneItems = [];
  bool _isLoadingLocation = false;
  bool _useManualCoordinates = false;
  String _selectedProfileTag = 'Self';

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onIdentityChanged);
    _latitudeController.addListener(_updateTimezoneFromCoords);
    _longitudeController.addListener(_updateTimezoneFromCoords);
  }

  void _onIdentityChanged() {
    if (mounted) setState(() {});
  }

  void _updateTimezoneFromCoords() {
    final lat = double.tryParse(_latitudeController.text);
    final lon = double.tryParse(_longitudeController.text);
    if (lat != null &&
        lon != null &&
        lat >= -90 &&
        lat <= 90 &&
        lon >= -180 &&
        lon <= 180) {
      try {
        final guessed = tzlookup.latLngToTimezoneString(lat, lon);
        if (_timezoneController.text != guessed) {
          setState(() {
            _timezoneController.text = guessed;
          });
        }
      } catch (e) {
        debugPrint('Error looking up timezone: $e');
      }
    }
  }

  void _onTimezoneSearch(String text) {
    final list = tz.timeZoneDatabase.locations.keys;
    final results = list
        .where((loc) => loc.toLowerCase().contains(text.toLowerCase()))
        .take(15);
    setState(() {
      _timezoneItems = results.map((tzone) {
        return AutoSuggestBoxItem<String>(
          value: tzone,
          label: tzone,
          onSelected: () {
            setState(() {
              _timezoneController.text = tzone;
            });
          },
        );
      }).toList();
    });
  }

  Future<void> _onCitySearch(String text) async {
    if (text.length < 2) {
      if (_cityItems.isNotEmpty) setState(() => _cityItems = []);
      return;
    }

    final results = await CityDatabase.searchCities(text);
    final limited = results.take(10);
    setState(() {
      _cityItems = limited.map((city) {
        return AutoSuggestBoxItem<City>(
          value: city,
          label: '${city.name}, ${city.country}',
          onSelected: () {
            setState(() {
              _selectedCity = city;
            });
          },
        );
      }).toList();
    });
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      final city = await CityDatabase.getCurrentLocation();
      if (city != null && mounted) {
        setState(() {
          _selectedCity = city;
          _citySearchController.text = city.displayName;
        });

        displayInfoBar(
          context,
          builder: (context, close) {
            return InfoBar(
              title: const Text('Location Found'),
              content: Text(city.displayName),
              severity: InfoBarSeverity.success,
              onClose: close,
            );
          },
        );
      } else if (mounted) {
        displayInfoBar(
          context,
          builder: (context, close) {
            return InfoBar(
              title: const Text('Location Error'),
              content: const Text(
                'Could not detect location. Please search manually.',
              ),
              severity: InfoBarSeverity.warning,
              onClose: close,
            );
          },
        );
      }
    } catch (e) {
      if (mounted) {
        displayInfoBar(
          context,
          builder: (context, close) {
            return InfoBar(
              title: const Text('Permission Error'),
              content: const Text('Location permission denied or unavailable'),
              severity: InfoBarSeverity.error,
              onClose: close,
            );
          },
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    }
  }

  Future<void> _generateChart() async {
    if (_formKey.currentState!.validate()) {
      if (!_useManualCoordinates && _selectedCity == null) {
        displayInfoBar(
          context,
          builder: (context, close) {
            return InfoBar(
              title: const Text('Missing Information'),
              content: const Text(
                'Please select a birth place or enter coordinates manually',
              ),
              severity: InfoBarSeverity.warning,
              onClose: close,
            );
          },
        );
        return;
      }

      if (_useManualCoordinates) {
        final lat = double.tryParse(_latitudeController.text);
        final long = double.tryParse(_longitudeController.text);

        if (lat == null ||
            long == null ||
            lat < -90 ||
            lat > 90 ||
            long < -180 ||
            long > 180) {
          displayInfoBar(
            context,
            builder: (context, close) {
              return InfoBar(
                title: const Text('Invalid Coordinates'),
                content: const Text(
                  'Please enter valid latitude (-90 to 90) and longitude (-180 to 180)',
                ),
                severity: InfoBarSeverity.warning,
                onClose: close,
              );
            },
          );
          return;
        }
      }

      // Validate Date (Future checks)
      final now = DateTime.now();
      if (_selectedDate.isAfter(now)) {
        displayInfoBar(
          context,
          builder: (context, close) {
            return InfoBar(
              title: const Text('Invalid Date'),
              content: const Text('Birth date cannot be in the future.'),
              severity: InfoBarSeverity.warning,
              onClose: close,
            );
          },
        );
        return;
      }

      final dt = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final double lat;
      final double long;
      final String locationName;
      final String timezone;

      if (_useManualCoordinates) {
        lat = double.parse(_latitudeController.text);
        long = double.parse(_longitudeController.text);
        locationName =
            'Lat: ${lat.toStringAsFixed(4)}, Long: ${long.toStringAsFixed(4)}';
        timezone = _timezoneController.text.isNotEmpty
            ? _timezoneController.text
            : 'UTC';
      } else {
        lat = _selectedCity!.latitude;
        long = _selectedCity!.longitude;
        locationName = _selectedCity!.displayName;
        timezone = _selectedCity!.timezone;
      }

      // Save to Database
      final name = _nameController.text;
      final db = ref.read(databaseProvider);

      try {
        await db
            .into(db.charts)
            .insert(
              ChartsCompanion.insert(
                name: drift.Value(name),
                birthTime: drift.Value(dt.toIso8601String()),
                latitude: drift.Value(lat),
                longitude: drift.Value(long),
                locationName: drift.Value(locationName),
                timezone: drift.Value(timezone),
              ),
            );
      } catch (e) {
        if (mounted) {
          displayInfoBar(
            context,
            builder: (context, close) {
              return InfoBar(
                title: const Text('Database Error'),
                content: Text('Failed to save chart: $e'),
                severity: InfoBarSeverity.error,
                onClose: close,
              );
            },
          );
        }
        return; // Don't navigate if save fails
      }

      final birthData = BirthData(
        dateTime: dt,
        location: Location(latitude: lat, longitude: long),
        name: name,
        place: locationName,
        timezone: timezone,
      );

      if (!mounted) return;

      if (widget.onSelectionMode) {
        context.pop(birthData);
      } else {
        // Navigate to Chart Screen
        context.push('/chart', extra: birthData);
      }
    } else {
      // Provide feedback if form is invalid
      displayInfoBar(
        context,
        builder: (context, close) {
          return InfoBar(
            title: const Text('Validation Error'),
            content: const Text('Please check all fields and try again.'),
            severity: InfoBarSeverity.error,
            onClose: close,
          );
        },
      );
    }
  }

  @override
  void dispose() {
    _nameController.removeListener(_onIdentityChanged);
    _nameController.dispose();
    _citySearchController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _timezoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final step1Done = _nameController.text.trim().isNotEmpty;
    final step3Done = _useManualCoordinates
        ? (_latitudeController.text.trim().isNotEmpty &&
              _longitudeController.text.trim().isNotEmpty)
        : _selectedCity != null;
    final accent = AppStyles.accentOf(context);

    final cardPad = EdgeInsets.all(
      ResponsiveHelper.useMobileLayout(context) ? 14 : 20,
    );

    return ScaffoldPage(
      header: PageHeader(
        title: Text(
          'New Chart',
          style: AppStyles.displayStyle(
            context,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: const Icon(FluentIcons.back),
          onPressed: () => context.pop(),
        ),
      ),
      content: SingleChildScrollView(
        child: Padding(
          padding: ResponsiveHelper.getResponsivePadding(context),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Live 3-step progress strip
                    _buildStepProgressBar(
                      context,
                      step1Done: step1Done,
                      step2Done: true,
                      step3Done: step3Done,
                    ),
                    const SizedBox(height: 16),

                    // Step 1: Personal Details
                    CelestialCard(
                      padding: cardPad,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStepHeader(
                            context,
                            stepNumber: '01',
                            icon: FluentIcons.personalize,
                            title: 'Personal Details',
                            accent: accent,
                          ),
                          const SizedBox(height: 18),
                          InfoLabel(
                            label: 'Full Name',
                            child: TextFormBox(
                              controller: _nameController,
                              placeholder: 'Enter Name',
                              prefix: const Padding(
                                padding: EdgeInsets.only(left: 8.0),
                                child: Icon(FluentIcons.contact),
                              ),
                              validator: (value) =>
                                  value == null || value.isEmpty
                                  ? 'Required'
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Profile Type (Optional)',
                            style: FluentTheme.of(context).typography.caption,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: ['Self', 'Partner', 'Family', 'Client']
                                .map((tag) {
                                  final selected = _selectedProfileTag == tag;
                                  return HoverButton(
                                    onPressed: () => setState(
                                      () => _selectedProfileTag = tag,
                                    ),
                                    builder: (context, states) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? accent.withValues(alpha: 0.18)
                                              : AppStyles.elevatedSurfaceOf(
                                                  context,
                                                ),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          border: Border.all(
                                            color: selected
                                                ? accent
                                                : states.isHovered
                                                ? accent.withValues(alpha: 0.45)
                                                : AppStyles.borderOf(context),
                                          ),
                                        ),
                                        child: Text(
                                          tag,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: selected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: selected
                                                ? accent
                                                : AppStyles.mutedTextOf(
                                                    context,
                                                  ),
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                })
                                .toList(),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Step 2: Birth Time & Date
                    CelestialCard(
                      padding: cardPad,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStepHeader(
                            context,
                            stepNumber: '02',
                            icon: FluentIcons.calendar,
                            title: 'Birth Date & Time',
                            accent: accent,
                          ),
                          const SizedBox(height: 18),
                          if (ResponsiveHelper.useMobileLayout(context))
                            Column(
                              children: [
                                InfoLabel(
                                  label: 'Date',
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: DatePicker(
                                      selected: _selectedDate,
                                      onChanged: (v) =>
                                          setState(() => _selectedDate = v),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                InfoLabel(
                                  label: 'Time',
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: TimePicker(
                                      selected: _selectedTime,
                                      onChanged: (v) =>
                                          setState(() => _selectedTime = v),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          else
                            Row(
                              children: [
                                Expanded(
                                  child: InfoLabel(
                                    label: 'Date',
                                    child: DatePicker(
                                      selected: _selectedDate,
                                      onChanged: (v) =>
                                          setState(() => _selectedDate = v),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: InfoLabel(
                                    label: 'Time',
                                    child: TimePicker(
                                      selected: _selectedTime,
                                      onChanged: (v) =>
                                          setState(() => _selectedTime = v),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Step 3: Location
                    CelestialCard(
                      padding: cardPad,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStepHeader(
                            context,
                            stepNumber: '03',
                            icon: FluentIcons.location,
                            title: 'Birth Place',
                            accent: accent,
                          ),
                          const SizedBox(height: 18),
                          // Toggle for manual coordinates
                          Checkbox(
                            checked: _useManualCoordinates,
                            onChanged: (value) {
                              setState(() {
                                _useManualCoordinates = value ?? false;
                                if (!_useManualCoordinates) {
                                  _latitudeController.clear();
                                  _longitudeController.clear();
                                }
                              });
                            },
                            content: const Flexible(
                              child: Text('Enter coordinates manually'),
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (_useManualCoordinates)
                            ResponsiveHelper.useMobileLayout(context)
                                ? Column(
                                    children: [
                                      InfoLabel(
                                        label: 'Latitude (-90 to 90)',
                                        child: TextFormBox(
                                          controller: _latitudeController,
                                          placeholder: 'e.g., 28.6139',
                                          prefix: const Padding(
                                            padding: EdgeInsets.only(left: 8.0),
                                            child: Icon(FluentIcons.globe),
                                          ),
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                                signed: true,
                                              ),
                                          validator: (value) {
                                            if (!_useManualCoordinates)
                                              return null;
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'Required';
                                            }
                                            final lat = double.tryParse(value);
                                            if (lat == null) {
                                              return 'Invalid number';
                                            }
                                            if (lat < -90 || lat > 90) {
                                              return 'Must be -90 to 90';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      InfoLabel(
                                        label: 'Longitude (-180 to 180)',
                                        child: TextFormBox(
                                          controller: _longitudeController,
                                          placeholder: 'e.g., 77.2090',
                                          prefix: const Padding(
                                            padding: EdgeInsets.only(left: 8.0),
                                            child: Icon(FluentIcons.globe),
                                          ),
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                                signed: true,
                                              ),
                                          validator: (value) {
                                            if (!_useManualCoordinates)
                                              return null;
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'Required';
                                            }
                                            final long = double.tryParse(value);
                                            if (long == null) {
                                              return 'Invalid number';
                                            }
                                            if (long < -180 || long > 180) {
                                              return 'Must be -180 to 180';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      InfoLabel(
                                        label: 'Timezone Override',
                                        child: AutoSuggestBox<String>(
                                          controller: _timezoneController,
                                          items: _timezoneItems,
                                          onChanged: (text, reason) {
                                            _onTimezoneSearch(text);
                                          },
                                          onSelected: (item) {
                                            setState(() {
                                              _timezoneController.text =
                                                  item.value!;
                                            });
                                          },
                                          placeholder: 'e.g., Europe/London',
                                        ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: InfoLabel(
                                              label: 'Latitude (-90 to 90)',
                                              child: TextFormBox(
                                                controller: _latitudeController,
                                                placeholder: 'e.g., 28.6139',
                                                prefix: const Padding(
                                                  padding: EdgeInsets.only(
                                                    left: 8.0,
                                                  ),
                                                  child: Icon(
                                                    FluentIcons.globe,
                                                  ),
                                                ),
                                                keyboardType:
                                                    const TextInputType.numberWithOptions(
                                                      decimal: true,
                                                      signed: true,
                                                    ),
                                                validator: (value) {
                                                  if (!_useManualCoordinates) {
                                                    return null;
                                                  }
                                                  if (value == null ||
                                                      value.isEmpty) {
                                                    return 'Required';
                                                  }
                                                  final lat = double.tryParse(
                                                    value,
                                                  );
                                                  if (lat == null) {
                                                    return 'Invalid number';
                                                  }
                                                  if (lat < -90 || lat > 90) {
                                                    return 'Must be -90 to 90';
                                                  }
                                                  return null;
                                                },
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: InfoLabel(
                                              label: 'Longitude (-180 to 180)',
                                              child: TextFormBox(
                                                controller:
                                                    _longitudeController,
                                                placeholder: 'e.g., 77.2090',
                                                prefix: const Padding(
                                                  padding: EdgeInsets.only(
                                                    left: 8.0,
                                                  ),
                                                  child: Icon(
                                                    FluentIcons.globe,
                                                  ),
                                                ),
                                                keyboardType:
                                                    const TextInputType.numberWithOptions(
                                                      decimal: true,
                                                      signed: true,
                                                    ),
                                                validator: (value) {
                                                  if (!_useManualCoordinates) {
                                                    return null;
                                                  }
                                                  if (value == null ||
                                                      value.isEmpty) {
                                                    return 'Required';
                                                  }
                                                  final long = double.tryParse(
                                                    value,
                                                  );
                                                  if (long == null) {
                                                    return 'Invalid number';
                                                  }
                                                  if (long < -180 ||
                                                      long > 180) {
                                                    return 'Must be -180 to 180';
                                                  }
                                                  return null;
                                                },
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      InfoLabel(
                                        label: 'Timezone Override',
                                        child: AutoSuggestBox<String>(
                                          controller: _timezoneController,
                                          items: _timezoneItems,
                                          onChanged: (text, reason) {
                                            _onTimezoneSearch(text);
                                          },
                                          onSelected: (item) {
                                            setState(() {
                                              _timezoneController.text =
                                                  item.value!;
                                            });
                                          },
                                          placeholder: 'e.g., Europe/London',
                                        ),
                                      ),
                                    ],
                                  )
                          else
                            ResponsiveHelper.useMobileLayout(context)
                                ? Column(
                                    children: [
                                      SizedBox(
                                        height: 56,
                                        child: AutoSuggestBox<City>(
                                          controller: _citySearchController,
                                          items: _cityItems,
                                          onChanged: (text, reason) {
                                            _onCitySearch(text);
                                          },
                                          onSelected: (item) {
                                            setState(() {
                                              _selectedCity = item.value;
                                            });
                                          },
                                          placeholder: 'Search city...',
                                          leadingIcon: const Padding(
                                            padding: EdgeInsets.all(8.0),
                                            child: Icon(FluentIcons.city_next),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      SizedBox(
                                        height: 56,
                                        width: double.infinity,
                                        child: FilledButton(
                                          onPressed: _isLoadingLocation
                                              ? null
                                              : _useCurrentLocation,
                                          child: _isLoadingLocation
                                              ? const SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child: ProgressRing(
                                                    strokeWidth: 2,
                                                  ),
                                                )
                                              : const Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Icon(FluentIcons.location),
                                                    SizedBox(width: 8),
                                                    Flexible(
                                                      child: Text(
                                                        'Use Current Location',
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Row(
                                    children: [
                                      Expanded(
                                        child: SizedBox(
                                          height: 40,
                                          child: AutoSuggestBox<City>(
                                            controller: _citySearchController,
                                            items: _cityItems,
                                            onChanged: (text, reason) {
                                              _onCitySearch(text);
                                            },
                                            onSelected: (item) {
                                              setState(() {
                                                _selectedCity = item.value;
                                              });
                                            },
                                            placeholder: 'Search city...',
                                            leadingIcon: const Padding(
                                              padding: EdgeInsets.all(8.0),
                                              child: Icon(
                                                FluentIcons.city_next,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      SizedBox(
                                        height: 40,
                                        width: 40,
                                        child: FilledButton(
                                          onPressed: _isLoadingLocation
                                              ? null
                                              : _useCurrentLocation,
                                          child: _isLoadingLocation
                                              ? const SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child: ProgressRing(
                                                    strokeWidth: 2,
                                                  ),
                                                )
                                              : const Icon(
                                                  FluentIcons.location,
                                                ),
                                        ),
                                      ),
                                    ],
                                  ),
                          if (!_useManualCoordinates && _selectedCity != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: CelestialCard(
                                elevated: true,
                                accentBorder: true,
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Icon(
                                      FluentIcons.location_fill,
                                      color: accent,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _selectedCity!.displayName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${_selectedCity!.latitude.toStringAsFixed(4)}°N, ${_selectedCity!.longitude.toStringAsFixed(4)}°E',
                                            style: AppStyles.tabularStyle(
                                              context,
                                              fontSize: 12,
                                              color: AppStyles.mutedTextOf(
                                                context,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Action
                    SizedBox(
                      height: ResponsiveHelper.useMobileLayout(context)
                          ? 56
                          : 48,
                      child: FilledButton(
                        onPressed: _generateChart,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(FluentIcons.favorite_star, size: 16),
                            SizedBox(width: 8),
                            Text(
                              'Generate Chart',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepProgressBar(
    BuildContext context, {
    required bool step1Done,
    required bool step2Done,
    required bool step3Done,
  }) {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        _buildStepPill(context, '1. Identity', step1Done),
        _buildStepPill(context, '2. Birth Moment', step2Done),
        _buildStepPill(context, '3. Birth Place', step3Done),
      ],
    );
  }

  Widget _buildStepPill(BuildContext context, String label, bool completed) {
    final accent = AppStyles.accentOf(context);
    final tone = completed ? AppStyles.beneficColor : accent;
    return CelestialBadge(
      label: label,
      icon: completed ? FluentIcons.check_mark : FluentIcons.radio_bullet,
      color: tone,
    );
  }

  Widget _buildStepHeader(
    BuildContext context, {
    required String stepNumber,
    required IconData icon,
    required String title,
    required Color accent,
  }) {
    return Row(
      children: [
        CelestialBadge(label: stepNumber, color: accent),
        const SizedBox(width: 10),
        Icon(icon, size: 18, color: accent),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: AppStyles.displayStyle(
              context,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
