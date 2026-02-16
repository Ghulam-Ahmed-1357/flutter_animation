import 'package:flutter/material.dart';

class Pagination extends StatefulWidget {
  const Pagination({super.key});

  @override
  State<Pagination> createState() => _PaginationState();
}

class _PaginationState extends State<Pagination> {
  int currentPage = 1;
  final int itemsPerPage = 10;
  final int totalItems = 51;

  @override
  Widget build(BuildContext context) {
    int totalPages = (totalItems / itemsPerPage).ceil();
    int start = (currentPage - 1) * itemsPerPage + 1;
    int end = (start + itemsPerPage - 1).clamp(1, totalItems);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$start–$end of $totalItems',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Expanded(child: const SizedBox()),
              InkWell(
                onTap: currentPage > 1
                    ? () {
                        setState(() => currentPage--);
                      }
                    : null,
                child: Container(
                  decoration: BoxDecoration(
                    color: currentPage > 1
                        ? Colors.grey.shade900
                        : Colors.grey.shade800,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.chevron_left,
                    color: currentPage > 1 ? Colors.white : Colors.grey,
                  ),
                ),
              ),
              const SizedBox(width: 15),
              InkWell(
                onTap: currentPage < totalPages
                    ? () {
                        setState(() => currentPage++);
                      }
                    : null,
                child: Container(
                  decoration: BoxDecoration(
                    color: currentPage < totalPages
                        ? Colors.grey.shade900
                        : Colors.grey.shade800,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.chevron_right,
                    color: currentPage < totalPages
                        ? Colors.white
                        : Colors.grey,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // IconButton(
              //   onPressed: currentPage > 1
              //       ? () {
              //           setState(() => currentPage--);
              //         }
              //       : null,
              //   icon: const Icon(Icons.chevron_left),
              //   color: currentPage > 1 ? Colors.white : Colors.grey,
              //   hoverColor: Colors.red,
              // ),
              // IconButton(
              //   onPressed: currentPage < totalPages
              //       ? () {
              //           setState(() => currentPage++);
              //         }
              //       : null,
              //   icon: const Icon(Icons.chevron_right),
              //   color: currentPage < totalPages ? Colors.white : Colors.grey,
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
