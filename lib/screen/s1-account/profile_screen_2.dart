// =======================>> Flutter Core
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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
  String? userName;
  String? userAvatar;
  String? userRole;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final AuthProvider authProvider = AuthProvider();
    try {
      final name = await authProvider.getUserName();
      final avatar = await authProvider.getUserAvatar();
      final role = await authProvider.getUserRole();

      if (mounted) {
        setState(() {
          userName = name ?? 'Unknown User';
          userAvatar = avatar;
          userRole = role ?? 'No Role';
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          userName = 'Unknown User';
          userRole = 'No Role';
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          // appBar
          appBar: AppBar(
            title: Text(
              "គណនី",
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  CustomHeader(),
                  UserProfileHeaderAcc(
                    authProvider: authProvider,
                    userName: userName,
                    userEmail: userRole,
                  ),
                  SizedBox(height: 4),
                  // Profile Actions
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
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
                                  await storage.delete(key: 'checkIn');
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
        );
      },
    );
  }
}

// ::: Class-c1 > UserProfileHeaderAcc (StatefulWidget)
class UserProfileHeaderAcc extends StatefulWidget {
  final AuthProvider authProvider;
  final String? userName;
  final String? userEmail;

  const UserProfileHeaderAcc({
    super.key,
    required this.authProvider,
    this.userName,
    this.userEmail,
  });

  @override
  State<UserProfileHeaderAcc> createState() => _UserProfileHeaderAccState();
}

// ::: Class-sc1 > _UserProfileHeaderAccState (UserProfileHeaderAcc>)
class _UserProfileHeaderAccState extends State<UserProfileHeaderAcc> {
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
                  image: AssetImage('assets/images/pos-back.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // Profile avatar
            Positioned(
              left: 16,
              bottom: -40,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 46,
                      backgroundImage: AssetImage('assets/images/suvannet.png'),
                    ),
                  ),
                ],
              ),
            ),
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
                    'ចាន់ សុវ៉ាន់ណេត',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  Spacer(),
                  IconButton(
                    onPressed: () {},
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
                          '099 999 999',
                          style: TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // Separator
                  SizedBox(width: 6),
                  Text(
                    '|',
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                  SizedBox(width: 6),

                  // Email
                  Flexible(
                    flex: 4,
                    child: Row(
                      children: [
                        Icon(Icons.email, size: 13, color: Colors.grey[700]),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'borath.muniroath@gmail.com',
                            style: TextStyle(fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Separator
                  SizedBox(width: 6),
                  Text(
                    '|',
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                  SizedBox(width: 6),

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
                          '1h',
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
