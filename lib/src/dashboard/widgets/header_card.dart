import 'package:bling_bling/src/core/utils/sp_helper.dart';
import 'package:bling_bling/src/core/utils/sp_strings.dart';
import 'package:flutter/material.dart';

class HeaderCard extends StatefulWidget {
  const HeaderCard({super.key});

  @override
  State<HeaderCard> createState() => _HeaderCardState();
}

class _HeaderCardState extends State<HeaderCard> {
  late TextEditingController headerInfoController;

  @override
  void initState() {
    headerInfoController = TextEditingController(
        text: SPHelper.sp.getString(SPStrings.headerInfoText) ??
            SPStrings.defaultHeaderInfoText);
    super.initState();
  }

  @override
  void dispose() {
    headerInfoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (context) {
            return Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom),
              child: SingleChildScrollView(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Column(
                      children: <Widget>[
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Info",
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          maxLength: 100,
                          controller: headerInfoController,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: "Header",
                          ),
                          maxLines: 2,
                          onChanged: (value) {
                            if (value.isEmpty) return;
                            setState(() {
                              SPHelper.sp
                                  .saveString(SPStrings.headerInfoText, value);
                            });
                          },
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                headerInfoController.text =
                                    SPStrings.defaultHeaderInfoText;
                                SPHelper.sp.saveString(SPStrings.headerInfoText,
                                    SPStrings.defaultHeaderInfoText);
                              });
                            },
                            child: const Text("Reset"),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
      child: InfoCard(header: headerInfoController.text),
    );
  }
}

class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.header,
  });

  final String header;

  @override
  Widget build(BuildContext context) {
    return Container(
      // margin: const EdgeInsets.symmetric(horizontal: 36),
      width: 350,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Theme.of(context).colorScheme.primaryContainer,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Text(
        header,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Theme.of(context).colorScheme.surfaceContainer,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
