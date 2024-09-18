import 'package:flutter/material.dart';

class DataBoxComponent extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icondata;
  const DataBoxComponent({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icondata,
  });

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return Container(
      width: screenWidth > 600 ? (screenWidth / 3.3) : (screenWidth / 2.5),
      padding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: const Color.fromARGB(255, 238, 238, 238),
        ),
        borderRadius: const BorderRadius.all(
          Radius.circular(8),
        ),
      ),
      child: Row(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(
              vertical: 10,
              horizontal: 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: Text(
                    subtitle,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(
              horizontal: 10,
            ),
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: Color(0xFFe3f2fd),
              borderRadius: BorderRadius.all(
                Radius.circular(
                  100,
                ),
              ),
            ),
            child: Icon(
              icondata,
              color: const Color(0xFF163564),
            ),
          ),
        ],
      ),
    );
  }
}
