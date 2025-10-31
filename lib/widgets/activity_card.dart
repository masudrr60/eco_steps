import 'package:flutter/material.dart';

class ActivityCard extends StatelessWidget {
  final String title;
  final bool done;
  final bool selected;
  final VoidCallback? onTap;

  const ActivityCard({
    super.key,
    required this.title,
    required this.done,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: done
              ? Colors.green.shade100
              : (selected ? Colors.green.shade50 : Colors.grey.shade200),
          child: Icon(
            done
                ? Icons.check
                : (selected ? Icons.check_circle : Icons.radio_button_unchecked),
            color: done
                ? Colors.green.shade600
                : (selected ? Colors.green.shade600 : Colors.grey.shade400),
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: done
                ? Colors.green.shade700
                : (selected ? Colors.green.shade700 : Colors.black87),
          ),
        ),
        trailing: done
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Done',
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : (selected
                ? Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Selected',
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey,
                  )),
        onTap: done ? null : onTap,
      ),
    );
  }
}