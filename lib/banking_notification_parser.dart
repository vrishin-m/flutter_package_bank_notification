library banking_notification_parser;


class ParsedTransaction {
  final double amount;
  final String provider;
  final bool isCredit;

  ParsedTransaction({
    required this.amount, 
    required this.provider, 
    required this.isCredit
  });
}

class BankingNotificationParser {
  static ParsedTransaction? parse(String title, String content, String package) {
    final amountRegex = RegExp(r'(?:₹|INR|Rs\.?)\s*(\d+(?:,\d{3})*(?:\.\d{1,2})?)');
    final match = amountRegex.firstMatch(content);
    
    if (match == null) return null; 

    String amountRaw = match.group(1)!.replaceAll(',', '');
    double parsedAmount = double.tryParse(amountRaw) ?? 0.0;
    if (parsedAmount == 0.0) return null;

    bool isCredit = false;
    final lowContent = content.toLowerCase();

    if (lowContent.contains('debited') || 
        lowContent.contains('spent') || 
        lowContent.contains('paid')) {
      isCredit = false;
    } else if (lowContent.contains('credited') || 
               lowContent.contains('received')) {
      isCredit = true;
    } else {
      return null; 
    }


    String providerLabel = 'System SMS';
    if (package.contains('android.apps.nbu.paisa')) providerLabel = 'GPay';
    if (package.contains('phonepe')) providerLabel = 'PhonePe';
    if (package.contains('paytm')) providerLabel = 'Paytm';

    return ParsedTransaction(
      amount: parsedAmount,
      provider: providerLabel,
      isCredit: isCredit,
    );
  }
}