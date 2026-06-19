import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:language_translator_app/profile_screen/profile_Controller.dart' show ProfileController;
import 'package:language_translator_app/service/storage_service.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app_routes.dart';
import '../payment/subscription_screen.dart';
import 'model/profile.dart';
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileController());
    // final StorageService _storageService = StorageService();
    final StorageService _storageService = Get.find<StorageService>();
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = controller.userProfile.value;
        final isPremium = controller.isPremium.value;

        return RefreshIndicator(
          onRefresh: () => controller.refreshData(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                _buildHeader(user),
                const SizedBox(height: 20),
                Text(
                  user?.name ?? "Guest User",
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                _buildStatusBadge(user?.plan?.toString(),isPremium),
                const SizedBox(height: 30),
                _buildSectionTitle("Account Settings"),

                // _buildProfileItem(
                //   icon: Icons.star,
                //   color: Colors.amber,
                //   title: isPremium ? "Subscription Active" : "Upgrade to Premium",
                //   subtitle: isPremium ? "You are a Pro member" : "Remove ads & unlock features",
                //   onTap: () async {
                //   await Get.to(SubscriptionScreen());
                //   },
                // ),

                _buildProfileItem(
                  icon: Icons.history,
                  color: Colors.purple,
                  title: "Translation History",
                  subtitle: "View your saved translations",
                  onTap: () => Get.toNamed(AppRoutes.history),
                ),

                const SizedBox(height: 20),

                // _buildSectionTitle("Support"),
                // _buildProfileItem(
                //   icon: Icons.help_outline,
                //   color: Colors.green,
                //   title: "Help & Support",
                //   onTap: () {},
                // ),

                _buildProfileItem(
                  icon: Icons.logout,
                  color: Colors.red,
                  title: "Logout",
                  onTap: () async {

                    await _storageService.clearAuthData();
                    print(await _storageService.getAuthToken());
                    Get.offAllNamed(AppRoutes.login);

                    // _storageService.clearAuthData();
                    // Get.offAllNamed(AppRoutes.login);

                  },
                ),

                const SizedBox(height: 20),
                _buildProfileItem(
                  icon: Icons.delete,
                  color: Colors.red,
                  title: "Delete Account",
                  onTap: () async {

                     _showDeleteConfirmation(context);
                  },
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      }),
    );
  }
  void _showReturnMessage(BuildContext context) {
    // Show message when user comes back to app
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log out after completing account deletion'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 6),
        ),
      );
    });
  }
  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Delete Account',
            style: TextStyle(color: Colors.red),
          ),
          content: const Text(
            'Are you sure you want to delete your account? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                try {
                  Navigator.pop(context);
                  final Uri url = Uri.parse('https://admin.mothertonguetranslator.com/delete-account');
                  // First, try to check if we can launch
                  final bool canLaunch = await canLaunchUrl(url);

                  if(canLaunch) {
                    final bool success = await launchUrl(
                      url,
                      mode: LaunchMode.externalApplication,
                    );
                    if(!success) {
                       //If external mode fails, try platform default
                      await launchUrl(url, mode: LaunchMode.platformDefault);
                    }
                    _showReturnMessage(context);
                  }
                } catch (e) {
                  print('Error launching URL: $e');
                }

              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Okay'),
            ),
          ],
        );
      },
    );
  }

  // --- UI COMPONENTS ---

  Widget _buildHeader(Profile? user) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Blue Curved Background
        Container(
          height: 220,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade800, Colors.blue.shade500],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(70)),
          ),
        ),
        // Header Content
        Column(
          children: [
            const SizedBox(height: 50),
            const Text(
              "My Profile",
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white,
                // Replace with NetworkImage(user.image) if you have URLs in API
                child: const Icon(Icons.person, size: 65, color: Colors.blue),
              ),
            ),

          ],
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String? plan,bool isPremium) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isPremium ? Colors.amber : Colors.grey[300],
        borderRadius:BorderRadius.circular(20),
      ),
      child: Text(
         plan=="free" ? "FREE ACCOUNT":"PRO MEMBER",
        style: TextStyle(
          color: isPremium ? Colors.white : Colors.black54,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildProfileItem({
    required IconData icon,
    required Color color,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(fontSize: 13)) : null,
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      ),
    );
  }
}


// class ProfileScreen extends StatelessWidget {
//   // Initialize the controller
//   final controller = Get.put(ProfileController());
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       // Use Obx to rebuild when data changes
//       body: Obx(() {
//         if (controller.isLoading.value) {
//           return const Center(child: CircularProgressIndicator());
//         }
//
//         final user = controller.userProfile.value;
//         final isPremium = controller.isPremium.value;
//
//         return RefreshIndicator(
//           onRefresh: () => controller.refreshData(),
//           child: SingleChildScrollView(
//             child: Column(
//
//               children: [
//
//                 Stack(
//                   alignment: Alignment.center,
//                   children: [
//                     Container(
//                       height: 220,
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [Colors.blue.shade800, Colors.blue.shade500],
//                           // colors: [Color(0xFF1A237E), Color(0xFF536DFE)],
//                           begin: Alignment.topCenter,
//                           end: Alignment.bottomCenter,
//                         ),
//                         borderRadius: const BorderRadius.vertical(
//                           bottom: Radius.circular(70),
//                         ),
//                       ),
//                     ),
//
//
//
//                     Column(
//                       children: [
//                         const SizedBox(height: 50),
//                         const Text(
//                           "My Profile",
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 22,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 20),
//                         // Profile Image with Border
//                         Container(
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             border: Border.all(color: Colors.white, width: 4),
//                           ),
//                           child: const CircleAvatar(
//                             radius: 50,
//                             backgroundColor: Colors.white,
//                             child: Icon(Icons.person, size: 60, color: Colors.blue),
//                           ),
//                         ),
//
//
//                       ],
//                     ),
//
//
//                     SizedBox(height: 15),
//
//                     Text(
//                       "User Name",
//                       style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//                     ),
//                     const SizedBox(height: 5),
//                     // Dynamic Status Badge
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
//                       decoration: BoxDecoration(
//                         color: isPremium ? Colors.amber : Colors.grey[300],
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Text(
//                         isPremium ? "PRO MEMBER" : "FREE ACCOUNT",
//                         style: TextStyle(
//                           color: isPremium ? Colors.white : Colors.black54,
//                           fontWeight: FontWeight.bold,
//                           fontSize: 12,
//                         ),
//                       ),
//                     ),
//
//                     const SizedBox(height: 30),
//
//                     // --- SETTINGS LIST ---
//                     _buildSectionTitle("Account Settings"),
//                     _buildProfileItem(
//                       icon: Icons.star,
//                       color: Colors.amber,
//                       title: isPremium ? "Subscription Active" : "Upgrade to Premium",
//                       subtitle: isPremium ? "You have full access" : "Remove ads & unlock history",
//                       onTap: () {
//                         // Navigate to your Premium Screen
//                         // Navigator.push(context, MaterialPageRoute(builder: (context) => PremiumScreen()));
//                       },
//                     ),
//                     _buildProfileItem(
//                       icon: Icons.history,
//                       color: Colors.blue,
//                       title: "Translation History",
//                       subtitle: "View your past translations",
//                       onTap: () {
//                         // Navigate to History
//
//                         Get.toNamed(AppRoutes.history);
//
//                       },
//                     ),
//
//                     const SizedBox(height: 20),
//
//                     _buildSectionTitle("Support"),
//                     _buildProfileItem(
//                       icon: Icons.help_outline,
//                       color: Colors.green,
//                       title: "Help & Support",
//                       onTap: () {},
//                     ),
//                     _buildProfileItem(
//                       icon: Icons.logout,
//                       color: Colors.red,
//                       title: "Logout",
//                       onTap: () {},
//                     ),
//                     const SizedBox(height: 30),
//
//
//                     // --- USER INFO & STATUS ---
//
//                   ],
//                 )
//
//                 // _buildHeader(user),
//                 // const SizedBox(height: 15),
//                 //
//                 // // Dynamic Name
//                 // Text(
//                 //   user?.name ?? "User Name", // Using data from API
//                 //   style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//                 // ),
//                 //
//                 // const SizedBox(height: 5),
//                 //
//                 // // Dynamic Status Badge
//                 // _buildStatusBadge(isPremium),
//                 //
//                 // const SizedBox(height: 30),
//                 //
//                 // _buildSectionTitle("Account Settings"),
//                 // _buildProfileItem(
//                 //   icon: Icons.star,
//                 //   color: Colors.amber,
//                 //   title: isPremium ? "Premium Active" : "Upgrade to Premium",
//                 //   subtitle: isPremium ? "Enjoy your full access" : "Remove ads & unlock history",
//                 //   onTap: () {},
//                 // ),
//                 //
//                 // _buildProfileItem(
//                 //   icon: Icons.email_outlined,
//                 //   color: Colors.blue,
//                 //   title: "Email",
//                 //   subtitle: user?.email ?? "Not provided",
//                 //   onTap: () {},
//                 // ),
//
//                 // ... rest of your items ...
//                 ]
//           )
//           ),
//         );
//       }),
//     );
//   }
//   Widget _buildSectionTitle(String title) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//       child: Text(
//         title,
//         style: TextStyle(
//           color: Colors.grey[600],
//           fontSize: 14,
//           fontWeight: FontWeight.bold,
//           letterSpacing: 1.1,
//         ),
//       ),
//     );
//   }
//   Widget _buildProfileItem({
//     required IconData icon,
//     required Color color,
//     required String title,
//     String? subtitle,
//     required VoidCallback onTap,
//   }) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(15),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: ListTile(
//         onTap: onTap,
//         leading: Container(
//           padding: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: color.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Icon(icon, color: color),
//         ),
//         title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
//         subtitle: subtitle != null ? Text(subtitle) : null,
//         trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
//       ),
//     );
//   }
//
//   Widget _buildHeader(Profile? user) {
//     return Stack(
//       alignment: Alignment.center,
//       children: [
//         Container(
//           height: 220,
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Colors.blue.shade800, Colors.blue.shade500],
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//             ),
//             borderRadius: const BorderRadius.vertical(bottom: Radius.circular(70)),
//           ),
//         ),
//         Column(
//           children: [
//             const SizedBox(height: 50),
//             const Text("My Profile", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 20),
//             Container(
//               decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 4)),
//               child:
//
//               CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
//               // CircleAvatar(
//               //   radius: 50,
//               //   backgroundColor: Colors.white,
//               //   // Load profile image from API if available
//               //   // backgroundImage: user?.profileImage != null ? NetworkImage(user!.profileImage!) : null,
//               //   // child: user?.profileImage == null ? const Icon(Icons.person, size: 60, color: Colors.blue) : null,
//               // ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
//
//   Widget _buildStatusBadge(bool isPremium) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
//       decoration: BoxDecoration(
//         color: isPremium ? Colors.amber : Colors.grey[300],
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Text(
//         isPremium ? "PRO MEMBER" : "FREE ACCOUNT",
//         style: TextStyle(
//           color: isPremium ? Colors.white : Colors.black54,
//           fontWeight: FontWeight.bold,
//           fontSize: 12,
//         ),
//       ),
//     );
//   }
//
// // ... keep your existing _buildProfileItem and _buildSectionTitle widgets ...
// }