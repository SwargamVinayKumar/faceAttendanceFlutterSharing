import 'package:face_attendance_flutter/pages/leave_approval_page_tab.dart';
import 'package:face_attendance_flutter/pages/profile_page_tab.dart';
import 'package:face_attendance_flutter/utils/statefullwrapper.dart';
import 'package:face_attendance_flutter/view_model/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../response_model/auth_response_model.dart';
import '../utils/custom_colors.dart';
import 'home_page_tab.dart';

class EmployeeMainPage extends StatefulWidget {
  const EmployeeMainPage({super.key});

  @override
  State<EmployeeMainPage> createState() => _EmployeeMainPageState();
}

class _EmployeeMainPageState extends State<EmployeeMainPage> {
  // final productViewModel = Get.put(ProductViewModel());
  int _selectedIndex = 0;
  var _selectedPageIndex = 0;
  final authViewModel  = Get.put(AuthViewModel());
  late List<Widget> _pages;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    final List<LabelValueModel> jeButtonOption = [LabelValueModel(label: "MARK ATTENDANCE",value: "assets/images/mark_attendance.png"),LabelValueModel(label: "TRACK ATTENDANCE",value: "assets/images/track_attendance.png"),LabelValueModel(label: "PENDING RECORDS",value: "assets/images/uploading.png")];

    _selectedPageIndex = 0;
    _pages = [
      HomePageTab(buttonOptions:jeButtonOption),
      // const LeaveApprovalPageTab(),
      const ProfilePageTab(),
      // const EmployListTab(),
    ];
    _pageController = PageController(initialPage: _selectedPageIndex);
  }

  void _onItemTapped(int index){
    setState(() {
      _selectedIndex = index;
      _pageController.jumpToPage(_selectedIndex);
    });
  }

  // void _monitorInternetConnection() {
  //   connectivitySubscription = Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
  //     if (result == ConnectivityResult.none) {
  //       authViewModel.internetConnection.value = false;
  //     } else {
  //       authViewModel.internetConnection.value = true;
  //     }
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return StatefulWrapper(
      onStart: (){

      },
      onInit: (){
      },
      child: Scaffold(
        backgroundColor: CustomColors.white,
        body: SafeArea(top: true,child:SizedBox(
          width: double.infinity,
          height:  double.infinity,
          child: Column(
            children: [
              Obx(() => authViewModel.internetConnection.value == false ?
              Container(width: double.infinity,color: CustomColors.red,child: Center(child: Text("No Internet Connection!",textAlign: TextAlign.center,style: TextStyle(color: CustomColors.white,fontWeight: FontWeight.w600),),),) : SizedBox()),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: _pages,
                ),
              ),
            ],
          ),
        )),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: CustomColors.secondary,
          selectedItemColor: CustomColors.primary,
          unselectedItemColor: CustomColors.white,
          unselectedIconTheme: IconThemeData(
            color: CustomColors.white,
          ),
          selectedIconTheme: IconThemeData(
            color: CustomColors.primary,
          ),
          selectedLabelStyle: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 10,
              fontFamily: 'Montserrat',
              color: CustomColors.primary),
          unselectedLabelStyle:  TextStyle(
              color: CustomColors.white,
              fontSize: 10,
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w500),
          items: [
            BottomNavigationBarItem(
              icon: Image.asset(
                'assets/images/home.png',
                width: 20,
                height: 20,
                color: _selectedIndex == 0
                    ? CustomColors.primary
                    : CustomColors.white,
              ),
              label: 'Home',
            ),
            // BottomNavigationBarItem(
            //   icon: Image.asset(
            //     'assets/images/leaves.png',
            //     width: 20,
            //     height: 20,
            //     color: _selectedIndex == 1
            //         ? CustomColors.primary
            //         : CustomColors.white,
            //   ),
            //   label: 'Leaves',
            // ),
            BottomNavigationBarItem(
              icon: Image.asset(
                'assets/images/profile.png',
                width: 20,
                height: 20,
                color: _selectedIndex == 1
                    ? CustomColors.primary
                    : CustomColors.white,
              ),
              label: 'Profile',
            ),
            // BottomNavigationBarItem(
            //   icon: Image.asset(
            //     'assets/images/employ_tab_icon.png',
            //     width: 20,
            //     height: 20,
            //     color: _selectedIndex == 3
            //         ? CustomColors.primary
            //         : CustomColors.white,
            //   ),
            //   label: 'Employs',
            // ),
          ],
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}
