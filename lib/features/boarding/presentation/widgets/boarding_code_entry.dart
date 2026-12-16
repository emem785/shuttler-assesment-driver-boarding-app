import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';

class BoardingCodeEntry extends StatefulWidget {
  const BoardingCodeEntry({
    required this.enabled,
    required this.onSubmit,
    super.key,
  });

  final bool enabled;
  final void Function(String code) onSubmit;

  @override
  State<BoardingCodeEntry> createState() {
    return _BoardingCodeEntryState();
  }
}

class _BoardingCodeEntryState extends State<BoardingCodeEntry> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    _focusNode.unfocus();
    final code = _controller.text;
    if (code.length == 6 && widget.enabled) {
      widget.onSubmit(code);
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _focusNode.requestFocus(),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
        decoration: BoxDecoration(
          color: DesignColors.white,
          borderRadius: BorderRadius.circular(DesignRadii.cardLarge),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Or type the code',
                  style: DesignFonts.displayStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _controller,
                  builder: (context, value, _) {
                    return Text(
                      '${value.text.length} of 6',
                      style: DesignFonts.displayStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: DesignColors.rustMid,
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Stack(
              children: [
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _controller,
                  builder: (context, value, _) {
                    return Row(
                      children: List.generate(6, (i) {
                        final ch = i < value.text.length ? value.text[i] : '';
                        final isActive =
                            widget.enabled && i == value.text.length;
                        return Expanded(
                          child: Container(
                            height: 52,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: ch.isEmpty
                                  ? DesignColors.white
                                  : DesignColors.ground,
                              borderRadius:
                                  BorderRadius.circular(DesignRadii.cell),
                              border: Border.all(
                                color: isActive
                                    ? DesignColors.ink
                                    : DesignColors.ground,
                                width: 2,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              ch,
                              style: DesignFonts.monoStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
                Positioned.fill(
                  child: Opacity(
                    opacity: 0,
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      enabled: widget.enabled,
                      maxLength: 6,
                      textCapitalization: TextCapitalization.characters,
                      buildCounter: (_, {
                        required currentLength,
                        required isFocused,
                        required maxLength,
                      }) {
                        return null;
                      },
                      style: const TextStyle(fontSize: 1),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                      ),
                      onChanged: (value) {
                        if (value.length == 6) _submit();
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (context, value, _) {
                final canSubmit = value.text.length == 6 && widget.enabled;
                return GestureDetector(
                  onTap: canSubmit ? _submit : null,
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: canSubmit
                          ? DesignColors.ink
                          : DesignColors.greyDisabled,
                      borderRadius: BorderRadius.circular(DesignRadii.button),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Board rider',
                      style: DesignFonts.displayStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: canSubmit ? DesignColors.white : DesignColors.grey,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
