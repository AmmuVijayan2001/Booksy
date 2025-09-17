// StreamBuilder<QuerySnapshot>(
// stream: FirebaseFirestore.instance.collection('users').snapshots(),
// builder:
// (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
// if (snapshot.connectionState == ConnectionState.waiting) {
// return const Center(child: CircularProgressIndicator());
// }
// if (snapshot.hasError) {
// return const Center(child: Text('Error fetching data'));
// }
// if (snapshot.hasData) {
// final users = snapshot.data!.docs;
//
// if (users.isEmpty) {
// return const Center(
// child: Text(
// 'No users found',
// style: TextStyle(color: Colors.white, fontSize: 16),
// ),
// );
// }
//
// return ListView.builder(
// itemCount: users.length,
// itemBuilder: (context, index) {
// final user = users[index].data() as Map<String, dynamic>;
// final name = user['name'] ?? 'No name';
// final phone = user['phone'] ?? 'No phone';
//
// return Card(
// color: Colors.grey[800],
// margin: const EdgeInsets.symmetric(
// vertical: 8.0, horizontal: 16.0),
// child: ListTile(
// leading: const Icon(Icons.person, color: Colors.white),
// title: Text(
// name,
// style: const TextStyle(
// color: Colors.white, fontSize: 18),
// ),
// subtitle: Row(
// mainAxisAlignment: MainAxisAlignment.spaceBetween,
// children: [
// Text(
// phone,
// style: const TextStyle(
// color: Colors.white70, fontSize: 14),
// ),
// Row(
// children: [
// GestureDetector(
// onTap: () => deleteUser(users[index].id),
// child: const  Icon(
// Icons.delete_outline,
// size: 15,
// color: Colors.white,
// ),
// ),
// const  SizedBox(
// width: 20,
// ),
// GestureDetector(
// onTap: () {
// Navigator.push(
// context,
// MaterialPageRoute(
// builder: (context) => EditPage(
// userId: users[index].id,
// currentName: name,
// currentPhone: phone),
// ));
// },
// child: const Icon(
// Icons.edit,
// size: 15,
// color: Colors.white,
// ),
// )
// ],
// )
// ],
// ),
// ),
// );
// },
// );
// }
// return const Center(
// child: Text(
// 'No data available',
// style: TextStyle(color: Colors.white, fontSize: 16),
// ));
// },
// ),