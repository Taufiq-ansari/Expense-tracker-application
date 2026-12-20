 // Row(
            //   children: [
            //     Expanded(
            //       child: GestureDetector(
            //         onTap: () => setState(() {
            //           _paymentType = PaymentType.cash;
            //           _bankNameCtrl.clear();
            //         }),
            //         child: AnimatedContainer(
            //           duration: const Duration(milliseconds: 180),
            //           margin: const EdgeInsets.only(right: 8),
            //           padding: const EdgeInsets.symmetric(
            //             vertical: 14,
            //             horizontal: 12,
            //           ),
            //           decoration: BoxDecoration(
            //             color: !_paymentType.isBank
            //                 ? const Color(0xFF0F6E56)
            //                 : AppColors.whiteColor,
            //             borderRadius: BorderRadius.circular(10),
            //             border: Border.all(
            //               color: !_paymentType.isBank
            //                   ? const Color(0xFF0F6E56)
            //                   : const Color(0xFFD3D1C7),
            //               width: 0.8,
            //             ),
            //           ),
            //           child: Column(
            //             mainAxisSize: MainAxisSize.min,
            //             children: [
            //               const Text('💵', style: TextStyle(fontSize: 22)),
            //               const SizedBox(height: 6),
            //               Text(
            //                 'Cash',
            //                 style: TextStyle(
            //                   fontSize: 13,
            //                   fontWeight: FontWeight.w600,
            //                   color: !_paymentType.isBank
            //                       ? AppColors.whiteColor
            //                       : AppColors.textColor,
            //                 ),
            //               ),
            //             ],
            //           ),
            //         ),
            //       ),
            //     ),
            //     Expanded(
            //       child: GestureDetector(
            //         onTap: () => setState(() {
            //           if (!_paymentType.isBank) {
            //             _paymentType = PaymentType.upi;
            //           }
            //         }),
            //         child: AnimatedContainer(
            //           duration: const Duration(milliseconds: 180),
            //           padding: const EdgeInsets.symmetric(
            //             vertical: 14,
            //             horizontal: 12,
            //           ),
            //           decoration: BoxDecoration(
            //             color: _paymentType.isBank
            //                 ? const Color(0xFF0F6E56)
            //                 : AppColors.whiteColor,
            //             borderRadius: BorderRadius.circular(10),
            //             border: Border.all(
            //               color: _paymentType.isBank
            //                   ? const Color(0xFF0F6E56)
            //                   : const Color(0xFFD3D1C7),
            //               width: 0.8,
            //             ),
            //           ),
            //           child: Column(
            //             mainAxisSize: MainAxisSize.min,
            //             children: [
            //               const Text('🏦', style: TextStyle(fontSize: 22)),
            //               const SizedBox(height: 6),
            //               Text(
            //                 'Bank',
            //                 style: TextStyle(
            //                   fontSize: 13,
            //                   fontWeight: FontWeight.w600,
            //                   color: _paymentType.isBank
            //                       ? AppColors.whiteColor
            //                       : AppColors.textColor,
            //                 ),
            //               ),
            //             ],
            //           ),
            //         ),
            //       ),
            //     ),
            //   ],
            // ),

            // if (_paymentType.isBank) ...[
            //   const SizedBox(height: 10),
            //   Wrap(
            //     spacing: 8,
            //     runSpacing: 8,
            //     children:
            //         [
            //           PaymentType.upi,
            //           PaymentType.creditCard,
            //           PaymentType.debitCard,
            //           PaymentType.netBanking,
            //         ].map((p) {
            //           final selected = _paymentType == p;
            //           return GestureDetector(
            //             onTap: () => setState(() => _paymentType = p),
            //             child: AnimatedContainer(
            //               duration: const Duration(milliseconds: 180),
            //               padding: const EdgeInsets.symmetric(
            //                 horizontal: 12,
            //                 vertical: 8,
            //               ),
            //               decoration: BoxDecoration(
            //                 color: selected
            //                     ? const Color(0xFF0F6E56)
            //                     : AppColors.whiteColor,
            //                 borderRadius: BorderRadius.circular(8),
            //                 border: Border.all(
            //                   color: selected
            //                       ? const Color(0xFF0F6E56)
            //                       : const Color(0xFFD3D1C7),
            //                   width: 0.8,
            //                 ),
            //               ),
            //               child: Row(
            //                 mainAxisSize: MainAxisSize.min,
            //                 children: [
            //                   Text(
            //                     p.icon,
            //                     style: const TextStyle(fontSize: 14),
            //                   ),
            //                   const SizedBox(width: 6),
            //                   Text(
            //                     p.label,
            //                     style: TextStyle(
            //                       fontSize: 13,
            //                       fontWeight: FontWeight.w600,
            //                       color: selected
            //                           ? AppColors.whiteColor
            //                           : AppColors.textColor,
            //                     ),
            //                   ),
            //                 ],
            //               ),
            //             ),
            //           );
            //         }).toList(),
            //   ),

            //   // Bank name chips
            //   const SizedBox(height: 10),
            //   Wrap(
            //     spacing: 8,
            //     runSpacing: 8,
            //     children: _bankOptions.map((bank) {
            //       final selected = _bankNameCtrl.text == bank;
            //       return GestureDetector(
            //         onTap: () => setState(() {
            //           if (bank == 'Other') {
            //             _bankNameCtrl.clear();
            //           } else {
            //             _bankNameCtrl.text = bank;
            //           }
            //         }),
            //         child: AnimatedContainer(
            //           duration: const Duration(milliseconds: 150),
            //           padding: const EdgeInsets.symmetric(
            //             horizontal: 12,
            //             vertical: 7,
            //           ),
            //           decoration: BoxDecoration(
            //             color: selected
            //                 ? const Color(0xFF0F6E56)
            //                 : AppColors.whiteColor,
            //             borderRadius: BorderRadius.circular(8),
            //             border: Border.all(
            //               color: selected
            //                   ? const Color(0xFF0F6E56)
            //                   : const Color(0xFFD3D1C7),
            //               width: 0.8,
            //             ),
            //           ),
            //           child: Text(
            //             bank,
            //             style: TextStyle(
            //               fontSize: 13,
            //               fontWeight: FontWeight.w600,
            //               color: selected
            //                   ? AppColors.whiteColor
            //                   : AppColors.textColor,
            //             ),
            //           ),
            //         ),
            //       );
            //     }).toList(),
            //   ),

            //   if (!_bankOptions
            //       .where((b) => b != 'Other')
            //       .contains(_bankNameCtrl.text)) ...[
            //     const SizedBox(height: 10),
            //     TextFormField(
            //       controller: _bankNameCtrl,
            //       textCapitalization: TextCapitalization.characters,
            //       onChanged: (_) => setState(() {}),
            //       decoration: _deco(hint: 'Enter bank name e.g. HSBC, DBS...'),
            //     ),
            //   ],
            // ],