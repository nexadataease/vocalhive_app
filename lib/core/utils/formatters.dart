// Small formatters used across features.
class VhFormat {
  const VhFormat._();

  /// 3200 -> "3.2K", 1200000 -> "1.2M".
  static String compact(num value) {
    if (value >= 1000000) return '${_trim(value / 1000000)}M';
    if (value >= 1000) return '${_trim(value / 1000)}K';
    return value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1);
  }

  static String _trim(double v) {
    final s = v.toStringAsFixed(1);
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }

  /// 125000 -> "₦125,000".
  static String naira(num value) => '₦${thousands(value)}';

  static String thousands(num value) {
    final rounded = value.round();
    final s = rounded.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return '${rounded < 0 ? '-' : ''}$buf';
  }

  static String coins(num value) => '${thousands(value)} V-Coins';

  /// Masks the middle of an e-mail for display.
  static String maskEmail(String email) {
    final at = email.indexOf('@');
    if (at <= 1) return email;
    final name = email.substring(0, at);
    final domain = email.substring(at);
    final visible = name.substring(0, name.length >= 3 ? 2 : 1);
    return '$visible${'*' * (name.length - visible.length)}$domain';
  }
}
