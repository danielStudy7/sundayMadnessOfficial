/// Rivalität aus `v_rivalries` mit aufgelösten Manager-Namen.
class RivalryPair {
  const RivalryPair({
    required this.managerAId,
    required this.managerBId,
    required this.managerAName,
    required this.managerBName,
    required this.totalGames,
    required this.balance,
  });

  final String managerAId;
  final String managerBId;
  final String managerAName;
  final String managerBName;
  final int totalGames;

  /// |Siege A − Siege B| über alle Begegnungen (niedriger = ausgeglichener).
  final int balance;
}
