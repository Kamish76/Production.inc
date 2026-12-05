import 'package:flutter/material.dart';
import '../models/game_data.dart';
import '../models/game_models.dart';
import '../services/production_game_service.dart';

/// Displays the 3-branch Milestone Upgrade Tree powered by Milestone Points (MP).
class TechTreeCard extends StatefulWidget {
  final ProductionGameService gameService;

  const TechTreeCard({
    super.key,
    required this.gameService,
  });

  @override
  State<TechTreeCard> createState() => _TechTreeCardState();
}

class _TechTreeCardState extends State<TechTreeCard> {
  UpgradeBranch _selectedBranch = UpgradeBranch.coreFactory;

  Color _branchColor(UpgradeBranch branch) {
    switch (branch) {
      case UpgradeBranch.oemParts:
        return Colors.cyanAccent;
      case UpgradeBranch.coreFactory:
        return Colors.purpleAccent;
      case UpgradeBranch.retailBrand:
        return Colors.amberAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final nodes = GameData.upgradeNodes
        .where((n) => n.branch == _selectedBranch)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Branch selector pills
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Row(
            children: UpgradeBranch.values.map((branch) {
              final isSelected = _selectedBranch == branch;
              final color = _branchColor(branch);
              final rankSum = GameData.upgradeNodes
                  .where((n) => n.branch == branch)
                  .fold<int>(0, (sum, n) => sum + widget.gameService.state.getUpgradeLevel(n.id));
              final maxSum = GameData.upgradeNodes
                  .where((n) => n.branch == branch)
                  .fold<int>(0, (sum, n) => sum + n.maxLevel);

              return Expanded(
                child: InkWell(
                  onTap: () => setState(() => _selectedBranch = branch),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? color.withValues(alpha: 0.16) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? color.withValues(alpha: 0.5) : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${branch.emoji} ${branch.displayName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isSelected ? color : Colors.grey[400],
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$rankSum/$maxSum',
                          style: TextStyle(
                            color: isSelected ? color.withValues(alpha: 0.9) : Colors.grey[600],
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _selectedBranch.subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey[400], fontSize: 12),
        ),
        const SizedBox(height: 14),
        for (final node in nodes)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildUpgradeNodeCard(context, node),
          ),
      ],
    );
  }

  Widget _buildUpgradeNodeCard(BuildContext context, UpgradeNode node) {
    final state = widget.gameService.state;
    final currentLevel = state.getUpgradeLevel(node.id);
    final isMaxed = currentLevel >= node.maxLevel;
    final nextCost = node.getCostForNextLevel(currentLevel);
    final color = _branchColor(node.branch);

    final meetsTier = state.factoryTier >= node.requiredTier;
    final meetsPrereqs = node.prerequisiteIds.every((id) => state.getUpgradeLevel(id) > 0);
    final canAfford = nextCost != null && state.milestonePoints >= nextCost;
    final canPurchase = !isMaxed && meetsTier && meetsPrereqs && canAfford;

    final nextDesc = !isMaxed && currentLevel < node.levelDescriptions.length
        ? node.levelDescriptions[currentLevel]
        : (node.levelDescriptions.isNotEmpty ? node.levelDescriptions.last : node.description);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isMaxed
              ? color.withValues(alpha: 0.7)
              : (canPurchase ? color.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.1)),
          width: isMaxed ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(node.emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      node.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      node.description,
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Level pips
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(node.maxLevel, (idx) {
                  final filled = idx < currentLevel;
                  return Container(
                    margin: const EdgeInsets.only(left: 4),
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? color : Colors.white.withValues(alpha: 0.12),
                      border: Border.all(
                        color: filled ? color : Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isMaxed ? 'MAXED: $nextDesc' : 'Next: $nextDesc',
              style: TextStyle(
                color: isMaxed ? color : Colors.grey[200],
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (!meetsTier)
                Text(
                  'Requires Tier ${node.requiredTier}',
                  style: const TextStyle(color: Colors.orangeAccent, fontSize: 11),
                )
              else if (!meetsPrereqs)
                const Text(
                  'Requires previous node',
                  style: TextStyle(color: Colors.orangeAccent, fontSize: 11),
                )
              else if (isMaxed)
                Text(
                  'Level $currentLevel / ${node.maxLevel}',
                  style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              const Spacer(),
              if (!isMaxed)
                ElevatedButton(
                  onPressed: canPurchase
                      ? () => widget.gameService.purchaseUpgrade(node.id)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color.withValues(alpha: 0.2),
                    foregroundColor: color,
                    disabledBackgroundColor: Colors.white.withValues(alpha: 0.05),
                    disabledForegroundColor: Colors.grey[600],
                    side: BorderSide(
                      color: canPurchase ? color : Colors.white.withValues(alpha: 0.1),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Upgrade (${nextCost ?? 0} MP)',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
