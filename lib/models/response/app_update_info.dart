class AppUpdateInfo {
  final bool updateRequired;
  final String? updateUrl;
  final bool showWhatsappIcon;

  AppUpdateInfo({
    required this.updateRequired,
    this.updateUrl,
    required this.showWhatsappIcon,
  });

  factory AppUpdateInfo.fromJson(Map<String, dynamic> json) {
    return AppUpdateInfo(
      updateRequired: json['update_required'] ?? false,
      updateUrl: json['update_url'],
      showWhatsappIcon: json['show_whatsapp_icon'] ?? false,
    );
  }
}
