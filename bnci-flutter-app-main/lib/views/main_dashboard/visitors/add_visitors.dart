import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import 'package:flutter_native_contact_picker/model/contact.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/hierarchy_node_model.dart';
import 'package:bnci/model/members_model.dart';
import 'package:bnci/model/visitors_model.dart';
import 'package:bnci/routes/api_routes.dart';
import 'package:bnci/service/geo_local_catalog.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/constants/themes.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_date_picker.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_textfield.dart';
import 'package:bnci/views/widgets/searchable_node_field.dart';

class AddVisitors extends StatefulWidget {
  final VisitorsData? visitorToEdit;
  const AddVisitors({super.key, this.visitorToEdit});

  @override
  State<AddVisitors> createState() => _AddVisitorsState();
}

class _AddVisitorsState extends State<AddVisitors> {
  late HomeController homeController;

  late TextEditingController firstNameController,
      lastNameController,
      companyNameController,
      mobileNumberController,
      emailController,
      address1Controller,
      address2Controller,
      postCodeController,
      professionController,
      dateController,
      visitedPlaceController;

  final emailRegExp = RegExp(
    r'^[a-zA-Z0-9.a-zA-Z0-9.!#$%&’*+/=?^_`{|}~-]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
  );

  final PageController _pageController = PageController();
  int _currentStep = 0;

  static const _steps = [
    'Chapter',
    'Personal',
    'Contact',
    'Address',
    'Visit',
  ];

  static const _visitTypes = ['Visitor', 'Guest', 'Substitute'];

  final FlutterNativeContactPicker _contactPicker =
      FlutterNativeContactPicker();

  List<HierarchyNodeData> _countries = [];
  List<HierarchyNodeData> _states = [];
  List<HierarchyNodeData> _districts = [];
  List<HierarchyNodeData> _chapters = [];
  String? _selectedCountryName;
  String? _selectedStateName;
  String? _selectedDistrictName;
  String? _selectedChapterName;
  int? _selectedCountryId;
  int? _selectedStateId;
  int? _selectedDistrictId;
  int? _selectedChapterId;
  bool _loadingChapters = false;
  bool _chaptersFetched = false;

  List<HierarchyNodeData> _addrCountries = [];
  List<HierarchyNodeData> _addrStates = [];
  List<HierarchyNodeData> _addrCities = [];
  String? _addrCountryName;
  String? _addrStateName;
  String? _addrCityName;
  int? _addrCountryId;
  int? _addrStateId;
  int? _addrCityId;

  String? _visitType;

  @override
  void initState() {
    homeController = context.read<HomeController>();
    final toEdit = widget.visitorToEdit;

    final fullName = (toEdit?.visitorName ?? '').trim();
    final nameParts = fullName.isEmpty ? <String>[] : fullName.split(RegExp(r'\s+'));
    firstNameController = TextEditingController(
      text: toEdit?.firstName ?? (nameParts.isNotEmpty ? nameParts.first : ''),
    );
    lastNameController = TextEditingController(
      text: toEdit?.lastName ??
          (nameParts.length > 1 ? nameParts.sublist(1).join(' ') : ''),
    );
    companyNameController = TextEditingController(text: toEdit?.companyName);
    visitedPlaceController = TextEditingController(text: toEdit?.visitedPlace);
    dateController = TextEditingController(text: toEdit?.visitDate);
    professionController = TextEditingController(
      text: toEdit?.profession ??
          toEdit?.designation ??
          toEdit?.visitorDesignation ??
          '',
    );
    address1Controller = TextEditingController(text: toEdit?.address1);
    address2Controller = TextEditingController(text: toEdit?.address2);
    postCodeController = TextEditingController(text: toEdit?.postCode);

    String initialMobile = toEdit?.mobileNumber ?? '';
    if (initialMobile.startsWith('+91-')) {
      initialMobile = initialMobile.replaceFirst('+91-', '');
    }
    mobileNumberController = TextEditingController(text: initialMobile);
    emailController = TextEditingController(text: toEdit?.email ?? '');

    _visitType = toEdit?.visitType;
    if (_visitType != null && _visitType!.isNotEmpty) {
      final match = _visitTypes.firstWhere(
        (t) => t.toLowerCase() == _visitType!.toLowerCase(),
        orElse: () => _visitType!,
      );
      _visitType = match;
    }

    _addrCountryName = toEdit?.addressCountry;
    _addrStateName = toEdit?.addressState;
    _addrCityName = toEdit?.addressCity;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.setSelectedVisitorDate = toEdit?.visitDate ?? '';
      _loadCountriesAndPrefill();
    });
    super.initState();
  }

  Future<void> _loadCountriesAndPrefill() async {
    await GeoLocalCatalog.instance.ensureLoaded();
    if (!mounted) return;

    setState(() {
      _countries = GeoLocalCatalog.instance.countries;
      _addrCountries = GeoLocalCatalog.instance.countries;
    });

    if (_addrCountryName != null && _addrCountryName!.trim().isNotEmpty) {
      HierarchyNodeData? country;
      for (final c in _addrCountries) {
        if ((c.name ?? '').toLowerCase() ==
            _addrCountryName!.trim().toLowerCase()) {
          country = c;
          break;
        }
      }
      if (country != null) {
        _addrCountryId = country.id;
        _addrCountryName = country.name;
        _addrStates =
            GeoLocalCatalog.instance.statesForCountry(_addrCountryId);
        if (_addrStateName != null) {
          HierarchyNodeData? state;
          for (final s in _addrStates) {
            if ((s.name ?? '').toLowerCase() ==
                _addrStateName!.trim().toLowerCase()) {
              state = s;
              break;
            }
          }
          if (state != null) {
            _addrStateId = state.id;
            _addrStateName = state.name;
            _addrCities =
                GeoLocalCatalog.instance.districtsForState(_addrStateId);
            if (_addrCityName != null) {
              for (final city in _addrCities) {
                if ((city.name ?? '').toLowerCase() ==
                    _addrCityName!.trim().toLowerCase()) {
                  _addrCityId = city.id;
                  _addrCityName = city.name;
                  break;
                }
              }
            }
          }
        }
        setState(() {});
      }
    }

    final toEdit = widget.visitorToEdit;
    if (toEdit == null || toEdit.stateId == null || toEdit.stateId! <= 0) {
      return;
    }

    final matchedState = GeoLocalCatalog.instance.findStateById(toEdit.stateId);
    final matchedCountry = matchedState?.parentId != null
        ? GeoLocalCatalog.instance.findCountryById(matchedState!.parentId)
        : null;

    setState(() {
      _selectedCountryId = matchedCountry?.id;
      _selectedCountryName = matchedCountry?.name;
      _states = GeoLocalCatalog.instance.statesForCountry(_selectedCountryId);
      _selectedStateId = matchedState?.id ?? toEdit.stateId;
      _selectedStateName = matchedState?.name ?? toEdit.stateName;
      _districts =
          GeoLocalCatalog.instance.districtsForState(_selectedStateId);
      _selectedChapterId = toEdit.chapterId;
      _selectedChapterName = toEdit.chapterName;
      if (toEdit.chapterName != null &&
          visitedPlaceController.text.trim().isEmpty) {
        visitedPlaceController.text = toEdit.chapterName!;
      }
    });

    if (_selectedStateId != null || _selectedDistrictId != null) {
      await _loadChaptersForScope(
        districtId: _selectedDistrictId,
        stateId: _selectedStateId,
        districtName: _selectedDistrictName,
        clearSelection: false,
      );
    }
  }

  Future<void> _loadChaptersForScope({
    int? districtId,
    int? stateId,
    String? districtName,
    bool clearSelection = true,
  }) async {
    final parentId = districtId ?? stateId;
    final keepId = clearSelection ? null : _selectedChapterId;
    final keepName = clearSelection ? null : _selectedChapterName;
    setState(() {
      _loadingChapters = true;
      _chaptersFetched = false;
      _chapters = [];
      if (clearSelection) {
        _selectedChapterName = null;
        _selectedChapterId = null;
      }
    });
    if (parentId == null && (districtName == null || districtName.trim().isEmpty)) {
      setState(() {
        _loadingChapters = false;
        _chaptersFetched = true;
      });
      return;
    }
    final response = await homeController.getHierarchyNodes(
      type: 'chapter',
      parentId: parentId,
      parentName: districtName ?? _selectedDistrictName,
    );
    if (!mounted) return;
    setState(() {
      _loadingChapters = false;
      _chaptersFetched = true;
      if (response.status == Status.COMPLETED) {
        _chapters = response.data ?? [];
      } else {
        _chapters = [];
      }
      if (keepId != null || (keepName != null && keepName.trim().isNotEmpty)) {
        HierarchyNodeData? match;
        for (final c in _chapters) {
          if (keepId != null && c.id == keepId) {
            match = c;
            break;
          }
          if (keepName != null &&
              (c.name ?? '').trim().toLowerCase() ==
                  keepName.trim().toLowerCase()) {
            match = c;
            break;
          }
        }
        if (match != null) {
          _selectedChapterId = match.id;
          _selectedChapterName = match.name;
        } else {
          _selectedChapterId = keepId;
          _selectedChapterName = keepName;
        }
      }
    });
  }

  void _onCountrySelected(HierarchyNodeData country) {
    setState(() {
      _selectedCountryName = country.name;
      _selectedCountryId = country.id;
      _selectedStateName = null;
      _selectedStateId = null;
      _selectedDistrictName = null;
      _selectedDistrictId = null;
      _selectedChapterName = null;
      _selectedChapterId = null;
      _states = GeoLocalCatalog.instance.statesForCountry(country.id);
      _districts = [];
      _chapters = [];
      _chaptersFetched = false;
    });
  }

  void _onStateSelected(HierarchyNodeData state) {
    setState(() {
      _selectedStateName = state.name;
      _selectedStateId = state.id;
      _selectedDistrictName = null;
      _selectedDistrictId = null;
      _selectedChapterName = null;
      _selectedChapterId = null;
      _districts = GeoLocalCatalog.instance.districtsForState(state.id);
      _chapters = [];
      _chaptersFetched = false;
      if (_selectedCountryId == null && state.parentId != null) {
        final country =
            GeoLocalCatalog.instance.findCountryById(state.parentId);
        _selectedCountryId = country?.id;
        _selectedCountryName = country?.name;
        _states = GeoLocalCatalog.instance.statesForCountry(_selectedCountryId);
      }
    });
  }

  Future<void> _onDistrictSelected(HierarchyNodeData district) async {
    setState(() {
      _selectedDistrictName = district.name;
      _selectedDistrictId = district.id;
      _selectedChapterName = null;
      _selectedChapterId = null;
      _chapters = [];
      _chaptersFetched = false;
    });
    await _loadChaptersForScope(
      districtId: district.id,
      stateId: _selectedStateId,
      districtName: district.name,
    );
  }

  void _onChapterSelected(HierarchyNodeData chapter) {
    setState(() {
      _selectedChapterName = chapter.name;
      _selectedChapterId = chapter.id;
      if ((chapter.name ?? '').isNotEmpty) {
        visitedPlaceController.text = chapter.name!;
      }
    });
  }

  void _onAddrCountrySelected(HierarchyNodeData country) {
    setState(() {
      _addrCountryName = country.name;
      _addrCountryId = country.id;
      _addrStateName = null;
      _addrStateId = null;
      _addrCityName = null;
      _addrCityId = null;
      _addrStates = GeoLocalCatalog.instance.statesForCountry(country.id);
      _addrCities = [];
    });
  }

  void _onAddrStateSelected(HierarchyNodeData state) {
    setState(() {
      _addrStateName = state.name;
      _addrStateId = state.id;
      _addrCityName = null;
      _addrCityId = null;
      _addrCities = GeoLocalCatalog.instance.districtsForState(state.id);
    });
  }

  void _onAddrCitySelected(HierarchyNodeData city) {
    setState(() {
      _addrCityName = city.name;
      _addrCityId = city.id;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    companyNameController.dispose();
    mobileNumberController.dispose();
    emailController.dispose();
    address1Controller.dispose();
    address2Controller.dispose();
    postCodeController.dispose();
    professionController.dispose();
    dateController.dispose();
    visitedPlaceController.dispose();
    super.dispose();
  }

  Future<bool> _requestContactsPermission() async {
    if (kIsWeb) return false;
    var status = await Permission.contacts.status;
    if (status.isGranted) return true;
    if (status.isDenied) {
      var result = await Permission.contacts.request();
      if (result.isGranted) return true;
      if (!mounted) return false;
      CustomToast.show(
        context,
        title: 'Contacts permission is required',
        isError: true,
      );
      return false;
    }
    if (status.isPermanentlyDenied) {
      if (mounted) {
        CustomToast.show(
          context,
          title: 'Enable Contacts permission in settings',
          isError: true,
        );
      }
      await openAppSettings();
      return false;
    }
    return false;
  }

  String _digitsPhone(String? raw) {
    final digits = (raw ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '';
    return digits.length > 10 ? digits.substring(digits.length - 10) : digits;
  }

  Future<void> _pickContactForName() async {
    if (kIsWeb) {
      CustomToast.show(
        context,
        title: 'Contact picker works on mobile app only',
        isError: true,
      );
      return;
    }
    final permissionGranted = await _requestContactsPermission();
    if (!permissionGranted) return;

    try {
      final Contact? contact = await _contactPicker.selectContact();
      if (contact == null || !mounted) return;
      final fullName = (contact.fullName ?? '').trim();
      final parts =
          fullName.isEmpty ? <String>[] : fullName.split(RegExp(r'\s+'));
      final phone = _digitsPhone(
        contact.selectedPhoneNumber ??
            (contact.phoneNumbers?.isNotEmpty == true
                ? contact.phoneNumbers!.first
                : null),
      );
      setState(() {
        firstNameController.text = parts.isNotEmpty ? parts.first : '';
        lastNameController.text =
            parts.length > 1 ? parts.sublist(1).join(' ') : '';
        if (phone.isNotEmpty) {
          mobileNumberController.text = phone;
        }
      });
    } catch (e) {
      if (!mounted) return;
      CustomToast.show(
        context,
        title: 'Could not open contacts. Try again on your phone.',
        isError: true,
      );
    }
  }

  Future<void> _pickContactForPhone() async {
    if (kIsWeb) {
      CustomToast.show(
        context,
        title: 'Contact picker works on mobile app only',
        isError: true,
      );
      return;
    }
    final permissionGranted = await _requestContactsPermission();
    if (!permissionGranted) return;

    try {
      // Prefer phone-number picker when available (lets user pick which number).
      Contact? contact;
      try {
        contact = await _contactPicker.selectPhoneNumber();
      } catch (_) {
        contact = await _contactPicker.selectContact();
      }
      if (contact == null || !mounted) return;

      final phone = _digitsPhone(
        contact.selectedPhoneNumber ??
            (contact.phoneNumbers?.isNotEmpty == true
                ? contact.phoneNumbers!.first
                : null),
      );
      if (phone.isEmpty) {
        CustomToast.show(
          context,
          title: 'No phone number found for this contact',
          isError: true,
        );
        return;
      }
      setState(() {
        mobileNumberController.text = phone;
      });
    } catch (e) {
      if (!mounted) return;
      CustomToast.show(
        context,
        title: 'Could not open contacts. Try again on your phone.',
        isError: true,
      );
    }
  }

  bool _validateStep(int step) {
    switch (step) {
      case 0:
        if (_selectedCountryId == null) {
          CustomToast.show(context, title: 'Please select country', isError: true);
          return false;
        }
        if (_selectedStateId == null) {
          CustomToast.show(context, title: 'Please select state', isError: true);
          return false;
        }
        if (_selectedDistrictId == null) {
          CustomToast.show(context, title: 'Please select district', isError: true);
          return false;
        }
        if (_selectedChapterId == null) {
          CustomToast.show(
            context,
            title: _chaptersFetched && _chapters.isEmpty
                ? 'No chapter assigned for this district'
                : 'Please select chapter',
            isError: true,
          );
          return false;
        }
        return true;
      case 1:
        if (firstNameController.text.trim().isEmpty) {
          CustomToast.show(context, title: 'Please enter first name', isError: true);
          return false;
        }
        if (lastNameController.text.trim().isEmpty) {
          CustomToast.show(context, title: 'Please enter last name', isError: true);
          return false;
        }
        if (companyNameController.text.trim().isEmpty) {
          CustomToast.show(context, title: 'Please enter company name', isError: true);
          return false;
        }
        return true;
      case 2:
        final mobile = mobileNumberController.text.trim();
        if (mobile.isEmpty) {
          CustomToast.show(
            context,
            title: 'Please enter phone number',
            isError: true,
          );
          return false;
        }
        if (mobile.length != 10) {
          CustomToast.show(
            context,
            title: 'Please enter 10 digit phone number',
            isError: true,
          );
          return false;
        }
        final email = emailController.text.trim();
        if (email.isEmpty) {
          CustomToast.show(context, title: 'Please enter email id', isError: true);
          return false;
        }
        if (!emailRegExp.hasMatch(email)) {
          CustomToast.show(context, title: 'Please enter valid email id', isError: true);
          return false;
        }
        return true;
      case 3:
        if (_addrCountryId == null) {
          CustomToast.show(context, title: 'Please select country', isError: true);
          return false;
        }
        if (address1Controller.text.trim().isEmpty) {
          CustomToast.show(context, title: 'Please enter address 1', isError: true);
          return false;
        }
        if (_addrStateId == null) {
          CustomToast.show(context, title: 'Please select state', isError: true);
          return false;
        }
        if (_addrCityId == null) {
          CustomToast.show(context, title: 'Please select city', isError: true);
          return false;
        }
        if (postCodeController.text.trim().isEmpty) {
          CustomToast.show(context, title: 'Please enter post code', isError: true);
          return false;
        }
        return true;
      case 4:
        if (dateController.text.trim().isEmpty ||
            homeController.selectedVisitorDate.trim().isEmpty) {
          CustomToast.show(context, title: 'Please select visit date', isError: true);
          return false;
        }
        if (professionController.text.trim().isEmpty) {
          CustomToast.show(context, title: 'Please enter profession', isError: true);
          return false;
        }
        if (_visitType == null || _visitType!.trim().isEmpty) {
          CustomToast.show(context, title: 'Please select visit type', isError: true);
          return false;
        }
        return true;
      default:
        return false;
    }
  }

  Future<void> _goNext() async {
    if (!_validateStep(_currentStep)) return;
    if (_currentStep < _steps.length - 1) {
      setState(() => _currentStep += 1);
      await _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
      return;
    }
    await addVisitor();
  }

  Future<void> _goBack() async {
    if (_currentStep == 0) {
      context.pop();
      return;
    }
    setState(() => _currentStep -= 1);
    await _pageController.animateToPage(
      _currentStep,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Future<void> addVisitor() async {
    final bool isEdit = widget.visitorToEdit != null;
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final fullName = '$firstName $lastName'.trim();
    final mobile = mobileNumberController.text.trim();
    final profession = professionController.text.trim();

    final VisitorsData visitorsData = VisitorsData(
      id: isEdit ? widget.visitorToEdit!.id : null,
      visitorName: fullName,
      firstName: firstName,
      lastName: lastName,
      visitedPlace: (_selectedChapterName ?? visitedPlaceController.text).trim(),
      mobileNumber: mobile.startsWith('+91-') ? mobile : '+91-$mobile',
      visitDate: homeController.selectedVisitorDate,
      visitorDesignation: profession,
      designation: profession,
      profession: profession,
      visitType: _visitType,
      email: emailController.text.trim(),
      companyName: companyNameController.text.trim(),
      businessCategory: profession,
      address1: address1Controller.text.trim(),
      address2: address2Controller.text.trim(),
      addressCountry: _addrCountryName,
      addressState: _addrStateName,
      addressCity: _addrCityName,
      postCode: postCodeController.text.trim(),
      stateId: _selectedStateId,
      stateName: _selectedStateName,
      chapterId: _selectedChapterId,
      chapterName: _selectedChapterName,
    );

    final response = isEdit
        ? await homeController.editVisitor(
            visitor: visitorsData,
            frontImage: null,
            backImage: null,
          )
        : await homeController.addVisitor(
            visitor: visitorsData,
            frontImage: null,
            backImage: null,
          );

    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      CustomToast.show(context, title: '${response.data}');
      context.pop();
      await homeController.getVisitors();
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    final isLoading = homeController.apiResponse.status == Status.LOADING;
    final isLast = _currentStep == _steps.length - 1;
    final noChapters = _chaptersFetched &&
        !_loadingChapters &&
        _chapters.isEmpty &&
        _selectedDistrictId != null;

    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: ActionBar(
          title: widget.visitorToEdit != null ? 'Edit Guest' : 'Add Guest',
        ),
        body: Column(
          children: [
            _buildStepHeader(),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentStep = i),
                children: [
                  _buildChapterPage(noChapters),
                  _buildPersonalPage(),
                  _buildContactPage(),
                  _buildAddressPage(),
                  _buildVisitPage(),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: Material(
          color: Colors.white,
          elevation: 0,
          child: SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: GenericColors.borderGrey, width: 1),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 48,
                      child: Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        ),
                      ),
                    )
                  : Row(
                      children: [
                        if (_currentStep > 0) ...[
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: OutlinedButton(
                                onPressed: _goBack,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.darkText,
                                  side: const BorderSide(
                                    color: AppColors.textFieldBorderColor,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  'Back',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _goNext,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                isLast ? 'Save Guest' : 'Continue',
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(_steps.length, (i) {
              final done = i < _currentStep;
              final current = i == _currentStep;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: i == _steps.length - 1 ? 0 : 6,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 3,
                    decoration: BoxDecoration(
                      color: done || current
                          ? AppColors.primary
                          : GenericColors.borderGrey,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          Text(
            _steps[_currentStep],
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pagePad({required List<Widget> children}) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: children,
    );
  }

  Widget _fieldGap() => const SizedBox(height: 14);

  Widget _labeledField({
    required String title,
    required Widget field,
    bool isReq = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: title,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkText,
                ),
              ),
              if (isReq)
                TextSpan(
                  text: ' *',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        field,
      ],
    );
  }

  Widget _buildChapterPage(bool noChapters) {
    return _pagePad(
      children: [
        SearchableNodeField(
          hintText: 'Country',
          selectedName: _selectedCountryName,
          items: _countries,
          onSelected: _onCountrySelected,
        ),
        _fieldGap(),
        SearchableNodeField(
          hintText: 'State',
          selectedName: _selectedStateName,
          items: _states,
          enabled: _selectedCountryId != null,
          emptyMessage: 'No state available',
          onSelected: _onStateSelected,
        ),
        _fieldGap(),
        SearchableNodeField(
          hintText: 'District',
          selectedName: _selectedDistrictName,
          items: _districts,
          enabled: _selectedStateId != null,
          emptyMessage: _selectedStateId == null
              ? 'Select state first'
              : 'No district available',
          onSelected: _onDistrictSelected,
        ),
        _fieldGap(),
        if (_loadingChapters)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: LinearProgressIndicator(
              minHeight: 2,
              color: AppColors.primary,
            ),
          ),
        SearchableNodeField(
          hintText: 'Chapter',
          selectedName: _selectedChapterName,
          items: _chapters,
          enabled: _selectedDistrictId != null && !_loadingChapters,
          emptyMessage: noChapters
              ? 'No chapter assigned'
              : (_selectedDistrictId == null
                  ? 'Select district first'
                  : 'No chapter assigned'),
          onSelected: _onChapterSelected,
        ),
        if (noChapters) ...[
          const SizedBox(height: 10),
          Text(
            'No chapter assigned for this district.',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.darkGrey,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPersonalPage() {
    return _pagePad(
      children: [
        _labeledField(
          title: 'Select from contacts',
          isReq: false,
          field: OutlinedButton.icon(
            onPressed: _pickContactForName,
            icon: const Icon(Icons.contacts_outlined, size: 20),
            label: const Text('Pick contact'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        _fieldGap(),
        _labeledField(
          title: 'First Name',
          field: CustomTextField(
            controller: firstNameController,
            hintText: 'First name',
            inputType: TextInputType.name,
            inputAction: TextInputAction.next,
          ),
        ),
        _fieldGap(),
        _labeledField(
          title: 'Last Name',
          field: CustomTextField(
            controller: lastNameController,
            hintText: 'Last name',
            inputType: TextInputType.name,
            inputAction: TextInputAction.next,
          ),
        ),
        _fieldGap(),
        _labeledField(
          title: 'Company Name',
          field: CustomTextField(
            controller: companyNameController,
            hintText: 'Company name',
            inputType: TextInputType.text,
            inputAction: TextInputAction.done,
          ),
        ),
      ],
    );
  }

  Widget _buildContactPage() {
    return _pagePad(
      children: [
        _labeledField(
          title: 'Select from contacts',
          isReq: false,
          field: OutlinedButton.icon(
            onPressed: _pickContactForPhone,
            icon: const Icon(Icons.contacts_outlined, size: 20),
            label: const Text('Pick contact'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        _fieldGap(),
        _labeledField(
          title: 'Phone Number',
          field: CustomTextField(
            controller: mobileNumberController,
            hintText: '10 digit phone number',
            inputType: TextInputType.number,
            inputAction: TextInputAction.next,
            maxLength: 10,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            suffixWidget: IconButton(
              tooltip: 'Pick from contacts',
              onPressed: _pickContactForPhone,
              icon: const Icon(
                Icons.contacts_outlined,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
        _fieldGap(),
        _labeledField(
          title: 'Email ID',
          field: CustomTextField(
            controller: emailController,
            hintText: 'Enter email id',
            inputType: TextInputType.emailAddress,
            inputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.none,
          ),
        ),
      ],
    );
  }

  Widget _buildAddressPage() {
    return _pagePad(
      children: [
        SearchableNodeField(
          hintText: 'Country',
          selectedName: _addrCountryName,
          items: _addrCountries,
          onSelected: _onAddrCountrySelected,
        ),
        _fieldGap(),
        _labeledField(
          title: 'Address 1',
          field: CustomTextField(
            controller: address1Controller,
            hintText: 'Address line 1',
            inputType: TextInputType.streetAddress,
            inputAction: TextInputAction.next,
          ),
        ),
        _fieldGap(),
        _labeledField(
          title: 'Address 2',
          isReq: false,
          field: CustomTextField(
            controller: address2Controller,
            hintText: 'Address line 2 (optional)',
            inputType: TextInputType.streetAddress,
            inputAction: TextInputAction.next,
          ),
        ),
        _fieldGap(),
        SearchableNodeField(
          hintText: 'State',
          selectedName: _addrStateName,
          items: _addrStates,
          enabled: _addrCountryId != null,
          emptyMessage: 'Select country first',
          onSelected: _onAddrStateSelected,
        ),
        _fieldGap(),
        SearchableNodeField(
          hintText: 'City',
          selectedName: _addrCityName,
          items: _addrCities,
          enabled: _addrStateId != null,
          emptyMessage: _addrStateId == null
              ? 'Select state first'
              : 'No city available',
          onSelected: _onAddrCitySelected,
        ),
        _fieldGap(),
        _labeledField(
          title: 'Post Code',
          field: CustomTextField(
            controller: postCodeController,
            hintText: 'Post code',
            inputType: TextInputType.text,
            inputAction: TextInputAction.done,
          ),
        ),
      ],
    );
  }

  Widget _buildVisitPage() {
    return _pagePad(
      children: [
        _labeledField(
          title: 'Visit Date',
          field: CustomTextField(
            controller: dateController,
            hintText: 'Select date',
            isReadOnly: true,
            inputAction: TextInputAction.next,
            suffixWidget: const Icon(
              Icons.calendar_today_outlined,
              size: 18,
              color: AppColors.darkGrey,
            ),
            onTap: () async {
              final selectDate = await CustomDatePicker().selectCustomDate(
                context,
                firstDateTime: DateTime.now(),
              );
              if (selectDate != null) {
                dateController.text =
                    DateFormat('dd-MM-yyyy').format(selectDate);
                homeController.setSelectedVisitorDate =
                    DateFormat('d MMM yyyy').format(selectDate);
                setState(() {});
              }
            },
          ),
        ),
        _fieldGap(),
        _labeledField(
          title: 'Profession',
          field: CustomTextField(
            controller: professionController,
            hintText: 'Profession',
            inputType: TextInputType.text,
            inputAction: TextInputAction.next,
          ),
        ),
        _fieldGap(),
        _labeledField(
          title: 'Visit Type',
          field: DropdownButtonFormField<String>(
            value: _visitType != null && _visitTypes.contains(_visitType)
                ? _visitType
                : null,
            hint: Text(
              'Select visit type',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.secondaryColor,
              ),
            ),
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              filled: true,
              fillColor: GenericColors.lightBgColor.withValues(alpha: 0.45),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.textFieldBorderColor,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.textFieldBorderColor,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
            items: _visitTypes
                .map(
                  (type) => DropdownMenuItem(
                    value: type,
                    child: Text(type),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() => _visitType = value);
            },
          ),
        ),
      ],
    );
  }
}

class AutoSearchingTextField extends StatelessWidget {
  const AutoSearchingTextField({
    super.key,
    required this.items,
    required this.onSelected,
    required this.controller,
    required this.hintText,
  });

  final List<Member> items;
  final ValueChanged<Member> onSelected;
  final TextEditingController controller;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return Autocomplete<Member>(
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text.isEmpty) {
          return const Iterable<Member>.empty();
        }

        return items.where(
          (member) => (member.name ?? '')
              .toLowerCase()
              .contains(textEditingValue.text.toLowerCase()),
        );
      },
      displayStringForOption: (Member option) =>
          option.name?.capitalize() ?? '',
      optionsViewBuilder: (context, onSelectedCallback, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.92,
            margin: const EdgeInsets.only(top: 5),
            decoration: Themes.dropDownBoxDecoration(),
            child: ListView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: options.length,
              itemBuilder: (BuildContext context, int index) {
                final option = options.elementAt(index);
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage:
                        NetworkImage(ApiRoutes.baseUrl + (option.image ?? '')),
                    radius: 25,
                  ),
                  title: HeaderTextBlack(
                    title: option.name?.capitalize() ?? '',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                  subtitle: BodyTextHint(
                    title: option.designation?.capitalize() ?? '',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                  onTap: () {
                    controller.text = option.designation ?? '';
                    controller.selection = TextSelection.fromPosition(
                      TextPosition(offset: controller.text.length),
                    );
                    onSelected(option);
                    onSelectedCallback(option);
                  },
                );
              },
            ),
          ),
        );
      },
      fieldViewBuilder:
          (context, textEditingController, focusNode, onFieldSubmitted) {
        textEditingController.text = controller.text;
        textEditingController.addListener(() {
          controller.value = textEditingController.value;
        });

        return CustomTextField(
          controller: textEditingController,
          focusNode: focusNode,
          inputType: TextInputType.text,
          hintText: hintText,
          inputAction: TextInputAction.next,
          validator: (value) {
            if (value!.isEmpty) {
              return "Please select visitor name";
            }
            return null;
          },
        );
      },
    );
  }
}

class AppTimePicker {
  static Future<String?> pickTime({
    required BuildContext context,
    required Color primaryColor,
    required TextTheme textTheme,
    bool use24HourFormat = false,
  }) async {
    final TimeOfDay initialTime = TimeOfDay.now();

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: use24HourFormat,
          ),
          child: Theme(
            data: ThemeData(
              useMaterial3: false,
              colorScheme: ColorScheme.light(
                primary: primaryColor,
                onPrimary: Colors.white,
                onSurface: Colors.black,
              ),
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: primaryColor,
                ),
              ),
              textTheme: textTheme,
            ),
            child: child!,
          ),
        );
      },
    );

    if (pickedTime == null) return null;

    return _formatTime(pickedTime);
  }

  static String _formatTime(TimeOfDay time) {
    int hour = time.hour;

    final period = time.period == DayPeriod.am ? 'AM' : 'PM';

    if (hour > 12) {
      hour -= 12;
    } else if (hour == 0) {
      hour = 12;
    }

    final formattedHour = hour.toString().padLeft(2, '0');
    final formattedMinute = time.minute.toString().padLeft(2, '0');

    return '$formattedHour:$formattedMinute $period';
  }
}
