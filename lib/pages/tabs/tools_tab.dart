import 'package:flutter/material.dart';

class ToolsTab extends StatefulWidget {
  const ToolsTab({super.key});

  @override
  State<ToolsTab> createState() => _ToolsTabState();
}

bool isAppLocked = true;

class Tool {
  final String name;
  final IconData icon;
  final String? description;
  final VoidCallback? onTap;

  Tool({required this.name, required this.icon, this.description, this.onTap});
}

List<Tool> getTools(bool isLocked) {
  List<Tool> tools = [
    Tool(
      name: "Attendance Statistics",
      icon: Icons.bar_chart,
      description: "View attendance summaries and trends",
    ),
    Tool(
      name: "Manual Computation",
      icon: Icons.calculate,
      description: "Compute metrics manually",
    ),
    Tool(
      name: "Preferences",
      icon: Icons.settings,
      description: "App settings and customization",
    ),
    Tool(
      name: "Ads",
      icon: Icons.campaign,
      description: "Sponsored content or ads",
    ),
  ];

  if (isLocked) {
    tools.insert(
      0,
      Tool(
        name: "Unlock App",
        icon: Icons.lock,
        description: "Authenticate to unlock all features",
      ),
    );
  }

  return tools;
}

class _ToolsTabState extends State<ToolsTab> {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Tools",
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onPrimary, // text color adapts to theme
          ),
        ),
        centerTitle: true,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.more_vert, color: colorScheme.onPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: getTools(isAppLocked).length,
        itemBuilder: (context, index) {
          final tool = getTools(isAppLocked)[index];

          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 8),
            color: colorScheme.surface, // adjusts for dark/light theme
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: ListTile(
              leading: Icon(tool.icon, color: Colors.blue, size: 30),
              title: Text(
                tool.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              subtitle: tool.description != null
                  ? Text(
                      tool.description!,
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    )
                  : null,
              onTap: tool.onTap,
            ),
          );
        },
      ),
    );
  }
}
