/// Sorguda kullanılabilecek kanıt modeli.
/// Her karakter için özel kanıtlar tanımlanır.
class EvidenceItem {
  final String id;
  final String name;
  final String description;
  final String emoji;
  final bool isKeyEvidence; // Bu kanıt şüpheliyi köşeye sıkıştırır mı?

  const EvidenceItem({
    required this.id,
    required this.name,
    required this.description,
    required this.emoji,
    this.isKeyEvidence = false,
  });
}
