import 'package:flutter/material.dart';
import 'package:tracking_cuaca/models/weather_models.dart';
import 'package:tracking_cuaca/widgets/glass_container.dart';

/// Glassmorphic top bar with debounced city search, autocomplete dropdown,
/// geolocation button, °C/°F toggle, and favorites / recent search chips.
class SearchBarSection extends StatefulWidget {
  final TextEditingController textController;
  final TemperatureUnit unit;
  final List<CitySuggestion> suggestions;
  final bool isSearchingSuggestions;
  final bool isLocating;
  final List<SavedCity> favorites;
  final List<SavedCity> recents;
  final String? activeCityKey;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onSubmitCity;
  final ValueChanged<CitySuggestion> onSelectSuggestion;
  final ValueChanged<SavedCity> onSelectSavedCity;
  final ValueChanged<SavedCity> onRemoveFavorite;
  final VoidCallback onClearRecents;
  final VoidCallback onUseLocation;
  final VoidCallback onToggleUnit;
  final VoidCallback onClearSuggestions;

  const SearchBarSection({
    super.key,
    required this.textController,
    required this.unit,
    required this.suggestions,
    required this.isSearchingSuggestions,
    required this.isLocating,
    required this.favorites,
    required this.recents,
    this.activeCityKey,
    required this.onQueryChanged,
    required this.onSubmitCity,
    required this.onSelectSuggestion,
    required this.onSelectSavedCity,
    required this.onRemoveFavorite,
    required this.onClearRecents,
    required this.onUseLocation,
    required this.onToggleUnit,
    required this.onClearSuggestions,
  });

  @override
  State<SearchBarSection> createState() => _SearchBarSectionState();
}

class _SearchBarSectionState extends State<SearchBarSection> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _handleSubmit(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    _focusNode.unfocus();
    widget.onSubmitCity(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final hasFavorites = widget.favorites.isNotEmpty;
    final hasRecents = widget.recents.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top row: Search field + Location button + °C/°F pill
        Row(
          children: [
            Expanded(
              child: GlassContainer(
                borderRadius: 20,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                opacity: 0.16,
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      color: Colors.white.withValues(alpha: 0.80),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: widget.textController,
                        focusNode: _focusNode,
                        textInputAction: TextInputAction.search,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                        cursorColor: Colors.white,
                        decoration: InputDecoration(
                          hintText: 'Cari kota (mis. Jakarta, Tokyo)...',
                          hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.56),
                            fontWeight: FontWeight.w400,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onChanged: (value) {
                          setState(() {});
                          widget.onQueryChanged(value);
                        },
                        onSubmitted: _handleSubmit,
                      ),
                    ),
                    if (widget.isSearchingSuggestions)
                      const Padding(
                        padding: EdgeInsets.only(right: 6),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white70,
                          ),
                        ),
                      )
                    else if (widget.textController.text.isNotEmpty)
                      IconButton(
                        tooltip: 'Hapus pencarian',
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          widget.textController.clear();
                          widget.onClearSuggestions();
                          setState(() {});
                        },
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Geolocation button
            Tooltip(
              message: 'Deteksi lokasi saat ini',
              child: GlassContainer(
                borderRadius: 18,
                padding: const EdgeInsets.all(13),
                opacity: 0.16,
                onTap: widget.isLocating ? null : widget.onUseLocation,
                child: widget.isLocating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.my_location_rounded,
                        size: 20,
                        color: Colors.white,
                      ),
              ),
            ),
            const SizedBox(width: 10),
            // Temperature unit toggle (°C / °F)
            Tooltip(
              message: 'Ubah satuan suhu (°C / °F)',
              child: GlassContainer(
                borderRadius: 18,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                opacity: 0.16,
                onTap: widget.onToggleUnit,
                child: Text(
                  widget.unit == TemperatureUnit.celsius ? '°C' : '°F',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),

        // Debounced autocomplete dropdown
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: widget.suggestions.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: GlassContainer(
                    borderRadius: 20,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    opacity: 0.22,
                    blurSigma: 24,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int i = 0; i < widget.suggestions.length; i++) ...[
                          InkWell(
                            onTap: () {
                              final selected = widget.suggestions[i];
                              widget.textController.text = selected.name;
                              _focusNode.unfocus();
                              widget.onSelectSuggestion(selected);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 11,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 18,
                                    color: Colors.white.withValues(alpha: 0.78),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      widget.suggestions[i].displayLabel,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Icon(
                                    Icons.north_west_rounded,
                                    size: 16,
                                    color: Colors.white.withValues(alpha: 0.55),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (i < widget.suggestions.length - 1)
                            Divider(
                              height: 1,
                              color: Colors.white.withValues(alpha: 0.12),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
        ),

        // Saved favorites & recent searches horizontal strip
        if (hasFavorites || hasRecents) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final fav in widget.favorites)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _CityChip(
                      label: fav.name,
                      icon: Icons.star_rounded,
                      iconColor: const Color(0xFFFDE047),
                      isActive: widget.activeCityKey == fav.key,
                      onTap: () => widget.onSelectSavedCity(fav),
                      onDelete: () => widget.onRemoveFavorite(fav),
                    ),
                  ),
                for (final recent in widget.recents.where(
                  (r) => !widget.favorites.any((f) => f.key == r.key),
                ))
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _CityChip(
                      label: recent.name,
                      icon: Icons.history_rounded,
                      iconColor: Colors.white.withValues(alpha: 0.75),
                      isActive: widget.activeCityKey == recent.key,
                      onTap: () => widget.onSelectSavedCity(recent),
                    ),
                  ),
                if (hasRecents)
                  Padding(
                    padding: const EdgeInsets.only(left: 2),
                    child: TextButton(
                      onPressed: widget.onClearRecents,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white.withValues(alpha: 0.65),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        minimumSize: const Size(0, 36),
                      ),
                      child: const Text(
                        'Bersihkan',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CityChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const _CityChip({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.isActive,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.white.withValues(alpha: isActive ? 0.28 : 0.12),
            border: Border.all(
              color: Colors.white.withValues(alpha: isActive ? 0.48 : 0.18),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: iconColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              if (onDelete != null) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: onDelete,
                  child: Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

