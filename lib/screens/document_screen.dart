import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:flutter_quill/quill_delta.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_docs_clone/auth_repository.dart/auth_repository.dart';
import 'package:google_docs_clone/auth_repository.dart/document_repository.dart';
import 'package:google_docs_clone/auth_repository.dart/socket_repository.dart';
import 'package:google_docs_clone/constants/colors.dart';
import 'package:google_docs_clone/models/document_model.dart';
import 'package:google_docs_clone/models/error_model.dart';
import 'package:google_docs_clone/widget/loader.dart';
import 'package:routemaster/routemaster.dart';

class DocumentScreen extends ConsumerStatefulWidget {
  final String id;
  const DocumentScreen({super.key, required this.id});

  @override
  ConsumerState<DocumentScreen> createState() => _DocumentScreenState();
}

class _DocumentScreenState extends ConsumerState<DocumentScreen> {
  final TextEditingController _controller = TextEditingController(
    text: 'Untitled Document',
  );
  quill.QuillController? _quillController;

  SocketRepository socketRepository = SocketRepository();
  ErrorModel? errorModel;

  void updateTitle(WidgetRef ref, String title) {
    ref
        .read(documentRespositoryProvider)
        .updateTitle(
          token: ref.read(userProvider)!.token,
          id: widget.id,
          title: title,
        );
  }

  @override
  void initState() {
    super.initState();
    socketRepository.joinRoom(widget.id);
    fetchDocumentData();
    socketRepository.changeListener((data) {
      _quillController?.compose(
        Delta.fromJson(data['delta']),
        _quillController?.selection ?? const TextSelection.collapsed(offset: 0),
        quill.ChangeSource.remote,
      );
    });

    Timer.periodic(const Duration(seconds: 2), (timer) {
      socketRepository.autoSave(<String, dynamic>{
        'delta': _quillController!.document.toDelta(),
        'room': widget.id,
      });
    });
  }

  void fetchDocumentData() async {
    errorModel = await ref
        .read(documentRespositoryProvider)
        .getDocumentById(ref.read(userProvider)!.token, widget.id);
    if (errorModel!.data != null) {
      _controller.text = (errorModel!.data as DocumentModel).title;
      _quillController = quill.QuillController(
        document: errorModel!.data.content.isEmpty
            ? quill.Document()
            : quill.Document.fromDelta(errorModel!.data.content),
        selection: const TextSelection.collapsed(offset: 0),
      );
      setState(() {});
    }
    _quillController!.document.changes.listen((event) {
      if (event.source == quill.ChangeSource.local) {
        Map<String, dynamic> map = {'delta': event.change, 'room': widget.id};
        socketRepository.typing(map);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    // _quillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_quillController == null) {
      return const Scaffold(body: Loader());
    }
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            children: [
              InkWell(
                onTap: () {
                  Routemaster.of(context).replace('/');
                },
                child: Image.asset('assets/images/docs-logo.png', height: 40),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 100,
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.only(left: 10),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: kblueColor),
                    ),
                  ),
                  onSubmitted: (value) => updateTitle(ref, value),
                ),
              ),
            ],
          ),
        ),

        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: kblueColor),
              onPressed: () {
                final scaffold = ScaffoldMessenger.of(context);
                Clipboard.setData(
                  ClipboardData(
                    text: 'http://localhost:3000/#/document/${widget.id}',
                  ),
                ).then(
                  (value) => scaffold.showSnackBar(
                    SnackBar(content: Text('Copied to Clipboard ')),
                  ),
                );
              },
              icon: Icon(Icons.lock, color: kwhiteColor, size: 16),
              label: const Text('Share'),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(decoration: BoxDecoration(color: kgreyColor)),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          quill.QuillSimpleToolbar(
            controller: _quillController!,
            config: const quill.QuillSimpleToolbarConfig(),
          ),
          Expanded(
            child: SizedBox(
              width: 400,
              child: Card(
                color: kwhiteColor,
                child: Padding(
                  padding: const EdgeInsets.all(30.0),
                  child: quill.QuillEditor.basic(
                    controller: _quillController!,
                    config: const quill.QuillEditorConfig(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
