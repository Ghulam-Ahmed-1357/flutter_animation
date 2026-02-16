import 'package:flutter/material.dart';
import 'package:popup_widget/folder_structure.dart';
import 'package:popup_widget/pagination.dart';
// import 'animated_logo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FolderStructurePage(),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:graphql_flutter/graphql_flutter.dart';

// void main() async {
//   await initHiveForFlutter(); // required by graphql_flutter cache system
//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   MyApp({super.key});

//   HttpLink httpLink = HttpLink("http://10.0.2.2:8000/graphql");

//   @override
//   Widget build(BuildContext context) {
//     ValueNotifier<GraphQLClient> client = ValueNotifier(
//       GraphQLClient(
//         link: httpLink,
//         cache: GraphQLCache(store: HiveStore()),
//       ),
//     );

//     return GraphQLProvider(
//       client: client,
//       child: MaterialApp(
//         title: 'GraphQL Demo',
//         home: UserListPage(),
//         debugShowCheckedModeBanner: false,
//       ),
//     );
//   }
// }

// class UserListPage extends StatelessWidget {
//   const UserListPage({super.key});
//   final String getUsersQuery = r'''
//   query {
//     users {
//       id
//       name
//       email
//       posts {
//         id
//         title
//         content
//       }
//     }
//   }
// ''';

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("GraphQL Users")),
//       body: Query(
//         options: QueryOptions(document: gql(getUsersQuery)),
//         builder: (result, {fetchMore, refetch}) {
//           if (result.isLoading) {
//             return Center(child: CircularProgressIndicator());
//           }

//           if (result.hasException) {
//             return Center(child: Text(result.exception.toString()));
//           }

//           final users = result.data?['users'] ?? [];

//           return ListView.builder(
//             itemCount: users.length,
//             itemBuilder: (context, index) {
//               final user = users[index];
//               final posts = user['posts'] as List;

//               return Card(
//                 margin: EdgeInsets.all(8),
//                 child: Padding(
//                   padding: const EdgeInsets.all(12.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         user['name'],
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       Text(user['email']),
//                       SizedBox(height: 8),
//                       Text(
//                         "Posts:",
//                         style: TextStyle(fontWeight: FontWeight.bold),
//                       ),
//                       // ignore: unnecessary_to_list_in_spreads
//                       ...posts.map((p) => Text("• ${p['title']}")).toList(),
//                       // ...posts.map((p) => Text("• ${p['content']}")),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }
