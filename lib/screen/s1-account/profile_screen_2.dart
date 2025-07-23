// =======================>> Flutter Core
import 'package:calendar/shared/entity/enum/e_variable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';

// =======================>> Providers Components
import 'package:calendar/providers/global/auth_provider.dart';
import 'package:provider/provider.dart';

// =======================>> Shared Components
import 'package:calendar/shared/component/bottom_appbar.dart';
import 'package:calendar/shared/widget/helper.dart';
import 'package:calendar/shared/entity/helper/colors.dart';

// ::: Class-p1 > ProfileScreen2 (StatefulWidget)
class ProfileScreen2 extends StatefulWidget {
  const ProfileScreen2({super.key});

  @override
  State<ProfileScreen2> createState() => _ProfileScreen2State();
}

// ::: Class-sp1 > _ProfileScreen2State (State<ProfileScreen2>)
class _ProfileScreen2State extends State<ProfileScreen2> {
  final storage = FlutterSecureStorage();
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    // // Load initial data without calling setState during build
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   final authProvider = Provider.of<AuthProvider>(context, listen: false);
    //   authProvider.handleCheckAuth().catchError((e) {
    //     if (mounted) {
    //       _scaffoldMessengerKey.currentState?.showSnackBar(
    //         SnackBar(content: Text('Error loading user data: $e')),
    //       );
    //     }
    //   });
    // });
  }

  void showEditOptions() {
    showModalBottomSheet(
      useRootNavigator: true,
      isScrollControlled: false,
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  leading: Icon(Icons.edit, color: HColors.darkgrey),
                  title: Text('កែប្រែគណនី'),
                  onTap: () {
                    Navigator.pop(context);
                    context.push('/update-profile');
                  },
                ),
                ListTile(
                  leading: Icon(Icons.lock_outline, color: HColors.darkgrey),
                  title: Text('កែប្រែពាក្យសម្ងាត់'),
                  onTap: () {
                    Navigator.pop(context);
                    context.push('/update-password');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return ScaffoldMessenger(
          key: _scaffoldMessengerKey,
          child: Scaffold(
            backgroundColor: Colors.white,
            // appBar
            appBar: AppBar(
              title: Text(
                "គណនី",
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
              ),
              centerTitle: true,
            ),
            body:
                authProvider.isChecking
                    ? Center(child: CircularProgressIndicator())
                    : SafeArea(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            CustomHeader(),
                            FutureBuilder<Map<String, String?>>(
                              future: Future.wait([
                                authProvider.getUserName(),
                                authProvider.getUserEmail(),
                                authProvider.getUserPhone(),
                                authProvider.getUserAvatar(),
                                authProvider.getUserRole(),
                                authProvider.getLastUpdated(),
                              ]).then(
                                (results) => {
                                  'name': results[0],
                                  'email': results[1],
                                  'phone': results[2],
                                  'avatar': results[3],
                                  'role': results[4],
                                  'lastLogin': results[5],
                                },
                              ),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }
                                if (snapshot.hasError) {
                                  return Center(
                                    child: Text(
                                      'Error: ${snapshot.error ?? 'Unknown'}',
                                    ),
                                  );
                                }
                                final userData =
                                    snapshot.data ??
                                    {
                                      'name': 'Unknown User',
                                      'email': 'No Email',
                                      'phone': 'No Phone',
                                      'avatar': null,
                                      'role': 'No Role',
                                      'lastLogin': 'Unknown',
                                    };
                                return UserProfileHeaderAcc(
                                  authProvider: authProvider,
                                  userName: userData['name'],
                                  userEmail: userData['email'],
                                  userPhone: userData['phone'],
                                  userAvatar: userData['avatar'],
                                  userRole: userData['role'],
                                  lastLogin: userData['lastLogin'],
                                  onEditPressed: showEditOptions,
                                );
                              },
                            ),
                            SizedBox(height: 4),
                            // Profile Actions
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Card(
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(
                                    color: HColors.darkgrey.withOpacity(0.2),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    // Security
                                    ProfileActionItem(
                                      icon: Icons.shield_outlined,
                                      text: 'ពាក្យសម្ងាត់ និងសុវត្ថិភាព',
                                      trailingIcon: Icons.check_circle,
                                      isVerified: true,
                                      onTap: () {},
                                    ),
                                    // Notifications
                                    ProfileActionItem(
                                      icon: Icons.notifications_active,
                                      text: 'ការជូនដំណឹង',
                                      onTap: () {},
                                    ),
                                    // App Version
                                    ProfileActionItem(
                                      icon: Icons.info_outline,
                                      text: 'អំពីកម្មវិធី',
                                      trailingText: 'ជំនាន់ 1.0.0',
                                      onTap: () {},
                                    ),
                                    // Log Out
                                    ProfileActionItem(
                                      icon: Icons.logout,
                                      text: 'ចាកចេញ',
                                      onTap: () {
                                        showConfirmDialog(
                                          context,
                                          'បញ្ជាក់ការចាកចេញ',
                                          'តើអ្នកពិតជាប្រាកដចង់ចាកចេញមែនឬទេ?',
                                          DialogType.primary,
                                          () async {
                                            await authProvider.handleLogout();
                                            await storage.delete(
                                              key: 'checkIn',
                                            );
                                            context.go('/login');
                                          },
                                        );
                                      },
                                      isLast: true,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
          ),
        );
      },
    );
  }
}

// ::: Class-c1 > UserProfileHeaderAcc (StatelessWidget)
class UserProfileHeaderAcc extends StatelessWidget {
  final AuthProvider authProvider;
  final String? userName;
  final String? userEmail;
  final String? userPhone;
  final String? userAvatar;
  final String? userRole;
  final String? lastLogin;
  final VoidCallback? onEditPressed;

  const UserProfileHeaderAcc({
    super.key,
    required this.authProvider,
    this.userName,
    this.userEmail,
    this.userPhone,
    this.userAvatar,
    this.userRole,
    this.lastLogin,
    this.onEditPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Background image
            Container(
              height: 200,
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/pos1.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // Profile avatar
            Positioned(left: 16, bottom: -40, child: _buildAvatar()),
          ],
        ),
        SizedBox(height: 48),

        // Info and action
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name + Icon Buttons Row
              Row(
                children: [
                  Text(
                    userName ?? 'Unknown User',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  Spacer(),
                  IconButton(
                    onPressed: onEditPressed,
                    icon: Icon(Icons.edit, size: 20, color: Colors.grey[700]),
                  ),
                  SizedBox(width: 4),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.settings,
                      size: 20,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 4),

              // Contact Row
              Row(
                children: [
                  // Phone number
                  Flexible(
                    flex: 2,
                    child: Row(
                      children: [
                        Icon(Icons.phone, size: 13, color: Colors.grey[700]),
                        SizedBox(width: 4),
                        Text(
                          userPhone ?? 'No Phone',
                          style: TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // Separator
                  Text(
                    '|',
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),

                  // Email
                  Flexible(
                    flex: 4,
                    child: Row(
                      children: [
                        Icon(Icons.email, size: 13, color: Colors.grey[700]),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            userEmail ?? 'No Email',
                            style: TextStyle(fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Separator
                  Text(
                    '|',
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),

                  // Last login
                  Flexible(
                    flex: 1,
                    child: Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: Colors.grey[700],
                        ),
                        SizedBox(width: 4),
                        Text(
                          lastLogin ?? 'Unknown',
                          style: TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 8),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar() {
    Widget avatarImage;

    if (userAvatar != null && userAvatar!.isNotEmpty) {
      if (userAvatar!.startsWith('http')) {
        avatarImage = Image.network(
          userAvatar!,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildDefaultAvatar(),
        );
      } else {
        avatarImage = Image.network(
          '$mainUrlFile$userAvatar',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildDefaultAvatar(),
        );
      }
    } else {
      avatarImage = _buildDefaultAvatar();
    }

    return ClipOval(
      child: Container(
        width: 100,
        height: 100,
        color: Colors.grey.withOpacity(0.1),
        child: avatarImage,
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      width: 40.0,
      height: 40.0,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.withOpacity(0.5),
      ),
      child: const Center(
        child: Icon(Icons.person, size: 24.0, color: Colors.white),
      ),
    );
  }
}

// ::: Class-c2 > ProfileActionItem (StatelessWidget)
class ProfileActionItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? trailingText;
  final IconData? trailingIcon;
  final bool isVerified;
  final VoidCallback onTap;
  final bool isLast;

  const ProfileActionItem({
    super.key,
    required this.icon,
    required this.text,
    this.trailingText,
    this.trailingIcon,
    this.isVerified = false,
    required this.onTap,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Icon(icon, size: 24, color: HColors.darkgrey),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(text, style: const TextStyle(fontSize: 16)),
                ),
                if (trailingIcon != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 8, right: 8),
                    child: Icon(
                      trailingIcon,
                      size: 16,
                      color: isVerified ? Colors.green : HColors.darkgrey,
                    ),
                  ),
                if (trailingText != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 8, right: 8),
                    child: Text(
                      trailingText!,
                      style: TextStyle(fontSize: 14, color: HColors.darkgrey),
                    ),
                  ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: HColors.darkgrey,
                ),
              ],
            ),
          ),
          if (!isLast)
            Divider(height: 1, color: HColors.darkgrey.withOpacity(0.1)),
        ],
      ),
    );
  }
}
