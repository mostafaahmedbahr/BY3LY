import 'package:flutter/material.dart';

import '../../../data/models/how_to_make_purchase_model.dart';
import '../../view_model/instruction_blocks_parser.dart';
import 'instruction_card.dart';

/// Server-rendered purchase instructions, drawn as a stack of themed cards
/// (see [InstructionBlocksParser]).
class PurchaseInstructionsCard extends StatelessWidget {
  const PurchaseInstructionsCard({super.key, required this.instructions});

  final PurchaseInstructions instructions;

  @override
  Widget build(BuildContext context) {
    final blocks = InstructionBlocksParser.parse(
      instructions.html,
      instructions.title,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          InstructionCard(block: blocks[i]),
        ],
      ],
    );
  }
}
