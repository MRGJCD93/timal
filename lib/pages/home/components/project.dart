import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter/material.dart';

class ProjectComponent extends StatelessWidget {
  final String img;
  final String title;
  final String subtitle;
  final String id;
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  final String companyId;
  const ProjectComponent({
    super.key,
    required this.img,
    required this.title,
    required this.subtitle,
    required this.id,
    required this.changeLang,
    required this.mobileRouter,
    required this.companyId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: const Color.fromARGB(255, 238, 238, 238),
        ),
        borderRadius: const BorderRadius.all(
          Radius.circular(8),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        vertical: 10,
        horizontal: 12,
      ),
      margin: const EdgeInsets.symmetric(
        vertical: 2,
      ),
      child: Row(
        children: [
          ClipOval(
            child: img == ''
                ? Image.asset(
                    'assets/images/newproject.png',
                    height: 60,
                    width: 60,
                  )
                : FastCachedImage(
                    url: img,
                    height: 60,
                    width: 60,
                    fit: BoxFit.cover,
                    fadeInDuration: const Duration(seconds: 1),
                    errorBuilder: (context, exception, stacktrace) {
                      return Image.asset(
                        'assets/images/newproject.png',
                        height: 60,
                        width: 60,
                      );
                    },
                    loadingBuilder: (context, progress) {
                      return Center(
                        child: SizedBox(
                          width: 40,
                          height: 40,
                          child: CircularProgressIndicator(
                            color: const Color(0xFF64b5f6),
                            value: progress.progressPercentage.value,
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(
            width: 12,
          ),
          Container(
            margin: const EdgeInsets.symmetric(
              horizontal: 10,
            ),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.6,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(
                  height: 4,
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
