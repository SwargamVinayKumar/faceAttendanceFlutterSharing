import 'package:face_attendance_flutter/utils/app_styles.dart';
import 'package:face_attendance_flutter/utils/custom_colors.dart';
import 'package:flutter/material.dart';

class LeaveApprovalPageTab extends StatelessWidget {
  const LeaveApprovalPageTab({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> leaveList = [];


    final List<String> myTabs = [
      "All",
      "Casual",
      "Sick"
    ];

    return DefaultTabController(
      length: myTabs.length,
      child: Scaffold(
          backgroundColor: CustomColors.white,
          body: SafeArea(top:true
              ,child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12,vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text("Leaves",style: TextStyle(fontWeight: FontWeight.w700,color: CustomColors.textColor,fontSize: 22),),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: TabBar(
                        dividerColor:CustomColors.white,
                        tabAlignment: TabAlignment.center,
                        unselectedLabelColor: CustomColors.textColor,
                        isScrollable: true,
                        indicatorColor: CustomColors.primary,
                        unselectedLabelStyle: TextStyle(
                          fontSize: 20, // Font size
                          fontWeight: FontWeight.w600,
                          fontStyle: FontStyle.normal,
                          color: CustomColors.textColor,
                          fontFamily: 'Montserrat',
                        ) ,
                        labelStyle: TextStyle(
                          fontSize: 20, // Font size
                          fontWeight: FontWeight.w600,
                          fontStyle: FontStyle.normal,
                          color: CustomColors.textColor,
                          fontFamily: 'Montserrat',
                        ),
                        tabs: myTabs.map((tabElement){
                          return Tab(
                            child: SizedBox(
                              width: MediaQuery.sizeOf(context).width * 0.35,
                              child: Center(child: Text(tabElement)), // Center the text inside the tab
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    Expanded(child: TabBarView(
                        children:
                        myTabs.map((tabName){
                          return SingleChildScrollView(
                            child: ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: leaveList.length ?? 0,
                                itemBuilder: (context, index) {
                                  final leaveData = leaveList[index];
                                  return Container(decoration: AppStyles.googleContainerStyle,child: const Column(
                                    children: [
                                      Text("bocsdx")
                                    ],
                                  ),);
                                }),
                          );
                        }).toList()
                    ),)
                  ],
                ),
              ))),
    );
  }
}

