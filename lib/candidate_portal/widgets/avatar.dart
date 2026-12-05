import 'package:flutter/material.dart';

class Avatar extends StatelessWidget {
  final String? url;
  final double radius;

  const Avatar({super.key, this.url, this.radius = 24});

  @override
  Widget build(BuildContext context) {
    final hasImage = (url ?? '').trim().isNotEmpty;
    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      child: hasImage
          ? ClipOval(
              child: Image.network(
                url!,
                fit: BoxFit.cover,
                width: radius * 2,
                height: radius * 2,
                errorBuilder: (_, __, ___) => const Icon(Icons.person),
              ),
            )
          : const Icon(Icons.person, size: 24),
    );
  }
}
