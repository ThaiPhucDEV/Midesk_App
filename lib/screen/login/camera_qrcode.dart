// // import 'package:flutter/material.dart';
// //
// // class CameraQRCode extends StatefulWidget {
// //
// //   @override
// //   State<CameraQRCode> createState() => _CameraQRCodeState();
// // }
// //
// // class _CameraQRCodeState extends State<CameraQRCode> {
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         elevation: 0,
// //         backgroundColor: Colors.white,
// //         leading: IconButton(onPressed: () {
// //           Navigator.pop(context);
// //         }, icon: const Icon(Icons.arrow_back_ios,color: Colors.black,),),
// //         actions: [
// //           TextButton(onPressed: () {}, child: const Text("Choose Image"))
// //         ],
// //       ),
// //       body: Container(
// //         color: Colors.white,
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Padding(
// //               padding: const EdgeInsets.all(15.0),
// //               child: Container(
// //                 decoration: BoxDecoration(
// //                   color: Colors.grey,
// //                   borderRadius: BorderRadius.circular(30)
// //                 ),
// //                 height: MediaQuery.of(context).size.height/2,
// //               ),
// //             ),
// //             const Padding(padding: EdgeInsets.all(40),child: Text("Bring the device close to your QR Code the system will scan the QR and log inautomatically after gettingthe information"),)
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:qr_code_scanner/qr_code_scanner.dart';
//
// import '../home_screen/bottomNav/ticket/export/export_new_ticket.dart';
//
// class QRViewExample extends StatefulWidget {
//   @override
//   _QRViewExampleState createState() => _QRViewExampleState();
// }
//
// class _QRViewExampleState extends State<QRViewExample> {
//   final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
//   Barcode? result;
//   QRViewController? controller;
//
//   @override
//   void reassemble() {
//     super.reassemble();
//     if (Platform.isAndroid) {
//       controller!.pauseCamera();
//     } else if (Platform.isIOS) {
//       controller!.resumeCamera();
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Column(
//         children: <Widget>[
//           Expanded(
//             flex: 4,
//             child: QRView(
//               key: qrKey,
//               onQRViewCreated: _onQRViewCreated,
//             ),
//           ),
//           Expanded(
//             flex: 1,
//             child: Center(
//               child: (result != null) ? Text('Barcode Type: ${result!.format}   Data: ${result!.code}') : Text('Scan a code'),
//             ),
//           )
//         ],
//       ),
//     );
//   }
//
//   void _onQRViewCreated(QRViewController controller) {
//     setState(() {
//       this.controller = controller;
//     });
//     controller.scannedDataStream.listen((scanData) {
//       setState(() {
//         result = scanData;
//         // Gửi mã đã quét được tới máy chủ để xác thực
//       });
//     });
//   }
// }
