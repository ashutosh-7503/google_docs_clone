import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_docs_clone/auth_repository.dart/auth_repository.dart';
import 'package:google_docs_clone/auth_repository.dart/document_repository.dart';
import 'package:google_docs_clone/constants/colors.dart';
import 'package:google_docs_clone/models/document_model.dart';
import 'package:google_docs_clone/models/error_model.dart';
import 'package:google_docs_clone/widget/loader.dart';
import 'package:routemaster/routemaster.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  void signOut(WidgetRef ref) {
    ref.read(authRepositoryProvider).signOut();
    ref.read(userProvider.notifier).update((state) => null);
  }

  void createDoc(BuildContext context, WidgetRef ref) async {
    String token = ref.read(userProvider)!.token;
    final snackBar = ScaffoldMessenger.of(context);
    final navigator = Routemaster.of(context);
    final errorModel = await ref
        .read(documentRespositoryProvider)
        .createDocument(token);
    if (errorModel.data != null) {
      navigator.push('/document/$errorModel.data.id');
    } else {
      snackBar.showSnackBar(SnackBar(content: Text(errorModel.error!)));
    }
  }

  void navigateToDocs(BuildContext context, String id) {
    Routemaster.of(context).push('/document/$id');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String token = ref.read(userProvider)!.token;
    final TextEditingController _code = TextEditingController();
    // final docAsync = ref.watch(documentsProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(documentsProvider);
          await ref.read(documentsProvider.future);
        },
        child: CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: true,
              title: Text(
                'Docs',
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text('Paste your document id here'),
                          content: TextField(controller: _code),
                          actions: [
                            TextButton(
                              onPressed: ()=>navigateToDocs(context, _code.text.trim()),
                              child: Text('Go to document'),
                            ),
                          ],
                        );
                      },
                    );
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: kblueColor),
                  child: Text(
                    'Open with code',
                    style: TextStyle(color: kwhiteColor),
                  ),
                ),
                IconButton(
                  onPressed: () => signOut(ref),
                  icon: Icon(Icons.logout, color: kredColor),
                ),
              ],
            ),
            FutureBuilder<ErrorModel>(
              future: ref
                  .watch(documentRespositoryProvider)
                  .getDocuments(token),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return SliverToBoxAdapter(child: Loader());
                }
                final documents = snapshot.data?.data ?? [];
                return SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    DocumentModel documentModel = documents[index];
                    return Column(
                      children: [
                        ListTile(
                          onTap: () =>
                              navigateToDocs(context, documentModel.id),
                          splashColor: Theme.of(context).splashColor,
                          dense: false,
                          leading: Icon(
                            Icons.picture_as_pdf,
                            color: Colors.red[400],
                          ),
                          title: Text(documentModel.title),
                          trailing: IconButton(
                            onPressed: () {},
                            icon: Icon(Icons.delete),
                          ),
                        ),
                        // const SizedBox(height: 8),
                      ],
                    );
                  }, childCount: documents.length),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kblueColor,
        onPressed: () => createDoc(context, ref),
        child: Icon(Icons.create, color: Colors.white),
      ),
    );
  }
}
