import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/quest.dart';
import 'game_widgets.dart';

class QuestCard extends StatelessWidget {
  const QuestCard({
    super.key,
    required this.quest,
    required this.status,
    required this.onTap,
    this.footer,
  });
  final Quest quest;
  final QuestStatus status;
  final VoidCallback onTap;
  final String? footer;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Material(
      color: GameColors.panel,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 16,
                    backgroundColor: GameColors.dark,
                    child: Icon(
                      Icons.person_outline,
                      size: 19,
                      color: GameColors.lime,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          quest.creatorName.trim().isEmpty
                              ? 'Explorador'
                              : quest.creatorName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          quest.createdAt == null
                              ? 'Compartió una misión'
                              : 'Publicado el ${_date(quest.createdAt!)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFB6C9BC),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Stack(
              children: [
                QuestImage(url: quest.imageUrl),
                Positioned(
                  top: 12,
                  right: 12,
                  child: QuestStatusBadge(status: status),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        categoryIcon(quest.category),
                        size: 16,
                        color: GameColors.lime,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          quest.category.label,
                          style: const TextStyle(
                            color: GameColors.lime,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    quest.title,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontSize: 21, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    quest.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFC5D1C8),
                      height: 1.4,
                    ),
                  ),
                  if (footer != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      footer!,
                      style: const TextStyle(
                        color: GameColors.yellow,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  static String _date(DateTime value) {
    final date = value.toLocal();
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
