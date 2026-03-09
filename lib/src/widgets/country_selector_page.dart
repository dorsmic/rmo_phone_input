import 'package:flutter/material.dart';
import 'package:rmo_phone_input/src/models/country_model.dart';
import 'package:rmo_phone_input/src/utils/util.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CountrySelectorPage extends StatefulWidget {
  final List<Country> countries;
  final String? locale;
  final bool showFlags;
  final bool useEmoji;
  final String? initialSearch;

  const CountrySelectorPage({
    Key? key,
    required this.countries,
    this.locale,
    this.showFlags = true,
    this.useEmoji = false,
    this.initialSearch,
  }) : super(key: key);

  @override
  State<CountrySelectorPage> createState() => _CountrySelectorPageState();
}

class _CountrySelectorPageState extends State<CountrySelectorPage> {
  late TextEditingController _searchController;
  late List<Country> _filteredCountries;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialSearch);
    _filteredCountries = Utils.filterCountries(
      countries: widget.countries,
      locale: widget.locale,
      value: _searchController.text.trim(),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {
      _filteredCountries = Utils.filterCountries(
        countries: widget.countries,
        locale: widget.locale,
        value: value.trim(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Iconsax.logout_copy, color: Colors.black, size: 24.r),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Sélectionner un pays',
          style: GoogleFonts.nunito(
            color: Colors.black,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF7F8FA),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: const Color(0xFFE2E4E8)),
              ),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: _onSearchChanged,
                style: GoogleFonts.nunito(fontSize: 16.sp),
                decoration: InputDecoration(
                  hintText: 'Rechercher un pays',
                  hintStyle: GoogleFonts.nunito(color: Colors.black54),
                  prefixIcon: Icon(
                    Iconsax.search_normal_1,
                    size: 20.r,
                    color: Colors.black54,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 15.h),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: _filteredCountries.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1, color: Color(0xFFF0F0F0)),
              itemBuilder: (context, index) {
                final country = _filteredCountries[index];
                return ListTile(
                  leading: widget.showFlags
                      ? _FlagWidget(country: country, useEmoji: widget.useEmoji)
                      : null,
                  title: Text(
                    Utils.getCountryName(country, widget.locale) ?? '',
                    style: GoogleFonts.nunito(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF1A1C1E),
                    ),
                  ),
                  trailing: Text(
                    country.dialCode ?? '',
                    style: GoogleFonts.nunito(
                      fontSize: 16.sp,
                      color: Colors.black54,
                    ),
                  ),
                  onTap: () => Navigator.pop(context, country),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FlagWidget extends StatelessWidget {
  final Country country;
  final bool useEmoji;

  const _FlagWidget({Key? key, required this.country, required this.useEmoji})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (useEmoji) {
      return Text(
        Utils.generateFlagEmojiUnicode(country.alpha2Code ?? ''),
        style: TextStyle(fontSize: 24.sp),
      );
    } else {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4.r),
        child: Image.asset(
          country.flagUri,
          package: 'rmo_phone_input',
          width: 32.w,
          height: 24.h,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              Icon(Icons.flag, size: 24.r),
        ),
      );
    }
  }
}
