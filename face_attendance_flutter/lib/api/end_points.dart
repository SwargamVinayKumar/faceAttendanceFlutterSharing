class EndPoints {
  EndPoints._();

  static const employeeAttendanceVersion = "employeeAttendanceVersion";
  static const login = "services/master/json/login";
  static const changePassword = "services/master/json/passwordUpdate";
  static const uploadEnrollment = "services/master/json/uploadEnrollment";
  static const fetchEnrollments = "services/master/json/fetchEnrollment";
  static const fetchEmployStatus = "services/master/json/employeeStatus";

  static const markAttendance = "api/MobileApp/MobileLogsInsert";
  static const fetchEmployeeAttendance = "api/MobileApp/MobileEmployeeAbsentPresentCounts";
  static const dateAttendance = "api/MobileApp/FetchMobileEmployeeAttendanceOnclick";


}